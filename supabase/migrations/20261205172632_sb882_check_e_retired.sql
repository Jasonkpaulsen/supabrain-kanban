-- ============================================================================
-- SB-882 migration_PROD.sql: sb882_check_e_retired, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-04.
-- Check E skips retired registry rows: pe_governance_drift_checks 722c9093 -> 742483d2 with its H15 holder pin in the same migration.
-- L4 (governance_change by effect: pe_governance_drift_checks is the H15 pin holder; DL-1 point 3 keeps it with Jason).
-- Jason's own words, attended override on SB-882. DL-1 does not cover it: audit_record_binding refuses a PRODUCTION binding
-- above effective L3, so ddl_arm_override refuses the DL-1 text here, and the gate below refuses DL-1 and text close to it.
-- The words must name SB-882, 722c9093 and 742483d2; said_at within 24 hours.
-- As ONE migration named sb882_check_e_retired with apply_migration, attended, between slots (sprint plan: 18:45-18:57 ET).
-- Fill the two bracketed placeholders on the arm line (his exact words and when he said them; the only bracketed tokens).
-- Unfilled, the arm refuses and nothing is written. Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('ff6fd763-9ce5-4440-a87a-ab47d8cf58aa'::uuid,
  nullif($w$B. I approve the SB-882 production apply: migration_PROD.sql md5 7b87934c, pe_governance_drift_checks 722c9093 to 742483d2; if H15 or H17 is red after it, roll back with rollback_PROD.sql md5 5bdea01c.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-05T12:23:00-05:00'::timestamptz);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-882: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it)';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-882: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
end
$envgate$;

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid;
begin
  select t.quote, t.said_at, t.work_item_id into v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-882: migration_PROD.sql: ddl_arm_override is not armed in this transaction';
  end if;
  if v_wi is distinct from 'ff6fd763-9ce5-4440-a87a-ab47d8cf58aa'::uuid then
    raise exception 'SB-882: migration_PROD.sql: the override is not armed on SB-882';
  end if;
  if pg_catalog.md5(v_quote) = 'f5dc18f5f1e55dc85dd50448e802385b'
     or exists (select 1 from (select pg_catalog.lower(pg_catalog.regexp_replace(v_quote, '[^A-Za-z0-9]+', '', 'g')) as x) a,
                              pg_catalog.generate_series(1, pg_catalog.length(a.x) - 39) g (i)
                 where pg_catalog.md5(pg_catalog.substr(a.x, g.i, 40)) in ('7caee2160bedb6bb9814b5e152851008', '5534c2a894570a200c6604c724d9445d', '3ca5a6591f81a95d9ffbc25feff97784', '4fc1f28aecb984852b6b69cd90c2596a', 'd92d3830a8070e154b17f30e547da47e', '8c6920c90e5347938abb36ea2922597f', '3345f0a7730c2ef8ae3d240c0484902e', 'e81a1a7c4b729107cdda979ef026e02e', '711b4f98115ebf9a128b6cc12202a15f', 'fcb70596c162c215bbb71039cab59bd1', '6d7acb586ce0109956dbbb59b70c8ed3', 'f1311fcf31435e7bf5cef9c949c88d1c', 'a8a97401a229b8d483d93a3ef2e2db05', '972947d2346d412b2c547764797d2eac', '20e42e266c0a5b0914f819cb8d65806d', '18620c85274ba05977ab0d82ab0926f7', 'd50c9b1d44c7f61ce945a2cc3b582e6e', '0fb4007809e70ef69e38b6fde9165d67', '69baaea8782bf7ff0c385fcfb6fcd9f6', '49afc3cdb0281999178724d866f8c6c7', 'db9071305432ec53d34f3b0356ebe063', '871479cdbd938eab67658d3144fb77be', 'a8ed59fa348c095f5d63f8fa1b1426da', '7c56fe9c914f680cce6020a8fae44651', '3aed331f499ce18041940a16f76e54a6', '861c5c43309b0f7e361f1f78951f4caf', 'cca0314df6cfab715e29a5c27e131c27', '87e6e2cf61ac247a51e060aa6eea29bd', '8e78856f1042a7a631e6f3581d745d0c', 'e57338c805d1e4e7f95a515f5e269211')) then
    raise exception 'SB-882: migration_PROD.sql: SB-882 is L4 (it changes the H15 pin holder, a governance object); DL-1 point 3 keeps it with Jason, so production needs his own words, not the DL-1 text or text close to it';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-882', '722c9093', '742483d2']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-882: migration_PROD.sql: the armed quote must name SB-882, 722c9093 and 742483d2';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-882: migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
  end if;
end
$quotegate$;

-- SB-868 pre-apply (as SB-874 D2-A v2.4): name the TEST migration this production file mirrors and run
-- public.audit_env_preapply_assert(test_versions, name) before any DDL. The TEST migration is found on the production
-- copy of the TEST ledger by content and name: the newest persisted TEST migration with stored_md5 59b83437d91f0368a172ec5d5b7c8ad5
-- (the md5 of migration_TEST.sql, which has no placeholders) and a name matching ^sb882_check_e_retired(_reapply[0-9]*)?$.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '59b83437d91f0368a172ec5d5b7c8ad5'
     and l.migration_name ~ '^sb882_check_e_retired(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-882): no TEST migration with stored md5 59b83437 named like ^sb882_check_e_retired(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb882_check_e_retired_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-882): TEST was rolled back after % (%); re-apply on TEST (sb882_check_e_retired_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-882): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb882_check_e_retired (SB-882, spec_v1 0aa3324b, approved by Jason on the board 2026-12-03 11:46 ET). Drift check E
-- skips scheduled_job_registry rows retired by meta.retired_at (it parses as timestamptz and is at or before now());
-- an unparseable, empty or null value is not retired (fail safe). One anchor in the holder's e_prompts CTE. Every other
-- check, every H15 pin and H17 are unchanged. pe_governance_drift_checks 722c9093 -> 742483d2, re-pinned in this
-- transaction (SB-877 R1): the H15 holder-pin row names this transaction's override token and is labelled by its basis (R7).
-- Override uses: 1 (CREATE OR REPLACE of the pe_-prefixed holder is a protected name for ddl_guard c9e68054).
set local lock_timeout = '5s';
set local statement_timeout = '300s';

do $pre$
declare v_bad text; v_used integer; v_h15v integer; v_h15p integer; v_h17v integer; v_h17p integer;
begin
  if session_user::text <> 'postgres' or coalesce(pg_catalog.current_setting('application_name', true), '') like 'supabase/dashboard%' then
    raise exception 'SB-882 preflight: needs a postgres session that ddl_guard sees';
  end if;
  select t.used_count into v_used from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found or v_used <> 0 then
    raise exception 'SB-882 preflight: ddl_arm_override is not armed (fresh) in this transaction';
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '722c9093df64074a94590b76db14f4f1' then 'holder_not_722c9093' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from 'c9e68054069c19fe0faaa629237a49fe' then 'ddl_guard_not_c9e68054' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from '0bc14df5a8c4cf965c542edd916f65ed' then 'ddl_arm_override_not_0bc14df5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')) is distinct from '0cc69c5b72ded99e8392f85c179f1b2b' then 'enforce_governance_audit_insert_not_0cc69c5b' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-882 preflight failed: %', v_bad;
  end if;
  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%'),
         count(*) filter (where d.check_code = 'H17' and d.is_violation),
         count(*) filter (where d.check_code = 'H17' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: %')
    into v_h15v, v_h15p, v_h17v, v_h17p
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d;
  if v_h15v <> 0 or v_h15p <> 1 or v_h17v <> 0 or v_h17p <> 1 then
    raise exception 'SB-882 preflight: H15 or H17 is not green (H15 %/% , H17 %/% violations/pass rows)', v_h15v, v_h15p, v_h17v, v_h17p;
  end if;
  -- snapshot for the post-check (same transaction, so now() is the same): every non-E row, E's violation subjects, holder properties
  perform pg_catalog.set_config('sb882.other', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.check_name, '') || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), ''))
      from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code <> 'E'), true);
  perform pg_catalog.set_config('sb882.e_before', (select coalesce(pg_catalog.string_agg(d.subject, ',' order by d.subject), '')
      from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'E' and d.is_violation), true);
  perform pg_catalog.set_config('sb882.props', (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text
      from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure), true);
