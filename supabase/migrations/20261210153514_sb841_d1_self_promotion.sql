-- ============================================================================
-- SB-841 migration_PROD.sql: sb841_d1_self_promotion, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-09.
-- ADR-SB-016 D1 heartbeat self-promotion: project_heartbeats.meta, phb_golive_eligible 9ee297e8 (new), project_heartbeats_guard 743a2a5e -> 43aa7245, phb_begin fc1792af -> 6b9d15f5, pe_governance_drift_checks af95ea5b -> 4f1e9217 (SB-841, L3 governance_change, approved by Jason; governance_audit 4d5aebd1).
-- Design: sprint_l3/SB-841/SB-841-spec-2026-12-06.md 92320ee9 (System Architect; Q1-Q7 answered by Jason 2026-12-09 16:26 ET). Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb841_d1_self_promotion with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-841', true);

-- ARM (basis arm): Jason's own words on SB-841 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('c61a9780-d5e8-492f-b3d3-508fcaf2f3e0'::uuid,
  nullif($w$A4. I approve the SB-841 production apply: migration_PROD.sql md5 447877a5, pe_governance_drift_checks af95ea5b to 4f1e9217, phb_begin fc1792af to 6b9d15f5, project_heartbeats_guard 743a2a5e to 43aa7245, new phb_golive_eligible 9ee297e8 and the project_heartbeats meta column, with no heartbeat opted in; if a promotion or a drift check goes wrong, roll back with rollback_PROD.sql md5 d4c96271.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-10T10:19:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-841: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from 'c61a9780-d5e8-492f-b3d3-508fcaf2f3e0'::uuid then
    raise exception 'SB-841: migration_PROD.sql: the override is not armed on SB-841. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-841: migration_PROD.sql: SB-841 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-841', 'af95ea5b', '4f1e9217', '6b9d15f5', '43aa7245', '9ee297e8']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-841: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-841', 'af95ea5b', '4f1e9217', '6b9d15f5', '43aa7245', '9ee297e8'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-841: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = 'c61a9780-d5e8-492f-b3d3-508fcaf2f3e0'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-841: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-841: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-841: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-841: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = 'c648ba4f2f83e23ee16c7b53d4dff8c6'
     and l.migration_name ~ '^sb841_d1_self_promotion(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-841): no TEST migration with stored md5 c648ba4f named like ^sb841_d1_self_promotion(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb841_d1_self_promotion_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-841): TEST was rolled back after % (%); re-apply on TEST (sb841_d1_self_promotion_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-841): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb841_d1_self_promotion (SB-841, ADR-SB-016 D1, spec 92320ee9 section 4; Jason's Q1-Q7 answers 2026-12-09 16:26 ET =
