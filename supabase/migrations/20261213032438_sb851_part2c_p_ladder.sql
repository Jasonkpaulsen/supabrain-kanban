-- ============================================================================
-- SB-851 migration_PROD.sql: sb851_part2c_p_ladder, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-11.
-- SB-851 part 2c (L4) + SB-798 school-monitor exemption: pe_governance_drift_checks production d4c9eb2b -> bcd9c1a1 / TEST 538e2647 -> 472cc32c; retired rows out of P, P high after N = 14 days on an enabled row, school-monitor exempt from the prompt-mirror drift scope; H15 holder re-pinned.
-- Design: sprint_l3/SB-851/part2c-spec-2026-12-11.md 233f202d (System Architect 58a8ccf9), reference edits part2c_holder_edits_ref.py f4342b4f (CTE renamed scope_exemption for the lint); SB-798 exemption spec; Jason 12:40 ET O2 (5c6f2785 line 7), 20:20 ET S5 (c8a06ce6 line 8). Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb851_part2c_p_ladder with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-851', true);

-- ARM (basis arm): Jason's own words on SB-851 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('ad3c3f17-fa00-40d9-8dd2-54147343e433'::uuid,
  nullif($w$W8 yes. I approve the SB-851 part 2c and SB-798 school-monitor exemption production apply: migration_PROD.sql md5 c4a44c42, pe_governance_drift_checks d4c9eb2b to bcd9c1a1 with N = 14, retired rows out of P and school-monitor exempt from the prompt-mirror drift scope, H15 holder re-pinned at L4 in my name in the same transaction; on apply lce-image-fulfiller's P goes high, license-sentinel-daily gets one info P row and the drift summary max_severity goes from medium to high; if a drift check goes wrong, roll back with rollback_PROD.sql md5 97103057, which restores d4c9eb2b. Apply tonight after 22:20 ET, after confirming SB-898 is closed and the TEST ledger rows are mirrored to production.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-12T21:56:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-851: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from 'ad3c3f17-fa00-40d9-8dd2-54147343e433'::uuid then
    raise exception 'SB-851: migration_PROD.sql: the override is not armed on SB-851. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-851: migration_PROD.sql: SB-851 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-851', 'd4c9eb2b', 'bcd9c1a1']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-851: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-851', 'd4c9eb2b', 'bcd9c1a1'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-851: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = 'ad3c3f17-fa00-40d9-8dd2-54147343e433'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-851: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-851: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-851: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-851: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '64c10176b9c8110d7db8c3096ad24947'
     and l.migration_name ~ '^sb851_part2c_p_ladder(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-851): no TEST migration with stored md5 64c10176 named like ^sb851_part2c_p_ladder(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb851_part2c_p_ladder_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-851): TEST was rolled back after % (%); re-apply on TEST (sb851_part2c_p_ladder_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-851): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb851_part2c_p_ladder (SB-851 part 2c + SB-798 school-monitor exemption; spec 233f202d, reference edits f4342b4f E0-E5,
-- CTE named scope_exemption for the template lint). One transaction: pe_governance_drift_checks production
-- d4c9eb2b -> bcd9c1a1 or TEST 538e2647 -> 472cc32c (only these two starting bodies); H15 holder
-- re-pinned in this transaction. P: rows retired by a valid past meta.retired_at leave P (one info P row each); an enabled
-- row registered more than 14 days ago is high (N = 14). school-monitor leaves the prompt-mirror drift scope (one SCOPE
-- info row). No other object, no registry or prompt write, no DROP. Guarded (pe_): armed above.
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-851 2c preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0' then
    v_bad := v_bad || ('guard stack is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')), 'absent') || ' / ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')), 'absent') || ', expected 3faabe36 / a317ad60');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') <> all (array['d4c9eb2bd4421a6121de23e215cbdde2', '538e2647a15e4b011f676a5e2d6c28d1']) then
    v_bad := v_bad || ('pe_governance_drift_checks is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') || ', not a known starting body');
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0 or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) is null or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) not like 'pass: % functions and % triggers match the pins (sb801_h15_pins_and_append_only_audit 2026-11-07)' then
    v_bad := v_bad || ('H15 is not one pass row (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) || ' violations)');
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-851 2c preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sb851.props', (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), true);
  perform pg_catalog.set_config('sb851.other', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code not in ('H15', 'P', 'SCOPE') and d.subject is distinct from 'school-monitor'), true);
  perform pg_catalog.set_config('sb851.scope_rest', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'SCOPE' and d.subject is distinct from 'school-monitor'), true);
  perform pg_catalog.set_config('sb851.pviol', (select coalesce(pg_catalog.string_agg(d.subject, ',' order by d.subject), '') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'P' and d.is_violation), true);
  perform pg_catalog.set_config('sb851.h15pass', (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), true);
