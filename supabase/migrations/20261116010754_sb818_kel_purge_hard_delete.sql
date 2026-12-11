-- SB-818 KEL / prediction-markets purge, option B hard delete. Package migration.sql md5 a4b8a159 (template). Confirmed by Jason 2026-11-15 20:06 ET: "confirm delete SB-818".
do $sb818$
declare
  c_confirm_words constant text := $q$confirm delete SB-818$q$;
  c_said_at_txt   constant text := $q$2026-11-15 20:06 America/New_York$q$;
  c_project  constant uuid  := 'ef6fdb53-9fd1-4d28-a7b8-d48b00074349';
  c_ticket   constant uuid  := '72e5e4ba-b501-4a2c-826a-946cf332533e';
  c_expect   constant jsonb := '{"work_items":65,"test_cases":48,"test_runs":91,"work_item_comments":20,"work_item_links":17,"reference_items":6,"governance_audit_links":106,"decision_links":1}';
  c_fp       constant jsonb := '{"work_items":"368d178b0ad110d6423ed87ed608f5f6","test_cases":"7f703c6cfd4f4bdb9b156753780335cf","test_runs":"ff96eb1d8849c0cd01ca41815f47ab80","work_item_comments":"1e8e59360fe42559f8100441df5c9252","work_item_links":"6c0a8377869ed300441d34735a58336d","reference_items":"457f8f0fe6f245ba71966c548714298d","governance_audit_links":"b2302fa1a150a433439501d91e269ddc","decision_links":"fdfc0b90589173a609ef5a6a6b178f60"}';
  c_window_check constant boolean := true;
  c_approval constant text := 'Jason Paulsen, chat 2026-11-15 19:41 ET: "SB-818''s hard-delete of KEL''s cancelled tickets - approved"';
  v_said_at  timestamptz;
  v_et       time;
  v_wi  uuid[]; v_tc uuid[]; v_tr uuid[]; v_cm uuid[]; v_lk uuid[]; v_ref uuid[]; v_ga uuid[]; v_dec uuid[];
  v_got      jsonb;
  v_fp       jsonb;
  v_n        bigint;
  v_del      jsonb := '{}';
  v_ga_total_before bigint;
  v_ga_total_after  bigint;
  v_ticket_status text;
  v_ticket_code   text;
  v_report   jsonb;
  k          text;
