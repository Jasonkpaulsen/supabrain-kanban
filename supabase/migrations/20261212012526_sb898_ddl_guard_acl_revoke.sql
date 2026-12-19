-- ============================================================================
-- SB-898 migration_PROD.sql: sb898_ddl_guard_acl_revoke, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-11.
-- ddl_guard catches REVOKE / ACL-only changes on protected functions: ddl_guard 891d5409 -> 3faabe36, new event trigger ddl_guard_acl_start (REVOKE), pe_governance_drift_checks production 4f1e9217 -> d4c9eb2b / TEST a295cfa8 -> 538e2647 (SB-898, L2, approved by Jason; governance_audit 86184eb7).
-- Design: sprint_l3/SB-898/SB-898-spec-2026-12-10.md 36fd10bd (System Architect, comment 2c454ecb; Q1 struck by Jason 2026-12-11 11:38 ET line C1, words d1551a86). Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb898_ddl_guard_acl_revoke with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-898', true);

-- ARM (basis arm): Jason's own words on SB-898 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('51ac5a8e-c72f-41d5-bb3f-61f22c55a776'::uuid,
  nullif($w$S4 yes. I approve the SB-898 production apply: migration_PROD.sql md5 0b56ff1f, ddl_guard 891d5409 to 3faabe36, pe_governance_drift_checks 4f1e9217 to d4c9eb2b and the new event trigger ddl_guard_acl_start (tag REVOKE only); if a REVOKE refusal or a drift check goes wrong, roll back with rollback_PROD.sql md5 3e0ac9aa.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-11T20:20:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-898: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from '51ac5a8e-c72f-41d5-bb3f-61f22c55a776'::uuid then
    raise exception 'SB-898: migration_PROD.sql: the override is not armed on SB-898. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-898: migration_PROD.sql: SB-898 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-898', '891d5409', '3faabe36', '4f1e9217', 'd4c9eb2b']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-898: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-898', '891d5409', '3faabe36', '4f1e9217', 'd4c9eb2b'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-898: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = '51ac5a8e-c72f-41d5-bb3f-61f22c55a776'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-898: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-898: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-898: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-898: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = 'ed7faabb6c46101e39d879203ebdb9b6'
     and l.migration_name ~ '^sb898_ddl_guard_acl_revoke(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-898): no TEST migration with stored md5 ed7faabb named like ^sb898_ddl_guard_acl_revoke(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb898_ddl_guard_acl_revoke_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-898): TEST was rolled back after % (%); re-apply on TEST (sb898_ddl_guard_acl_revoke_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-898): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb898_ddl_guard_acl_revoke (SB-898, spec 36fd10bd sections 3-4; Jason's B10 2026-12-10 10:19 ET). One transaction:
