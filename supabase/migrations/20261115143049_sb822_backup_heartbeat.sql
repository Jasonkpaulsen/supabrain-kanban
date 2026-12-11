-- SB-822 migration: backup heartbeat. Package md5 6d02be47 (template). Applied on Jason's words 2026-11-15 09:29 ET.
do $sb822$
declare
  v_quote   text := 'Apply SB-822: the backup heartbeat migration, the backup.yml heartbeat step and the JARVIS morning sweep line.';
  v_said_at text := '2026-11-15T09:29:00-05:00';
  v_md5     text;
  v_n       int;
begin
  if not exists (select 1 from public.work_items w where w.id = '58894ee4-bccf-4d7b-a3c7-ec3a3f1f16f3'::uuid and w.ticket_code = 'SB-822') then
    raise exception 'SB-822: work item 58894ee4-bccf-4d7b-a3c7-ec3a3f1f16f3 is not SB-822 here. Nothing was changed.';
  end if;

  select md5(pg_get_functiondef('public.cron_health_check()'::regprocedure)) into v_md5;
  if v_md5 is distinct from '480d4cc8f4f46e4f1b1639f5984c51d5' then
    raise exception 'SB-822: cron_health_check is not the expected build (md5 %, expected 480d4cc8f4f46e4f1b1639f5984c51d5). Nothing was changed.', v_md5;
  end if;
  select md5(string_agg(conname || '=' || pg_get_constraintdef(oid), '|' order by conname)) from pg_catalog.pg_constraint where conrelid = 'public.scheduled_job_registry'::regclass and conname in ('scheduled_job_registry_host_check', 'scheduled_job_registry_host_ids', 'scheduled_job_registry_telemetry_check') into v_md5;
  if v_md5 is distinct from 'b74e38fae6020230e5c8e276eebcb7bf' then
    raise exception 'SB-822: scheduled_job_registry constraints are not the expected build (md5 %, expected b74e38fae6020230e5c8e276eebcb7bf). Nothing was changed.', v_md5;
  end if;
  if to_regclass('public.backup_runs') is not null or to_regprocedure('public.backup_runs_insert_only()') is not null then
    raise exception 'SB-822: public.backup_runs or backup_runs_insert_only() already exists. Nothing was changed.';
  end if;
  if exists (select 1 from public.scheduled_job_registry where job = 'supabase-daily-backup') then
    raise exception 'SB-822: registry row supabase-daily-backup already exists. Nothing was changed.';
  end if;

  perform public.ddl_arm_override('58894ee4-bccf-4d7b-a3c7-ec3a3f1f16f3'::uuid, v_quote, v_said_at::timestamptz);

  create table public.backup_runs (
    id            bigint generated always as identity primary key,
    run_id        bigint not null check (run_id > 0),
    run_attempt   integer not null default 1 check (run_attempt > 0),
    started_at    timestamptz not null,
    conclusion    text not null check (conclusion in ('success', 'failure', 'cancelled')),
    data_bytes    bigint check (data_bytes >= 0),
    schema_bytes  bigint check (schema_bytes >= 0),
    grant_count   integer check (grant_count >= 0),
    snapshot_date date,
    recorded_at   timestamptz not null default now(),
    constraint backup_runs_run_attempt_key unique (run_id, run_attempt)
  );
  comment on table public.backup_runs is 'SB-822: one heartbeat row per run of the open-brain-backups backup.yml workflow (last step, if: always()). Sizes and counts only, never dump content. Insert-only. Read by cron_health_check() through scheduled_job_registry job supabase-daily-backup.';
  alter table public.backup_runs enable row level security;
  revoke all on table public.backup_runs from public, anon, authenticated, service_role;
  revoke all on sequence public.backup_runs_id_seq from public, anon, authenticated, service_role;

  create function public.backup_runs_insert_only()
   returns trigger
   language plpgsql
   set search_path to ''
  as $fn$
  begin
    raise exception 'SB-822: public.backup_runs is insert-only (% refused)', tg_op using errcode = '42501';
  end
  $fn$;
  revoke all on function public.backup_runs_insert_only() from public, anon, authenticated, service_role;
  create trigger backup_runs_insert_only_row before update or delete on public.backup_runs
    for each row execute function public.backup_runs_insert_only();
  create trigger backup_runs_insert_only_truncate before truncate on public.backup_runs
    for each statement execute function public.backup_runs_insert_only();

  alter table public.scheduled_job_registry
    drop constraint scheduled_job_registry_host_check,
    add constraint scheduled_job_registry_host_check
      check (host = any (array['cloud', 'mac', 'pg_cron', 'launchd', 'github_actions'])),
    drop constraint scheduled_job_registry_host_ids,
    add constraint scheduled_job_registry_host_ids
      check (((host = any (array['cloud', 'mac'])) and (trigger_id is not null) and (cron_jobname is null))
          or ((host = 'pg_cron') and (cron_jobname is not null) and (trigger_id is null))
          or ((host = 'launchd') and (trigger_id is null) and (cron_jobname is null))
          or ((host = 'github_actions') and (trigger_id is null) and (cron_jobname is null))),
    drop constraint scheduled_job_registry_telemetry_check,
    add constraint scheduled_job_registry_telemetry_check
      check (telemetry = any (array['pending', 'agent_runs', 'cron', 'backup_runs']));

  insert into public.scheduled_job_registry (job, name, host, schedule, tz, expected_runs_per_day, max_gap_hours,
                                            telemetry, enabled, owner, notes, meta)
  values ('supabase-daily-backup', 'Supabase Daily Backup (GitHub Actions, open-brain-backups backup.yml)', 'github_actions',
          '0 3 * * *', 'UTC', 1, 26, 'backup_runs', true, 'Supabase Platform Engineer',
          'SB-822: the last step of backup.yml writes one public.backup_runs row per run (if: always()). cron_health_check() flags no success row within 26 h, or a failed run. staleness.yml (09:30 UTC) stays as the out-of-band backstop.',
          jsonb_build_object('ticket', 'SB-822', 'repo', 'open-brain-backups', 'workflow', '.github/workflows/backup.yml',
                             'backstop', '.github/workflows/staleness.yml'));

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
          else '' end;

  -- One row per day, clean or not: silence must be distinguishable from a dead monitor.
  insert into activity_log (project_id, user_id, agent_name, action, target_table, summary, meta)
  values ('a07a7f3d-722f-468f-81fa-84e2c5fba704','5ecbd44a-a3e2-4363-9133-dff3851ba0f5',
          'System','commented','cron_health', v_summary,
          jsonb_build_object('artifact','cron_health','failures',v_failures,'silent_jobs',v_stale,'registry',v_registry,'backup',v_backup));

  return jsonb_build_object('summary', v_summary, 'failures', v_failures, 'silent_jobs', v_stale, 'registry', v_registry, 'backup', v_backup);
