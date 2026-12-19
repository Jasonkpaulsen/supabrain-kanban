-- ============================================================================
-- SB-908 migration_PROD.sql: sb908_ruling_human_touch, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-13.
-- SB-908 (L3): phb_human_touched cf616285 -> 779e100d (a Jason ruling recorded after p_since is a human touch); pe_governance_drift_checks production bcd9c1a1 -> ade01479 / TEST 472cc32c -> c94e4291 (phb_human_touched joins h15_fn); H15 holder re-pinned.
-- Design: System Architect spec effe5549 (phb-sb d3e82a7d, 2026-12-13 08:41 ET), cases e30a6365; Jason W4 2026-12-11 21:33 ET (governance_audit a88c6749); Jason 2026-12-13 12:23 ET (words/jason-2026-12-13-1223.txt 7b1af9ee). Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb908_ruling_human_touch with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-908', true);

-- ARM (basis arm): Jason's own words on SB-908 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('3f0aa357-60d4-43b7-83a8-970b7ab67058'::uuid,
  nullif($w$I approve the SB-908 production apply, package sprint_l3/SB-908 md5sums.txt a9abcb92: first mirror the three TEST ledger rows (20261213173321, 20261213173929, 20261213174102) to production, then apply migration_PROD.sql md5 ea2dca09 (TEST stored dc801f51) as one attended migration sb908_ruling_human_touch, taking phb_human_touched cf616285 to 779e100d and the H15 holder pe_governance_drift_checks bcd9c1a1 to ade01479 with phb_human_touched added to H15; if the post-check or H15 fails, or a NEEDS_HUMAN_PERSISTED report is cleared without a later Jason ruling, roll it back with rollback_PROD.sql md5 11fa32ae, restoring cf616285 and bcd9c1a1.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-13T13:34:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-908: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from '3f0aa357-60d4-43b7-83a8-970b7ab67058'::uuid then
    raise exception 'SB-908: migration_PROD.sql: the override is not armed on SB-908. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-908: migration_PROD.sql: SB-908 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-908', 'cf616285', '779e100d', 'ade01479']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-908: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-908', 'cf616285', '779e100d', 'ade01479'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-908: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = '3f0aa357-60d4-43b7-83a8-970b7ab67058'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-908: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-908: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-908: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-908: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = 'dc801f518f27102ab32666d1faf7e013'
     and l.migration_name ~ '^sb908_ruling_human_touch(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-908): no TEST migration with stored md5 dc801f51 named like ^sb908_ruling_human_touch(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb908_ruling_human_touch_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-908): TEST was rolled back after % (%); re-apply on TEST (sb908_ruling_human_touch_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-908): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb908_ruling_human_touch (SB-908 L3; Architect spec effe5549, cases e30a6365). One transaction:
-- phb_human_touched cf616285 -> 779e100d (one added OR branch: a governance_audit row on the ticket, decided_by
-- 'Jason Paulsen', created after p_since, notes containing 'kind: test_case_ruling |'; every other branch byte-identical);
-- pe_governance_drift_checks production bcd9c1a1 -> ade01479 or TEST 472cc32c -> c94e4291
-- (h15_fn gains phb_human_touched pinned at 779e100d); H15 holder re-pinned in this transaction (AC4).
-- No other object, no DROP. Guarded (phb_, pe_): armed above.
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-908 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0' then
    v_bad := v_bad || ('guard stack is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')), 'absent') || ' / ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')), 'absent') || ', expected 3faabe36 / a317ad60');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') <> all (array['bcd9c1a1ea41f9b7a133873155d384b0', '472cc32cac7faee567a177136112042c']) then
    v_bad := v_bad || ('pe_governance_drift_checks is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') || ', not a known starting body');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_human_touched(uuid,timestamp with time zone)')), 'absent') <> 'cf616285154382cbb1211aefd3084a30' then
    v_bad := v_bad || ('phb_human_touched is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_human_touched(uuid,timestamp with time zone)')), 'absent') || ', not cf616285');
  end if;
  if (select count(*) from pg_catalog.pg_proc p where p.proname = 'phb_human_touched' and p.pronamespace = 'public'::regnamespace) <> 1 then
    v_bad := v_bad || 'phb_human_touched has another overload'::text;
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0 or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) is null or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) !~ '^pass: [0-9]+ functions and [0-9]+ triggers match the pins [(]sb801_h15_pins_and_append_only_audit 2026-11-07[)]$' then
    v_bad := v_bad || ('H15 is not one pass row (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) || ' violations)');
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-908 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sb908.props_h', (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || p.prolang::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), true);
  perform pg_catalog.set_config('sb908.props_t', (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || p.prolang::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_human_touched(uuid,timestamp with time zone)')), true);
  perform pg_catalog.set_config('sb908.other', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code <> 'H15'), true);
  perform pg_catalog.set_config('sb908.h15pass', (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), true);
end
$preflight$;

-- phb_human_touched: counted edit on cf616285, result md5 asserted
do $sb908_pht$
declare
  v_src  text;
  v_from text;
  v_to   text;
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$      from public.work_items w
$o01$];
  c_new text[] := array[
$n01$        -- SB-908: a Jason ruling recorded by public.record_test_case_ruling after p_since is a human touch
        or exists (
             select 1
               from public.governance_audit g
              where g.work_item_id = w.id
                and g.decided_by = 'Jason Paulsen'
                and g.created_at > p_since
                and g.notes like '%kind: test_case_ruling |%')
      from public.work_items w
$n01$];
  c_cnt integer[] := array[1];