end
$preflight$;

-- pe_governance_drift_checks: counted edits on production's d4c9eb2b or TEST's 538e2647, result md5 asserted
do $sb851_hold$
declare
  v_src  text;
  v_from text;
  v_to   text;
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$    select r.job, r.host, r.enabled, r.trigger_id, r.updated_at, r.max_gap_hours, coalesce(r.meta, '{}'::jsonb) as meta,
$o01$,
$o02$  -- SB-740 dynamic scope (ADR-SB-012 §10 M-4, SB-768): host cloud or mac, a trigger_id, enabled or not.
  reg as ($o02$,
$o03$    where g.host in ('cloud', 'mac') and nullif(btrim(g.trigger_id), '') is not null),$o03$,
$o04$    select 'P', 'Sweep prompt available to the check', s.job, true, 'medium',
$o04$,
$o05$    from sweeps s where s.prompt is null
    union all
    select 'S', 'Sweep prompt mirror is fresh', st.job, false, 'warning',$o05$,
$o06$    from reg g join sweeps s on s.job = g.job
    -- H1
$o06$];
  c_new text[] := array[
$n01$    select r.job, r.host, r.enabled, r.trigger_id, r.updated_at, r.created_at, r.max_gap_hours, coalesce(r.meta, '{}'::jsonb) as meta,
$n01$,
$n02$  -- SB-798 / SB-851 2c (Jason Paulsen 2026-12-11 11:38 ET, C2): "school-monitor is exempt from the prompt-mirror drift scope;
  -- its family data about minors stays out of the registry." A job listed here leaves the SB-740 scope (P, S, C-E and the
  -- SCOPE inventory) and is reported once as an info row. Changing this list is a holder edit (H15 re-pin, Jason's words).
  scope_exemption as (
    select x.job, x.basis from (values
      ('school-monitor'::text, 'Jason Paulsen 2026-12-11 11:38 ET (C2, SB-798): family data about minors stays out of the registry'::text)
    ) as x (job, basis)),
  -- SB-740 dynamic scope (ADR-SB-012 §10 M-4, SB-768): host cloud or mac, a trigger_id, enabled or not.
  reg as ($n02$,
$n03$    where g.host in ('cloud', 'mac') and nullif(btrim(g.trigger_id), '') is not null
      and not exists (select 1 from scope_exemption x where x.job = g.job)),$n03$,
$n04$    -- SB-851 2c (L4; N = 14 days, Jason 2026-12-11 08:11 ET line 6 and 11:38 ET C12): a row retired by meta.retired_at (a valid
    -- timestamp, not in the future; the SB-882 predicate) is out of P; an enabled row created more than 14 days ago is high.
    select 'P', 'Sweep prompt available to the check', s.job, true,
      case when exists (select 1 from reg_all g where g.job = s.job and g.enabled and g.created_at < now() - interval '14 days')
           then 'high' else 'medium' end,
$n04$,
$n05$        || case when exists (select 1 from reg_all g where g.job = s.job and g.enabled and g.created_at < now() - interval '14 days')
                then ' Open on an enabled row registered more than 14 days ago: severity high (SB-851 2c, N = 14).' else '' end
    from sweeps s where s.prompt is null
      and not exists (select 1 from reg_all g
                       where g.job = s.job
                         and case when pg_catalog.pg_input_is_valid(g.meta->>'retired_at', 'timestamptz')
                                  then (g.meta->>'retired_at')::timestamptz <= now() else false end)
    union all
    select 'P', 'Sweep prompt available to the check', s.job, false, 'info',
      'retired ' || (g.meta->>'retired_at') || ': out of P (SB-851 2c); no mirror needed. Scope: ' || s.scope_label || '.'
    from sweeps s join reg_all g on g.job = s.job
    where s.prompt is null
      and case when pg_catalog.pg_input_is_valid(g.meta->>'retired_at', 'timestamptz')
               then (g.meta->>'retired_at')::timestamptz <= now() else false end
    union all
    select 'S', 'Sweep prompt mirror is fresh', st.job, false, 'warning',$n05$,
$n06$    from reg g join sweeps s on s.job = g.job
    union all
    select 'SCOPE', 'Drift scope: registry rows with host cloud or mac and a trigger_id, enabled or not', x.job, false, 'info',
      'exempt from the prompt-mirror drift scope (P, S, C-E not run): ' || x.basis
    from scope_exemption x where exists (select 1 from reg_all g where g.job = x.job)
    -- H1
$n06$];
  c_cnt integer[] := array[1, 1, 1, 1, 1, 1];