end $function$;

  select md5(pg_get_functiondef('public.cron_health_check()'::regprocedure)) into v_md5;
  if v_md5 is distinct from 'f74e093f88cb1da28281d589d4be9188' then
    raise exception 'SB-822: post-check failed, cron_health_check md5 % (expected f74e093f88cb1da28281d589d4be9188). Rolled back.', v_md5;
  end if;
  select md5(string_agg(conname || '=' || pg_get_constraintdef(oid), '|' order by conname)) from pg_catalog.pg_constraint where conrelid = 'public.scheduled_job_registry'::regclass and conname in ('scheduled_job_registry_host_check', 'scheduled_job_registry_host_ids', 'scheduled_job_registry_telemetry_check') into v_md5;
  if v_md5 is distinct from '8c81bad738c7f73f024dacd595c17c67' then
    raise exception 'SB-822: post-check failed, constraints md5 % (expected 8c81bad738c7f73f024dacd595c17c67). Rolled back.', v_md5;
  end if;
  select count(*) into v_n from pg_catalog.pg_trigger t
   where t.tgrelid = 'public.backup_runs'::regclass and not t.tgisinternal and t.tgenabled = 'O'
     and t.tgfoid = 'public.backup_runs_insert_only()'::regprocedure;
  if v_n <> 2 or not (select c.relrowsecurity from pg_catalog.pg_class c where c.oid = 'public.backup_runs'::regclass)
     or has_table_privilege('anon', 'public.backup_runs', 'select,insert,update,delete')
     or has_table_privilege('authenticated', 'public.backup_runs', 'select,insert,update,delete') then
    raise exception 'SB-822: post-check failed, backup_runs guard incomplete (triggers %, RLS or client grants). Rolled back.', v_n;
  end if;
  raise notice 'SB-822 migration applied: cron_health_check md5 %, backup_runs created, supabase-daily-backup registered', v_md5;
end
$sb822$;;
