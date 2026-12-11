select set_config('application_name', 'attended:jason:SB-662', true) ;
-- SB-662 step 2: P07 hook. cron_health_check() as live on PROD at 2026-11-20 00:20 ET (md5 f74e093f88cb1da28281d589d4be9188, includes SB-822),
-- plus one guarded block after the backup section that calls sql_audit_integrity() and sql_audit_daily_digest() (each writes its own
-- activity_log row) and carries their outcome in meta.sql_audit and the return value. A fault there is caught so the cron health row is never lost.
CREATE OR REPLACE FUNCTION public.cron_health_check()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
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
  -- missing: no success row within max_gap_hours (covers a run that never happened and a run that failed).
  select coalesce(jsonb_agg(jsonb_build_object('job', g.job, 'host', g.host, 'max_gap_hours', g.max_gap_hours,
           'last_success', (select max(b.started_at) from backup_runs b where b.conclusion = 'success'),
           'last_row', (select max(b.started_at) from backup_runs b))
           order by g.job), '[]'::jsonb)
    into v_backup_missing
  from scheduled_job_registry g
  where g.enabled and g.telemetry = 'backup_runs'
    and g.monitor_from < now() - g.max_gap_hours * interval '1 hour'
    and not exists (select 1 from backup_runs b
                    where b.conclusion = 'success'
                      and b.started_at > now() - g.max_gap_hours * interval '1 hour');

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
end $function$
;
;