begin
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_human_touched(uuid,timestamp with time zone)');
  v_from := pg_catalog.md5(v_src);
  v_to := case v_from when 'cf616285154382cbb1211aefd3084a30' then '779e100df41794b98d7299778841742b' end;
  if v_to is null then
    raise exception 'SB-908: public.phb_human_touched(uuid,timestamp with time zone) is %, not one of the known starting bodies (cf616285 -> 779e100d). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_src) - pg_catalog.length(pg_catalog.replace(v_src, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> c_cnt[i] then
      raise exception 'SB-908: edit % of public.phb_human_touched(uuid,timestamp with time zone) matches % times, expected %. Nothing was applied.', i, v_n, c_cnt[i];
    end if;
    v_src := pg_catalog.replace(v_src, c_old[i], c_new[i]);
  end loop;
  if pg_catalog.md5(v_src) is distinct from v_to then
    raise exception 'SB-908: rebuilt public.phb_human_touched(uuid,timestamp with time zone) is %, expected % (from %). Nothing was applied.', pg_catalog.md5(v_src), v_to, v_from;
  end if;
  perform pg_catalog.set_config('sb908.pht_from', v_from, true);
  perform pg_catalog.set_config('sb908.pht_to', v_to, true);
  execute $hdr$create or replace function public.phb_human_touched(p_work_item_id uuid, p_since timestamp with time zone)
 returns boolean
 language sql
 stable
 set search_path to 'public'$hdr$ || ' as ' || pg_catalog.quote_literal(v_src);
end
$sb908_pht$;

-- pe_governance_drift_checks: counted edit on production's bcd9c1a1 or TEST's 472cc32c, result md5 asserted
do $sb908_hold$
declare
  v_src  text;
  v_from text;
  v_to   text;
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$      -- SB-841 (Q5): the two ADR-SB-016 D1 decision points
$o01$];
  c_new text[] := array[
$n01$      -- SB-908: the NEEDS_HUMAN_PERSISTED human-touch rule (a Jason ruling after the report is a touch)
      ('public.phb_human_touched(uuid,timestamp with time zone)', '779e100df41794b98d7299778841742b'),
      -- SB-841 (Q5): the two ADR-SB-016 D1 decision points
$n01$];
  c_cnt integer[] := array[1];
