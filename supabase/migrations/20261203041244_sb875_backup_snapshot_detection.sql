-- ============================================================================
-- SB-875 migration_PROD.sql: migration sb875_backup_snapshot_detection (PRODUCTION hzqqvbvhnzmgqivfigej). NOT APPLIED.  Build v2 (2026-12-03).
-- Phase 1 (detection), design claude/SB-875-spec-2026-12-02.md section 2 + amendment A1 (Architect comment 17664d5c,
-- accepted under DL-1 point 2, governance_audit 933338d4). Jason approved SB-875 with D1 A, D2 b, D3, D4 keep, D5 UTC
-- (chat 2026-12-02 18:42 ET, governance_audit 6be518bf; decide audit 5a5df048).
-- Objects: NEW public.backup_snapshot_status(timestamptz) prosrc 6ccd898b53f8596d1f9896312e6029b6, ACL {postgres=X/postgres,service_role=X/postgres};
--          public.cron_health_check() prosrc 661033925dc52feaff2ebe975394095e -> 728994e26bf8fbed88bde33ccacc5c66 (backup block only, see cron_health_check.prosrc.diff);
--          scheduled_job_registry supabase-daily-backup meta md5 03229370 -> 44024362 (adds snapshot_due_utc 05:15).
-- v2 change: v1 (fa32ef22) was refused on TEST at ~02:32Z by ddl_guard: "GRANT needs an attended override". ddl_guard gates
-- GRANT by command tag regardless of the object, so this header arms ddl_arm_override in the same transaction.
-- Apply ONCE with apply_migration, name sb875_backup_snapshot_detection, attended (application_name must not start with
-- cloud:), outside 02:40-03:40Z and the sweep/phb slots.
-- Everything from the SHARED BODY marker to the END marker (inclusive, with its newline) is byte-identical in
-- migration_TEST.sql and migration_PROD.sql: md5 29e669e4b4df8e24fe263d680735d665.
-- Prepared by the Supabase Platform Engineer (cf702c67), 2026-12-03 UTC, by work/build_v2.py.
-- ============================================================================
-- PRODUCTION GATE, two modes (A1.6). Fill exactly ONE of:
--   MODE DL-1 (default path): <<BINDING_ID>> = the id of JARVIS's own governance_audit row on SB-875, decided_by
--   'JARVIS — Master Orchestrator', decision 'approved', notes starting 'DL-1 BINDING' and naming 728994e2 (the new
--   cron_health_check) and 29e669e4 (the shared-body md5; this file's own md5 cannot be named, it would be self-referential).
--   JARVIS writes it after QA TEST GO and the R5 baseline match (DL-1 point 1). The gate checks the embedded DL-1 text is
--   f5dc18f5, arms ddl_arm_override on SB-875 with it (said_at 2026-12-02T20:33-05:00, no 24 h limit) and writes no row
--   in Jason's name. (ddl_arm_override itself records the arm in governance_audit, SB-778 design; see README.)
--   MODE JASON: <<JASON_QUOTE>> = Jason's exact words (any non-empty text; no md5 is required in it) and <<SAID_AT>>
--   (ISO 8601 with offset, within 24 h). The gate arms on SB-875 with his words and writes the production_deployment row
--   in his name.
-- Filling changes this file's md5; record the unfilled md5 (md5sums.txt) and the stored one.
do $prodgate$
declare
  c_binding constant text := 'd30c70a5-5fd6-41c5-954f-bd896d462624';
  c_quote   constant text := $jq$<<JASON_QUOTE>>$jq$;
  c_said_at constant text := '<<SAID_AT>>';
  c_dl1     constant text := $dl1$DL-1 (standing instruction, 2026-12-02), until I say "revoke DL-1" or SB-874 replaces part 2:
1. For any ticket I have approved, TEST builds need no words from me. For tickets at L3 or below (the higher of the ticket's level and its category's level), package, prompt and profile md5s, production applies and rehearsed rollbacks need no words either, when the scope is unchanged, QA has given TEST GO and JARVIS's baseline check matches on production and TEST. JARVIS records the md5s and the evidence as its own decision in governance_audit, and may use this text as the quote to arm the ddl override for that apply.
2. The PM decides L2 items and accepts the Architect's recommended spec answers, and QA's recommended test rulings and AC fixes, below L4 when the agents agree. List them daily; I can reverse any.
3. Still mine: L4; any change to a governance object, an approval or identity function, the authority tables, or JARVIS's own prompt; security, money, legal, external or public commitments; new projects; scope changes; disagreements at L4.
4. Backup: until SB-875 recovery is live or 2026-12-16, if the nightly backup has no success for that UTC day by 22:40 ET and no run is queued or running, JARVIS may dispatch backup.yml on main once, that night after 22:40 ET or the next morning 07:15–08:20 ET, then log it and tell me. No other GitHub action.
5. Bring me at most 3 decisions a day in one digest, with what was decided for me and how to reverse it. Interrupt me only for urgent items.$dl1$;
  c_dl1_at  constant timestamptz := '2026-12-02T20:33:00-05:00';
  v_dl1     boolean;
  v_jason   boolean;
  v_said    timestamptz;
  v_b       record;
  v_tok     uuid;
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-875 migration_PROD.sql refused, _env.marker exists (this is TEST)';
  end if;
  v_dl1   := c_binding not like '%<<%';
  v_jason := c_quote not like '%<<%' or c_said_at not like '%<<%';
  if v_dl1 = v_jason then
    raise exception 'SB-875 migration_PROD.sql: fill exactly one mode: <<BINDING_ID>> (DL-1) or <<JASON_QUOTE>> + <<SAID_AT>> (Jason)';
  end if;
  if pg_catalog.md5(c_dl1) is distinct from 'f5dc18f5f1e55dc85dd50448e802385b' then
    raise exception 'SB-875 migration_PROD.sql: embedded DL-1 text md5 is %, not f5dc18f5', pg_catalog.md5(c_dl1);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamptz)'::pg_catalog.regprocedure)
       is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::pg_catalog.regprocedure)
       is distinct from '734a998497223cab8ea4a1d4bc730eb1' then
    raise exception 'SB-875 migration_PROD.sql: ddl_arm_override is not 9f7d34fd or ddl_guard is not 734a9984; the statement-class review no longer holds, stop';
  end if;
  if v_dl1 then
    -- DL-1 binding mode: JARVIS's own decision row; no said_at expiry for the DL-1 text; this gate writes no row in Jason's name.
    select g.id, g.work_item_id, g.decided_by, g.decision, g.notes into v_b
      from public.governance_audit g where g.id::text = c_binding;
    if not found then
      raise exception 'SB-875 migration_PROD.sql: binding % not found in governance_audit', c_binding;
    end if;
    if v_b.work_item_id is distinct from '0cf0e882-a296-4133-b4df-7268e3a72f18'::uuid or v_b.decided_by is distinct from 'JARVIS — Master Orchestrator'
       or v_b.decision is distinct from 'approved' or v_b.notes not like 'DL-1 BINDING%'
       or pg_catalog.strpos(v_b.notes, '728994e2') = 0 or pg_catalog.strpos(v_b.notes, '29e669e4') = 0 then
      raise exception 'SB-875 migration_PROD.sql: binding % is not a JARVIS DL-1 BINDING row on SB-875 that names what this file needs (see header)', c_binding;
    end if;
    v_tok := public.ddl_arm_override('0cf0e882-a296-4133-b4df-7268e3a72f18'::uuid, c_dl1, c_dl1_at);
    raise notice 'SB-875 migration_PROD.sql: DL-1 binding mode, binding %', c_binding;
  else
    -- Jason mode: his exact words, said within the last 24 hours.
    if c_quote like '%<<%' or c_said_at like '%<<%' or pg_catalog.btrim(c_quote) = '' then
      raise exception 'SB-875 migration_PROD.sql: Jason mode needs both <<JASON_QUOTE>> (non-empty) and <<SAID_AT>>';
    end if;
    v_said := c_said_at::timestamptz;
    if v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
      raise exception 'SB-875 migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
    end if;
    v_tok := public.ddl_arm_override('0cf0e882-a296-4133-b4df-7268e3a72f18'::uuid, c_quote, v_said);
    insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
    values ('0cf0e882-a296-4133-b4df-7268e3a72f18', 3, 'production_deployment', 'Jason Paulsen', 'approved',
            'SB-875 production apply, Phase 1 detection (sb875_backup_snapshot_detection), shared body 29e669e4. Quote, ' || c_said_at || ': "' || c_quote
            || '". backup_snapshot_status 6ccd898b (new); cron_health_check 66103392 -> 728994e2; registry supabase-daily-backup '
            || 'meta 03229370 -> 44024362.');
    raise notice 'SB-875 migration_PROD.sql: Jason mode, said_at %', c_said_at;
  end if;