end
$pre$;

-- the one anchor (spec_v1 section 2), 722c9093 -> 742483d2
do $holder_edit$
declare
  v_def text;
  v_old text := $o$  e_prompts as (
    select sw.job as subject, sw.prompt from sweeps sw where sw.prompt is not null
    union all
$o$;
  v_new text := $n$  e_prompts as (
    select sw.job as subject, sw.prompt from sweeps sw where sw.prompt is not null
      -- SB-882 (SB-747 follow-up): a registry row retired by meta.retired_at (a valid timestamp, not in the future) is out of E.
      and not exists (select 1 from reg_all g
                       where g.job = sw.job
                         and case when pg_catalog.pg_input_is_valid(g.meta->>'retired_at', 'timestamptz')
                                  then (g.meta->>'retired_at')::timestamptz <= now() else false end)
    union all
$n$;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '722c9093df64074a94590b76db14f4f1' then
    raise exception 'SB-882: holder is not 722c9093 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old, ''))) / pg_catalog.length(v_old) <> 1 then
    raise exception 'SB-882: holder anchor not found exactly once';
  end if;
  execute pg_catalog.replace(v_def, v_old, v_new);
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '742483d2165d522cfd5ba78c5d751401' then
    raise exception 'SB-882: holder md5 after the edit is not 742483d2';
  end if;
end
$holder_edit$;

-- the H15 holder pin row naming this transaction's override token (SB-877 R1, GR-1 rule E), labelled by basis (R7)
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 4, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 742483d2165d522cfd5ba78c5d751401 | sb882_check_e_retired: check E skips registry rows retired by meta.retired_at, pe_governance_drift_checks 722c9093 -> 742483d2 | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build of approved SB-882 (governance_audit 4d4ad087)' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current();

-- P1 post-check: holder md5 and properties, override use, H15 32/17, H17, every non-E row unchanged, E rows (and a rolled-back fixture probe)
do $post$
declare
  v_fail text[] := '{}'; v_tok text := pg_catalog.current_setting('supabrain.ddl_override');
  v_h15v integer; v_h15p integer; v_h17v integer; v_h17p integer; v_val text;
  v_e_before text := pg_catalog.current_setting('sb882.e_before');
  v_e_after text; v_epass integer; v_retired text[];
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '742483d2165d522cfd5ba78c5d751401' then
    v_fail := v_fail || 'holder_md5'::text;
  end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text
        from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from pg_catalog.current_setting('sb882.props') then
    v_fail := v_fail || 'holder_properties_changed'::text;
  end if;
  if (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok) < 1
     or (select t.last_used from public.ddl_override_tokens t where t.id::text = v_tok) not like '%pe_governance_drift_checks%' then
    v_fail := v_fail || 'override_use'::text;
  end if;
  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%'),
         count(*) filter (where d.check_code = 'H17' and d.is_violation),
         count(*) filter (where d.check_code = 'H17' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: %'),
         coalesce(pg_catalog.string_agg(d.subject, ',' order by d.subject) filter (where d.check_code = 'E' and d.is_violation), ''),
         count(*) filter (where d.check_code = 'E' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: % sweep prompts checked')
    into v_h15v, v_h15p, v_h17v, v_h17p, v_e_after, v_epass
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d;
  if v_h15v <> 0 or v_h15p <> 1 then
    v_fail := v_fail || ('h15_not_green(' || v_h15v || ' violations, ' || v_h15p || ' pass rows)');
  end if;
  if v_h17v <> 0 or v_h17p <> 1 then
    v_fail := v_fail || ('h17_not_green(' || v_h17v || ' violations, ' || v_h17p || ' pass rows)');
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.check_name, '') || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), ''))
        from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code <> 'E') is distinct from pg_catalog.current_setting('sb882.other') then
    v_fail := v_fail || 'non_e_rows_changed'::text;
  end if;
  select coalesce(pg_catalog.array_agg(r.job), '{}') into v_retired
    from public.scheduled_job_registry r where case when pg_catalog.pg_input_is_valid(r.meta->>'retired_at', 'timestamptz') then (r.meta->>'retired_at')::timestamptz <= pg_catalog.now() else false end;
  -- E after = E before minus the retired registry jobs; no retired job is flagged; the pass row exists iff no violation
  if v_e_after is distinct from (select coalesce(pg_catalog.string_agg(x.s, ',' order by x.s), '')
                                   from pg_catalog.unnest(pg_catalog.string_to_array(nullif(v_e_before, ''), ',')) x (s)
                                  where x.s <> all (v_retired)) then
    v_fail := v_fail || ('e_rows(before ' || v_e_before || ' after ' || v_e_after || ')');
  end if;
  if (v_e_after = '') <> (v_epass = 1) then
    v_fail := v_fail || ('e_pass_row(' || v_epass || ')');
  end if;
  -- fixture probe (spec section 6 cases 1-5 and 7), rolled back: a registry row whose mirror computes WIP without assigned_agent_id
  begin
    insert into public.scheduled_job_registry (job, name, host, trigger_id, schedule, expected_runs_per_day, max_gap_hours, enabled, owner, meta)
    values ('sb882-probe', 'SB-882 post-check probe (rolled back)', 'cloud', 'trig_SB882probe', '0 0 * * *', 1, 25, false, 'Supabase Platform Engineer',
            pg_catalog.jsonb_build_object('retired_at', '2026-12-01T03:34:42Z', 'prompt_mirror', pg_catalog.jsonb_build_object('text', 'SB-882 probe: count WIP per agent')));
    if exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'E' and d.subject = 'sb882-probe') then
      v_fail := v_fail || 'probe_retired_still_flagged'::text;
    end if;
    if exists (select 1 from public.pe_governance_drift_checks(pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object('job', 'sb882-probe', 'prompt', 'SB-882 probe: count WIP per agent')), '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d
                where d.check_code = 'E' and d.subject = 'sb882-probe') then
      v_fail := v_fail || 'probe_retired_flagged_in_supplied_mode'::text;
    end if;
    update public.scheduled_job_registry set meta = meta || pg_catalog.jsonb_build_object('retired_at', '2026-12-01') where job = 'sb882-probe';
    if exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'E' and d.subject = 'sb882-probe') then
      v_fail := v_fail || 'probe_date_only_still_flagged'::text;
    end if;
    foreach v_val in array array['2026-13-45', 'yes', '', 'future'] loop
      update public.scheduled_job_registry
         set meta = meta || pg_catalog.jsonb_build_object('retired_at', case when v_val = 'future' then (pg_catalog.now() + interval '1 day')::text else v_val end)
       where job = 'sb882-probe';
      if not exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'E' and d.subject = 'sb882-probe' and d.is_violation) then
        v_fail := v_fail || ('probe_not_flagged_with_retired_at_' || coalesce(nullif(v_val, ''), 'empty'));
      end if;
    end loop;
    update public.scheduled_job_registry set meta = meta - 'retired_at' where job = 'sb882-probe';
    if not exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'E' and d.subject = 'sb882-probe' and d.is_violation) then
      v_fail := v_fail || 'probe_live_not_flagged'::text;
    end if;
    raise exception using errcode = 'P0001', message = 'sb882-probe-rollback';
  exception when others then
    if sqlerrm <> 'sb882-probe-rollback' then v_fail := v_fail || ('probe_error:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 80)); end if;
  end;
  if exists (select 1 from public.scheduled_job_registry r where r.job = 'sb882-probe') then
    v_fail := v_fail || 'probe_row_left_behind'::text;
  end if;
  if pg_catalog.cardinality(v_fail) > 0 then
    raise exception 'SB-882 post-check failed: %', pg_catalog.array_to_string(v_fail, ', ');
  end if;
  raise notice 'SB-882 build record: pe_governance_drift_checks %, H15 pass 32 functions and 17 triggers, H17 pass, E violations before [%] after [%], retired registry jobs [%], override used %',
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), v_e_before, v_e_after, pg_catalog.array_to_string(v_retired, ','),
    (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok);
end
$post$;
-- ===== END SHARED BODY =====
;