begin
  if c_confirm_words is null or c_confirm_words = '<' || 'JASON_CONFIRM_WORDS' || '>' or c_confirm_words ~ '^\s*<.*>\s*$'
     or c_said_at_txt is null or c_said_at_txt = '<' || 'SAID_AT' || '>' or c_said_at_txt ~ '^\s*<.*>\s*$' then
    raise exception 'SB818-GUARD-0: confirm words / said_at placeholders are not filled. Nothing was changed.';
  end if;
  if c_confirm_words !~* 'confirm delete' or c_confirm_words !~* 'SB-?818' then
    raise exception 'SB818-GUARD-0: the confirm words must contain "confirm delete" and "SB-818" (got: %). Nothing was changed.', c_confirm_words;
  end if;
  begin
    v_said_at := c_said_at_txt::timestamptz;
  exception when others then
    raise exception 'SB818-GUARD-0: SAID_AT "%" is not a timestamp. Nothing was changed.', c_said_at_txt;
  end;
  if v_said_at > now() + interval '5 minutes' or v_said_at < now() - interval '36 hours' then
    raise exception 'SB818-GUARD-0: SAID_AT % is in the future or older than 36 hours; get fresh words from Jason. Nothing was changed.', v_said_at;
  end if;
  v_et := (now() at time zone 'America/New_York')::time;
  if c_window_check and v_et >= time '21:45' and v_et < time '22:20' then
    raise exception 'SB818-GUARD-0: % ET is inside the nightly backup window (21:50-22:15, guarded 21:45-22:20). Run later. Nothing was changed.', v_et;
  end if;
  if current_setting('application_name', true) ~ '^cloud:' then
    raise exception 'SB818-GUARD-0: destructive migration is attended only; refusing to run from %', current_setting('application_name', true);
  end if;

  perform set_config('lock_timeout', '5s', true);
  lock table public.governance_audit, public.decisions, public.work_item_comments, public.work_item_links,
             public.work_item_labels, public.test_cases, public.test_runs, public.reference_items, public.agent_runs,
             public.articles, public.heartbeat_instructions, public.ddl_override_tokens, public.phb_run_ticket_log,
             public.phb_parks, public.phb_blocked_reports, public.phb_ticket_cooldowns
    in share row exclusive mode;

  select w.status, w.ticket_code into v_ticket_status, v_ticket_code from public.work_items w where w.id = c_ticket;
  if v_ticket_code is null then
    raise exception 'SB818-GUARD-1: tracker ticket % not found. Nothing was changed.', c_ticket;
  end if;
  if not exists (select 1 from public.projects p where p.id = c_project and p.archived) then
    raise exception 'SB818-GUARD-1: project % missing or not archived. Nothing was changed.', c_project;
  end if;

  v_wi  := array(select w.id from public.work_items w where w.project_id = c_project order by w.id);
  v_tc  := array(select t.id from public.test_cases t where t.work_item_id = any (v_wi) or t.project_id = c_project order by t.id);
  v_tr  := array(select r.id from public.test_runs r
                  where r.test_case_id = any (v_tc) or r.work_item_id = any (v_wi) or r.bug_ticket_id = any (v_wi) order by r.id);
  v_cm  := array(select c.id from public.work_item_comments c where c.work_item_id = any (v_wi) order by c.id);
  v_lk  := array(select l.id from public.work_item_links l where l.from_item_id = any (v_wi) or l.to_item_id = any (v_wi) order by l.id);
  v_ref := array(select r.id from public.reference_items r where r.project_id = c_project order by r.id);
  v_ga  := array(select g.id from public.governance_audit g where g.work_item_id = any (v_wi) order by g.id);
  v_dec := array(select d.id from public.decisions d where d.work_item_id = any (v_wi) order by d.id);

  v_got := jsonb_build_object('work_items', cardinality(v_wi), 'test_cases', cardinality(v_tc), 'test_runs', cardinality(v_tr),
             'work_item_comments', cardinality(v_cm), 'work_item_links', cardinality(v_lk), 'reference_items', cardinality(v_ref),
             'governance_audit_links', cardinality(v_ga), 'decision_links', cardinality(v_dec));
  v_fp  := jsonb_build_object('work_items', md5(array_to_string(v_wi, ',')), 'test_cases', md5(array_to_string(v_tc, ',')),
             'test_runs', md5(array_to_string(v_tr, ',')), 'work_item_comments', md5(array_to_string(v_cm, ',')),
             'work_item_links', md5(array_to_string(v_lk, ',')), 'reference_items', md5(array_to_string(v_ref, ',')),
             'governance_audit_links', md5(array_to_string(v_ga, ',')), 'decision_links', md5(array_to_string(v_dec, ',')));
  if v_got is distinct from c_expect then
    raise exception 'SB818-GUARD-2: pre-counts differ from the pinned list. expected % got %. Nothing was changed.', c_expect, v_got;
  end if;
  if v_fp is distinct from c_fp then
    raise exception 'SB818-GUARD-2: counts match but the row sets changed (fingerprints differ). expected % got %. Nothing was changed.', c_fp, v_fp;
  end if;

  select count(*) into v_n from public.work_items w where w.id = any (v_wi) and (w.status <> 'cancelled' or not w.archived);
  if v_n <> 0 then raise exception 'SB818-GUARD-3: % KEL work items are not cancelled+archived. Nothing was changed.', v_n; end if;
  select count(*) into v_n from public.work_item_links l where (l.from_item_id = any (v_wi)) <> (l.to_item_id = any (v_wi));
  if v_n <> 0 then raise exception 'SB818-GUARD-3: % cross-project links into KEL. Nothing was changed.', v_n; end if;
  select count(*) into v_n from public.work_items w
   where not (w.id = any (v_wi)) and (w.parent_id = any (v_wi) or w.cancel_replaced_by = any (v_wi));
  if v_n <> 0 then raise exception 'SB818-GUARD-3: % non-KEL work items point at KEL items. Nothing was changed.', v_n; end if;
  select (select count(*) from public.work_item_labels x where x.work_item_id = any (v_wi))
       + (select count(*) from public.agent_runs x where x.work_item_id = any (v_wi))
       + (select count(*) from public.articles x where x.work_item_id = any (v_wi))
       + (select count(*) from public.heartbeat_instructions x where x.work_item_id = any (v_wi))
       + (select count(*) from public.ddl_override_tokens x where x.work_item_id = any (v_wi))
       + (select count(*) from public.phb_run_ticket_log x where x.work_item_id = any (v_wi))
       + (select count(*) from public.phb_parks x where x.work_item_id = any (v_wi))
       + (select count(*) from public.phb_blocked_reports x where x.work_item_id = any (v_wi))
       + (select count(*) from public.phb_ticket_cooldowns x where x.work_item_id = any (v_wi))
    into v_n;
  if v_n <> 0 then raise exception 'SB818-GUARD-3: % rows in labels/agent_runs/articles/heartbeat/ddl tokens/phb tables point at KEL items. Nothing was changed.', v_n; end if;
  if c_ticket = any (v_wi) then raise exception 'SB818-GUARD-3: tracker ticket is inside the delete set. Nothing was changed.'; end if;

  select count(*) into v_ga_total_before from public.governance_audit;

  create schema if not exists archive;
  revoke all on schema archive from public;
  revoke all on schema archive from anon, authenticated, service_role;
  comment on schema archive is 'Not exposed to the API. Row-level backups taken by destructive migrations (SB-818 first). Owner-only.';

  create table archive.sb818_kel_purge_rows (
    src_table   text        not null check (src_table in ('work_items','test_cases','test_runs','work_item_comments','work_item_links','reference_items')),
    src_id      uuid        not null,
    row_data    jsonb       not null,
    archived_at timestamptz not null default now(),
    purge_ref   text        not null default 'SB-818',
    primary key (src_table, src_id)
  );
  create table archive.sb818_kel_audit_links (
    src_table     text        not null check (src_table in ('governance_audit','decisions')),
    src_id        uuid        not null,
    work_item_id  uuid        not null,
    ticket_code   text        not null,
    ticket_title  text,
    row_before    jsonb       not null,
    fp_without_link text      not null,
    archived_at   timestamptz not null default now(),
    primary key (src_table, src_id)
  );
  alter table archive.sb818_kel_purge_rows  enable row level security;
  alter table archive.sb818_kel_audit_links enable row level security;
  revoke all on table archive.sb818_kel_purge_rows, archive.sb818_kel_audit_links from public;
  revoke all on table archive.sb818_kel_purge_rows, archive.sb818_kel_audit_links from anon, authenticated, service_role;
  comment on table archive.sb818_kel_purge_rows is 'SB-818: full copy (to_jsonb) of every row hard-deleted by the KEL purge. Restore: rollback_from_archive.sql. Keep.';
  comment on table archive.sb818_kel_audit_links is 'SB-818: governance_audit / decisions rows whose work_item_id the FK set to null when the KEL items were deleted. Join here to see which KEL ticket each audit row was about. Keep.';

  insert into archive.sb818_kel_purge_rows (src_table, src_id, row_data)
  select 'work_items', x.id, to_jsonb(x) from public.work_items x where x.id = any (v_wi)
  union all select 'test_cases', x.id, to_jsonb(x) from public.test_cases x where x.id = any (v_tc)
  union all select 'test_runs', x.id, to_jsonb(x) from public.test_runs x where x.id = any (v_tr)
  union all select 'work_item_comments', x.id, to_jsonb(x) from public.work_item_comments x where x.id = any (v_cm)
  union all select 'work_item_links', x.id, to_jsonb(x) from public.work_item_links x where x.id = any (v_lk)
  union all select 'reference_items', x.id, to_jsonb(x) from public.reference_items x where x.id = any (v_ref);
  get diagnostics v_n = row_count;
  if v_n <> cardinality(v_wi) + cardinality(v_tc) + cardinality(v_tr) + cardinality(v_cm) + cardinality(v_lk) + cardinality(v_ref) then
    raise exception 'SB818-GUARD-4: archived % rows, expected %. Nothing was changed.', v_n,
      cardinality(v_wi) + cardinality(v_tc) + cardinality(v_tr) + cardinality(v_cm) + cardinality(v_lk) + cardinality(v_ref);
  end if;

  insert into archive.sb818_kel_audit_links (src_table, src_id, work_item_id, ticket_code, ticket_title, row_before, fp_without_link)
  select 'governance_audit', g.id, g.work_item_id, w.ticket_code, w.title, to_jsonb(g), md5((to_jsonb(g) - 'work_item_id')::text)
    from public.governance_audit g join public.work_items w on w.id = g.work_item_id where g.id = any (v_ga)
  union all
  select 'decisions', d.id, d.work_item_id, w.ticket_code, w.title, to_jsonb(d), md5((to_jsonb(d) - 'work_item_id' - 'updated_at')::text)
    from public.decisions d join public.work_items w on w.id = d.work_item_id where d.id = any (v_dec);
  get diagnostics v_n = row_count;
  if v_n <> cardinality(v_ga) + cardinality(v_dec) then
    raise exception 'SB818-GUARD-4: mapped % audit links, expected %. Nothing was changed.', v_n, cardinality(v_ga) + cardinality(v_dec);
  end if;

  delete from public.test_runs          where id = any (v_tr);  get diagnostics v_n = row_count; v_del := v_del || jsonb_build_object('test_runs', v_n);
  delete from public.test_cases         where id = any (v_tc);  get diagnostics v_n = row_count; v_del := v_del || jsonb_build_object('test_cases', v_n);
  delete from public.work_item_links    where id = any (v_lk);  get diagnostics v_n = row_count; v_del := v_del || jsonb_build_object('work_item_links', v_n);
  delete from public.work_item_comments where id = any (v_cm);  get diagnostics v_n = row_count; v_del := v_del || jsonb_build_object('work_item_comments', v_n);
  delete from public.reference_items    where id = any (v_ref) and project_id = c_project; get diagnostics v_n = row_count; v_del := v_del || jsonb_build_object('reference_items', v_n);
  delete from public.work_items         where id = any (v_wi) and project_id = c_project and status = 'cancelled';
  get diagnostics v_n = row_count; v_del := v_del || jsonb_build_object('work_items', v_n);

  for k in select jsonb_object_keys(v_del) loop
    if (v_del ->> k)::bigint <> (c_expect ->> k)::bigint then
      raise exception 'SB818-GUARD-5: deleted % % rows, expected %. Rolled back, nothing was changed.', v_del ->> k, k, c_expect ->> k;
    end if;
  end loop;

  select (select count(*) from public.work_items x where x.project_id = c_project or x.id = any (v_wi))
       + (select count(*) from public.test_cases x where x.project_id = c_project or x.id = any (v_tc))
       + (select count(*) from public.test_runs x where x.id = any (v_tr) or x.work_item_id = any (v_wi) or x.bug_ticket_id = any (v_wi))
       + (select count(*) from public.work_item_comments x where x.id = any (v_cm) or x.work_item_id = any (v_wi))
       + (select count(*) from public.work_item_links x where x.id = any (v_lk) or x.from_item_id = any (v_wi) or x.to_item_id = any (v_wi))
       + (select count(*) from public.reference_items x where x.project_id = c_project)
    into v_n;
  if v_n <> 0 then raise exception 'SB818-GUARD-6: % KEL rows remain after delete. Rolled back.', v_n; end if;

  select count(*) into v_ga_total_after from public.governance_audit;
  if v_ga_total_after <> v_ga_total_before then
    raise exception 'SB818-GUARD-6: governance_audit row count moved % -> %. Rolled back.', v_ga_total_before, v_ga_total_after;
  end if;
  select count(*) into v_n
    from archive.sb818_kel_audit_links m join public.governance_audit g on g.id = m.src_id
   where m.src_table = 'governance_audit' and g.work_item_id is null and md5((to_jsonb(g) - 'work_item_id')::text) = m.fp_without_link;
  if v_n <> cardinality(v_ga) then
    raise exception 'SB818-GUARD-6: only % of % governance_audit rows are intact with a nulled link. Rolled back.', v_n, cardinality(v_ga);
  end if;
  select count(*) into v_n
    from archive.sb818_kel_audit_links m join public.decisions d on d.id = m.src_id
   where m.src_table = 'decisions' and d.work_item_id is null and md5((to_jsonb(d) - 'work_item_id' - 'updated_at')::text) = m.fp_without_link;
  if v_n <> cardinality(v_dec) then
    raise exception 'SB818-GUARD-6: only % of % decisions are intact with a nulled link. Rolled back.', v_n, cardinality(v_dec);
  end if;
  if not exists (select 1 from public.projects p where p.id = c_project) then
    raise exception 'SB818-GUARD-6: the KEL projects row disappeared. Rolled back.';
  end if;

  v_report := jsonb_build_object('deleted', v_del, 'deleted_total',
                (select sum(value::bigint) from jsonb_each_text(v_del)),
                'archived_rows', (select count(*) from archive.sb818_kel_purge_rows),
                'audit_links_mapped', (select count(*) from archive.sb818_kel_audit_links),
                'governance_audit_links_nulled', cardinality(v_ga), 'decision_links_nulled', cardinality(v_dec),
                'governance_audit_total', v_ga_total_after);
  insert into public.governance_audit (work_item_id, from_status, to_status, authority_level, action_category, decided_by, decision, notes)
  values (c_ticket, v_ticket_status, v_ticket_status, 3, 'data_deletion', 'Jason Paulsen', 'approved',
          format('SB-818 KEL purge APPLIED (option B, hard delete). Confirmed by Jason at %s: "%s". Approval: %s. '
                 'Deleted %s rows: %s. Kept: projects KEL %s (archived), activity_log, jarvis_briefings, decisions; '
                 '%s governance_audit rows and %s decision had work_item_id set to null by the FK (rows otherwise unchanged; '
                 'old links in archive.sb818_kel_audit_links). Backup of every deleted row: archive.sb818_kel_purge_rows. '
                 'Restore path: SB-818 rollback_from_archive.sql. Applied by JARVIS (attended).',
                 v_said_at, c_confirm_words, c_approval, v_report ->> 'deleted_total', v_del::text, c_project,
                 cardinality(v_ga), cardinality(v_dec)));

  raise notice 'SB818 REPORT %', v_report;
end
$sb818$;;