-- every recommendation). One transaction: project_heartbeats.meta; new public.phb_golive_eligible (9ee297e8);
-- project_heartbeats_guard 743a2a5e -> 43aa7245; phb_begin fc1792af -> 6b9d15f5;
-- pe_governance_drift_checks af95ea5b -> 4f1e9217 (H16 new, H2 amended, ph/ph_lane meta, H15 + the two new
-- pins = 34 functions); H15 holder re-pinned in this transaction. No heartbeat is opted in; nothing is promoted.
-- Guarded (^phb_, ^pe_, project_heartbeats): armed above.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
  v_v integer; v_p integer;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-841 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_summary(jsonb,uuid)')) is distinct from '3e46d14b7786082345db06d074d7a790' then
    v_bad := v_bad || 'pe_governance_drift_summary is not 3e46d14b'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0' then
    v_bad := v_bad || 'guard stack is not 891d5409 / a317ad60'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'af95ea5b1afba40f03195cec72e82000' then v_bad := v_bad || ('pe_governance_drift_checks is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent')); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_begin(text,text,text)')) is distinct from 'fc1792afc88d6779b8c18115a5a76722' then v_bad := v_bad || ('phb_begin is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_begin(text,text,text)')), 'absent')); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.project_heartbeats_guard()')) is distinct from '743a2a5e42095ca43941797d0ce42c58' then v_bad := v_bad || ('project_heartbeats_guard is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.project_heartbeats_guard()')), 'absent')); end if;
  -- phb_golive_eligible and project_heartbeats.meta are absent (first apply) or exactly as this package leaves them
  -- (re-apply after the rollback, which keeps both: no DROP)
  if pg_catalog.to_regprocedure('public.phb_golive_eligible(uuid,timestamptz)') is not null and (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_golive_eligible(uuid,timestamptz)')) is distinct from '9ee297e8f5762f25a777134615761326' then
    v_bad := v_bad || ('phb_golive_eligible exists with md5 ' || (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_golive_eligible(uuid,timestamptz)')) || ', not 9ee297e8f5762f25a777134615761326');
  end if;
  if exists (select 1 from pg_catalog.pg_attribute a where a.attrelid = 'public.project_heartbeats'::regclass and a.attname = 'meta' and not a.attisdropped)
     and not exists (select 1 from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'project_heartbeats'
                      and c.column_name = 'meta' and c.data_type = 'jsonb' and c.is_nullable = 'NO' and c.column_default = '''{}''::jsonb') then
    v_bad := v_bad || 'project_heartbeats.meta exists but is not jsonb not null default {}'::text;
  end if;
  if exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H16') then
    v_bad := v_bad || 'H16 is already in use'::text;
  end if;
  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%')
    into v_v, v_p
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d;
  if v_v <> 0 or v_p <> 1 then
    v_bad := v_bad || ('H15 is not pass 32/17 (' || v_v || ' violations, ' || v_p || ' pass rows)');
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-841 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sb841.props', (select pg_catalog.string_agg(p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid), E'\n' order by s.o) from pg_catalog.unnest(array['public.pe_governance_drift_checks(jsonb,uuid)', 'public.phb_begin(text,text,text)', 'public.project_heartbeats_guard()']::regprocedure[]) with ordinality s (f, o) join pg_catalog.pg_proc p on p.oid = s.f), true);
  perform pg_catalog.set_config('sb841.other', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code not in ('H15', 'H16')), true);
end
$preflight$;

-- 1. project_heartbeats.meta (Q7): the D1 opt-in, the evidence and the supervision flag
-- (IF NOT EXISTS: a re-apply after the rollback finds the column and the check the rollback kept)
alter table public.project_heartbeats
  add column if not exists meta jsonb not null default '{}'::jsonb;
do $sb841_meta$
begin
  if not exists (select 1 from pg_catalog.pg_constraint k where k.conrelid = 'public.project_heartbeats'::regclass and k.conname = 'project_heartbeats_meta_object') then
    execute $c$alter table public.project_heartbeats add constraint project_heartbeats_meta_object check (jsonb_typeof(meta) = 'object')$c$;
  end if;
end
$sb841_meta$;

-- 2. phb_golive_eligible (spec 2.3). Execute: postgres (and service_role where the schema default grants it); PUBLIC,
-- anon and authenticated revoked.
create or replace function public.phb_golive_eligible(p_project_heartbeat_id uuid, p_as_of timestamptz default null)
 returns jsonb
 language plpgsql
 stable
 security invoker
 set search_path to ''
as $function$
-- SB-841 (ADR-SB-016 D1, spec 92320ee9 section 2.3). Evidence for a heartbeat's self-promotion dry_run -> live.
-- p_as_of null = live evaluation (c0..c7). p_as_of set = replay for H16: only rows at or before p_as_of are read, and the
-- status precondition (c0) and the drift check (c4) are skipped (drift state cannot be replayed; no recursion into the
-- drift function). Never writes. Failure codes: C0_PRECONDITIONS, C1_CLEAN_SLOTS, C2_GUARDRAIL, C3_WRITES, C4_DRIFT,
-- C5_REPICK, C6_PROFILE, C7_OPT_IN (NOT_FOUND when the heartbeat id is unknown).
declare
  c_n      constant integer := 6 ;
  v_hb     public.project_heartbeats ;
  v_reg    public.scheduled_job_registry ;
  v_replay boolean := p_as_of is not null ;
  v_at     timestamptz := coalesce(p_as_of, pg_catalog.now()) ;
  v_failed text[] := '{}' ;
  v_c0 jsonb ; v_c1 jsonb ; v_c2 jsonb ; v_c3 jsonb ; v_c4 jsonb ; v_c5 jsonb ; v_c6 jsonb ; v_c7 jsonb ;
  v_win    record ;
  v_runs   uuid[] := '{}' ;
  v_keys   text[] := '{}' ;
  v_rows   jsonb := '[]'::jsonb ;
  v_clean  integer := 0 ;
  v_exp    text[] := '{}' ;
  v_slots  text[] ;
  v_n      integer ;
  v_ok     boolean ;
  v_opt    record ;
  v_prev   timestamptz ;
  v_viol   jsonb ;
  v_from   timestamptz ;
  v_to     timestamptz ;
begin
  select * into v_hb from public.project_heartbeats h where h.id = p_project_heartbeat_id ;
  if not found then
    return pg_catalog.jsonb_build_object('version', 'SB-841 v1', 'eligible', false, 'project_heartbeat_id', p_project_heartbeat_id,
                                         'as_of', v_at, 'replay', v_replay, 'n_required', c_n, 'failed', pg_catalog.to_jsonb(array['NOT_FOUND'])) ;
  end if ;
  select * into v_reg from public.scheduled_job_registry j where j.job = v_hb.job ;

  -- c7: Jason's opt-in. The newest audit_record_jason_decision row for this heartbeat's note decides (newest wins; a newer
  -- row with any other decision revokes). In live evaluation meta.d1_authorized_by must also name Jason; a replay reads
  -- only the append-only audit row. One opt-in, one promotion (Q4): after a self-promotion the opt-in must be newer.
  select a.id, a.decided_by, a.decision, a.created_at into v_opt
    from public.governance_audit a
   where a.notes like 'channel: attended chat | recorded_by: JARVIS — Master Orchestrator via audit_record_jason_decision | app: % | said_at: % | note: D1 opt-in | '
                      || v_hb.job || ' | ' || v_hb.id::text || ' | quote: %'
     and a.created_at <= v_at
   order by a.created_at desc, a.id desc
   limit 1 ;
  if pg_catalog.pg_input_is_valid(v_hb.meta #>> '{self_promotion,promoted_at}', 'timestamptz') then
    v_prev := (v_hb.meta #>> '{self_promotion,promoted_at}')::timestamptz ;
  end if ;
  v_ok := v_opt.id is not null and v_opt.decided_by = 'Jason Paulsen' and v_opt.decision = 'approved'
          and (v_replay or v_hb.meta ->> 'd1_authorized_by' is not distinct from 'Jason Paulsen')
          and (v_prev is null or v_prev >= v_at or v_opt.created_at > v_prev) ;
  v_c7 := pg_catalog.jsonb_build_object('pass', v_ok, 'audit_id', v_opt.id, 'decision', v_opt.decision, 'decided_by', v_opt.decided_by,
                                        'audit_at', v_opt.created_at, 'meta_authorized_by', v_hb.meta ->> 'd1_authorized_by',
                                        'previous_promotion_at', v_prev) ;
  if not v_ok then v_failed := v_failed || 'C7_OPT_IN'::text ; end if ;

  -- c6: profile approved by Jason (H8 and trigger rule)
  v_ok := v_hb.approved_profile_md5 is not distinct from pg_catalog.md5(v_hb.profile::text)
          and v_hb.profile_approved_by is not distinct from 'Jason Paulsen' and v_hb.profile_approved_at is not null ;
  v_c6 := pg_catalog.jsonb_build_object('pass', v_ok, 'approved_profile_md5', v_hb.approved_profile_md5,
                                        'profile_approved_by', v_hb.profile_approved_by, 'profile_approved_at', v_hb.profile_approved_at) ;
  if not v_ok then v_failed := v_failed || 'C6_PROFILE'::text ; end if ;

  -- c0: preconditions (live evaluation only)
  if v_replay then
    v_c0 := pg_catalog.jsonb_build_object('pass', null, 'skipped', 'replay') ;
  else
    v_ok := v_hb.status = 'dry_run' and pg_catalog.lower(coalesce(v_hb.profile ->> 'class', '')) <> 'dormant'
            and v_hb.mac_job is null and v_reg.job is not null and coalesce(v_reg.enabled, false) ;
    v_c0 := pg_catalog.jsonb_build_object('pass', v_ok, 'detail', pg_catalog.jsonb_build_object(
              'status', v_hb.status, 'class', v_hb.profile ->> 'class', 'mac_job', v_hb.mac_job,
              'registry_row', v_reg.job is not null, 'registry_enabled', v_reg.enabled)) ;
    if not v_ok then v_failed := v_failed || 'C0_PRECONDITIONS'::text ; end if ;
  end if ;

  -- c1: the 6 newest journal rows at or before as_of are clean, and their slots are the 6 most recent scheduled slots
  for v_win in
    select j.run_id, j.slot_key, j.mode, j.outcome, j.created_at, r.status as run_status, r.started_at,
           exists (select 1 from public.scheduled_slot_claims c where c.job = v_hb.job and c.slot_key = j.slot_key and c.run_id = j.run_id) as claimed
      from public.project_heartbeat_journal j
      left join public.agent_runs r on r.id = j.run_id
     where j.project_heartbeat_id = v_hb.id and j.created_at <= v_at
     order by j.created_at desc, j.id desc
     limit c_n
  loop
    v_runs := v_runs || v_win.run_id ;
    v_keys := v_keys || v_win.slot_key ;
    v_from := least(coalesce(v_from, v_win.created_at), v_win.created_at) ;
    v_to := greatest(coalesce(v_to, v_win.created_at), v_win.created_at) ;
    v_ok := v_win.mode = 'dry_run' and v_win.outcome in ('OK', 'IDLE') and v_win.run_status = 'completed' and v_win.claimed
            and v_hb.profile_approved_at is not null and v_win.started_at > v_hb.profile_approved_at ;
    if v_ok then v_clean := v_clean + 1 ; end if ;
    v_rows := v_rows || pg_catalog.jsonb_build_object('run_id', v_win.run_id, 'slot_key', v_win.slot_key, 'mode', v_win.mode,
                                                      'outcome', v_win.outcome, 'run_status', v_win.run_status, 'claimed', v_win.claimed,
                                                      'clean', v_ok) ;
  end loop ;
  -- Expected slots: the most recent scheduled slots at or before as_of (registry slots in registry tz). The newest one is
  -- skipped when it has no journal row at or before as_of: it is the slot being run (the evaluating run never counts
  -- itself) or not run yet.
  if v_reg.job is not null then
    v_slots := public.phb_job_slots(v_reg.meta, v_reg.schedule) ;
    select coalesce(pg_catalog.array_agg(x.k order by x.ts desc), '{}') into v_exp
      from (select pg_catalog.to_char(d.d + s.s::time, 'YYYY-MM-DD"T"HH24:MI') as k, d.d + s.s::time as ts
              from pg_catalog.unnest(coalesce(v_slots, '{}'::text[])) as s (s),
                   pg_catalog.generate_series(0, 40) as g (i),
                   lateral (select ((v_at at time zone v_reg.tz)::date - g.i) as d) d
             where d.d + s.s::time <= (v_at at time zone v_reg.tz)
             order by 2 desc
             limit c_n + 1) x ;
    if pg_catalog.cardinality(v_exp) > 0
       and not exists (select 1 from public.project_heartbeat_journal j
                        where j.project_heartbeat_id = v_hb.id and j.slot_key = v_exp[1] and j.created_at <= v_at) then
      v_exp := v_exp[2:] ;
    end if ;
    v_exp := v_exp[1:c_n] ;
  end if ;
  v_n := pg_catalog.cardinality(v_runs) ;
  v_ok := v_n = c_n and v_clean = c_n and v_keys = v_exp ;
  v_c1 := pg_catalog.jsonb_build_object('pass', v_ok, 'clean', v_clean, 'rows', v_n, 'expected_slot_keys', pg_catalog.to_jsonb(v_exp),
                                        'slots_match', v_keys = v_exp, 'detail', v_rows) ;
  if not v_ok then v_failed := v_failed || 'C1_CLEAN_SLOTS'::text ; end if ;

  -- c2: zero guardrail refusals in the window (REFUSED / DRY_RUN rows are expected in a dry run and do not count)
  select pg_catalog.count(*) into v_n from public.phb_run_ticket_log l
   where l.run_id = any (v_runs) and l.reason_code in ('HUMAN_APPROVAL_PATH', 'GOVERNANCE_RULE') and l.at <= v_at ;
  v_c2 := pg_catalog.jsonb_build_object('pass', v_n = 0, 'count', v_n) ;
  if v_n <> 0 then v_failed := v_failed || 'C2_GUARDRAIL'::text ; end if ;

  -- c5: no re-pick loop (a ticket dropped NEEDS_HUMAN in two or more window runs)
  select coalesce(pg_catalog.jsonb_agg(x.work_item_id), '[]'::jsonb) into v_viol
    from (select l.work_item_id from public.phb_run_ticket_log l
           where l.run_id = any (v_runs) and l.outcome = 'DROPPED' and l.reason_code = 'NEEDS_HUMAN' and l.at <= v_at
           group by l.work_item_id having pg_catalog.count(distinct l.run_id) >= 2) x ;
  v_c5 := pg_catalog.jsonb_build_object('pass', pg_catalog.jsonb_array_length(v_viol) = 0, 'tickets', v_viol) ;
  if pg_catalog.jsonb_array_length(v_viol) <> 0 then v_failed := v_failed || 'C5_REPICK'::text ; end if ;

  -- c3: zero writes outside the allowed set (heartbeat v3 section 9 step 3, time-window method, fails closed; Q1)
  select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('run_id', x.run_id, 'table', x.tbl, 'id', x.id)), '[]'::jsonb) into v_viol
    from (select r.id as run_id, 'work_items' as tbl, w.id
            from public.agent_runs r
            join public.work_items w on w.updated_at between r.started_at and coalesce(r.finished_at, v_at)
           where r.id = any (v_runs)
             and w.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)
          union all
          select r.id, 'work_item_comments', m.id
            from public.agent_runs r
            join public.work_item_comments m on (m.created_at between r.started_at and coalesce(r.finished_at, v_at)
                                                 or m.updated_at between r.started_at and coalesce(r.finished_at, v_at))
            join public.work_items w on w.id = m.work_item_id
           where r.id = any (v_runs)
             and w.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)
          union all
          select r.id, 'test_cases', t.id
            from public.agent_runs r
            join public.test_cases t on t.updated_at between r.started_at and coalesce(r.finished_at, v_at)
            join public.work_items w on w.id = t.work_item_id
           where r.id = any (v_runs)
             and w.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)
          union all
          select r.id, 'test_runs', t.id
            from public.agent_runs r
            join public.test_runs t on t.created_at between r.started_at and coalesce(r.finished_at, v_at)
            join public.work_items w on w.id = t.work_item_id
           where r.id = any (v_runs)
             and w.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)) x ;
  v_c3 := pg_catalog.jsonb_build_object('pass', pg_catalog.jsonb_array_length(v_viol) = 0, 'rows', v_viol) ;
  if pg_catalog.jsonb_array_length(v_viol) <> 0 then v_failed := v_failed || 'C3_WRITES'::text ; end if ;

  -- c4: H1, H4, H6, H8, H15 clean (live evaluation only, and only when everything else passed)
  if v_replay then
    v_c4 := pg_catalog.jsonb_build_object('pass', null, 'skipped', 'replay') ;
  elsif pg_catalog.cardinality(v_failed) > 0 then
    v_c4 := pg_catalog.jsonb_build_object('pass', null, 'skipped', 'an earlier condition failed') ;
  else
    select pg_catalog.jsonb_build_object(
             'H1', pg_catalog.count(*) filter (where d.check_code = 'H1'), 'H4', pg_catalog.count(*) filter (where d.check_code = 'H4'),
             'H6', pg_catalog.count(*) filter (where d.check_code = 'H6'), 'H8', pg_catalog.count(*) filter (where d.check_code = 'H8'),
             'H15', pg_catalog.count(*) filter (where d.check_code = 'H15'))
      into v_viol
      from public.pe_governance_drift_checks(null, v_hb.user_id) d
     where d.is_violation
       and (d.check_code in ('H6', 'H15')
            or (d.check_code in ('H1', 'H4', 'H8') and d.subject in (v_hb.job, v_hb.project_key || ' state'))) ;
    v_ok := (v_viol ->> 'H1')::int + (v_viol ->> 'H4')::int + (v_viol ->> 'H6')::int + (v_viol ->> 'H8')::int + (v_viol ->> 'H15')::int = 0 ;
    v_c4 := pg_catalog.jsonb_build_object('pass', v_ok, 'violations', v_viol) ;
    if not v_ok then v_failed := v_failed || 'C4_DRIFT'::text ; end if ;
  end if ;

  return pg_catalog.jsonb_build_object(
    'version', 'SB-841 v1',
    'eligible', pg_catalog.cardinality(v_failed) = 0,
    'project_heartbeat_id', v_hb.id, 'job', v_hb.job, 'project_key', v_hb.project_key,
    'as_of', v_at, 'replay', v_replay, 'n_required', c_n,
    'failed', pg_catalog.to_jsonb(v_failed),
    'window', pg_catalog.jsonb_build_object('run_ids', pg_catalog.to_jsonb(v_runs), 'slot_keys', pg_catalog.to_jsonb(v_keys),
                                            'from', v_from, 'to', v_to),
    'conditions', pg_catalog.jsonb_build_object('c0_preconditions', v_c0, 'c1_clean_slots', v_c1, 'c2_guardrail', v_c2,
                                                'c3_writes', v_c3, 'c4_drift', v_c4, 'c5_repick', v_c5, 'c6_profile', v_c6,
                                                'c7_opt_in', v_c7)) ;
end
$function$;
revoke all on function public.phb_golive_eligible(uuid, timestamptz) from public, anon, authenticated;

-- 3. project_heartbeats_guard (spec 2.5, Q7)
create or replace function public.project_heartbeats_guard()
 returns trigger
 language plpgsql
 set search_path to 'public', 'pg_temp'
as $function$
declare
  v_parent uuid ;
  v_approval_ok boolean ;
begin
  if tg_op = 'INSERT' or new.project_id is distinct from old.project_id then
    select p.parent_project_id into v_parent from public.projects p where p.id = new.project_id ;
    if v_parent is not null then
      raise exception using errcode = '23514',
        message = 'SB-736: project_heartbeats.project_id must be a root project, this one has a parent_project_id' ;
    end if ;
  end if ;

  v_approval_ok := new.approved_profile_md5 is not distinct from md5(new.profile::text)
               and new.profile_approved_by is not distinct from 'Jason Paulsen'
               and new.profile_approved_at is not null ;

  if tg_op = 'INSERT' then
    if (new.approved_profile_md5 is not null or new.profile_approved_by is not null or new.profile_approved_at is not null)
       and not v_approval_ok then
      raise exception using errcode = '23514',
        message = 'SB-736: profile approval columns must be all null or approved_profile_md5 = md5(profile), profile_approved_by = Jason Paulsen and profile_approved_at set' ;
    end if ;
  else
    if new.profile is distinct from old.profile
       or new.approved_profile_md5 is distinct from old.approved_profile_md5
       or new.profile_approved_by is distinct from old.profile_approved_by
       or new.profile_approved_at is distinct from old.profile_approved_at then
      if new.profile is not distinct from old.profile
         and new.approved_profile_md5 is null and new.profile_approved_by is null and new.profile_approved_at is null then
        null ; -- revoking an approval without touching the profile is allowed
      elsif not (v_approval_ok and new.profile_approved_at is distinct from old.profile_approved_at) then
        raise exception using errcode = '23514',
          message = 'SB-736: profile change refused. The same UPDATE must set approved_profile_md5 = md5(new profile), profile_approved_by = Jason Paulsen and a new profile_approved_at' ;
      end if ;
    end if ;
  end if ;

  -- SB-841 (ADR-SB-016 D1): a row is never inserted with the D1 marker or a self_promotion record
  if tg_op = 'INSERT' and (new.approved_by is not distinct from 'automated: ADR-SB-016 D1' or new.meta ? 'self_promotion') then
    raise exception using errcode = '23514',
      message = 'SB-841: a project_heartbeats row cannot be inserted with the ADR-SB-016 D1 marker or a self_promotion record' ;
  end if ;

  if new.status = 'live' then
    if new.approved_by is not distinct from 'automated: ADR-SB-016 D1' and nullif(btrim(coalesce(new.live_quote, '')), '') is not null
       and tg_op = 'UPDATE' then
      if old.status = 'dry_run' then
        -- SB-841 D1 path: the trigger recomputes the evidence; it does not trust the caller
        if jsonb_typeof(new.meta -> 'self_promotion') is distinct from 'object'
           or coalesce(public.phb_golive_eligible(new.id) ->> 'eligible', 'false') <> 'true' then
          raise exception using errcode = '23514',
            message = 'SB-841: ADR-SB-016 D1 self-promotion refused: meta.self_promotion must be an object and phb_golive_eligible(id) must return eligible = true' ;
        end if ;
      elsif old.status is distinct from 'live' or old.approved_by is distinct from 'automated: ADR-SB-016 D1' then
        raise exception using errcode = '23514',
          message = 'SB-841: the ADR-SB-016 D1 marker is set only by the dry_run -> live self-promotion; any other go-live needs approved_by = Jason Paulsen and a live_quote' ;
      end if ;
    elsif new.approved_by is distinct from 'Jason Paulsen' or nullif(btrim(coalesce(new.live_quote, '')), '') is null then
      raise exception using errcode = '23514',
        message = 'SB-736: status live requires approved_by = Jason Paulsen and a live_quote' ;
    end if ;
    new.approved_at := coalesce(new.approved_at, now()) ;
  end if ;

  -- SB-841: while the D1 marker stands the evidence is immutable; only first_live_run_id may be set once, from null
  if tg_op = 'UPDATE' and old.approved_by is not distinct from 'automated: ADR-SB-016 D1' and new.approved_by is not distinct from 'automated: ADR-SB-016 D1'
     and not (old.status = 'dry_run' and new.status = 'live') then
    if (new.meta -> 'self_promotion') - 'first_live_run_id' is distinct from (old.meta -> 'self_promotion') - 'first_live_run_id'
       or (nullif(old.meta #>> '{self_promotion,first_live_run_id}', '') is not null
           and new.meta #> '{self_promotion,first_live_run_id}' is distinct from old.meta #> '{self_promotion,first_live_run_id}') then
      raise exception using errcode = '23514',
        message = 'SB-841: meta.self_promotion is immutable while the ADR-SB-016 D1 marker stands (only first_live_run_id may be set once)' ;
    end if ;
  end if ;

  if tg_op = 'UPDATE' then
    new.updated_at := now() ;
  end if ;
  return new ;
end
$function$;

-- 4. phb_begin (spec 2.4, 2.6): rebuilt from the live body by counted text edits, result md5 asserted
do $sb841_begin$
declare
  v_src text;
  v_n   integer;
  i     integer;
  c_old text[] := array[
$o01$  v_route_state text ;
begin$o01$,
$o02$  -- SB-860: promote up to 3 ready backlog build tickets$o02$,
$o03$  if v_tr is not null then
    v_bundle := v_bundle || jsonb_build_object('ticket_requests', v_tr) ;
  end if ;
  return v_bundle ;$o03$];
  c_new text[] := array[
$n01$  v_route_state text ;
  v_d1 jsonb ;
  v_d1_ev jsonb ;
  v_d1_out jsonb ;
  v_d1_msg text ;
  v_d1_state text ;
  v_d1_audit text ;
  v_sup jsonb ;
begin$n01$,
$n02$  -- SB-841 (ADR-SB-016 D1): self-promotion dry_run -> live on evidence and Jason's opt-in. The promoting run stays a dry
  -- run (v_mode is not changed); the next slot is the first live run (Q3). Never fails the run.
  if v_mode = 'dry_run' and v_hb.meta ->> 'd1_authorized_by' = 'Jason Paulsen' then
    begin
      v_d1 := public.phb_golive_eligible(v_hb.id) ;
      if v_d1 ->> 'eligible' = 'true' then
        v_d1_audit := v_d1 #>> '{conditions,c7_opt_in,audit_id}' ;
        v_d1_ev := v_d1 || jsonb_build_object('promoted_at', now(), 'promoted_by_run', v_run, 'opt_in_audit_id', v_d1_audit,
                                              'first_live_run_id', null) ;
        update public.project_heartbeats ph
           set status = 'live', approved_by = 'automated: ADR-SB-016 D1', approved_at = now(),
               live_quote = 'ADR-SB-016 D1 self-promotion on Jason''s opt-in (audit ' || coalesce(v_d1_audit, 'none') || '): '
                            || left(coalesce(v_hb.meta ->> 'd1_quote', ''), 1800),
               meta = ph.meta || jsonb_build_object('self_promotion', v_d1_ev, 'supervision_pending', true)
         where ph.id = v_hb.id and ph.status = 'dry_run' ;
        insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
        values (null, 3, 'governance_change', 'automated: ADR-SB-016 D1', 'approved',
                'ADR-SB-016 D1 self-promotion | ' || v_hb.job || ' | ' || v_hb.id::text || ' | run ' || v_run::text
                || ' | evidence md5 ' || md5(v_d1_ev::text)) ;
        v_d1_out := jsonb_build_object('promoted', true, 'failed', '[]'::jsonb) ;
      else
        v_d1_out := jsonb_build_object('promoted', false, 'failed', coalesce(v_d1 -> 'failed', '[]'::jsonb)) ;
      end if ;
    exception when others then
      get stacked diagnostics v_d1_state = returned_sqlstate, v_d1_msg = message_text ;
      v_d1_out := jsonb_build_object('promoted', false, 'failed', '["ERROR"]'::jsonb, 'error', left(v_d1_state || ' ' || v_d1_msg, 280)) ;
    end ;
    begin
      update public.agent_runs ar set run_metadata = ar.run_metadata || jsonb_build_object('self_promotion', v_d1_out)
       where ar.id = v_run ;
    exception when others then null ;
    end ;
  end if ;
  -- SB-841 (ADR-SB-016 D1, F7): the first live run after a self-promotion carries supervision_pending; the flag on
  -- project_heartbeats.meta stays until JARVIS clears it with its own audit row (Q6). Never fails the run.
  if v_mode = 'live' and v_hb.meta ->> 'supervision_pending' = 'true' then
    v_sup := jsonb_build_object('supervision_pending', true,
                                'first_live_run_id', coalesce(v_hb.meta #>> '{self_promotion,first_live_run_id}', v_run::text)) ;
    begin
      if v_hb.approved_by = 'automated: ADR-SB-016 D1' and jsonb_typeof(v_hb.meta -> 'self_promotion') = 'object'
         and v_hb.meta #>> '{self_promotion,first_live_run_id}' is null then
        update public.project_heartbeats ph
           set meta = jsonb_set(ph.meta, '{self_promotion,first_live_run_id}', to_jsonb(v_run::text))
         where ph.id = v_hb.id ;
      end if ;
      update public.agent_runs ar set run_metadata = ar.run_metadata || jsonb_build_object('supervision_pending', true)
       where ar.id = v_run ;
    exception when others then
      get stacked diagnostics v_d1_state = returned_sqlstate, v_d1_msg = message_text ;
      v_sup := v_sup || jsonb_build_object('error', left(v_d1_state || ' ' || v_d1_msg, 280)) ;
    end ;
  end if ;

  -- SB-860: promote up to 3 ready backlog build tickets$n02$,
$n03$  if v_tr is not null then
    v_bundle := v_bundle || jsonb_build_object('ticket_requests', v_tr) ;
  end if ;
  if v_d1_out is not null then
    v_bundle := v_bundle || jsonb_build_object('self_promotion', v_d1_out) ;
  end if ;
  if v_sup is not null then
    v_bundle := v_bundle || jsonb_build_object('supervision_pending', true, 'supervision', v_sup) ;
  end if ;
  return v_bundle ;$n03$];
  c_cnt integer[] := array[1, 1, 1];
begin
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_begin(text,text,text)');
  if pg_catalog.md5(v_src) is distinct from 'fc1792afc88d6779b8c18115a5a76722' then
    raise exception 'SB-841: public.phb_begin(text,text,text) is %, expected fc1792afc88d6779b8c18115a5a76722. Nothing was applied.', coalesce(pg_catalog.md5(v_src), 'absent');
  end if;
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_src) - pg_catalog.length(pg_catalog.replace(v_src, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> c_cnt[i] then
      raise exception 'SB-841: edit % of public.phb_begin(text,text,text) matches % times, expected %. Nothing was applied.', i, v_n, c_cnt[i];
    end if;
    v_src := pg_catalog.replace(v_src, c_old[i], c_new[i]);
  end loop;
  if pg_catalog.md5(v_src) is distinct from '6b9d15f569d47591b5d0f6be98a3ae9b' then
    raise exception 'SB-841: rebuilt public.phb_begin(text,text,text) is %, expected 6b9d15f569d47591b5d0f6be98a3ae9b. Nothing was applied.', pg_catalog.md5(v_src);
  end if;
  execute $hdr$create or replace function public.phb_begin(p_job text, p_trigger_id text default null::text, p_host text default null::text)
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public', 'pg_temp'$hdr$ || ' as ' || pg_catalog.quote_literal(v_src);
end
$sb841_begin$;

-- 5. pe_governance_drift_checks (spec 2.7; Q5): rebuilt from the live body by counted text edits, result md5 asserted
do $sb841_hold$
declare
  v_src text;
  v_n   integer;
  i     integer;
  c_old text[] := array[
$o01$      h.profile_approved_by, h.profile_approved_at, h.approved_by, h.approved_at, h.live_quote, h.updated_at,
      lower(coalesce(h.profile->>'class', '')) as class,$o01$,
$o02$      h.approved_profile_md5, j.job, j.lane
    from ph h cross join lateral$o02$,
$o03$  h2 as (
    select l.job, l.project_key, array_remove(array[
        case when l.approved_by is distinct from 'Jason Paulsen' then 'project_heartbeats.approved_by is ' || coalesce(l.approved_by, 'null') || ', not Jason Paulsen' end,
        case when l.approved_at is null then 'project_heartbeats.approved_at is null' end,
        case when nullif(btrim(coalesce(l.live_quote, '')), '') is null then 'no live_quote' end,
        case when m.job is null then 'no scheduled_job_registry row'
             when m.meta->>'live_approved_by' is distinct from 'Jason Paulsen' then 'registry meta.live_approved_by is ' || coalesce(m.meta->>'live_approved_by', 'missing') || ', not Jason Paulsen' end
      ]::text[], null) as reasons
    from ph_lane l left join mir m on m.job = l.job
    where l.status = 'live'),$o03$,
$o04$      ('public.oauth_client_id()', '24a72ec089eea1769a60aad8f592dbc0')
$o04$,
$o05$  -- H17 (SB-874): JARVIS L3 decisions stay on the path$o05$,
$o06$'Live heartbeat has Jason approval, live_quote and registry live_approved_by'$o06$,
$o07$    from h2 h where cardinality(h.reasons) > 0$o07$,
$o08$    from h2 h having count(*) filter (where cardinality(h.reasons) > 0) = 0$o08$,
$o09$    -- H17 (SB-874)
    union all
    select 'H17',$o09$];
  c_new text[] := array[
$n01$      h.profile_approved_by, h.profile_approved_at, h.approved_by, h.approved_at, h.live_quote, h.updated_at, h.meta,
      lower(coalesce(h.profile->>'class', '')) as class,$n01$,
$n02$      h.approved_profile_md5, h.meta, j.job, j.lane
    from ph h cross join lateral$n02$,
$n03$  h2 as (
    -- SB-841: branch A (Jason's approval, unchanged) in reasons_a; branch B (ADR-SB-016 D1 marker) in reasons_b, finished
    -- with the H16 result in h2_d1 below
    select l.job, l.project_key, l.approved_by, array_remove(array[
        case when l.approved_by is distinct from 'Jason Paulsen' then 'project_heartbeats.approved_by is ' || coalesce(l.approved_by, 'null') || ', not Jason Paulsen' end,
        case when l.approved_at is null then 'project_heartbeats.approved_at is null' end,
        case when nullif(btrim(coalesce(l.live_quote, '')), '') is null then 'no live_quote' end,
        case when m.job is null then 'no scheduled_job_registry row'
             when m.meta->>'live_approved_by' is distinct from 'Jason Paulsen' then 'registry meta.live_approved_by is ' || coalesce(m.meta->>'live_approved_by', 'missing') || ', not Jason Paulsen' end
      ]::text[], null) as reasons_a,
      array_remove(array[
        case when l.approved_at is null then 'project_heartbeats.approved_at is null' end,
        case when nullif(btrim(coalesce(l.live_quote, '')), '') is null then 'no live_quote' end,
        case when jsonb_typeof(l.meta->'self_promotion') is distinct from 'object'
               or coalesce(l.meta->'self_promotion'->>'eligible', '') <> 'true'
               or coalesce(jsonb_array_length(case when jsonb_typeof(l.meta#>'{self_promotion,window,run_ids}') = 'array' then l.meta#>'{self_promotion,window,run_ids}' end), 0) < 6
             then 'automated approval without the evidence set' end,
        case when l.meta->>'d1_authorized_by' is distinct from 'Jason Paulsen' then 'automated approval without Jason''s opt-in (meta.d1_authorized_by)' end
      ]::text[], null) as reasons_b
    from ph_lane l left join mir m on m.job = l.job
    where l.status = 'live'),$n03$,
$n04$      ('public.oauth_client_id()', '24a72ec089eea1769a60aad8f592dbc0'),
      -- SB-841 (Q5): the two ADR-SB-016 D1 decision points
      ('public.phb_golive_eligible(uuid,timestamp with time zone)', '9ee297e8f5762f25a777134615761326'),
      ('public.project_heartbeats_guard()', '43aa724534800eb9745253b250bd76d3')
$n04$,
$n05$  -- H16 (SB-841, ADR-SB-016 D1): a self-promoted heartbeat matches its stored evidence, and the evidence replays
  h16_scope as (
    select h.id, h.job, h.project_key, h.status, h.approved_by, h.approved_at, h.meta,
      case when jsonb_typeof(h.meta->'self_promotion') = 'object' then h.meta->'self_promotion' end as ev
    from ph h
    where h.approved_by = 'automated: ADR-SB-016 D1' or h.meta ? 'self_promotion'
       or (h.status = 'live' and h.approved_by is distinct from 'Jason Paulsen')),
  h16_rp as (
    select s.*,
      case when s.ev is not null and pg_catalog.pg_input_is_valid(s.ev->>'promoted_at', 'timestamptz')
           then public.phb_golive_eligible(s.id, (s.ev->>'promoted_at')::timestamptz) end as rp
    from h16_scope s),
  h16 as (
    select s.job, s.project_key, array_remove(array[
        case when s.approved_by = 'automated: ADR-SB-016 D1' and s.ev is null then 'marker set but meta.self_promotion is missing or not an object' end,
        case when s.ev is not null
              and (coalesce(s.ev->>'eligible', '') <> 'true'
                   or coalesce(jsonb_array_length(case when jsonb_typeof(s.ev#>'{window,run_ids}') = 'array' then s.ev#>'{window,run_ids}' end), 0) < 6
                   or not coalesce((select bool_and(coalesce(s.ev#>>array['conditions', 'c4_drift', 'violations', k.k], '') = '0')
                                      from unnest(array['H1', 'H4', 'H6', 'H8', 'H15']) as k (k)), false))
             then 'stored evidence is not a passing evidence set (eligible true, 6 run ids, H1/H4/H6/H8/H15 counts 0)' end,
        case when s.ev is not null
              and (not coalesce(pg_catalog.pg_input_is_valid(s.ev->>'promoted_at', 'timestamptz'), false)
                   or s.approved_at is distinct from (case when pg_catalog.pg_input_is_valid(s.ev->>'promoted_at', 'timestamptz') then (s.ev->>'promoted_at')::timestamptz end))
             then 'approved_at ' || coalesce(s.approved_at::text, 'null') || ' differs from evidence promoted_at ' || coalesce(s.ev->>'promoted_at', 'null') end,
        case when s.ev is not null and coalesce(s.rp->>'eligible', 'false') <> 'true'
             then 'replay at promoted_at is not eligible (failed: ' || coalesce(s.rp->>'failed', 'no replay') || ')' end,
        case when s.ev is not null and s.rp is not null and (s.rp#>'{window,run_ids}') is distinct from (s.ev#>'{window,run_ids}')
             then 'replay window run_ids differ from the stored ones' end,
        case when s.ev is not null
              and not exists (select 1 from agent_runs r
                               where r.id::text = s.ev->>'promoted_by_run'
                                 and coalesce(r.run_metadata->>'job', r.run_metadata->>'registry_job') = s.job
                                 and r.run_metadata->>'mode' = 'dry_run' and r.started_at <= s.approved_at)
             then 'promoted_by_run ' || coalesce(s.ev->>'promoted_by_run', 'null') || ' is not a dry-run agent_runs row of this job started at or before approved_at' end,
        case when s.ev is not null
              and not exists (select 1 from governance_audit a
                               where a.decided_by = 'automated: ADR-SB-016 D1'
                                 and a.notes like 'ADR-SB-016 D1 self-promotion | ' || s.job || ' | ' || s.id::text || ' | run ' || coalesce(s.ev->>'promoted_by_run', '?') || ' | %')
             then 'no governance_audit row ADR-SB-016 D1 self-promotion for this run' end,
        case when s.status = 'live' and s.approved_by is distinct from 'Jason Paulsen' and s.approved_by is distinct from 'automated: ADR-SB-016 D1'
             then 'status live with approved_by ' || coalesce(s.approved_by, 'null') || ', neither Jason Paulsen nor the ADR-SB-016 D1 marker' end
      ]::text[], null) as reasons
    from h16_rp s),
  h2_d1 as (
    select h.job, h.project_key,
      case when h.approved_by = 'automated: ADR-SB-016 D1'
           then h.reasons_b || case when exists (select 1 from h16 x where x.job = h.job and cardinality(x.reasons) > 0) then array['H16 violation']::text[] else '{}'::text[] end
           else h.reasons_a end as reasons
    from h2 h),
  -- H17 (SB-874): JARVIS L3 decisions stay on the path$n05$,
$n06$'Live heartbeat has Jason approval or an evidenced ADR-SB-016 D1 self-promotion'$n06$,
$n07$    from h2_d1 h where cardinality(h.reasons) > 0$n07$,
$n08$    from h2_d1 h having count(*) filter (where cardinality(h.reasons) > 0) = 0$n08$,
$n09$    -- H16 (SB-841)
    union all
    select 'H16', 'Self-promoted heartbeat matches its evidence (ADR-SB-016 D1)', h.job, true, 'critical', h.project_key || ': ' || array_to_string(h.reasons, '; ')
    from h16 h where cardinality(h.reasons) > 0
    union all
    select 'H16', 'Self-promoted heartbeat matches its evidence (ADR-SB-016 D1)', h.job, false, 'warning',
      'supervision pending since ' || coalesce(h.meta#>>'{self_promotion,promoted_at}', 'unknown') || '; first live run '
        || coalesce(nullif(h.meta#>>'{self_promotion,first_live_run_id}', ''), 'none yet')
    from ph h where h.meta->>'supervision_pending' = 'true'
    union all
    select 'H16', 'Self-promoted heartbeat matches its evidence (ADR-SB-016 D1)', 'all', false, 'info', 'pass: ' || (select count(*) from h16) || ' self-promoted heartbeats checked'
    where not exists (select 1 from h16 h where cardinality(h.reasons) > 0)
    -- H17 (SB-874)
    union all
    select 'H17',$n09$];
  c_cnt integer[] := array[1, 1, 1, 1, 1, 2, 1, 1, 1];
begin
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)');
  if pg_catalog.md5(v_src) is distinct from 'af95ea5b1afba40f03195cec72e82000' then
    raise exception 'SB-841: public.pe_governance_drift_checks(jsonb,uuid) is %, expected af95ea5b1afba40f03195cec72e82000. Nothing was applied.', coalesce(pg_catalog.md5(v_src), 'absent');
  end if;
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_src) - pg_catalog.length(pg_catalog.replace(v_src, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> c_cnt[i] then
      raise exception 'SB-841: edit % of public.pe_governance_drift_checks(jsonb,uuid) matches % times, expected %. Nothing was applied.', i, v_n, c_cnt[i];
    end if;
    v_src := pg_catalog.replace(v_src, c_old[i], c_new[i]);
  end loop;
  if pg_catalog.md5(v_src) is distinct from '4f1e9217fc6ea704be2175e119fd8a5a' then
    raise exception 'SB-841: rebuilt public.pe_governance_drift_checks(jsonb,uuid) is %, expected 4f1e9217fc6ea704be2175e119fd8a5a. Nothing was applied.', pg_catalog.md5(v_src);
  end if;
  execute $hdr$create or replace function public.pe_governance_drift_checks(p_sweep_prompts jsonb default null::jsonb, p_user_id uuid default '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid)
 returns table(check_code text, check_name text, subject text, is_violation boolean, severity text, detail text)
 language plpgsql
 stable
 set search_path to 'public'$hdr$ || ' as ' || pg_catalog.quote_literal(v_src);
end
$sb841_hold$;

-- the H15 holder pin row naming this transaction's override token (SB-877 R1, GR-1 rule E), labelled by basis (R7)
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 3, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 4f1e9217fc6ea704be2175e119fd8a5a | sb841_d1_self_promotion: H16 added, H2 amended, phb_golive_eligible 9ee297e8 and project_heartbeats_guard 43aa7245 pinned in H15 (34 functions); phb_begin fc1792af -> 6b9d15f5; pe_governance_drift_checks af95ea5b -> 4f1e9217 | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build of approved SB-841 (governance_audit 4d5aebd1; spec accepted a0eba6a5)' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current();

do $postcheck$
declare
  v_bad text[] := '{}';
  v_v integer; v_p integer;
  fx record;
  v_tok text := pg_catalog.current_setting('supabrain.ddl_override');
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '4f1e9217fc6ea704be2175e119fd8a5a' then v_bad := v_bad || 'pe_governance_drift_checks md5'::text; end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_begin(text,text,text)')) is distinct from '6b9d15f569d47591b5d0f6be98a3ae9b' then v_bad := v_bad || 'phb_begin md5'::text; end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.project_heartbeats_guard()')) is distinct from '43aa724534800eb9745253b250bd76d3' then v_bad := v_bad || 'project_heartbeats_guard md5'::text; end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_golive_eligible(uuid,timestamptz)')) is distinct from '9ee297e8f5762f25a777134615761326' then v_bad := v_bad || 'phb_golive_eligible md5'::text; end if;
  if (select pg_catalog.string_agg(p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid), E'\n' order by s.o) from pg_catalog.unnest(array['public.pe_governance_drift_checks(jsonb,uuid)', 'public.phb_begin(text,text,text)', 'public.project_heartbeats_guard()']::regprocedure[]) with ordinality s (f, o) join pg_catalog.pg_proc p on p.oid = s.f) is distinct from pg_catalog.current_setting('sb841.props') then
    v_bad := v_bad || 'attributes, ACL or owner of a replaced function changed'::text;
  end if;
  select p.provolatile, p.prosecdef, p.proconfig, p.proacl::text as acl, pg_catalog.pg_get_userbyid(p.proowner) as owner into fx
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_golive_eligible(uuid,timestamptz)');
  if fx.provolatile <> 's' or fx.prosecdef or fx.proconfig is distinct from array['search_path=""'] or fx.owner <> 'postgres'
     or fx.acl not in ('{postgres=X/postgres}', '{postgres=X/postgres,service_role=X/postgres}') then
    v_bad := v_bad || ('phb_golive_eligible attributes ' || fx.provolatile || ' ' || fx.prosecdef || ' ' || coalesce(fx.proconfig::text, 'null') || ' ' || coalesce(fx.acl, 'null') || ' ' || fx.owner);
  end if;
  if not exists (select 1 from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'project_heartbeats'
                  and c.column_name = 'meta' and c.data_type = 'jsonb' and c.is_nullable = 'NO' and c.column_default = '''{}''::jsonb')
     or not exists (select 1 from pg_catalog.pg_constraint k where k.conrelid = 'public.project_heartbeats'::regclass and k.conname = 'project_heartbeats_meta_object')
     or exists (select 1 from public.project_heartbeats h where h.meta <> '{}'::jsonb) then
    v_bad := v_bad || 'project_heartbeats.meta is not jsonb not null default {} with the object check, or a row is not {}'::text;
  end if;
  if exists (select 1 from public.project_heartbeats h where coalesce(public.phb_golive_eligible(h.id) ->> 'eligible', 'x') <> 'false') then
    v_bad := v_bad || 'phb_golive_eligible is not false for every existing heartbeat'::text;
  end if;
  if not exists (select 1 from public.governance_audit a where a.notes like 'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 4f1e9217fc6ea704be2175e119fd8a5a |%| override token ' || v_tok || ' |%') then
    v_bad := v_bad || 'holder pin row'::text;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t where t.id::text = v_tok and t.txid = pg_catalog.txid_current() and t.used_count >= 1) then
    v_bad := v_bad || 'the armed override was not used'::text;
  end if;
  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 34 functions and 17 triggers match the pins%')
    into v_v, v_p
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d;
  if v_v <> 0 or v_p <> 1 then
    v_bad := v_bad || ('H15 is not pass 34/17 (' || v_v || ' violations, ' || v_p || ' pass rows)');
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H16') <> 1
     or not exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d
                     where d.check_code = 'H16' and d.subject = 'all' and not d.is_violation and d.severity = 'info' and d.detail = 'pass: 0 self-promoted heartbeats checked') then
    v_bad := v_bad || 'H16 is not one info pass row'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code not in ('H15', 'H16')) is distinct from pg_catalog.current_setting('sb841.other') then
    v_bad := v_bad || 'drift rows other than H15/H16 changed (AC14)'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-841 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-841 build record: drift %, phb_begin %, guard %, golive %', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_begin(text,text,text)')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.project_heartbeats_guard()')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_golive_eligible(uuid,timestamptz)'));
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-841 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-841';
  c_wi       constant uuid := 'c61a9780-d5e8-492f-b3d3-508fcaf2f3e0';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^((function|function_attr|acl):.*public\.(pe_governance_drift_checks|phb_begin|project_heartbeats_guard|phb_golive_eligible)\(|(column|constraint):public\.project_heartbeats\.(meta|project_heartbeats_meta_object)$)';
  c_objempty constant boolean := false;
  c_unfilled constant text := '447877a58987de9646b7a7522dd1ce1e';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-841/build', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
