-- ============================================================================
-- SB-906 migration_PROD.sql: sb906_crm_steward_last_run_at, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-12.
-- crm_steward_scheduled drops its last_run_at write; SB-829 trigger trg_sb829_agent_runs_last_run_at owns last_run_at.
-- Design: System Architect comment 991f6983 (phb-sb 56dd760f); Jason D25 2026-12-12 21:50 ET. Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb906_crm_steward_last_run_at with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-906', true);

-- WORDS (basis words, as SB-889): Jason's own words recorded with public.audit_record_jason_decision on SB-906, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-906 production apply: migration_PROD.sql md5 8a59fa4b, crm_steward_scheduled 5a52c0ab to 9403e2ff (it stops writing last_run_at; SB-829's trigger owns it); if a steward run or last_run_at goes wrong, roll back with rollback_PROD.sql md5 b30988ee.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-13T10:24:00-05:00'::timestamptz;
  v_id    uuid;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-906: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-906']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-906: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-906'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said < pg_catalog.now() - interval '24 hours' or v_said > pg_catalog.now() + interval '5 minutes' then
    raise exception 'SB-906: migration_PROD.sql: said_at % must be within the last 24 hours and at most 5 minutes ahead. Nothing was applied.', v_said using errcode = '22023';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-906: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('72df591e-c9ba-4531-b5cc-ee6f9ea2456c'::uuid, 2, 'engineering_execution', 'approved', v_quote, v_said,
                                             'SB-906 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-906 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-906: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-906: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-906: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
  end if;
end
$envgate$;

-- ===== F1 SB-868 PRE-APPLY (package template fixed block F1, apply variant) =====
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = 'db3e634fb2f1888a795b52297998d500'
     and l.migration_name ~ '^sb906_crm_steward_last_run_at(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-906): no TEST migration with stored md5 db3e634f named like ^sb906_crm_steward_last_run_at(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb906_crm_steward_last_run_at_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-906): TEST was rolled back after % (%); re-apply on TEST (sb906_crm_steward_last_run_at_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-906): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (TEST counterpart: the bare file sb906_crm_steward_last_run_at.sql db3e634f, applied on TEST) =====
-- SB-906: crm_steward_scheduled drops its last_run_at write (SB-829's trigger owns it). Function text byte-identical to db3e634f.
CREATE OR REPLACE FUNCTION public.crm_steward_scheduled(p_task text DEFAULT 'daily'::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  v_uid    uuid := auth.uid();
  v_agent  public.agents%rowtype;
  v_start  timestamptz := clock_timestamp();
  v_out    jsonb;
  v_state  text;
  v_err    text;
  v_note   text;
  v_run_id uuid;
  v_esc    text;
begin
  if v_uid is null then
    raise exception 'the scheduled steward needs a signed-in owner' using errcode = '42501';
  end if;
  if p_task is null or p_task not in ('daily', 'weekly') then
    raise exception 'unknown steward task %', coalesce(p_task, '(null)') using errcode = '22023';
  end if;
  select * into v_agent from public.agents a
   where a.user_id = v_uid and a.name = 'CRM Data Steward'
   order by a.created_at limit 1;
  if v_agent.id is null or not coalesce(v_agent.automation_enabled, false)
     or coalesce(v_agent.status, 'active') <> 'active' then
    return jsonb_build_object('task', p_task, 'skipped', true,
                              'reason', 'steward agent missing, not active, or automation off');
  end if;

  begin
    if p_task = 'daily' then
      v_out := public.crm_steward_run(false, 200);
      v_note := format('decisions %s%s; merged %s; confirmed A/B/C %s/%s/%s; conflicts kept/took/left %s/%s/%s; dismissed %s; expired %s',
        v_out->>'decisions', case when (v_out->>'capped')::boolean then ' (capped)' else '' end,
        v_out#>>'{merges,merged}',
        v_out#>>'{confirmed,tier_a}', v_out#>>'{confirmed,tier_b_14d}', v_out#>>'{confirmed,tier_c_corroborated}',
        v_out#>>'{conflicts,kept_existing}', v_out#>>'{conflicts,took_incoming}', v_out#>>'{conflicts,left_tier_a_vs_a}',
        v_out#>>'{gray_zone,dismissed}',
        coalesce((v_out#>>'{expired,facts}')::int, 0) + coalesce((v_out#>>'{expired,interactions}')::int, 0));
    else  -- weekly: QA sample (SB-575), then Jason's digest (SB-574)
      v_out := jsonb_build_object('qa_sample', public.crm_steward_qa_sample(10));
      v_out := v_out || jsonb_build_object('digest', public.crm_steward_digest(true) - 'items' - 'fyi_merges');
      v_note := format('%s; %s',
        case when (v_out#>>'{qa_sample,skipped}')::boolean then 'qa sample skipped (already taken this week)'
             else format('qa sample %s (merges %s) %s', v_out#>>'{qa_sample,sampled}',
                         v_out#>>'{qa_sample,merges}', coalesce(v_out#>>'{qa_sample,ticket_code}', 'no ticket')) end,
        case when (v_out#>>'{digest,skipped}')::boolean then 'digest skipped (already delivered this week)'
             else format('digest %s items, %s FYI merges, %s', v_out#>>'{digest,item_count}',
                         v_out#>>'{digest,fyi_merge_count}', coalesce(v_out#>>'{digest,ticket_code}', 'nothing to send')) end);
    end if;
    v_state := case when (v_out->>'disabled')::boolean then 'cancelled' else 'completed' end;
  exception when others then
    v_state := 'failed';
    v_err := sqlstate || ': ' || left(sqlerrm, 300);
  end;

  insert into public.agent_runs (user_id, agent_id, project_id, started_at, finished_at,
                                 status, trigger_type, result_summary, error_message, error_code, run_metadata)
  values (v_uid, v_agent.id,
          (select ap.project_id from public.agent_projects ap where ap.agent_id = v_agent.id order by ap.assigned_at limit 1),
          v_start, clock_timestamp(),
          v_state, 'scheduled', coalesce(v_note, v_err, v_out::text), v_err,
          case when v_state = 'failed' then split_part(v_err, ':', 1) end,
          jsonb_build_object('task', p_task, 'summary', v_out, 'source', 'crm_steward_scheduled'))
  returning id into v_run_id;

  -- SB-906: last_run_at is owned by SB-829's trigger trg_sb829_agent_runs_last_run_at
  -- (set from agent_runs.started_at on the insert above); no write here.
  update public.agents
     set run_count   = coalesce(run_count, 0) + 1,
         error_count = coalesce(error_count, 0) + (v_state = 'failed')::int,
         last_error  = case when v_state = 'failed' then v_err else last_error end
   where id = v_agent.id and user_id = v_uid;

  -- SB-574: a failed run escalates at once (one open escalation at a time; never breaks the log)
  if v_state = 'failed' then
    begin
      if not exists (select 1 from public.work_items w
                      where w.user_id = v_uid and w.meta->>'issue_type' = 'crm_steward_run_failed'
                        and w.status not in ('done', 'cancelled') and not w.archived) then
        insert into public.work_items (project_id, parent_id, type, title, description, status, priority, assignee, user_id, meta)
        select p.id, (select w.id from public.work_items w where w.user_id = v_uid and w.ticket_code = 'SB-570'), 'bug',
               format('CRM Data Steward: scheduled %s run failed (%s)', p_task, split_part(v_err, ':', 1)),
               format(E'The scheduled CRM Data Steward %s run failed (agent_runs %s, error code %s). '
                      || E'Its work was rolled back, so nothing changed; the next scheduled run retries.\n\n'
                      || E'Look at agent_runs.error_message and cron.job_run_details. While this ticket is open, '
                      || E'further failures are counted in the weekly digest instead of opening new tickets. Ids only.',
                      p_task, v_run_id, split_part(v_err, ':', 1)),
               'escalated', 'high', 'JARVIS — Master Orchestrator', v_uid,
               jsonb_build_object('originating_agent', 'CRM Data Steward', 'generated_by', 'crm_steward_scheduled',
                                  'auto_generated', true, 'issue_type', 'crm_steward_run_failed', 'run_id', v_run_id,
                                  'task', p_task, 'error_code', split_part(v_err, ':', 1), 'source_ticket', 'SB-574')
          from public.projects p where p.user_id = v_uid and p.project_key = 'SB'
        returning ticket_code into v_esc;
      end if;
    exception when others then
      v_esc := null;
    end;
  end if;

  return jsonb_build_object('task', p_task, 'status', v_state, 'summary', v_out, 'error', v_err,
                            'run_id', v_run_id, 'escalation', v_esc);
end $function$ ;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-906 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-906';
  c_wi       constant uuid := '72df591e-c9ba-4531-b5cc-ee6f9ea2456c';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl):.*public\.crm_steward_scheduled\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := '8a59fa4bf46c315075b44a612c1b0503';
  v_cap      text;
  v_quote    text;
  v_audit    uuid;
  v_tok      uuid;
  v_objs     jsonb;
begin
  select pg_catalog.md5(p.prosrc) into v_cap from pg_catalog.pg_proc p
   where p.oid = pg_catalog.to_regprocedure('public.audit_env_migration_capture()');
  if v_cap is distinct from '955949e65f37353fec51d7e6a7663a18' then
    raise exception 'SB-887 F2 (%): audit_env_migration_capture() is %, not the SB-887 body 955949e6; apply SB-887 first. Nothing was applied.', c_ticket, coalesce(v_cap, 'absent') using errcode = '55000';
  end if;
  if c_unfilled !~ '^[0-9a-f]{32}$' then
    raise exception 'SB-887 F2 (%): % is not filled (the file-md5 placeholder must hold its unfilled md5; use fill.py). Nothing was applied.', c_ticket, c_file using errcode = '22023';
  end if;
  if coalesce(pg_catalog.current_setting('sb887.annotation', true), '') <> '' then
    raise exception 'SB-887 F2 (%): sb887.annotation is already set in this transaction. Nothing was applied.', c_ticket using errcode = '55000';
  end if;
  if c_basis = 'arm' then
    select t.id, t.quote into v_tok, v_quote from public.ddl_override_tokens t
     where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
       and t.txid = pg_catalog.txid_current() and t.work_item_id = c_wi;
    if v_tok is null then
      raise exception 'SB-887 F2 (%): basis arm, but no override is armed on % in this transaction. Nothing was applied.', c_ticket, c_wi using errcode = '42501';
    end if;
    select a.id into v_audit from public.governance_audit a
     where a.work_item_id = c_wi and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%'
     order by a.created_at desc limit 1;
  elsif c_basis = 'words' then
    v_audit := nullif(coalesce(pg_catalog.current_setting('sb887.words_audit', true), ''), '')::uuid;
    v_quote := nullif(coalesce(pg_catalog.current_setting('sb887.words_quote', true), ''), '');
  elsif c_basis = 'binding' then
    v_audit := nullif(coalesce(pg_catalog.current_setting('sb887.binding_audit', true), ''), '')::uuid;
    v_quote := null;
  else
    raise exception 'SB-887 F2 (%): unknown basis %. Nothing was applied.', c_ticket, c_basis using errcode = '22023';
  end if;
  if v_audit is null or not exists (select 1 from public.governance_audit a where a.id = v_audit and a.work_item_id = c_wi) then
    raise exception 'SB-887 F2 (%): no governance_audit row for basis % on % in this transaction (%). Nothing was applied.', c_ticket, c_basis, c_wi, coalesce(v_audit::text, 'none') using errcode = '42501';
  end if;
  if c_basis in ('arm', 'words') then
    if public.is_blank_text(v_quote) then
      raise exception 'SB-887 F2 (%): basis % needs Jason''s quote; it is blank. Nothing was applied.', c_ticket, c_basis using errcode = '22023';
    end if;
    if pg_catalog.strpos(v_quote, pg_catalog.left(c_unfilled, 8)) = 0 then
      raise exception 'SB-887 F2 (%): Jason''s words do not name % md5 %. Nothing was applied.', c_ticket, c_file, pg_catalog.left(c_unfilled, 8) using errcode = '22023';
    end if;
  end if;
  select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('category', o.category, 'object_key', o.object_key, 'fp', o.fp)
                                       order by o.category, o.object_key), '[]'::jsonb)
    into v_objs
    from public.audit_env_fp_objects() o
   where (o.category || ':' || o.object_key) ~ c_objre;
  if pg_catalog.jsonb_array_length(v_objs) = 0 and not c_objempty then
    raise exception 'SB-887 F2 (%): no audit_env_fp_objects() row matches %. Nothing was applied.', c_ticket, c_objre using errcode = '55000';
  end if;
  perform pg_catalog.set_config('sb887.annotation', pg_catalog.jsonb_build_object(
    'ticket_code', c_ticket, 'file_md5', c_unfilled, 'jason_quote', v_quote, 'governance_audit_id', v_audit,
    'actor', 'Supabase Platform Engineer', 'actor_agent_id', 'cf702c67-e5ad-4ce2-a3d4-51fc0c0b3121',
    'objects', v_objs,
    'evidence', pg_catalog.format('%s (unfilled %s), basis %s, governance_audit %s; form: same-transaction (SB-887)', c_file, c_unfilled, c_basis, v_audit),
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-906/prod', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
