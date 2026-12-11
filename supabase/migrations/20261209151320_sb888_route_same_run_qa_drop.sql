-- ============================================================================
-- SB-888 migration_PROD.sql: sb888_route_same_run_qa_drop, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-09.
-- One-run ATTENDED_QA routing: public.phb_route_to_jason 6a83c392 -> ad5bccbd (SB-888, L2 process_change, approved by Jason; governance_audit 0981578a).
-- Design: sprint_l3/SB-887-888/spec.md c09f842b (System Architect). Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb888_route_same_run_qa_drop with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-888', true);

-- ARM (basis arm): Jason's own words on SB-888 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('4cd37d6f-9ac0-4f60-b0be-c77e3a84340b'::uuid,
  nullif($w$2. I approve the SB-888 production apply: migration_PROD.sql md5 dde3bc26, phb_route_to_jason 6a83c392 to ad5bccbd; if routing goes wrong, roll back with rollback_PROD.sql md5 402b7caa.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-09T10:02:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-888: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from '4cd37d6f-9ac0-4f60-b0be-c77e3a84340b'::uuid then
    raise exception 'SB-888: migration_PROD.sql: the override is not armed on SB-888. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-888: migration_PROD.sql: SB-888 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-888', '6a83c392', 'ad5bccbd']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-888: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-888', '6a83c392', 'ad5bccbd'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-888: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = '4cd37d6f-9ac0-4f60-b0be-c77e3a84340b'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-888: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-888: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-888: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-888: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '8fbe21b46706f8ab887f4f777792d2bd'
     and l.migration_name ~ '^sb888_route_same_run_qa_drop(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-888): no TEST migration with stored md5 8fbe21b4 named like ^sb888_route_same_run_qa_drop(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb888_route_same_run_qa_drop_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-888): TEST was rolled back after % (%); re-apply on TEST (sb888_route_same_run_qa_drop_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-888): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb888_route_same_run_qa_drop (SB-888, spec c09f842b, design route_edits.sql ddad7de6 R1-R3). public.phb_route_to_jason
-- 6a83c392 -> ad5bccbd: ATTENDED_QA is accepted when this same run's QA stage already dropped the ticket NEEDS_HUMAN
-- (phb_run_ticket_log); the NEEDS_HUMAN_PERSISTED report is upserted in the same transaction as phb_drop_ticket does and
-- eligibility is judged again; activity_log meta gains attended_qa_basis only on that path. The SB-865 pinned UPDATE
-- (c6c2e116) is unchanged. Signature, SECURITY DEFINER, search_path, owner and ACL unchanged. Guarded (^phb_): armed above.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
  r     record;
  v_fn  oid := pg_catalog.to_regprocedure('public.phb_route_to_jason(uuid,uuid,text,text)');
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-888 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = v_fn) is distinct from '6a83c3921543a8f13b6e5950d22e4a77' then
    v_bad := v_bad || ('public.phb_route_to_jason(uuid,uuid,text,text) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = v_fn), 'absent') || ', expected 6a83c3921543a8f13b6e5950d22e4a77');
  end if;
  for r in select b.sig, b.m, (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(b.sig)) as live
             from (values
      ('public.phb_jason_step_eligible(public.work_items,text)', 'a04b0df1ecfbeb5a9b3aedae497bf9c9'),
      ('public.phb_drop_ticket(uuid,uuid,text,text)', '97f2708211cf08fa4ce77a9f2ce01c7b'),
      ('public.enforce_authority_governance()', '7df702cea827db8ef120d0111d3bc9fa'),
      ('public.ddl_guard()', '891d5409e2ef81776d2dc134a75072d2')
                  ) b (sig, m) loop
    if r.live is distinct from r.m then
      v_bad := v_bad || (r.sig || ' is ' || coalesce(r.live, 'absent') || ', expected ' || r.m);
    end if;
  end loop;
  if pg_catalog.strpos((select x.prosrc from pg_catalog.pg_proc x where x.oid = v_fn), $pin$update public.work_items x set status = 'awaiting_jason', assignee = 'Jason Paulsen', assigned_agent_id = null, meta = coalesce(x.meta, '{}'::jsonb) || jsonb_build_object('jason_step', v_step) where x.id = p_work_item_id and x.status = 'review'$pin$) = 0
     or pg_catalog.md5($pin$update public.work_items x set status = 'awaiting_jason', assignee = 'Jason Paulsen', assigned_agent_id = null, meta = coalesce(x.meta, '{}'::jsonb) || jsonb_build_object('jason_step', v_step) where x.id = p_work_item_id and x.status = 'review'$pin$) <> 'c6c2e1169bd975991b98128f08804687' then
    v_bad := v_bad || 'the SB-865 pinned UPDATE (c6c2e116) is not in phb_route_to_jason byte-exact'::text;
  end if;
  if not exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d
                  where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass:%')
     or exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) then
    v_bad := v_bad || 'H15 is not pass'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-888 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('pkg888.acl_before', (select p.proacl::text from pg_catalog.pg_proc p where p.oid = v_fn), true);
