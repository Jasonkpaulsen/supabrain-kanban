-- ============================================================================
-- SB-902 migration_PROD.sql: sb902_backup_0203et_alignment, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-12.
-- cron_health_check and backup_snapshot_status key off the first successful backup of the UTC day: backup_snapshot_status 6ccd898b -> fbcb0a92 (adds first_success_started_at; default due 05:15 -> 08:00 = 03:00 EST; status rules unchanged), cron_health_check 728994e2 -> 8556c8ae (26h rule from the newest day's first success; a late run after the day's first success is not a failure). Registry meta 44024362 (live snapshot_due_utc 05:15) is untouched here: its 08:00 change is its own package.
-- Design: Jason 16:48/16:49 ET (words/jason-2026-12-12-1648-backup-timing.txt 82909128: backups from 02:03 ET, verification after) on top of D9 (words/jason-2026-12-12-1623-d9.txt 0dde1100 line 2; JARVIS decision db65a6dd); spec sprint_l3/SB-902/timing-spec-2026-12-12.md. Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb902_backup_0203et_alignment with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-902', true);

-- WORDS (basis words, as SB-889): Jason's own words recorded with public.audit_record_jason_decision on SB-902, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-902 v2 production apply: migration_PROD.sql md5 7d64d6e3 (backup_snapshot_status 6ccd898b→fbcb0a92, cron_health_check 728994e2→8556c8ae; registry meta 44024362 untouched, snapshot due stays 05:15), then cron_health_PROD.sql md5 bba9f461 (cron-health-daily jobid 10 and its registry row 55 7→45 8 UTC); if the morning backup reading or the cron health row goes wrong, roll back with rollback_PROD.sql md5 207495fa and cron_health_rollback_PROD.sql md5 577edae7.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-13T10:24:00-05:00'::timestamptz;
  v_id    uuid;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-902: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-902', '6ccd898b', 'fbcb0a92', '728994e2', '8556c8ae']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-902: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-902', '6ccd898b', 'fbcb0a92', '728994e2', '8556c8ae'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said < pg_catalog.now() - interval '24 hours' or v_said > pg_catalog.now() + interval '5 minutes' then
    raise exception 'SB-902: migration_PROD.sql: said_at % must be within the last 24 hours and at most 5 minutes ahead. Nothing was applied.', v_said using errcode = '22023';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-902: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('ae9ba86c-a2a4-4a0e-b6ba-8245de942242'::uuid, 2, 'engineering_execution', 'approved', v_quote, v_said,
                                             'SB-902 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-902 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-902: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-902: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-902: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = 'b36e13c845108a16696ad1bd6c270153'
     and l.migration_name ~ '^sb902_backup_0203et_alignment(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-902): no TEST migration with stored md5 b36e13c8 named like ^sb902_backup_0203et_alignment(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb902_backup_0203et_alignment_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-902): TEST was rolled back after % (%); re-apply on TEST (sb902_backup_0203et_alignment_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-902): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- SB-902: backup_snapshot_status 6ccd898b -> fbcb0a92, cron_health_check 728994e2 -> 8556c8ae.
-- CREATE OR REPLACE only (signatures, owner, ACL, volatility, SECURITY DEFINER/INVOKER and search_path unchanged; asserted).
-- Registry meta (snapshot_due_utc, md5 44024362) is not touched.

do $chk$
declare
  v_bss text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.backup_snapshot_status(timestamp with time zone)'));
  v_chc text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.cron_health_check()'));
  v_fp  jsonb := (select pg_catalog.jsonb_object_agg(o.category || ':' || o.object_key, o.fp) from public.audit_env_fp_objects() o
                   where (o.category || ':' || o.object_key) in ('function_attr:public.backup_snapshot_status(p_as_of timestamp with time zone)', 'function_attr:public.cron_health_check()',
                                                                 'acl:function:public.backup_snapshot_status(p_as_of timestamp with time zone)', 'acl:function:public.cron_health_check()'));
begin
  if v_bss is distinct from '6ccd898b53f8596d1f9896312e6029b6' or v_chc is distinct from '728994e26bf8fbed88bde33ccacc5c66' then
    raise exception 'SB-902 preflight: the functions are not at their starting bodies 6ccd898b / 728994e2 (backup_snapshot_status %, cron_health_check %). Nothing was applied.',
      coalesce(v_bss, 'absent'), coalesce(v_chc, 'absent') using errcode = '55000';
  end if;
  if v_fp is distinct from pg_catalog.jsonb_build_object(
       'function_attr:public.backup_snapshot_status(p_as_of timestamp with time zone)', '547013aeca7a16b7f0c538b7e5cdef3f', 'function_attr:public.cron_health_check()', '562ab37679e110f9d7cf5a787dee191f',
       'acl:function:public.backup_snapshot_status(p_as_of timestamp with time zone)', '6d080cde71ba23dd27a1be7d2e844c7c', 'acl:function:public.cron_health_check()', '6d080cde71ba23dd27a1be7d2e844c7c') then
    raise exception 'SB-902 preflight: attribute or ACL fingerprints are not the expected ones: %. Nothing was applied.', v_fp using errcode = '55000';
  end if;
  raise notice 'SB-902 preflight: backup_snapshot_status %, cron_health_check %, attributes and ACLs unchanged', left(v_bss, 8), left(v_chc, 8);
end
$chk$;

create or replace function public.backup_snapshot_status(p_as_of timestamp with time zone default now())
 returns jsonb
 language plpgsql
 stable
 set search_path to 'public'
as $sb902$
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
  v_first_at timestamptz;
begin
  -- SB-875: is there a snapshot for the UTC day that should have one by p_as_of? Pure read, no writes.
  -- Rules (spec 2.2): the expected date is p_as_of's UTC date, or the day before while the UTC time is before
  -- meta.snapshot_due_utc (default 08:00). A row's date is snapshot_date, or started_at's UTC date when the run
  -- failed before naming its snapshot. ok = a success row with data_bytes > 0 for that date; failed = rows for that
  -- date but none ok; missing = no row for that date. Only rows started at or before p_as_of count (point in time).
  -- SB-902: first_success_started_at = the first ok row (success, data_bytes > 0) for the expected date: when the day was
  -- first covered (the 07:03Z = 02:03 EST backup.yml cron, or backup-recovery's dispatch after the due time when GitHub
  -- fires the cron late). The status rules are unchanged; backup-recovery dispatches on 'missing' after the due time.
  -- SB-902 v2 (Jason 12-12 16:49 ET, backups from 02:03 ET, verification after): the default due is 08:00 (03:00 EST),
  -- after the 02:00-03:00 ET backup window. meta.snapshot_due_utc (scheduled_job_registry) still wins when it is set.
  select r.job, r.meta, r.monitor_from into g
    from scheduled_job_registry r
   where r.enabled and r.telemetry = 'backup_runs'
   order by r.job
   limit 1;
  if not found then
    return jsonb_build_object('job', null, 'expected_date', null, 'due_utc', null,
                              'as_of', to_char(p_as_of at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                              'status', 'not_monitored', 'rows_for_date', 0,
                              'last_success_started_at', null, 'last_success_snapshot_date', null,
                              'first_success_started_at', null);
  end if;

  v_utc := p_as_of at time zone 'UTC';
  v_due := coalesce((g.meta->>'snapshot_due_utc')::time, time '08:00');
  v_expected := v_utc::date - case when v_utc::time < v_due then 1 else 0 end;

  select count(*)::integer, coalesce(bool_or(b.conclusion = 'success' and coalesce(b.data_bytes, 0) > 0), false)
    into v_rows, v_ok
    from backup_runs b
   where coalesce(b.snapshot_date, (b.started_at at time zone 'UTC')::date) = v_expected
     and b.started_at <= p_as_of;

  select min(b.started_at) into v_first_at
    from backup_runs b
   where coalesce(b.snapshot_date, (b.started_at at time zone 'UTC')::date) = v_expected
     and b.started_at <= p_as_of
     and b.conclusion = 'success' and coalesce(b.data_bytes, 0) > 0;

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
                            'last_success_snapshot_date', v_last_dt,
                            'first_success_started_at', to_char(v_first_at at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'));
end
$sb902$;

create or replace function public.cron_health_check()
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public'
as $sb902$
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
  v_first_day date;
  v_first_at timestamptz;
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
  -- SB-902: the 26h rule keys off the FIRST successful backup of the newest snapshot day (first_success), not the newest
  -- success. GitHub fires the 02:47Z cron 8-16 h late, after backup-recovery (05:29Z) has covered the day, so a late
  -- second snapshot no longer restarts the clock: a missing next day trips at first backup + 26 h (about 07:30Z),
  -- before this check's 07:55Z run. The snapshot_date rule is unchanged (backup_snapshot_status, snapshot_due_utc).
  select d.day, d.first_at into v_first_day, v_first_at
    from (select coalesce(b.snapshot_date, (b.started_at at time zone 'UTC')::date) as day, min(b.started_at) as first_at
            from backup_runs b
           where b.conclusion = 'success'
           group by 1) d
   order by d.day desc
   limit 1;
  begin
    v_snapshot := public.backup_snapshot_status(now());
  exception when others then
    v_snapshot := jsonb_build_object('status', 'error', 'error', left(sqlerrm, 200));
  end;
  select coalesce(jsonb_agg(jsonb_build_object('job', x.job, 'host', x.host, 'max_gap_hours', x.max_gap_hours,
           'last_success', (select max(b.started_at) from backup_runs b where b.conclusion = 'success'),
           'last_row', (select max(b.started_at) from backup_runs b),
           'first_success', v_first_at, 'first_success_date', v_first_day,
           'rule', case when x.r26 and x.rsnap then 'both' when x.r26 then '26h' else 'snapshot_date' end,
           'expected_date', case when x.job = v_snapshot->>'job' then v_snapshot->'expected_date' end,
           'status', case when x.job = v_snapshot->>'job' then v_snapshot->'status' end)
           order by x.job), '[]'::jsonb)
    into v_backup_missing
  from (select g.job, g.host, g.max_gap_hours,
               (g.monitor_from < now() - g.max_gap_hours * interval '1 hour'
                and (v_first_at is null or v_first_at <= now() - g.max_gap_hours * interval '1 hour')) as r26,
               coalesce(g.job = v_snapshot->>'job' and v_snapshot->>'status' = 'missing', false) as rsnap
          from scheduled_job_registry g
         where g.enabled and g.telemetry = 'backup_runs') x
  where x.r26 or x.rsnap;

  -- failed: non-success rows of the last 24h that no later success has superseded.
  -- SB-902: nor a run on a snapshot day whose first successful backup came before it (a late duplicate cron run that
  -- fails or is cancelled after the day is covered is not a missed backup).
  select coalesce(jsonb_agg(jsonb_build_object('run_id', b.run_id, 'run_attempt', b.run_attempt, 'conclusion', b.conclusion,
           'started_at', b.started_at, 'snapshot_date', b.snapshot_date)
           order by b.started_at desc), '[]'::jsonb)
    into v_backup_failed
  from backup_runs b
  where b.conclusion <> 'success' and b.started_at > now() - interval '24 hours'
    and exists (select 1 from scheduled_job_registry g where g.enabled and g.telemetry = 'backup_runs')
    and not exists (select 1 from backup_runs s where s.conclusion = 'success' and s.started_at > b.started_at)
    and not exists (select 1 from backup_runs s where s.conclusion = 'success' and s.started_at < b.started_at
                      and coalesce(s.snapshot_date, (s.started_at at time zone 'UTC')::date)
                          = coalesce(b.snapshot_date, (b.started_at at time zone 'UTC')::date));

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
end $sb902$;

do $chk$
declare
  v_bss text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.backup_snapshot_status(timestamp with time zone)'));
  v_chc text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.cron_health_check()'));
  v_fp  jsonb := (select pg_catalog.jsonb_object_agg(o.category || ':' || o.object_key, o.fp) from public.audit_env_fp_objects() o
                   where (o.category || ':' || o.object_key) in ('function_attr:public.backup_snapshot_status(p_as_of timestamp with time zone)', 'function_attr:public.cron_health_check()',
                                                                 'acl:function:public.backup_snapshot_status(p_as_of timestamp with time zone)', 'acl:function:public.cron_health_check()'));
begin
  if v_bss is distinct from 'fbcb0a92696117433eddacfb6ac44083' or v_chc is distinct from '8556c8ae9db090279cea2542b046a8a6' then
    raise exception 'SB-902 post-check: the new bodies are not fbcb0a92 / 8556c8ae (backup_snapshot_status %, cron_health_check %). Nothing was applied.',
      coalesce(v_bss, 'absent'), coalesce(v_chc, 'absent') using errcode = '55000';
  end if;
  if v_fp is distinct from pg_catalog.jsonb_build_object(
       'function_attr:public.backup_snapshot_status(p_as_of timestamp with time zone)', '547013aeca7a16b7f0c538b7e5cdef3f', 'function_attr:public.cron_health_check()', '562ab37679e110f9d7cf5a787dee191f',
       'acl:function:public.backup_snapshot_status(p_as_of timestamp with time zone)', '6d080cde71ba23dd27a1be7d2e844c7c', 'acl:function:public.cron_health_check()', '6d080cde71ba23dd27a1be7d2e844c7c') then
    raise exception 'SB-902 post-check: attribute or ACL fingerprints are not the expected ones: %. Nothing was applied.', v_fp using errcode = '55000';
  end if;
  raise notice 'SB-902 post-check: backup_snapshot_status %, cron_health_check %, attributes and ACLs unchanged', left(v_bss, 8), left(v_chc, 8);
end
$chk$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-902 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-902';
  c_wi       constant uuid := 'ae9ba86c-a2a4-4a0e-b6ba-8245de942242';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl:function):public\.(backup_snapshot_status|cron_health_check)\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := '7d64d6e3fc315d5a617fd335f8fec621';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-902', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