-- ddl_guard 891d5409 -> 3faabe36 (REVOKE / ACL-only commands on protected routines judged by effect, G-D
-- predicate written once); new event trigger ddl_guard_acl_start (ddl_command_start, tags REVOKE; on a re-apply after the
-- rollback the disabled trigger is re-enabled instead); pe_governance_drift_checks re-pins ddl_guard and adds h15_evt
-- (4 event-trigger pins), production 4f1e9217 -> d4c9eb2b or TEST a295cfa8 -> 538e2647
-- (only these two starting bodies); H15 holder re-pinned in this transaction. ddl_arm_override is not changed. No DROP.
-- Q1 struck (Jason 2026-12-11 11:38 ET, C1): ACL_TAGS in work/build_sb898.py is REVOKE only.
-- Guarded (ddl_, pe_): armed above.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-898 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0' then
    v_bad := v_bad || ('guard stack is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')), 'absent') || ' / ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')), 'absent') || ', expected 891d5409 / a317ad60');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') <> all (array['4f1e9217fc6ea704be2175e119fd8a5a', 'a295cfa86e7029f1717b5ee0e6602400']) then
    v_bad := v_bad || ('pe_governance_drift_checks is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') || ', not a known starting body');
  end if;
  if (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_start') is distinct from 'ddl_command_start|public.ddl_guard()|O|ALTER DEFAULT PRIVILEGES,ALTER EXTENSION,ALTER POLICY,ALTER SCHEMA,GRANT,SECURITY LABEL'
     or (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_end') is distinct from 'ddl_command_end|public.ddl_guard()|O|'
     or (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_drop') is distinct from 'sql_drop|public.ddl_guard()|O|' then
    v_bad := v_bad || 'ddl_guard_start/end/drop are not as pinned (event, function, O, tags)'::text;
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0 or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) is null or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) not like 'pass: % functions and % triggers match the pins (sb801_h15_pins_and_append_only_audit 2026-11-07)' then
    v_bad := v_bad || ('H15 is not one pass row (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) || ' violations)');
  end if;
  -- ddl_guard_acl_start is absent (first apply) or exactly as the rollback leaves it: disabled, same event, function and tags
  if (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start') is not null and (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start') is distinct from 'ddl_command_start|public.ddl_guard()|D|REVOKE' then
    v_bad := v_bad || ('ddl_guard_acl_start exists as ' || (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start'));
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-898 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sb898.props', (select pg_catalog.string_agg(p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid), E'\n' order by s.o) from pg_catalog.unnest(array['public.ddl_guard()', 'public.pe_governance_drift_checks(jsonb,uuid)']::regprocedure[]) with ordinality s (f, o) join pg_catalog.pg_proc p on p.oid = s.f), true);
  perform pg_catalog.set_config('sb898.other', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code <> 'H15'), true);
  perform pg_catalog.set_config('sb898.h15pass', (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), true);
end
$preflight$;

-- 1. ddl_guard (spec 3.1-3.3): rebuilt from the live body by counted text edits, result md5 asserted
do $sb898_guard$
declare
  v_src  text;
  v_from text;
  v_to   text;
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$  r      record;
$o01$,
$o02$    'env_change_ledger','governance_pins'];
$o02$,
$o03$  if tg_event = 'sql_drop' then
$o03$,
$o04$  elsif tg_event = 'ddl_command_end' then
    for r in
$o04$,
$o05$      if r.classid = 'pg_catalog.pg_proc'::regclass and r.command_tag <> 'COMMENT'
         and (r.schema_name = 'family_gateway'
              or exists (select 1 from pg_catalog.pg_proc p where p.oid = r.objid and p.proname ~ c_protected_fn)
              or exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                          where t.tgfoid = r.objid and not t.tgisinternal and c.relnamespace = 'public'::regnamespace
                            and (c.relname = any (c_protected_tbl) or t.tgname ~ '^(enforce_|audit_|trg_)'))
              or (r.schema_name = 'public'
                  and exists (select 1 from pg_catalog.pg_event_trigger e where e.evtfoid = r.objid))) then
$o05$];
  c_new text[] := array[
$n01$  r      record;
  v_need boolean := false;
  v_prot oid[];
  v_snap jsonb;
  v_chg  text;
$n01$,
$n02$    'env_change_ledger','governance_pins'];
  -- SB-898 (Jason 2026-12-10, B10): the ACL-only command tags of event trigger ddl_guard_acl_start, judged by effect.
  -- Q1 pending: strike the second element if Jason says so (it is also in the trigger's tag list and the H15 pin).
  c_acl_tags constant text[] := array['REVOKE'];
$n02$,
$n03$  -- SB-898: the protected-routine set, written once and used by G-D and by the ACL snapshot: by name (c_protected_fn),
  -- by schema (family_gateway), or by role (the function of a non-internal trigger on a protected public table or of a
  -- public trigger named enforce_/audit_/trg_, or a public event-trigger function). Computed only when needed.
  if tg_event = 'ddl_command_start' then
    v_need := tg_tag = any (c_acl_tags);
  elsif tg_event = 'ddl_command_end' then
    v_need := tg_tag = any (c_acl_tags)
              or exists (select 1 from pg_catalog.pg_event_trigger_ddl_commands() d
                          where not d.in_extension and d.classid = 'pg_catalog.pg_proc'::regclass and d.command_tag <> 'COMMENT');
  end if;
  if v_need then
    v_prot := array(
      select p.oid from pg_catalog.pg_proc p
       where p.proname ~ c_protected_fn
          or p.pronamespace = pg_catalog.to_regnamespace('family_gateway')
          or exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                      where t.tgfoid = p.oid and not t.tgisinternal and c.relnamespace = 'public'::regnamespace
                        and (c.relname = any (c_protected_tbl) or t.tgname ~ '^(enforce_|audit_|trg_)'))
          or (p.pronamespace = 'public'::regnamespace
              and exists (select 1 from pg_catalog.pg_event_trigger e where e.evtfoid = p.oid)));
  end if;

  -- SB-898 start (ddl_guard_acl_start): snapshot {oid: md5(proacl, '<default>' when null)} of every protected routine in
  -- a transaction-local setting, written here immediately before the command runs. Never refuses.
  if tg_event = 'ddl_command_start' and tg_tag = any (c_acl_tags) then
    select coalesce(pg_catalog.jsonb_object_agg(p.oid::text, pg_catalog.md5(coalesce(p.proacl::text, '<default>'))), '{}'::jsonb)
      into v_snap
      from pg_catalog.pg_proc p where p.oid = any (v_prot);
    perform pg_catalog.set_config('supabrain.ddl_acl_snap', v_snap::text, true);
    return;
  end if;

  if tg_event = 'sql_drop' then