end
$preflight$;

create or replace function public.phb_route_to_jason(p_run_id uuid, p_work_item_id uuid, p_reason text, p_note text)
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public', 'pg_temp'
as $function$
declare
  r       public.agent_runs ;
  w       public.work_items ;
  v_jason boolean := public.is_jason_session() ;
  v_job   text ;
  v_mode  text ;
  v_claim record ;
  v_code  text ;
  v_step  jsonb ;
  v_after public.work_items ;
  v_basis text ;
begin
  -- SB-865: the only path from review to the For Jason column (awaiting_jason) for a ticket that waits only on Jason.
  -- Callers: the phb QA stage with its run and its qa claim, or Jason's own login. The approval is kept.
  select * into w from public.work_items where id = p_work_item_id for update ;
  if not found then
    return jsonb_build_object('ok', false, 'reason_code', 'TICKET_NOT_FOUND') ;
  end if ;
  if not v_jason then
    select * into r from public.agent_runs where id = p_run_id ;
    if not found then
      return jsonb_build_object('ok', false, 'reason_code', 'RUN_NOT_FOUND') ;
    end if ;
    v_job := coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ;
    v_mode := coalesce(r.run_metadata ->> 'mode', (select jp.mode from public.v_phb_job_projects jp where jp.job = v_job limit 1), 'dry_run') ;
    select l.stage, l.agent_id, a.name as agent_name into v_claim
      from public.phb_run_ticket_log l left join public.agents a on a.id = l.agent_id
     where l.run_id = p_run_id and l.work_item_id = p_work_item_id and l.outcome = 'CLAIMED'
     order by l.at desc limit 1 ;
    -- No QA claim is needed: phb_review_queue omits the very tickets this is for (an L4 without sign-off, a
    -- NEEDS_HUMAN block). The server checks the reason itself (phb_jason_step_eligible) and the run's projects.
    if r.status <> 'running' then
      v_code := 'RUN_NOT_RUNNING' ;
    elsif v_mode = 'dry_run' then
      v_code := 'DRY_RUN' ;
    elsif w.project_id not in (select jp.project_id from public.v_phb_job_projects jp where jp.job = v_job) then
      v_code := 'NOT_IN_RUN_PROJECTS' ;
    end if ;
  end if ;
  v_code := coalesce(v_code, public.phb_jason_step_eligible(w, p_reason)) ;
  -- SB-888: one-run routing. When this same run's QA stage already dropped the ticket NEEDS_HUMAN (phb_drop_ticket
  -- logged it in phb_run_ticket_log), the human step is on record. Persist the NEEDS_HUMAN_PERSISTED report in this
  -- transaction, as phb_drop_ticket does, and judge eligibility again. Run callers only; every other refusal stays.
  if v_code = 'NOT_ATTENDED_QA' and not v_jason and not public.is_blank_text(p_note)
     and exists (select 1 from public.phb_run_ticket_log d
                  where d.run_id = p_run_id and d.work_item_id = p_work_item_id and d.stage = 'qa'
                    and d.outcome = 'DROPPED' and d.reason_code = 'NEEDS_HUMAN') then
    insert into public.phb_blocked_reports as br (work_item_id, blocker_code, first_seen_job, first_reported_run_id, first_reported_at, cleared_at)
    values (p_work_item_id, 'NEEDS_HUMAN_PERSISTED', v_job, null, now(), null)
    on conflict on constraint phb_blocked_reports_pkey do update
       set first_seen_job = excluded.first_seen_job, first_reported_run_id = null, first_reported_at = now(), cleared_at = null
     where br.cleared_at is not null ;
    v_basis := 'same_run_qa_drop' ;
    v_code := public.phb_jason_step_eligible(w, p_reason) ;
  end if ;
  if v_code is null and public.is_blank_text(p_note) then
    v_code := 'NOTE_REQUIRED' ;
  end if ;
  if v_code is not null then
    return jsonb_build_object('ok', false, 'reason_code', v_code, 'status', w.status) ;
  end if ;

  v_step := jsonb_build_object('reason', p_reason, 'note', left(btrim(p_note), 500), 'from_status', 'review',
                               'from_assignee', w.assignee, 'from_agent_id', w.assigned_agent_id,
                               'review_entered_at', w.review_entered_at, 'routed_at', now(),
                               'routed_by', case when v_jason then 'Jason Paulsen' else coalesce(v_claim.agent_name, w.assignee) end,
                               'run_id', p_run_id) ;
  -- enforce_authority_governance recognises the next statement by the md5 of its text, run from this function.
  -- Editing its text needs the pin in enforce_authority_governance (and its H15 pin) updated with it.
  update public.work_items x set status = 'awaiting_jason', assignee = 'Jason Paulsen', assigned_agent_id = null, meta = coalesce(x.meta, '{}'::jsonb) || jsonb_build_object('jason_step', v_step) where x.id = p_work_item_id and x.status = 'review' ;

  select * into v_after from public.work_items where id = p_work_item_id ;
  insert into public.work_item_comments (work_item_id, user_id, body)
  values (w.id, w.user_id,
          format('[%s] For Jason (%s): %s It returns to review by itself when %s, and QA closes it on its next run.',
                 case when v_jason then 'Jason Paulsen' else coalesce(v_claim.agent_name, w.assignee) end, p_reason, btrim(p_note),
                 case p_reason when 'L4_SIGNOFF' then 'you sign off one of its live test cases'
                               when 'MERGE' then 'the merge is recorded (meta.pr_merged_at)'
                               else 'the human step is cleared (your comment, or the blocked cases replaced or passed)' end)) ;
  insert into public.activity_log (project_id, user_id, agent_name, action, target_table, target_id, summary, meta)
  values (w.project_id, w.user_id, 'System', 'updated', 'work_items', w.id,
          format('For Jason: %s moved from review to awaiting_jason (%s).', coalesce(w.ticket_code, w.id::text), p_reason),
          jsonb_build_object('trigger', 'phb_route_to_jason', 'event', 'routed_to_jason', 'ticket_code', w.ticket_code,
                             'reason', p_reason, 'run_id', p_run_id, 'from_assignee', w.assignee)
          || case when v_basis is null then '{}'::jsonb else jsonb_build_object('attended_qa_basis', v_basis) end) ;
  return jsonb_build_object('ok', v_after.status = 'awaiting_jason', 'reason_code', null, 'status_after', v_after.status,
                            'assignee', v_after.assignee, 'approval_status', v_after.approval_status,
                            'review_entered_at', v_after.review_entered_at) ;
