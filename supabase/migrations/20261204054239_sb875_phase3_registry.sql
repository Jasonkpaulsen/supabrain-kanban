-- ============================================================================
-- SB-875 phase3_registry.sql: registry data change for D1 A (TEST or PRODUCTION; it detects which). NOT APPLIED.  Build v3 (2026-12-04).
-- Run after Jason merges the cron PR (done: PR #5 merged 2026-12-04 00:16 ET, main 2b1575f7), never before.
-- supabase-daily-backup: schedule '0 3 * * *' -> '47 2 * * *'; notes md5 4345ae05 -> 858c79bb (staleness 09:30 -> 09:19 UTC, D5 window).
-- ddl_guard: this file is DML only (one UPDATE on scheduled_job_registry), which no event trigger sees, so it arms nothing.
-- v3 (post-SB-874, PE finding D8): Jason mode records his words with public.audit_record_jason_decision (the v2 direct
-- governance_audit INSERT in his name is refused by the M1 insert guard 0cc69c5b). DL-1 mode as v2, plus the binding must
-- be an audit_record_binding row with scope PRODUCTION. TEST = _env.marker AND phb_is_test_env() (a mismatch is refused).
-- The update block ($sb875p3$) is v2's plus one check (QA 96b05068 item 1): it refuses unless the gate block set
-- sb875.p3_gate in this transaction (TEST, DL-1 binding or Jason mode), as phase 4 does with sb875.p4_approval.
-- Prepared by the Supabase Platform Engineer (cf702c67), 2026-12-04 UTC, by work/build_v3.py.
-- ============================================================================
-- PRODUCTION GATE, two modes (A1.6). Fill exactly ONE of:
--   MODE DL-1 (default path): <<BINDING_ID>> = the id returned by public.audit_record_binding('0cf0e882-a296-4133-b4df-7268e3a72f18',
--   'PRODUCTION', ...) run by JARVIS on production; its text must name the schedule '47 2 * * *' and the notes md5 858c79bb.
--   Writes no row in Jason's name. (No arm: DML only, so no one-hour limit applies here.)
--   MODE JASON: <<JASON_QUOTE>> = Jason's exact words (non-empty, not DL-1-like) and <<SAID_AT>> (within 24 h).
--   Records them with public.audit_record_jason_decision on SB-875 (level 3, production_deployment).
-- Filling changes this file's md5; record the unfilled md5 (md5sums.txt) and the stored one.
do $sb875p3gate$
declare
  c_binding constant text := 'ae8c6860-698e-413b-b66a-7452298f0059';
  c_quote   constant text := $jq$<<JASON_QUOTE>>$jq$;
  c_said_at constant text := '<<SAID_AT>>';
  v_dl1     boolean;
  v_jason   boolean;
  v_said    timestamptz;
  v_b       record;
begin
  if (pg_catalog.to_regclass('_env.marker') is not null) <> public.phb_is_test_env() then
    raise exception 'SB-875 phase 3 refused: _env.marker and phb_is_test_env() disagree (marker created on production, or TEST re-created); report it';
  end if;
  if public.phb_is_test_env() then
    raise notice 'SB-875 phase 3: TEST parity copy, no words or binding needed (DL-1 point 1)';
    perform pg_catalog.set_config('sb875.p3_gate', 'TEST parity copy (DL-1 point 1)', true);
    return;
  end if;
  v_dl1   := c_binding not like '%<<%';
  v_jason := c_quote not like '%<<%' or c_said_at not like '%<<%';
  if v_dl1 = v_jason then
    raise exception 'SB-875 phase 3 (production): fill exactly one mode: <<BINDING_ID>> (DL-1) or <<JASON_QUOTE>> + <<SAID_AT>> (Jason)';
  end if;
  if v_dl1 then
    -- DL-1 binding mode: JARVIS's own decision row, written by public.audit_record_binding with scope PRODUCTION
    -- (v3 hardening: notes start 'DL-1 BINDING (JARVIS decision) | scope PRODUCTION |' and end '| via audit_record_binding',
    -- so a hand-written pre-M1 binding or a scope TEST binding is refused).
    select g.id, g.work_item_id, g.decided_by, g.decision, g.notes, g.created_at into v_b
      from public.governance_audit g where g.id::text = c_binding;
    if not found then
      raise exception 'SB-875 phase 3 (production): binding % not found in governance_audit', c_binding;
    end if;
    if v_b.work_item_id is distinct from '0cf0e882-a296-4133-b4df-7268e3a72f18'::uuid or v_b.decided_by is distinct from 'JARVIS — Master Orchestrator'
       or v_b.decision is distinct from 'approved'
       or v_b.notes not like 'DL-1 BINDING (JARVIS decision) | scope PRODUCTION |%'
       or v_b.notes not like '%| via audit_record_binding'
       or pg_catalog.strpos(v_b.notes, '858c79bb') = 0 or pg_catalog.strpos(v_b.notes, '47 2 * * *') = 0 then
      raise exception 'SB-875 phase 3 (production): binding % is not a JARVIS DL-1 BINDING row (audit_record_binding, scope PRODUCTION) on SB-875 that names 47 2 * * * and 858c79bb', c_binding;
    end if;
    perform pg_catalog.set_config('sb875.p3_gate', 'JARVIS DL-1 binding ' || c_binding, true);
    raise notice 'SB-875 phase 3 (production): DL-1 binding mode, binding %', c_binding;
  else
    -- Jason mode: his exact words, said within the last 24 hours (not the DL-1 text or text close to it).
    if c_quote like '%<<%' or c_said_at like '%<<%' or pg_catalog.btrim(c_quote) = '' then
      raise exception 'SB-875 phase 3 (production): Jason mode needs both <<JASON_QUOTE>> (non-empty) and <<SAID_AT>>';
    end if;
    if public.phb_dl1_quote_class(c_quote) <> 'other' then
      raise exception 'SB-875 phase 3 (production): Jason mode needs Jason''s own words; the quote is the DL-1 text or close to it (use DL-1 binding mode)';
    end if;
    v_said := c_said_at::timestamptz;
    if v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
      raise exception 'SB-875 phase 3 (production): said_at % is not within the last 24 hours', v_said;
    end if;
    perform public.audit_record_jason_decision('0cf0e882-a296-4133-b4df-7268e3a72f18'::uuid, 3, 'production_deployment', 'approved', c_quote, v_said,
      'SB-875 phase 3 registry: supabase-daily-backup schedule 0 3 -> 47 2, notes 4345ae05 -> 858c79bb');
    perform pg_catalog.set_config('sb875.p3_gate', 'Jason Paulsen, ' || c_said_at, true);
    raise notice 'SB-875 phase 3 (production): Jason mode, said_at %', c_said_at;
  end if;
end
$sb875p3gate$;

do $sb875p3$
declare
  c_new     constant text := $n$SB-822: the last step of backup.yml writes one public.backup_runs row per run (if: always()). cron_health_check() flags no success row within 26 h, or a failed run. staleness.yml (09:19 UTC) stays as the out-of-band backstop. SB-875: backup cron 47 2 * * * (02:47Z), staleness 19 9 * * *; window 02:40-03:20Z (D5, UTC).$n$;
  v_n       integer;
  v_gate    text := pg_catalog.current_setting('sb875.p3_gate', true);
begin
  -- v3 (QA 96b05068 item 1): this block runs only after the gate block in the same transaction (as phase 4 does).
  if coalesce(v_gate, '') = '' then
    raise exception 'SB-875 phase 3: the approval gate did not run in this transaction';
  end if;
  if (select r.schedule || '|' || md5(r.notes) from public.scheduled_job_registry r where r.job = 'supabase-daily-backup')
     is distinct from '0 3 * * *|4345ae051ceaea5abbb1a25c82406160' then
    raise exception 'SB-875 phase 3: supabase-daily-backup schedule/notes are not the expected pre-state';
  end if;
  update public.scheduled_job_registry set schedule = '47 2 * * *', notes = c_new where job = 'supabase-daily-backup';
  get diagnostics v_n = row_count;
  if v_n <> 1 or (select r.schedule || '|' || md5(r.notes) from public.scheduled_job_registry r where r.job = 'supabase-daily-backup')
     is distinct from '47 2 * * *|858c79bb2743e85629e096150ef9ecc3' then
    raise exception 'SB-875 phase 3: post-check failed';
  end if;
  raise notice 'SB-875 phase 3 registry applied (%)', case when pg_catalog.to_regclass('_env.marker') is null then 'production' else 'TEST' end;
end
$sb875p3$;
;