$n03$,
$n04$  elsif tg_event = 'ddl_command_end' then
    -- SB-898 end: an ACL-only command reports no target (classid/objid null), so it is judged by effect: every protected
    -- routine whose ACL differs from the start snapshot is named. No snapshot fails closed. The setting is cleared
    -- before deciding. Runs before the row loop, so an empty loop cannot skip it.
    if tg_tag = any (c_acl_tags) then
      v_snap := nullif(pg_catalog.current_setting('supabrain.ddl_acl_snap', true), '')::jsonb;
      perform pg_catalog.set_config('supabrain.ddl_acl_snap', '', true);
      if v_snap is null or v_snap = '{}'::jsonb then
        v_what := tg_tag || ' without ACL snapshot';
      else
        select pg_catalog.string_agg(k.key::oid::regprocedure::text, ', ' order by k.key::oid::regprocedure::text)
          into v_chg
          from pg_catalog.jsonb_each_text(v_snap) k
          left join pg_catalog.pg_proc p on p.oid = k.key::oid
         where case when p.oid is null then '<missing>' else pg_catalog.md5(coalesce(p.proacl::text, '<default>')) end
               is distinct from k.value;
        if v_chg is not null then
          v_what := tg_tag || ' changed the ACL of protected function(s): ' || v_chg;
        end if;
      end if;
    end if;
    for r in
$n04$,
$n05$      -- SB-898: the same predicate, read from v_prot (computed once above; also used by the ACL snapshot).
      if r.classid = 'pg_catalog.pg_proc'::regclass and r.command_tag <> 'COMMENT' and r.objid = any (v_prot) then
$n05$];
  c_cnt integer[] := array[1, 1, 1, 1, 1];
begin
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()');
  v_from := pg_catalog.md5(v_src);
  v_to := case v_from when '891d5409e2ef81776d2dc134a75072d2' then '3faabe369fca665c18ffb9b4d0050273' end;
  if v_to is null then
    raise exception 'SB-898: public.ddl_guard() is %, not one of the known starting bodies (891d5409 -> 3faabe36). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_src) - pg_catalog.length(pg_catalog.replace(v_src, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> c_cnt[i] then
      raise exception 'SB-898: edit % of public.ddl_guard() matches % times, expected %. Nothing was applied.', i, v_n, c_cnt[i];
    end if;
    v_src := pg_catalog.replace(v_src, c_old[i], c_new[i]);
  end loop;
  if pg_catalog.md5(v_src) is distinct from v_to then
    raise exception 'SB-898: rebuilt public.ddl_guard() is %, expected % (from %). Nothing was applied.', pg_catalog.md5(v_src), v_to, v_from;
  end if;
  execute $hdr$create or replace function public.ddl_guard()
 returns event_trigger
 language plpgsql
 security definer
 set search_path to ''$hdr$ || ' as ' || pg_catalog.quote_literal(v_src);
end
$sb898_guard$;