end
$function$;

do $postcheck$
declare
  v_bad text[] := '{}';
  r     record;
  v_fn  oid := pg_catalog.to_regprocedure('public.phb_route_to_jason(uuid,uuid,text,text)');
  fx    record;
begin
  select x.prosecdef, x.proconfig, x.proacl::text as acl, pg_catalog.pg_get_userbyid(x.proowner) as owner, pg_catalog.md5(x.prosrc) as m
    into fx from pg_catalog.pg_proc x where x.oid = v_fn;
  if fx.m is distinct from 'ad5bccbdc876486d3536170c2f58920f' then v_bad := v_bad || ('md5(prosrc) ' || coalesce(fx.m, 'absent') || ', expected ad5bccbdc876486d3536170c2f58920f'); end if;
  if not fx.prosecdef then v_bad := v_bad || 'not SECURITY DEFINER'::text; end if;
  if fx.proconfig is distinct from array['search_path=public, pg_temp'] then v_bad := v_bad || ('proconfig ' || coalesce(fx.proconfig::text, 'null')); end if;
  if fx.acl is distinct from pg_catalog.current_setting('pkg888.acl_before', true) then
    v_bad := v_bad || ('proacl ' || coalesce(fx.acl, 'null') || ' is not the ACL before (' || coalesce(pg_catalog.current_setting('pkg888.acl_before', true), 'null') || ')');
  end if;
  if fx.owner <> 'postgres' then v_bad := v_bad || ('owner ' || fx.owner); end if;
  for r in select b.sig, b.m, (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(b.sig)) as live
             from (values
      ('public.phb_jason_step_eligible(public.work_items,text)', 'a04b0df1ecfbeb5a9b3aedae497bf9c9'),
      ('public.phb_drop_ticket(uuid,uuid,text,text)', '97f2708211cf08fa4ce77a9f2ce01c7b'),
      ('public.enforce_authority_governance()', '7df702cea827db8ef120d0111d3bc9fa'),
      ('public.ddl_guard()', '891d5409e2ef81776d2dc134a75072d2')
                  ) b (sig, m) loop
    if r.live is distinct from r.m then
      v_bad := v_bad || (r.sig || ' changed to ' || coalesce(r.live, 'absent') || ', expected ' || r.m);
    end if;
  end loop;
  if pg_catalog.strpos((select x.prosrc from pg_catalog.pg_proc x where x.oid = v_fn), $pin$update public.work_items x set status = 'awaiting_jason', assignee = 'Jason Paulsen', assigned_agent_id = null, meta = coalesce(x.meta, '{}'::jsonb) || jsonb_build_object('jason_step', v_step) where x.id = p_work_item_id and x.status = 'review'$pin$) = 0
     or pg_catalog.md5($pin$update public.work_items x set status = 'awaiting_jason', assignee = 'Jason Paulsen', assigned_agent_id = null, meta = coalesce(x.meta, '{}'::jsonb) || jsonb_build_object('jason_step', v_step) where x.id = p_work_item_id and x.status = 'review'$pin$) <> 'c6c2e1169bd975991b98128f08804687' then
    v_bad := v_bad || 'the SB-865 pinned UPDATE (c6c2e116) is not in phb_route_to_jason byte-exact'::text;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count >= 1) then
    v_bad := v_bad || 'the armed override was not used by this DDL'::text;
  end if;
  if not exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d
                  where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass:%')
     or exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) then
    v_bad := v_bad || 'H15 is not pass'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-888 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-888 build record: public.phb_route_to_jason(uuid,uuid,text,text) %', fx.m;
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-888 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-888';
  c_wi       constant uuid := '4cd37d6f-9ac0-4f60-b0be-c77e3a84340b';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl):.*public\.phb_route_to_jason\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'dde3bc2693b722920e37fb8a37fc0595';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-887-888/build/SB-888', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