end
$prodgate$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- SB-875 Phase 1 (detection): public.backup_snapshot_status(p_as_of) + cron_health_check backup.missing extension
-- + registry meta.snapshot_due_utc = '05:15' on supabase-daily-backup. Neither function name matches ddl_guard's
-- protected-function regex (enforce_|audit_|phb_|log_scheduled_run_|decide_work_item|wip_release|ddl_|
-- external_connection_), but ddl_guard (734a9984) refuses every GRANT by command tag at ddl_command_start, whatever
-- the object, so the file header arms ddl_arm_override in this transaction for the one GRANT below (TEST: TOPS-001
-- with the DL-1 text; production: SB-875, DL-1 binding or Jason's words). REVOKE, COMMENT, CREATE [OR REPLACE]
-- FUNCTION of these two names and the registry UPDATE are not gated. ACL set explicitly (SB-863 default-privilege gap).
set local lock_timeout = '5s';
set local statement_timeout = '60s';

do $sb875pre$
begin
  if (select md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.cron_health_check()'::pg_catalog.regprocedure)
     is distinct from '661033925dc52feaff2ebe975394095e' then
    raise exception 'SB-875: cron_health_check prosrc is not 66103392; stop (rebuild on the live body)';
  end if;
  if pg_catalog.to_regprocedure('public.backup_snapshot_status(timestamp with time zone)') is not null then
    raise exception 'SB-875: public.backup_snapshot_status(timestamptz) already exists';
  end if;
  if (select md5(r.meta::text) from public.scheduled_job_registry r where r.job = 'supabase-daily-backup')
     is distinct from '03229370bfa8c1ac686322ebb006e4b8' then
    raise exception 'SB-875: registry supabase-daily-backup meta is not 03229370 (or the row is missing)';
  end if;
  if (select md5(pg_catalog.string_agg(c.column_name || ':' || c.data_type || ':' || c.is_nullable || ':' || coalesce(c.column_default, ''),
                                        ' | ' order by c.ordinal_position))
        from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'backup_runs')
     is distinct from 'd27766e3da1366d6db2ba2f64da54250' then
    raise exception 'SB-875: public.backup_runs columns are not d27766e3';
  end if;
end
$sb875pre$;

-- 1. Snapshot status (STABLE, SECURITY INVOKER, no writes) ------------------------------------------------------------
create function public.backup_snapshot_status(p_as_of timestamptz default now())
returns jsonb
language plpgsql
stable
security invoker
set search_path = public
as $function$
declare
  g          record;
  v_utc      timestamp;
  v_due      time;
  v_expected date;
  v_rows     integer;
  v_ok       boolean;
  v_status   text;
  v_last_at  timestamptz;
  v_last_dt  date;
begin
  -- SB-875: is there a snapshot for the UTC day that should have one by p_as_of? Pure read, no writes.
  -- Rules (spec 2.2): the expected date is p_as_of's UTC date, or the day before while the UTC time is before
  -- meta.snapshot_due_utc (default 05:15). A row's date is snapshot_date, or started_at's UTC date when the run
  -- failed before naming its snapshot. ok = a success row with data_bytes > 0 for that date; failed = rows for that
  -- date but none ok; missing = no row for that date. Only rows started at or before p_as_of count (point in time).
  select r.job, r.meta, r.monitor_from into g
    from scheduled_job_registry r
   where r.enabled and r.telemetry = 'backup_runs'
   order by r.job
   limit 1;
  if not found then
    return jsonb_build_object('job', null, 'expected_date', null, 'due_utc', null,
                              'as_of', to_char(p_as_of at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                              'status', 'not_monitored', 'rows_for_date', 0,
                              'last_success_started_at', null, 'last_success_snapshot_date', null);
  end if;

  v_utc := p_as_of at time zone 'UTC';
  v_due := coalesce((g.meta->>'snapshot_due_utc')::time, time '05:15');
  v_expected := v_utc::date - case when v_utc::time < v_due then 1 else 0 end;

  select count(*)::integer, coalesce(bool_or(b.conclusion = 'success' and coalesce(b.data_bytes, 0) > 0), false)
    into v_rows, v_ok
    from backup_runs b
   where coalesce(b.snapshot_date, (b.started_at at time zone 'UTC')::date) = v_expected
     and b.started_at <= p_as_of;

  select b.started_at, b.snapshot_date into v_last_at, v_last_dt
    from backup_runs b
   where b.conclusion = 'success' and b.started_at <= p_as_of
   order by b.started_at desc, b.id desc
   limit 1;

  v_status := case when p_as_of < g.monitor_from then 'not_monitored'
                   when v_ok then 'ok'
                   when v_rows > 0 then 'failed'
                   else 'missing' end;

  return jsonb_build_object('job', g.job, 'expected_date', v_expected, 'due_utc', to_char(v_due, 'HH24:MI'),
                            'as_of', to_char(p_as_of at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                            'status', v_status, 'rows_for_date', v_rows,
                            'last_success_started_at', to_char(v_last_at at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                            'last_success_snapshot_date', v_last_dt);
end
$function$;

revoke all on function public.backup_snapshot_status(timestamptz) from public, anon, authenticated;
grant execute on function public.backup_snapshot_status(timestamptz) to service_role;

comment on function public.backup_snapshot_status(timestamptz) is
  'SB-875: snapshot status for the expected UTC date of the enabled backup_runs-telemetry job (ok, failed, missing, not_monitored). Read-only. Used by cron_health_check() and the backup-recovery task.';

-- 2. cron_health_check: backup block only (backup.missing gains rule, expected_date, status) -----------------------
create or replace function public.cron_health_check()
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_failures jsonb;
  v_stale jsonb;
  v_missing jsonb;
  v_stuck jsonb;
  v_run_failed jsonb;
  v_off_standard jsonb;
  v_registry jsonb;
  v_backup_missing jsonb;
  v_backup_failed jsonb;
  v_backup jsonb;
  v_snapshot jsonb;
  v_sql_audit jsonb;
  v_summary text;
begin
  -- Failed runs in the last 24h
  select coalesce(jsonb_agg(jsonb_build_object('job', j.jobname, 'at', d.end_time, 'error', left(d.return_message, 200)) order by d.end_time desc), '[]'::jsonb)
    into v_failures
  from cron.job_run_details d join cron.job j on j.jobid=d.jobid
  where d.end_time > now() - interval '24 hours' and d.status = 'failed';

  -- Active jobs that have not run at all in the last 25h (scheduler-dead detection).
  -- Catches the failure mode a failure-log check misses: a job that silently stopped firing.
  select coalesce(jsonb_agg(jsonb_build_object('job', j.jobname, 'schedule', j.schedule)), '[]'::jsonb)
    into v_stale
  from cron.job j
  where j.active
    and not exists (select 1 from cron.job_run_details d
                    where d.jobid=j.jobid and d.start_time > now() - interval '25 hours');

  -- SB-661: scheduled tasks that report through agent_runs (scheduled_job_registry.telemetry = 'agent_runs').
  select coalesce(jsonb_agg(jsonb_build_object('job', g.job, 'host', g.host, 'max_gap_hours', g.max_gap_hours,
           'last_run', (select max(r.started_at) from agent_runs r where r.run_metadata->>'registry_job' = g.job))
           order by g.job), '[]'::jsonb)
    into v_missing
  from scheduled_job_registry g
  where g.enabled and g.telemetry = 'agent_runs'
    and g.monitor_from < now() - g.max_gap_hours * interval '1 hour'
    and not exists (select 1 from agent_runs r
                    where r.run_metadata->>'registry_job' = g.job
                      and r.started_at > now() - g.max_gap_hours * interval '1 hour');

  select coalesce(jsonb_agg(jsonb_build_object('job', r.run_metadata->>'registry_job', 'run_id', r.id, 'started_at', r.started_at)
           order by r.started_at), '[]'::jsonb)
    into v_stuck
  from agent_runs r
  where r.run_metadata ? 'registry_job' and r.status = 'running' and r.started_at < now() - interval '2 hours';

  select coalesce(jsonb_agg(jsonb_build_object('job', r.run_metadata->>'registry_job', 'run_id', r.id, 'status', r.status,
           'at', coalesce(r.finished_at, r.started_at), 'error', left(r.error_message, 200))
           order by coalesce(r.finished_at, r.started_at) desc), '[]'::jsonb)
    into v_run_failed
  from agent_runs r
  where r.run_metadata ? 'registry_job' and r.status in ('failed', 'timeout')
    and coalesce(r.finished_at, r.started_at) > now() - interval '24 hours';

  -- Declared state only: the live connectors are read from list_triggers by a prompt step.
  select coalesce(jsonb_agg(jsonb_build_object('job', g.job, 'host', g.host, 'connectors', g.connectors) order by g.job), '[]'::jsonb)
    into v_off_standard
  from scheduled_job_registry g
  where g.enabled and g.host in ('cloud', 'mac')
    and g.connectors is distinct from array['0be37871-004b-4f8a-8ee4-ae3313b8884b']::text[];

  v_registry := jsonb_build_object('missing', v_missing, 'stuck', v_stuck, 'failed', v_run_failed,
                                   'off_standard_connectors', v_off_standard);

  -- SB-822: jobs that report through public.backup_runs (telemetry = 'backup_runs', the nightly GitHub backup).
  -- missing: no success row within max_gap_hours (covers a run that never happened and a run that failed),
  -- SB-875: or no row at all for the expected UTC snapshot date (public.backup_snapshot_status(now())).
  -- One entry per job; rule = '26h', 'snapshot_date' or 'both'. A 'failed' snapshot status stays under failed.
  begin
    v_snapshot := public.backup_snapshot_status(now());
  exception when others then
    v_snapshot := jsonb_build_object('status', 'error', 'error', left(sqlerrm, 200));
  end;
  select coalesce(jsonb_agg(jsonb_build_object('job', x.job, 'host', x.host, 'max_gap_hours', x.max_gap_hours,
           'last_success', (select max(b.started_at) from backup_runs b where b.conclusion = 'success'),
           'last_row', (select max(b.started_at) from backup_runs b),
           'rule', case when x.r26 and x.rsnap then 'both' when x.r26 then '26h' else 'snapshot_date' end,
           'expected_date', case when x.job = v_snapshot->>'job' then v_snapshot->'expected_date' end,
           'status', case when x.job = v_snapshot->>'job' then v_snapshot->'status' end)
           order by x.job), '[]'::jsonb)
    into v_backup_missing
  from (select g.job, g.host, g.max_gap_hours,
               (g.monitor_from < now() - g.max_gap_hours * interval '1 hour'
                and not exists (select 1 from backup_runs b
                                where b.conclusion = 'success'
                                  and b.started_at > now() - g.max_gap_hours * interval '1 hour')) as r26,
               coalesce(g.job = v_snapshot->>'job' and v_snapshot->>'status' = 'missing', false) as rsnap
          from scheduled_job_registry g
         where g.enabled and g.telemetry = 'backup_runs') x
  where x.r26 or x.rsnap;

  -- failed: non-success rows of the last 24h that no later success has superseded.
  select coalesce(jsonb_agg(jsonb_build_object('run_id', b.run_id, 'run_attempt', b.run_attempt, 'conclusion', b.conclusion,
           'started_at', b.started_at, 'snapshot_date', b.snapshot_date)
           order by b.started_at desc), '[]'::jsonb)
    into v_backup_failed
  from backup_runs b
  where b.conclusion <> 'success' and b.started_at > now() - interval '24 hours'
    and exists (select 1 from scheduled_job_registry g where g.enabled and g.telemetry = 'backup_runs')
    and not exists (select 1 from backup_runs s where s.conclusion = 'success' and s.started_at > b.started_at);

  v_backup := jsonb_build_object('missing', v_backup_missing, 'failed', v_backup_failed);
  if v_snapshot ? 'error' then
    v_backup := v_backup || jsonb_build_object('snapshot_error', v_snapshot->'error');
  end if;

  -- SB-662 (WP9a, WP3 extension point): SQL audit integrity check and 24 h digest; each writes its own activity_log row.
  begin
    v_sql_audit := jsonb_build_object('integrity', public.sql_audit_integrity(), 'digest_unattributed', public.sql_audit_daily_digest()->'unattributed');
  exception when others then
    v_sql_audit := jsonb_build_object('error', left(sqlerrm, 200));
  end;

  v_summary := case
    when jsonb_array_length(v_failures)=0 and jsonb_array_length(v_stale)=0
     and jsonb_array_length(v_missing)=0 and jsonb_array_length(v_stuck)=0 and jsonb_array_length(v_run_failed)=0
     and jsonb_array_length(v_backup_missing)=0 and jsonb_array_length(v_backup_failed)=0
      then 'Cron health: all clear — every active job ran, zero failures in 24h; no scheduled task missing, stuck or failed.'
    else format('Cron health: %s failed run(s), %s silent job(s) in 24h; scheduled tasks: %s missing, %s stuck, %s failed.',
                jsonb_array_length(v_failures), jsonb_array_length(v_stale),
                jsonb_array_length(v_missing), jsonb_array_length(v_stuck), jsonb_array_length(v_run_failed))
  end
  || case when jsonb_array_length(v_backup_missing) > 0 or jsonb_array_length(v_backup_failed) > 0
          then format(' Nightly backup: %s missing, %s failed (SB-822).', jsonb_array_length(v_backup_missing), jsonb_array_length(v_backup_failed))
          else '' end
  || case when jsonb_array_length(v_off_standard) > 0
          then format(' Separately, connector standard: %s cloud/Mac task(s) declared off-standard (SB-657).', jsonb_array_length(v_off_standard))
          else '' end
  || case when coalesce(v_sql_audit->'integrity'->>'status', 'ERROR') <> 'OK'
          then format(' SQL audit integrity: %s (SB-662).', coalesce(v_sql_audit->'integrity'->>'status', 'ERROR'))
          else '' end;

  -- One row per day, clean or not: silence must be distinguishable from a dead monitor.
  insert into activity_log (project_id, user_id, agent_name, action, target_table, summary, meta)
  values ('a07a7f3d-722f-468f-81fa-84e2c5fba704','5ecbd44a-a3e2-4363-9133-dff3851ba0f5',
          'System','commented','cron_health', v_summary,
          jsonb_build_object('artifact','cron_health','failures',v_failures,'silent_jobs',v_stale,'registry',v_registry,'backup',v_backup,'sql_audit',v_sql_audit));

  return jsonb_build_object('summary', v_summary, 'failures', v_failures, 'silent_jobs', v_stale, 'registry', v_registry, 'backup', v_backup, 'sql_audit', v_sql_audit);
end $function$;

-- 3. Registry: due time for the snapshot-date rule -----------------------------------------------------------------
update public.scheduled_job_registry
   set meta = meta || jsonb_build_object('snapshot_due_utc', '05:15')
 where job = 'supabase-daily-backup';

-- 4. Post-checks (raise rolls the whole migration back) ------------------------------------------------------------
do $sb875post$
declare
  v_s jsonb;
begin
  if (select md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.backup_snapshot_status(timestamptz)'::pg_catalog.regprocedure)
     is distinct from '6ccd898b53f8596d1f9896312e6029b6' then
    raise exception 'SB-875 post: backup_snapshot_status prosrc is not 6ccd898b';
  end if;
  if (select md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.cron_health_check()'::pg_catalog.regprocedure)
     is distinct from '728994e26bf8fbed88bde33ccacc5c66' then
    raise exception 'SB-875 post: cron_health_check prosrc is not 728994e2';
  end if;
  if exists (select 1 from pg_catalog.pg_proc p
              where p.oid in ('public.backup_snapshot_status(timestamptz)'::pg_catalog.regprocedure,
                              'public.cron_health_check()'::pg_catalog.regprocedure)
                and (select pg_catalog.array_agg(x::text order by x::text) from pg_catalog.unnest(p.proacl) x)
                    is distinct from array['postgres=X/postgres', 'service_role=X/postgres']) then
    raise exception 'SB-875 post: ACL of backup_snapshot_status or cron_health_check is not {postgres=X/postgres,service_role=X/postgres}';
  end if;
  if (select p.provolatile::text || p.prosecdef::text || pg_catalog.array_to_string(p.proconfig, ',')
        from pg_catalog.pg_proc p where p.oid = 'public.backup_snapshot_status(timestamptz)'::pg_catalog.regprocedure)
     is distinct from 'sfalsesearch_path=public' then
    raise exception 'SB-875 post: backup_snapshot_status must be STABLE, SECURITY INVOKER, search_path=public';
  end if;
  if (select p.provolatile::text || p.prosecdef::text || pg_catalog.array_to_string(p.proconfig, ',')
        from pg_catalog.pg_proc p where p.oid = 'public.cron_health_check()'::pg_catalog.regprocedure)
     is distinct from 'vtruesearch_path=public' then
    raise exception 'SB-875 post: cron_health_check must stay VOLATILE, SECURITY DEFINER, search_path=public';
  end if;
  if (select md5(r.meta::text) from public.scheduled_job_registry r where r.job = 'supabase-daily-backup')
     is distinct from '440243622ceaf8c3315aa169c51cdabd' then
    raise exception 'SB-875 post: registry supabase-daily-backup meta is not 44024362';
  end if;
  -- smoke (read-only): an as_of before monitor_from is not_monitored; the function returns every documented key
  v_s := public.backup_snapshot_status('2000-01-01T00:00:00Z'::timestamptz);
  if v_s->>'status' is distinct from 'not_monitored'
     or (select pg_catalog.count(*) from pg_catalog.jsonb_object_keys(v_s)) <> 8 then
    raise exception 'SB-875 post: smoke call returned %', v_s;
  end if;
  raise notice 'SB-875 phase 1 applied: backup_snapshot_status %, cron_health_check % -> %, registry meta % -> %',
    '6ccd898b', '66103392', '728994e2', '03229370', '44024362';
end
$sb875post$;
-- ===== END SHARED BODY =====
;