-- 2. event trigger ddl_guard_acl_start (spec 3.1). Q1 struck (Jason 2026-12-11 C1): tag REVOKE only.
do $sb898_evt$
begin
  if (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start') is null then
    create event trigger ddl_guard_acl_start on ddl_command_start
      when tag in ('REVOKE')
      execute function public.ddl_guard();
  elsif (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start') = 'ddl_command_start|public.ddl_guard()|D|REVOKE' then
    alter event trigger ddl_guard_acl_start enable;
  else
    raise exception 'SB-898: ddl_guard_acl_start is %, not absent or as the rollback leaves it. Nothing was applied.', (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start');
  end if;
end
$sb898_evt$;

-- 3. pe_governance_drift_checks (spec 3.4): counted edits on production's 4f1e9217 or TEST's a295cfa8, result md5 asserted
do $sb898_hold$
declare
  v_src  text;
  v_from text;
  v_to   text;
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$      ('public.ddl_guard()', '891d5409e2ef81776d2dc134a75072d2'),
$o01$,
$o02$    left join pg_trigger t on t.tgrelid = to_regclass(g.tbl) and t.tgname = g.tgname and not t.tgisinternal
    left join pg_proc tp on tp.oid = t.tgfoid),
$o02$,
$o03$    from h15_tg g where g.enabled is distinct from g.pin_state or g.live_fn is distinct from g.fn
    union all
    select 'H15', 'Governance guards match the pinned build (functions and triggers)', 'all', false, 'info',
$o03$,
$o04$      and not exists (select 1 from h15_tg g where g.enabled is distinct from g.pin_state or g.live_fn is distinct from g.fn)
$o04$];
  c_new text[] := array[
$n01$      ('public.ddl_guard()', '3faabe369fca665c18ffb9b4d0050273'),  -- SB-898
$n01$,
$n02$    left join pg_trigger t on t.tgrelid = to_regclass(g.tbl) and t.tgname = g.tgname and not t.tgisinternal
    left join pg_proc tp on tp.oid = t.tgfoid),
  -- H15 (SB-898): the four ddl_guard event triggers match their pins (event, function, enabled state, sorted tag list;
  -- '' = all tags). Event-trigger DDL never fires an event trigger, so this is the only detection of a disabled or
  -- replaced guard trigger. One row per trigger that differs.
  h15_evt as (
    select x.evtname, x.detail
    from (select g.evtname,
            case when e.oid is null then 'event trigger missing'
                 when e.evtevent::text is distinct from g.evtevent then 'event ' || e.evtevent::text || ', pinned ' || g.evtevent
                 when e.evtfoid is distinct from to_regprocedure(g.fn) then 'function ' || e.evtfoid::regprocedure::text || ', pinned ' || g.fn
                 when e.evtenabled::text is distinct from g.pin_state then 'evtenabled ' || e.evtenabled::text || ', pinned ' || g.pin_state
                 when lt.tags is distinct from g.tags then 'tags [' || lt.tags || '], pinned [' || g.tags || ']'
            end as detail
          from (values
      ('ddl_guard_start', 'ddl_command_start', 'public.ddl_guard()', 'O', 'ALTER DEFAULT PRIVILEGES,ALTER EXTENSION,ALTER POLICY,ALTER SCHEMA,GRANT,SECURITY LABEL'),
      ('ddl_guard_end', 'ddl_command_end', 'public.ddl_guard()', 'O', ''),
      ('ddl_guard_drop', 'sql_drop', 'public.ddl_guard()', 'O', ''),
      ('ddl_guard_acl_start', 'ddl_command_start', 'public.ddl_guard()', 'O', 'REVOKE')) as g (evtname, evtevent, fn, pin_state, tags)
          left join pg_event_trigger e on e.evtname = g.evtname
          left join lateral (select coalesce(string_agg(tg.tag, ',' order by tg.tag collate "C"), '') as tags
                               from unnest(e.evttags) as tg (tag)) lt on true) x
    where x.detail is not null),
$n02$,
$n03$    from h15_tg g where g.enabled is distinct from g.pin_state or g.live_fn is distinct from g.fn
    union all
    select 'H15', 'Governance guards match the pinned build (functions and triggers)', e.evtname, true, 'high',
      e.detail || ' (event-trigger pins set by SB-898)'
    from h15_evt e
    union all
    select 'H15', 'Governance guards match the pinned build (functions and triggers)', 'all', false, 'info',
$n03$,
$n04$      and not exists (select 1 from h15_tg g where g.enabled is distinct from g.pin_state or g.live_fn is distinct from g.fn)
      and not exists (select 1 from h15_evt)
$n04$];
  c_cnt integer[] := array[1, 1, 1, 1];