begin
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)');
  v_from := pg_catalog.md5(v_src);
  v_to := case v_from when 'd4c9eb2bd4421a6121de23e215cbdde2' then 'bcd9c1a1ea41f9b7a133873155d384b0' when '538e2647a15e4b011f676a5e2d6c28d1' then '472cc32cac7faee567a177136112042c' end;
  if v_to is null then
    raise exception 'SB-851 2c: public.pe_governance_drift_checks(jsonb,uuid) is %, not one of the known starting bodies (d4c9eb2b -> bcd9c1a1 or 538e2647 -> 472cc32c). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_src) - pg_catalog.length(pg_catalog.replace(v_src, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> c_cnt[i] then
      raise exception 'SB-851 2c: edit % of public.pe_governance_drift_checks(jsonb,uuid) matches % times, expected %. Nothing was applied.', i, v_n, c_cnt[i];
    end if;
    v_src := pg_catalog.replace(v_src, c_old[i], c_new[i]);
  end loop;
  if pg_catalog.md5(v_src) is distinct from v_to then
    raise exception 'SB-851 2c: rebuilt public.pe_governance_drift_checks(jsonb,uuid) is %, expected % (from %). Nothing was applied.', pg_catalog.md5(v_src), v_to, v_from;
  end if;
  perform pg_catalog.set_config('sb851.hold_from', v_from, true);
  perform pg_catalog.set_config('sb851.hold_to', v_to, true);
  execute $hdr$create or replace function public.pe_governance_drift_checks(p_sweep_prompts jsonb default null::jsonb, p_user_id uuid default '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid)
 returns table(check_code text, check_name text, subject text, is_violation boolean, severity text, detail text)
 language plpgsql
 stable
 set search_path to 'public'$hdr$ || ' as ' || pg_catalog.quote_literal(v_src);
end
$sb851_hold$;

-- the H15 holder pin row naming this transaction's override token (SB-877 R1, GR-1 rule E); md5 = the asserted result above
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 3 else 4 end, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 ' || pg_catalog.current_setting('sb851.hold_to')
       || ' | sb851_part2c_p_ladder: P retired-out, N = 14 high, school-monitor exempt (holder ' || pg_catalog.left(pg_catalog.current_setting('sb851.hold_from'), 8) || ' -> '
       || pg_catalog.left(pg_catalog.current_setting('sb851.hold_to'), 8) || ') | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build of approved SB-851 part 2c (Jason 2026-12-11 12:40 ET O2, L4; spec 233f202d)' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current();

do $postcheck$
declare
  v_bad text[] := '{}';
  v_tok text := pg_catalog.current_setting('supabrain.ddl_override');
  v_exp text;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from pg_catalog.current_setting('sb851.hold_to') then v_bad := v_bad || 'pe_governance_drift_checks md5'::text; end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from pg_catalog.current_setting('sb851.props') then
    v_bad := v_bad || 'attributes, ACL, owner, arguments or result of the holder changed'::text;
  end if;
  if not exists (select 1 from public.governance_audit a where a.notes like 'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 '
                   || pg_catalog.current_setting('sb851.hold_to') || ' |%| override token ' || v_tok || ' |%') then
    v_bad := v_bad || 'holder pin row'::text;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t where t.id::text = v_tok and t.txid = pg_catalog.txid_current() and t.used_count >= 1) then
    v_bad := v_bad || 'the armed override was not used'::text;
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0 or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) is distinct from pg_catalog.current_setting('sb851.h15pass') then
    v_bad := v_bad || ('H15 is not the same pass row (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) || ' violations; ' || coalesce((select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), 'no pass row') || ')');
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code not in ('H15', 'P', 'SCOPE') and d.subject is distinct from 'school-monitor') is distinct from pg_catalog.current_setting('sb851.other') then
    v_bad := v_bad || 'drift rows other than H15, P, SCOPE and school-monitor changed'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'SCOPE' and d.subject is distinct from 'school-monitor') is distinct from pg_catalog.current_setting('sb851.scope_rest') then
    v_bad := v_bad || 'SCOPE rows of jobs other than school-monitor changed'::text;
  end if;
  -- AC 1/5: the P violations are the starting set minus school-monitor and minus rows retired by a valid past retired_at
  select coalesce(pg_catalog.string_agg(x, ',' order by x), '') into v_exp
    from pg_catalog.unnest(pg_catalog.string_to_array(nullif(pg_catalog.current_setting('sb851.pviol'), ''), ',')) as x
   where x <> 'school-monitor' and x not in (select g.job from public.scheduled_job_registry g where case when pg_catalog.pg_input_is_valid(g.meta->>'retired_at', 'timestamptz') then (g.meta->>'retired_at')::timestamptz <= now() else false end);
  if (select coalesce(pg_catalog.string_agg(d.subject, ',' order by d.subject), '') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'P' and d.is_violation) is distinct from v_exp then
    v_bad := v_bad || ('P violations are [' || (select coalesce(pg_catalog.string_agg(d.subject, ',' order by d.subject), '') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'P' and d.is_violation) || '], expected [' || v_exp || ']');
  end if;
  -- AC 1: one info P row per retired row that was a P violation
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'P' and not d.is_violation and d.severity = 'info' and d.detail like 'retired %: out of P (SB-851 2c)%')
     is distinct from (select count(*) from pg_catalog.unnest(pg_catalog.string_to_array(nullif(pg_catalog.current_setting('sb851.pviol'), ''), ',')) as x
                        where x <> 'school-monitor' and x in (select g.job from public.scheduled_job_registry g where case when pg_catalog.pg_input_is_valid(g.meta->>'retired_at', 'timestamptz') then (g.meta->>'retired_at')::timestamptz <= now() else false end)) then
    v_bad := v_bad || 'retired info P rows'::text;
  end if;
  -- AC 3/4: severity high exactly on enabled rows registered more than 14 days ago
  if exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d join public.scheduled_job_registry g on g.job = d.subject
              where d.check_code = 'P' and d.is_violation
                and d.severity is distinct from case when g.enabled and g.created_at < now() - interval '14 days' then 'high' else 'medium' end) then
    v_bad := v_bad || 'P severity ladder'::text;
  end if;
  -- AC 5: school-monitor has exactly one row, the SCOPE exemption (when its registry row exists)
  if exists (select 1 from public.scheduled_job_registry g where g.job = 'school-monitor')
     and (select pg_catalog.string_agg(d.check_code || '|' || d.is_violation::text || '|' || d.severity, ',') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.subject = 'school-monitor')
         is distinct from 'SCOPE|false|info' then
    v_bad := v_bad || 'school-monitor rows'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-851 2c post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-851 2c build record: holder % -> %, P violations [%]', pg_catalog.current_setting('sb851.hold_from'),
    pg_catalog.current_setting('sb851.hold_to'), (select coalesce(pg_catalog.string_agg(d.subject, ',' order by d.subject), '') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'P' and d.is_violation);
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-851 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-851';
  c_wi       constant uuid := 'ad3c3f17-fa00-40d9-8dd2-54147343e433';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl:function):public\.pe_governance_drift_checks\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'c4a44c42db931c1834cf5ae0334457b1';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-851/part2c', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