begin
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)');
  v_from := pg_catalog.md5(v_src);
  v_to := case v_from when 'bcd9c1a1ea41f9b7a133873155d384b0' then 'ade014798f275f389eb6d53204c71b1f' when '472cc32cac7faee567a177136112042c' then 'c94e429105502a2719266a6e37823acd' end;
  if v_to is null then
    raise exception 'SB-908: public.pe_governance_drift_checks(jsonb,uuid) is %, not one of the known starting bodies (bcd9c1a1 -> ade01479 or 472cc32c -> c94e4291). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_src) - pg_catalog.length(pg_catalog.replace(v_src, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> c_cnt[i] then
      raise exception 'SB-908: edit % of public.pe_governance_drift_checks(jsonb,uuid) matches % times, expected %. Nothing was applied.', i, v_n, c_cnt[i];
    end if;
    v_src := pg_catalog.replace(v_src, c_old[i], c_new[i]);
  end loop;
  if pg_catalog.md5(v_src) is distinct from v_to then
    raise exception 'SB-908: rebuilt public.pe_governance_drift_checks(jsonb,uuid) is %, expected % (from %). Nothing was applied.', pg_catalog.md5(v_src), v_to, v_from;
  end if;
  perform pg_catalog.set_config('sb908.hold_from', v_from, true);
  perform pg_catalog.set_config('sb908.hold_to', v_to, true);
  execute $hdr$create or replace function public.pe_governance_drift_checks(p_sweep_prompts jsonb default null::jsonb, p_user_id uuid default '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid)
 returns table(check_code text, check_name text, subject text, is_violation boolean, severity text, detail text)
 language plpgsql
 stable
 set search_path to 'public'$hdr$ || ' as ' || pg_catalog.quote_literal(v_src);
end
$sb908_hold$;

-- the H15 holder pin row naming this transaction's override token (SB-877 R1, GR-1 rule E); md5 = the asserted result above
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 3, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 ' || pg_catalog.current_setting('sb908.hold_to')
       || ' | sb908_ruling_human_touch: phb_human_touched joins H15 at its SB-908 body (holder ' || pg_catalog.left(pg_catalog.current_setting('sb908.hold_from'), 8) || ' -> '
       || pg_catalog.left(pg_catalog.current_setting('sb908.hold_to'), 8) || '; phb_human_touched '
       || pg_catalog.left(pg_catalog.current_setting('sb908.pht_from'), 8) || ' -> ' || pg_catalog.left(pg_catalog.current_setting('sb908.pht_to'), 8)
       || ') | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build of approved SB-908 (Jason W4 2026-12-11 21:33 ET, L3, governance_audit a88c6749; Jason 2026-12-13 12:23 ET)' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current();

do $postcheck$
declare
  v_bad text[] := '{}';
  v_tok text := pg_catalog.current_setting('supabrain.ddl_override');
  v_exp text;
  v_src text;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from pg_catalog.current_setting('sb908.hold_to') then v_bad := v_bad || 'pe_governance_drift_checks md5'::text; end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_human_touched(uuid,timestamp with time zone)')) is distinct from pg_catalog.current_setting('sb908.pht_to') then v_bad := v_bad || 'phb_human_touched md5'::text; end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || p.prolang::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from pg_catalog.current_setting('sb908.props_h') then
    v_bad := v_bad || 'attributes, ACL, owner, arguments or result of the holder changed'::text;
  end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || p.prolang::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_human_touched(uuid,timestamp with time zone)')) is distinct from pg_catalog.current_setting('sb908.props_t') then
    v_bad := v_bad || 'attributes, ACL, owner, arguments, result or language of phb_human_touched changed'::text;
  end if;
  if not exists (select 1 from public.governance_audit a where a.notes like 'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 '
                   || pg_catalog.current_setting('sb908.hold_to') || ' |%| override token ' || v_tok || ' |%') then
    v_bad := v_bad || 'holder pin row'::text;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t where t.id::text = v_tok and t.txid = pg_catalog.txid_current() and t.used_count >= 1) then
    v_bad := v_bad || 'the armed override was not used'::text;
  end if;
  v_exp := pg_catalog.regexp_replace(pg_catalog.current_setting('sb908.h15pass'), '^pass: ([0-9]+) functions',
             'pass: ' || ((pg_catalog.substring(pg_catalog.current_setting('sb908.h15pass'), '^pass: ([0-9]+) functions'))::integer + 1) || ' functions');
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0 or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) is distinct from v_exp then
    v_bad := v_bad || ('H15 is not the expected pass row ' || v_exp || ' (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) || ' violations; ' || coalesce((select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), 'no pass row') || ')');
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code <> 'H15') is distinct from pg_catalog.current_setting('sb908.other') then
    v_bad := v_bad || 'drift rows other than H15 changed'::text;
  end if;
  -- AC3: the new body minus the SB-908 branch is the starting body
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_human_touched(uuid,timestamp with time zone)');
  if pg_catalog.md5(pg_catalog.replace(v_src, $br$        -- SB-908: a Jason ruling recorded by public.record_test_case_ruling after p_since is a human touch
        or exists (
             select 1
               from public.governance_audit g
              where g.work_item_id = w.id
                and g.decided_by = 'Jason Paulsen'
                and g.created_at > p_since
                and g.notes like '%kind: test_case_ruling |%')
$br$, '')) is distinct from 'cf616285154382cbb1211aefd3084a30' then
    v_bad := v_bad || 'phb_human_touched minus the SB-908 branch is not cf616285'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-908 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-908 build record: phb_human_touched % -> %, holder % -> %', pg_catalog.current_setting('sb908.pht_from'),
    pg_catalog.current_setting('sb908.pht_to'), pg_catalog.current_setting('sb908.hold_from'), pg_catalog.current_setting('sb908.hold_to');
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-908 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-908';
  c_wi       constant uuid := '3f0aa357-60d4-43b7-83a8-970b7ab67058';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl:function):public\.(pe_governance_drift_checks|phb_human_touched)\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'ea2dca0923c2bec1d2bd2b3e504abaf2';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-908', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