begin
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)');
  v_from := pg_catalog.md5(v_src);
  v_to := case v_from when '4f1e9217fc6ea704be2175e119fd8a5a' then 'd4c9eb2bd4421a6121de23e215cbdde2' when 'a295cfa86e7029f1717b5ee0e6602400' then '538e2647a15e4b011f676a5e2d6c28d1' end;
  if v_to is null then
    raise exception 'SB-898: public.pe_governance_drift_checks(jsonb,uuid) is %, not one of the known starting bodies (4f1e9217 -> d4c9eb2b or a295cfa8 -> 538e2647). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_src) - pg_catalog.length(pg_catalog.replace(v_src, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> c_cnt[i] then
      raise exception 'SB-898: edit % of public.pe_governance_drift_checks(jsonb,uuid) matches % times, expected %. Nothing was applied.', i, v_n, c_cnt[i];
    end if;
    v_src := pg_catalog.replace(v_src, c_old[i], c_new[i]);
  end loop;
  if pg_catalog.md5(v_src) is distinct from v_to then
    raise exception 'SB-898: rebuilt public.pe_governance_drift_checks(jsonb,uuid) is %, expected % (from %). Nothing was applied.', pg_catalog.md5(v_src), v_to, v_from;
  end if;
  perform pg_catalog.set_config('sb898.hold_from', v_from, true);
  perform pg_catalog.set_config('sb898.hold_to', v_to, true);
  execute $hdr$create or replace function public.pe_governance_drift_checks(p_sweep_prompts jsonb default null::jsonb, p_user_id uuid default '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid)
 returns table(check_code text, check_name text, subject text, is_violation boolean, severity text, detail text)
 language plpgsql
 stable
 set search_path to 'public'$hdr$ || ' as ' || pg_catalog.quote_literal(v_src);
end
$sb898_hold$;

-- the H15 holder pin row naming this transaction's override token (SB-877 R1, GR-1 rule E); md5 = the asserted result above
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 3, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 ' || pg_catalog.current_setting('sb898.hold_to')
       || ' | sb898_ddl_guard_acl_revoke: ddl_guard 891d5409 -> 3faabe36 pinned, h15_evt pins the 4 guard event triggers (holder ' || pg_catalog.left(pg_catalog.current_setting('sb898.hold_from'), 8) || ' -> '
       || pg_catalog.left(pg_catalog.current_setting('sb898.hold_to'), 8) || ') | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build of approved SB-898 (governance_audit 86184eb7; spec 36fd10bd)' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current();

do $postcheck$
declare
  v_bad text[] := '{}';
  v_tok text := pg_catalog.current_setting('supabrain.ddl_override');
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273' then v_bad := v_bad || 'ddl_guard md5'::text; end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from pg_catalog.current_setting('sb898.hold_to') then v_bad := v_bad || 'pe_governance_drift_checks md5'::text; end if;
  if (select pg_catalog.string_agg(p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid), E'\n' order by s.o) from pg_catalog.unnest(array['public.ddl_guard()', 'public.pe_governance_drift_checks(jsonb,uuid)']::regprocedure[]) with ordinality s (f, o) join pg_catalog.pg_proc p on p.oid = s.f) is distinct from pg_catalog.current_setting('sb898.props') then
    v_bad := v_bad || 'attributes, ACL or owner of a replaced function changed'::text;
  end if;
  if (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start') is distinct from 'ddl_command_start|public.ddl_guard()|O|REVOKE' then
    v_bad := v_bad || ('ddl_guard_acl_start is ' || coalesce((select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start'), 'absent'));
  end if;
  if not exists (select 1 from public.governance_audit a where a.notes like 'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 '
                   || pg_catalog.current_setting('sb898.hold_to') || ' |%| override token ' || v_tok || ' |%') then
    v_bad := v_bad || 'holder pin row'::text;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t where t.id::text = v_tok and t.txid = pg_catalog.txid_current() and t.used_count >= 1) then
    v_bad := v_bad || 'the armed override was not used'::text;
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0 or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) is distinct from pg_catalog.current_setting('sb898.h15pass') then
    v_bad := v_bad || ('H15 is not the same pass row (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) || ' violations; ' || coalesce((select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), 'no pass row') || ')');
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code <> 'H15') is distinct from pg_catalog.current_setting('sb898.other') then
    v_bad := v_bad || 'drift rows other than H15 changed'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-898 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-898 build record: ddl_guard %, holder % -> %, ddl_guard_acl_start %', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')),
    pg_catalog.current_setting('sb898.hold_from'), pg_catalog.current_setting('sb898.hold_to'), (select e.evtevent::text || '|' || fn.pronamespace::regnamespace::text || '.' || fn.proname::text || '()|' || e.evtenabled::text || '|' || coalesce((select pg_catalog.string_agg(tg.tag, ',' order by tg.tag collate "C") from pg_catalog.unnest(e.evttags) as tg (tag)), '') from pg_catalog.pg_event_trigger e left join pg_catalog.pg_proc fn on fn.oid = e.evtfoid where e.evtname = 'ddl_guard_acl_start');
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-898 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-898';
  c_wi       constant uuid := '51ac5a8e-c72f-41d5-bb3f-61f22c55a776';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^((function|function_attr|acl:function):public\.(ddl_guard|pe_governance_drift_checks)\(|event_trigger:ddl_guard_(start|end|drop|acl_start)$)';
  c_objempty constant boolean := false;
  c_unfilled constant text := '0b56ff1f1d344acce28f34d2bbe19f41';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-898/build_v2', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
