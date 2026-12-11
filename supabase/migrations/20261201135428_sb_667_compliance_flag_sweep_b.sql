select set_config('application_name', 'attended:SB-667', true) ;
-- SB-667 part B (REBASED from package 47ab1dfe md5 bfec41fa, rebase note ae937976, design option C c2d72b19).
-- Package steps 3-5 plus option C item 2. Changes from the package text: registry telemetry 'cron.job_run_details' -> 'cron'
-- (scheduled_job_registry_telemetry_check allows pending|agent_runs|cron|backup_runs; the package value raised 23514), and
-- compliance_screened is read as text (9 rows hold 'no_impact'; the boolean cast raises 22P02 on a screened-but-unflagged item).
-- Steps 2-4 need pg_cron and run on production only; on TEST (no pg_cron) they are no-ops, so one text serves both.
-- 1. option C item 2: the flagger reads compliance_screened as text (the only change from part A, prosrc 2bf4b7aa)
create or replace function public.compliance_flag_sweep(p_dry boolean default true)
returns table(work_item_id uuid, ticket_code text, matched text[], applied boolean)
language plpgsql security definer set search_path = public as $f$
#variable_conflict use_column
declare v_cfg jsonb ;
begin
  select r.meta into v_cfg from public.reference_items r
   where r.meta->>'config_key' = 'compliance_flag_sweep' and coalesce(r.archived,false) = false
   order by r.updated_at desc limit 1 ;
  if v_cfg is null or jsonb_array_length(coalesce(v_cfg->'keywords','[]'::jsonb)) = 0 then
    raise exception 'compliance_flag_sweep: config row missing or keyword list empty' using errcode = 'P0002' ;
  end if ;
  return query
  with cand as (
    select w.id as h_id, w.ticket_code as h_code,
           array(select k from jsonb_array_elements_text(v_cfg->'keywords') k
                  where (coalesce(w.title,'') || ' ' || coalesce(w.description,'')) ilike '%' || k || '%') as h_hits
      from public.work_items w
     where split_part(w.ticket_code, '-', 1) in (select jsonb_array_elements_text(v_cfg->'scope_prefixes'))
       and w.status not in ('done','cancelled','archived')
       and coalesce((w.meta->>'compliance_flagged')::boolean, false) = false
       and coalesce(w.meta->>'compliance_screened','false') in ('false','') ),
  hits as (select * from cand where cardinality(h_hits) > 0),
  upd as (
    update public.work_items w
       set meta = coalesce(w.meta,'{}'::jsonb) || jsonb_build_object(
             'compliance_flagged', true, 'flagged_by', 'compliance_flag_sweep',
             'flagged_date', to_char(now() at time zone 'America/New_York', 'YYYY-MM-DD'))
      from hits
     where w.id = hits.h_id and not p_dry
    returning w.id )
  select h.h_id, h.h_code, h.h_hits, (not p_dry) from hits h order by h.h_code ;
end $f$ ;
revoke all on function public.compliance_flag_sweep(boolean) from public, anon, authenticated ;
-- 2. pg_cron P10 (package step 3; production only)
do $d$
begin
  if to_regnamespace('cron') is not null then
    if not exists (select 1 from pg_catalog.pg_class c where c.relnamespace = 'cron'::regnamespace and c.relname = 'job') then
      raise exception 'SB-667 part B: cron schema present but cron.job missing' ;
    end if ;
    execute $e$select cron.schedule('compliance-flag-daily', '10 8 * * *', 'select count(*) from public.compliance_flag_sweep(false)')
               where not exists (select 1 from cron.job where jobname = 'compliance-flag-daily')$e$ ;
  end if ;
end $d$ ;
-- 3. registry row (package step 4; guard object; telemetry 'cron'; only where pg_cron exists)
insert into public.scheduled_job_registry (job, name, host, cron_jobname, schedule, tz, expected_runs_per_day, max_gap_hours, telemetry, enabled, owner, notes, meta)
select 'compliance-flag-daily', 'Compliance flag sweep (P10)', 'pg_cron', 'compliance-flag-daily', '10 8 * * *', 'UTC', 1, 26,
       'cron', true, 'SupaBrain Operations PM',
       'SB-667 WP8: deterministic compliance flagger; scope and keywords from the compliance_flag_sweep config row.',
       jsonb_build_object('ticket', 'SB-667', 'design', 'claude/SB-optimized-schedule-design-2026-10-29.md section 6 WP8')
where to_regnamespace('cron') is not null
  and not exists (select 1 from public.scheduled_job_registry where job = 'compliance-flag-daily') ;
-- 4. retire the disabled daily LLM row (package step 5; no re-plan)
update public.scheduled_job_registry
   set meta = coalesce(meta,'{}'::jsonb) || jsonb_build_object('retired_at', now(), 'retired_by_ticket', 'SB-667', 'replaced_by', 'compliance-flag-daily')
 where job = 'license-sentinel-daily' and enabled = false and to_regnamespace('cron') is not null ;;
