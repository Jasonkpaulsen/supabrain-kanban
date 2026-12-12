select set_config('application_name', 'attended:jarvis:SB-850', true) ;

create or replace function public.lce_create_write_ticket(p_article_id uuid)
returns jsonb
language plpgsql
set search_path to ''
as $fn$
-- SB-850 (Jason 2026-11-18 19:27 ET "make the fix with recommendations"): create a build-ready
-- Write: ticket for an approved LCE article so phb-lce can write it in its next run, without a
-- separate spec run. Idempotent. Cases follow lanes.writer.writer_case_set of the approved
-- phb-lce profile (md5 17a0103a). Called by the lce-article-sweep task.
declare
  c_user   constant uuid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  c_proj   constant uuid := '90d800b3-e508-47d7-acc9-56c668f7234f';
  c_writer constant uuid := 'e50f05b3-a328-4b05-987c-d88d34becb14';
  a        public.articles%rowtype;
  v_wi     uuid;
  v_code   text;
  v_new    boolean := false;
  v_cases  int := 0;
  v_num    text;
  v_aid    text := p_article_id::text;
  v_q      text[];
  v_t      text[];
  v_e      text[];
  i        int;
begin
  select * into a from public.articles
   where id = p_article_id and user_id = c_user and project_id = c_proj;
  if not found then
    return jsonb_build_object('ok', false, 'reason', 'ARTICLE_NOT_FOUND', 'article_id', p_article_id);
  end if;

  select w.id, w.ticket_code into v_wi, v_code
    from public.work_items w
   where w.project_id = c_proj and w.type = 'task' and coalesce(w.archived, false) = false
     and w.status in ('backlog', 'todo', 'in_progress', 'review', 'on_hold')
     and w.meta ->> 'article_id' = v_aid
   order by w.created_at
   limit 1;

  if v_wi is null then
    if a.status <> 'approved' then
      return jsonb_build_object('ok', false, 'reason', 'NOT_APPROVED', 'status', a.status, 'article_id', p_article_id);
    end if;
    if nullif(btrim(coalesce(a.body_md, '')), '') is not null then
      return jsonb_build_object('ok', false, 'reason', 'BODY_PRESENT', 'article_id', p_article_id);
    end if;

    insert into public.work_items (project_id, user_id, title, description, status, priority, type,
                                   approval_status, authority_level, action_category,
                                   assigned_agent_id, assignee, meta)
    values (c_proj, c_user, 'Write: ' || a.title,
      'Write the LinkedIn article for the idea Jason approved in Article Studio.' || chr(10) ||
      'Pillar: ' || coalesce(a.pillar, 'n/a') || chr(10) ||
      'Hook: ' || coalesce(a.hook, 'n/a') || chr(10) ||
      'Slot: ' || coalesce(a.publish_slot_label, 'n/a') || chr(10) ||
      'Target: 1500 to 2000 words, hook under 210 characters, Content Writer standards plus the Humanizer pass.' || chr(10) || chr(10) ||
      'ACCEPTANCE CRITERIA (phb-lce writer_case_set, one test case each)' || chr(10) ||
      '1. Article status is in_review (or later, if Jason moved it on).' || chr(10) ||
      '2. 1500 to 2000 words in body_md, headings excluded.' || chr(10) ||
      '3. First paragraph (the hook) at most 210 characters.' || chr(10) ||
      '4. No em or en dash in body_md.' || chr(10) ||
      '5. None of the Content Writer banned phrases.' || chr(10) ||
      '6. A [Content Writer] HUMANIZED: comment on this ticket from the build run.' || chr(10) ||
      '7. A feedback_history entry by Content Writer from the build run.' || chr(10) ||
      '8. Editorial fields (approved_by, approved_at, scheduled_for, published_at) unchanged while in_review.' || chr(10) || chr(10) ||
      'Built by phb-lce (writer lane, Content Writer). Never approve, schedule or publish.',
      'todo', 'high', 'task', 'approved', 1, 'draft_writing', c_writer, 'Content Writer',
      jsonb_build_object('article_id', p_article_id, 'created_by', 'lce-article-sweep', 'lane', 'writer',
                         'created_via', 'lce_create_write_ticket'))
    returning id, ticket_code into v_wi, v_code;
    v_new := true;
  else
    update public.work_items
       set meta = coalesce(meta, '{}'::jsonb) || jsonb_build_object('lane', 'writer')
     where id = v_wi and nullif(meta ->> 'lane', '') is null
       and coalesce(held_by_gate, '') not like 'enforce\_%';
  end if;

  if exists (select 1 from public.test_cases t
              where t.work_item_id = v_wi and coalesce(t.archived, false) = false and t.status <> 'retired') then
    return jsonb_build_object('ok', true, 'work_item_id', v_wi, 'ticket_code', v_code, 'created', v_new,
                              'cases_added', 0, 'note', 'cases already present');
  end if;

  v_num := regexp_replace(coalesce(v_code, ''), '\D', '', 'g');
  if v_num = '' then
    return jsonb_build_object('ok', false, 'reason', 'NO_TICKET_CODE', 'work_item_id', v_wi);
  end if;

  v_t := array[
    'Article status is in_review or later',
    'Word count 1500 to 2000 (headings excluded)',
    'Hook (first paragraph) at most 210 characters',
    'No em or en dash in body_md',
    'No Content Writer banned phrase',
    'HUMANIZED comment from the build run',
    'feedback_history entry by Content Writer from the build run',
    'Editorial fields unchanged while in_review'];
  v_e := array[
    'pass = true (status in_review, scheduled or published)',
    'pass = true (words between 1500 and 2000)',
    'pass = true (hook_chars <= 210)',
    'pass = true (dash_count = 0, body present)',
    'pass = true (no banned phrase, body present)',
    'pass = true (a [Content Writer] HUMANIZED: comment between the build claim and review_entered_at)',
    'pass = true (entry by Content Writer whose run_id = meta.developed_run_id)',
    'pass = true (fields equal the values recorded at ticket creation, or status is no longer in_review)'];
  v_q := array[
    format($q$select a.status in ('in_review', 'scheduled', 'published') as pass, a.status from public.articles a where a.id = %L$q$, v_aid),
    format($q$select coalesce(s.n between 1500 and 2000, false) as pass, s.n as words from (select (select count(*) from regexp_split_to_table(regexp_replace(coalesce(a.body_md, ''), '^#[^\n]*$', '', 'gn'), '\s+') w where w <> '') as n from public.articles a where a.id = %L) s$q$, v_aid),
    format($q$select coalesce(char_length(h.p) <= 210, false) as pass, char_length(h.p) as hook_chars from (select (select btrim(b) from regexp_split_to_table(coalesce(a.body_md, ''), '\n\s*\n') with ordinality t(b, i) where btrim(b) <> '' and btrim(b) !~ '^#' order by i limit 1) as p from public.articles a where a.id = %L) h$q$, v_aid),
    format($q$select coalesce(btrim(a.body_md), '') <> '' and strpos(a.body_md, chr(8212)) = 0 and strpos(a.body_md, chr(8211)) = 0 as pass, char_length(coalesce(a.body_md, '')) - char_length(replace(replace(coalesce(a.body_md, ''), chr(8212), ''), chr(8211), '')) as dash_count from public.articles a where a.id = %L$q$, v_aid),
    format($q$select coalesce(btrim(a.body_md), '') <> '' and a.body_md !~* '(in today.s rapidly evolving landscape|game-changer|paradigm shift|leverage|synergy|best-in-class|thought leader|disrupt)' as pass from public.articles a where a.id = %L$q$, v_aid),
    format($q$select exists (select 1 from public.work_items w join public.work_item_comments c on c.work_item_id = w.id where w.id = %L and c.body like '[Content Writer] HUMANIZED:%%' and c.created_at >= (select min(l.at) from public.phb_run_ticket_log l where l.work_item_id = w.id and l.outcome = 'CLAIMED' and l.stage in ('build', 'rework') and l.run_id::text = w.meta ->> 'developed_run_id') and c.created_at <= w.review_entered_at) as pass$q$, v_wi::text),
    format($q$select exists (select 1 from public.articles a, public.work_items w, jsonb_array_elements(coalesce(a.feedback_history, '[]'::jsonb)) e where a.id = %L and w.id = %L and e ->> 'by' = 'Content Writer' and e ->> 'run_id' = w.meta ->> 'developed_run_id') as pass$q$, v_aid, v_wi::text),
    format($q$select a.status <> 'in_review' or (a.approved_by is not distinct from %L and a.approved_at is not distinct from %L::timestamptz and a.scheduled_for is not distinct from %L::timestamptz and a.published_at is not distinct from %L::timestamptz) as pass from public.articles a where a.id = %L$q$,
           a.approved_by, a.approved_at, a.scheduled_for, a.published_at, v_aid)];

  for i in 1 .. 8 loop
    insert into public.test_cases (user_id, project_id, work_item_id, test_code, title, description, category,
                                   test_type, test_steps, expected_result, test_query, status, priority, meta)
    values (c_user, c_proj, v_wi, format('TC-LCE%s-%s', v_num, i), v_t[i],
            'phb-lce writer_case_set case ' || i || ' for ' || v_code || ' (article ' || v_aid || ').',
            case when i in (7, 8) then 'data_integrity' else 'functional' end,
            'sql_query',
            'Run test_query read-only through execute_sql and read the pass column. Evidence: counts and ids only, never article text.',
            v_e[i], v_q[i], 'ready', 'high',
            jsonb_build_object('drafted_by', 'LinkedIn Content PM', 'template', 'phb-lce writer_case_set (profile 17a0103a)',
                               'created_via', 'lce_create_write_ticket', 'case', i));
    v_cases := v_cases + 1;
  end loop;

  return jsonb_build_object('ok', true, 'work_item_id', v_wi, 'ticket_code', v_code, 'created', v_new, 'cases_added', v_cases);
end
$fn$;

revoke all on function public.lce_create_write_ticket(uuid) from public, anon, authenticated;

comment on function public.lce_create_write_ticket(uuid) is 'SB-850: build-ready Write: ticket (meta.lane writer + 8 phb-lce writer cases) for an approved LCE article. Idempotent. Called by lce-article-sweep.';;
