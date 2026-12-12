-- ============================================================================
-- SB-889 migration_PROD.sql: sb889_record_test_case_ruling, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED.
-- Builder: Supabase Platform Engineer (cf702c67), 2026-12-07. Design: ../spec.md 00c3b2cb. Ticket stored L4: production
-- needs Jason's own sentence naming SB-889 and 0d8240e2 (record_test_case_ruling md5 built on TEST); DL-1 cannot bind it.
-- Fill the two bracketed placeholders in the words block with fill.py (his exact words, verbatim from a words file, and
-- when he said them). Unfilled, the said_at placeholder cast fails and nothing is written.
-- Order: words (audit_record_jason_decision on SB-889, decision approved) -> env gate (system identifier 7606130613603586966)
-- -> SB-868 pre-apply (TEST migration stored_md5 ee745f3d) -> shared body -> ledger annotation step (annotate_PROD.sql).
-- As ONE migration named sb889_record_test_case_ruling with apply_migration, attended (never cloud:), between slots.
-- Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-889', true);

do $words$
declare
  v_quote text := nullif($w$1. Apply SB-889 to production: migration_PROD.sql md5 80583cfc, record_test_case_ruling 0d8240e2; if it goes wrong, roll back with rollback_PROD.sql md5 50b101a9.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-08T23:58:00-05:00'::timestamptz;
  v_id    uuid;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-889: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if pg_catalog.strpos(v_quote, 'SB-889') = 0 or pg_catalog.strpos(v_quote, '0d8240e2') = 0 then
    raise exception 'SB-889: migration_PROD.sql: Jason''s words must name SB-889 and 0d8240e2 (the TEST-built md5 of record_test_case_ruling). Nothing was applied.' using errcode = '22023';
  end if;
  if v_said is null or v_said < pg_catalog.now() - interval '24 hours' or v_said > pg_catalog.now() + interval '5 minutes' then
    raise exception 'SB-889: migration_PROD.sql: said_at % must be within the last 24 hours and at most 5 minutes ahead. Nothing was applied.', v_said using errcode = '22023';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-889: migration_PROD.sql: SB-889 is L4; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('d2b27d75-d6a8-462c-8772-d96b545f5972'::uuid, 4, 'governance_change', 'approved', v_quote, v_said,
                                             'SB-889 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb889.words_audit', v_id::text, true);
  raise notice 'SB-889 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-889: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-889: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
end
$envgate$;

-- SB-868 pre-apply (as SB-882 v2.4): the newest persisted TEST migration on the production copy of the TEST ledger with
-- stored_md5 ee745f3d5f22987fbf09ef166fbe2b96 and a name matching ^sb889_record_test_case_ruling(_reapply[0-9]*)?$, then public.audit_env_preapply_assert before any DDL.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = 'ee745f3d5f22987fbf09ef166fbe2b96'
     and l.migration_name ~ '^sb889_record_test_case_ruling(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-889): no TEST migration with stored md5 ee745f3d named like ^sb889_record_test_case_ruling(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb889_record_test_case_ruling_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-889): TEST was rolled back after % (%); re-apply on TEST (sb889_record_test_case_ruling_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-889): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
set local lock_timeout = '5s';
set local statement_timeout = '120s';

do $preflight$
declare
  v_fn   oid := pg_catalog.to_regprocedure('public.record_test_case_ruling(uuid,text,text,timestamptz,text)');
  v_md5  text;
  v_bad  text[] := '{}';
  r      record;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-889 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if exists (select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'record_test_case_ruling' and p.oid is distinct from v_fn) then
    v_bad := v_bad || 'another public.record_test_case_ruling overload exists'::text;
  end if;
  select pg_catalog.md5(p.prosrc) into v_md5 from pg_catalog.pg_proc p where p.oid = v_fn;
  if not (v_fn is null or v_md5 in ('0d8240e209e4ddff989075d06d797228', '15c9d1ce0a111ce98adcc666863aab86')) then
    v_bad := v_bad || ('record_test_case_ruling exists with md5 ' || coalesce(v_md5, '?') || ' (expected absent, 0d8240e2 on a re-apply, or the rollback stub 15c9d1ce before a re-apply)');
  end if;
  for r in select b.sig, b.m, (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(b.sig)) as live
             from (values
      ('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamptz,text)', '65077e6fa0f7e22f83edafab53a11144'),
      ('public.enforce_governance_audit_insert()', '0cc69c5b72ded99e8392f85c179f1b2b'),
      ('public.enforce_uat_guard()', 'e6e4dde8ad9bdf2f899d758b0d174d72'),
      ('public.enforce_qa_gate()', '46346b8abf60cea2ed3958c0e1438a3c'),
      ('public.phb_jason_step_ready(public.work_items)', '03c4a402c3820b1a942d23d6c065e2c2'),
      ('public.ddl_guard()', '891d5409e2ef81776d2dc134a75072d2')
                  ) b (sig, m) loop
    if r.live is distinct from r.m then
      v_bad := v_bad || (r.sig || ' is ' || coalesce(r.live, 'absent') || ', expected ' || r.m);
    end if;
  end loop;
  for r in select c.rel, c.con, c.def,
                  (select pg_catalog.pg_get_constraintdef(k.oid) from pg_catalog.pg_constraint k
                    where k.conrelid = pg_catalog.to_regclass(c.rel) and k.conname = c.con) as live
             from (values
      ('public.test_cases', 'test_cases_status_check', 'CHECK ((status = ANY (ARRAY[''draft''::text, ''ready''::text, ''in_progress''::text, ''passed''::text, ''failed''::text, ''blocked''::text, ''retest''::text, ''uat_pending''::text, ''uat_approved''::text, ''retired''::text])))'),
      ('public.test_cases', 'test_cases_last_result_check', 'CHECK ((last_result = ANY (ARRAY[''pass''::text, ''fail''::text, ''blocked''::text])))'),
      ('public.governance_audit', 'governance_audit_decision_check', 'CHECK ((decision = ANY (ARRAY[''approved''::text, ''rejected''::text, ''auto''::text, ''deferred''::text, ''escalated''::text, ''notified''::text, ''un_approve''::text, ''un_reject''::text, ''cancelled''::text, ''reopened''::text, ''uat_signoff''::text])))')
                  ) c (rel, con, def) loop
    if r.live is distinct from r.def then
      v_bad := v_bad || (r.con || ' on ' || r.rel || ' is ' || coalesce(r.live, 'absent') || ', not as read for the spec');
    end if;
  end loop;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-889 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$preflight$;

create or replace function public.record_test_case_ruling(
  p_case_id  uuid,
  p_verdict  text,
  p_quote    text,
  p_said_at  timestamptz,
  p_note     text default null
) returns jsonb
language plpgsql
security definer
set search_path = ''
as $fn$
declare
  v_app     text := coalesce(pg_catalog.current_setting('application_name', true), '');
  v_role    text := coalesce(auth.role(), '');
  v_verdict text := pg_catalog.lower(pg_catalog.btrim(coalesce(p_verdict, '')));
  v_by      constant text := 'Jason Paulsen (ruling)';
  v_now     timestamptz := pg_catalog.now();
  v_quote   text;
  v_note    text;
  v_case    public.test_cases%rowtype;
  w         public.work_items%rowtype;
  v_signed  text;
  v_audit   uuid;
  v_ruling  jsonb;
  v_ev      text;
  v_status  text;
  v_result  text;
  v_live    integer;
  v_live_np integer;
  v_nh      boolean;
  v_nhp     boolean;
begin
  -- SB-889 (governance_audit a967b615): records one ruling or result of Jason Paulsen's on one test case, with one
  -- governance_audit row in his name written by public.audit_record_jason_decision. Writes no column whose name starts
  -- with the uat prefix, no ticket row, no run row. Every refusal raises, so nothing is written.
  -- C1 client role (R1)
  if v_role in ('authenticated', 'anon') then
    raise exception 'SB-889: record_test_case_ruling is for an attended sitting on the agent connection; Jason''s own login records results on the board (signoff_test_case_uat for acceptance).% Nothing was changed.',
      case when public.is_jason_session() then ' This session is Jason''s own Kanban login.' else '' end
      using errcode = '42501', detail = pg_catalog.format('session_user %s, role claim %s', session_user, v_role);
  end if;
  -- C2 connection (R1), the same predicate as audit_record_jason_decision
  if not (session_user::text = 'postgres' or v_role = 'service_role') then
    raise exception 'SB-889: record_test_case_ruling is for an attended sitting on the agent connection; Jason''s own login records results on the board (signoff_test_case_uat for acceptance). Nothing was changed.'
      using errcode = '42501', detail = pg_catalog.format('session_user %s, role claim %s', session_user, nullif(v_role, ''));
  end if;
  -- C3 attended (R2)
  if v_app ~ '^cloud:' then
    raise exception 'SB-889: a scheduled session (%) cannot record Jason''s rulings; they are recorded only in an attended session. Nothing was changed.', v_app
      using errcode = '42501';
  end if;
  -- R3 verdict
  if v_verdict not in ('pass', 'fail', 'met_by_ruling', 'not_required') then
    raise exception 'SB-889: p_verdict must be pass, fail, met_by_ruling or not_required (got %). A UAT sign-off goes through public.signoff_test_case_uat; uat_* columns are never written here. Nothing was changed.', coalesce(p_verdict, 'null')
      using errcode = '22023';
  end if;
  -- R4 quote
  if public.is_blank_text(p_quote) then
    raise exception 'SB-889: a ruling needs Jason''s exact words in p_quote. Nothing was changed.' using errcode = '22023';
  end if;
  v_quote := pg_catalog.btrim(p_quote);
  -- R5 said_at
  if p_said_at is null or p_said_at < v_now - interval '24 hours' or p_said_at > v_now + interval '5 minutes' then
    raise exception 'SB-889: p_said_at (%) must be within the last 24 hours and at most 5 minutes ahead. Nothing was changed.', coalesce(p_said_at::text, 'null')
      using errcode = '22023';
  end if;
  -- R6 note
  v_note := case when public.is_blank_text(p_note) then null else pg_catalog.btrim(p_note) end;
  if pg_catalog.length(v_note) > 2000 then
    raise exception 'SB-889: p_note is limited to 2000 characters. Nothing was changed.' using errcode = '22023';
  end if;

  -- lock and read the case (R7, R8, R9)
  select * into v_case from public.test_cases where id = p_case_id for update;
  if not found then
    raise exception 'SB-889: test case % not found. Nothing was changed.', coalesce(p_case_id::text, 'null') using errcode = 'P0002';
  end if;
  if v_case.status = 'retired' or coalesce(v_case.archived, false) or v_case.work_item_id is null then
    raise exception 'SB-889: test case % is % and cannot take a ruling. Nothing was changed.', coalesce(v_case.test_code, v_case.id::text),
      case when v_case.status = 'retired' then 'retired' when coalesce(v_case.archived, false) then 'archived' else 'not linked to a ticket' end
      using errcode = '22023';
  end if;
  if v_case.status in ('uat_pending', 'uat_approved') or v_case.uat_signed_off_by is not null
     or v_case.uat_signed_off_at is not null or v_case.uat_batch_id is not null then
    v_signed := pg_catalog.concat_ws(', ', 'status ' || v_case.status,
                  'signed off by ' || v_case.uat_signed_off_by, 'at ' || v_case.uat_signed_off_at::text, 'batch ' || v_case.uat_batch_id::text);
    raise exception 'SB-889: test case % carries Jason''s UAT record (%); a ruling does not change a signed case. Nothing was changed.', coalesce(v_case.test_code, v_case.id::text), v_signed
      using errcode = '22023';
  end if;

  -- lock and read the ticket (R10, R11); FOR SHARE stops a concurrent close between the check and the write
  select * into w from public.work_items where id = v_case.work_item_id for share;
  if not found then
    raise exception 'SB-889: ticket % of test case % not found. Nothing was changed.', v_case.work_item_id, coalesce(v_case.test_code, v_case.id::text)
      using errcode = 'P0002';
  end if;
  if w.status in ('done', 'cancelled') or coalesce(w.archived, false) then
    raise exception 'SB-889: ticket % is % (closed); a ruling on its cases is refused. Reopen the ticket first. Nothing was changed.', coalesce(w.ticket_code, w.id::text),
      case when w.status in ('done', 'cancelled') then w.status else 'archived' end
      using errcode = '22023';
  end if;

  -- the audit row first (decision notified, which no approval logic reads), then the one UPDATE; both in the caller's transaction
  v_audit := public.audit_record_jason_decision(w.id, w.authority_level, w.action_category, 'notified', v_quote, p_said_at,
    pg_catalog.format('kind: test_case_ruling | verdict: %s | ticket %s | test_case %s %s | prior: status %s, last_result %s | via: public.record_test_case_ruling (SB-889) | ruling_note: %s',
      v_verdict, w.ticket_code, v_case.test_code, v_case.id, v_case.status, coalesce(v_case.last_result, 'null'), coalesce(v_note, '-')));

  v_ruling := pg_catalog.jsonb_build_object('verdict', v_verdict, 'audit_id', v_audit, 'quote', v_quote, 'said_at', p_said_at,
    'note', v_note, 'recorded_at', v_now, 'recorded_via', 'public.record_test_case_ruling', 'app', v_app,
    'prior', pg_catalog.jsonb_build_object('status', v_case.status, 'last_result', v_case.last_result, 'last_tested_by', v_case.last_tested_by,
                                           'last_tested_at', v_case.last_tested_at, 'last_evidence_md5', pg_catalog.md5(v_case.last_evidence)));
  v_ev := pg_catalog.format('Ruling by Jason Paulsen: %s. Said %s; recorded %s via public.record_test_case_ruling (SB-889), governance_audit %s. Quote: "%s"%s',
    v_verdict, p_said_at, v_now, v_audit, v_quote, case when v_note is null then '' else E'\nNote: ' || v_note end);

  update public.test_cases t
     set status         = case v_verdict when 'pass' then 'passed' when 'fail' then 'failed' when 'met_by_ruling' then 'passed' else 'retired' end,
         last_result    = case v_verdict when 'pass' then 'pass' when 'fail' then 'fail' when 'met_by_ruling' then 'pass' else t.last_result end,
         last_tested_by = case when v_verdict = 'not_required' then t.last_tested_by else v_by end,
         last_tested_at = case when v_verdict = 'not_required' then t.last_tested_at else v_now end,
         last_evidence  = case when v_verdict = 'not_required' then t.last_evidence else v_ev end,
         meta           = case v_verdict
                            when 'met_by_ruling' then coalesce(t.meta, '{}'::jsonb) || pg_catalog.jsonb_build_object('met_by_ruling', v_ruling)
                            when 'not_required' then coalesce(t.meta, '{}'::jsonb) || pg_catalog.jsonb_build_object('retired_by_ruling', v_ruling,
                              'retired_at', v_now, 'retired_by', v_by,
                              'retired_reason', pg_catalog.format('Jason Paulsen ruling: not required (governance_audit %s)', v_audit))
                            else (coalesce(t.meta, '{}'::jsonb) - 'met_by_ruling') || pg_catalog.jsonb_build_object('result_by_ruling', v_ruling)
                          end
   where t.id = v_case.id and t.work_item_id = v_case.work_item_id
  returning t.status, t.last_result into v_status, v_result;
  if not found then
    raise exception 'SB-889: test case % moved while it was being ruled on. Nothing was changed.', coalesce(v_case.test_code, v_case.id::text)
      using errcode = '40001';
  end if;

  -- what still holds the ticket (this function changes nothing on work_items)
  select pg_catalog.count(*), pg_catalog.count(*) filter (where t.last_result is distinct from 'pass')
    into v_live, v_live_np
    from public.test_cases t
   where t.work_item_id = w.id and t.status is distinct from 'retired' and not coalesce(t.archived, false);
  v_nh  := coalesce(w.meta ->> 'needs_human', 'false') = 'true';
  v_nhp := exists (select 1 from public.phb_blocked_reports b
                    where b.work_item_id = w.id and b.blocker_code = 'NEEDS_HUMAN_PERSISTED' and b.cleared_at is null);

  return pg_catalog.jsonb_build_object(
    'test_code', v_case.test_code, 'case_id', v_case.id, 'ticket_code', w.ticket_code, 'verdict', v_verdict,
    'status', v_status, 'last_result', v_result, 'audit_id', v_audit, 'recorded_at', v_now,
    'counts_for_qa_gate', (v_result = 'pass' and v_status is distinct from 'retired'),
    'counts_for_l4', false,
    'live_cases_not_passed', v_live_np, 'live_cases', v_live,
    'ticket_needs_human', v_nh, 'needs_human_persisted_open', v_nhp);
end
$fn$;

revoke all on function public.record_test_case_ruling(uuid,text,text,timestamptz,text) from public, anon, authenticated, service_role;

comment on function public.record_test_case_ruling(uuid,text,text,timestamptz,text) is 'SB-889 (governance_audit a967b615): records Jason Paulsen''s ruling or result on one test case (pass, fail, met_by_ruling, not_required) with one governance_audit row through audit_record_jason_decision. Attended sessions only; never writes uat_*.';

do $postcheck$
declare
  v_fn    oid := pg_catalog.to_regprocedure('public.record_test_case_ruling(uuid,text,text,timestamptz,text)');
  p       record;
  r       record;
  v_fail  text[] := '{}';
  v_prev  text;
  v_state text;
  v_msg   text;
begin
  if v_fn is null then
    raise exception 'SB-889 post-check: public.record_test_case_ruling(uuid,text,text,timestamptz,text) is absent';
  end if;
  select x.prosecdef, x.proconfig, x.proacl::text as acl, pg_catalog.pg_get_userbyid(x.proowner) as owner, x.prorettype,
         pg_catalog.md5(x.prosrc) as m, x.provolatile, pg_catalog.obj_description(x.oid, 'pg_proc') as cmt
    into p from pg_catalog.pg_proc x where x.oid = v_fn;
  if not p.prosecdef then v_fail := v_fail || 'not SECURITY DEFINER'::text; end if;
  if p.proconfig is distinct from array['search_path=""'] then v_fail := v_fail || ('proconfig ' || coalesce(p.proconfig::text, 'null')); end if;
  if p.acl is distinct from '{postgres=X/postgres}' then v_fail := v_fail || ('proacl ' || coalesce(p.acl, 'null')); end if;
  if p.owner <> 'postgres' then v_fail := v_fail || ('owner ' || p.owner); end if;
  if p.prorettype <> 'jsonb'::regtype then v_fail := v_fail || 'does not return jsonb'::text; end if;
  if p.provolatile <> 'v' then v_fail := v_fail || 'not VOLATILE'::text; end if;
  if p.m <> '0d8240e209e4ddff989075d06d797228' then v_fail := v_fail || ('md5(prosrc) ' || p.m || ', expected 0d8240e209e4ddff989075d06d797228'); end if;
  if p.cmt is null or pg_catalog.strpos(p.cmt, 'SB-889') = 0 or pg_catalog.strpos(p.cmt, 'a967b615') = 0 then
    v_fail := v_fail || 'comment does not name SB-889 and a967b615'::text;
  end if;
  for r in select b.sig, b.m, (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure(b.sig)) as live
             from (values
      ('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamptz,text)', '65077e6fa0f7e22f83edafab53a11144'),
      ('public.enforce_governance_audit_insert()', '0cc69c5b72ded99e8392f85c179f1b2b'),
      ('public.enforce_uat_guard()', 'e6e4dde8ad9bdf2f899d758b0d174d72'),
      ('public.enforce_qa_gate()', '46346b8abf60cea2ed3958c0e1438a3c'),
      ('public.phb_jason_step_ready(public.work_items)', '03c4a402c3820b1a942d23d6c065e2c2'),
      ('public.ddl_guard()', '891d5409e2ef81776d2dc134a75072d2')
                  ) b (sig, m) loop
    if r.live is distinct from r.m then
      v_fail := v_fail || (r.sig || ' changed to ' || coalesce(r.live, 'absent'));
    end if;
  end loop;
  if exists (select 1 from public.ddl_override_tokens t where t.txid = pg_catalog.txid_current()) then
    v_fail := v_fail || 'an override token was armed in this transaction'::text;
  end if;
  -- one rolled-back probe: refusals that come before any read or write, so no fixture rows are needed and none are left
  v_prev := coalesce(pg_catalog.current_setting('application_name', true), '');
  perform pg_catalog.set_config('application_name', 'cloud:sb889-probe', true);
  begin
    perform public.record_test_case_ruling(pg_catalog.gen_random_uuid(), 'pass', 'probe', pg_catalog.now(), null);
    v_state := 'none'; v_msg := '';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm;
  end;
  perform pg_catalog.set_config('application_name', v_prev, true);
  if v_state <> '42501' or v_msg not like 'SB-889: a scheduled session (cloud:sb889-probe) cannot record%' then
    v_fail := v_fail || ('probe R2 gave ' || v_state || ' ' || pg_catalog.left(v_msg, 120));
  end if;
  begin
    perform public.record_test_case_ruling(pg_catalog.gen_random_uuid(), 'pass', '   ', pg_catalog.now(), null);
    v_state := 'none'; v_msg := '';
  exception when others then
    v_state := sqlstate; v_msg := sqlerrm;
  end;
  if v_state <> '22023' or v_msg not like 'SB-889: a ruling needs Jason''s exact words%' then
    v_fail := v_fail || ('probe R4 gave ' || v_state || ' ' || pg_catalog.left(v_msg, 120));
  end if;
  if coalesce(pg_catalog.current_setting('application_name', true), '') is distinct from v_prev then
    v_fail := v_fail || 'application_name was not restored'::text;
  end if;
  if pg_catalog.cardinality(v_fail) > 0 then
    raise exception 'SB-889 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_fail, '; ');
  end if;
  raise notice 'SB-889 build record: record_test_case_ruling %', p.m;
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== LEDGER ANNOTATION (spec 8.3 step 5) =====
-- SB-887 (fixed annotation block in the package template) has not landed (todo, L2, read 2026-12-07), so the automatic
-- capture row does not exist while this file runs and cannot be annotated from inside it. Immediately after this apply,
-- in the same attended session and before anything else, run annotate_PROD.sql from this folder (it finds the capture row
-- by migration_name and stored_md5, the words row by its note on SB-889, and calls public.audit_env_change_append).
;
