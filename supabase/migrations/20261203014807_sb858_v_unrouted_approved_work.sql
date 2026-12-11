-- ============================================================================
-- migration_PROD.sql : sb858_v_unrouted_approved_work (SB-858), PRODUCTION. NOT APPLIED.
-- Apply only after migration_TEST.sql is applied on TEST and TC-SB858-1..4 (v2 text) pass there (change-log rule 3).
-- Attended (the cloud lane has no TEST access); as ONE migration named sb858_v_unrouted_approved_work.
-- No ddl_arm_override: nothing in the body is caught by ddl_guard (spec section 6).
-- Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-858: migration_PROD.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb858_v_unrouted_approved_work (SB-858, ROUTING 1/2). Spec: SB-858/spec.md (System Architect, 2026-12-01).
-- Additive: one security_invoker view, select-only, postgres-only ACL on both projects. No ddl_guard override is needed:
-- CREATE VIEW, REVOKE and COMMENT ON VIEW on an unprotected relation are not caught (ddl_guard 734a9984).
set local lock_timeout = '5s';
set local statement_timeout = '60s';
select pg_catalog.set_config('application_name', 'attended:SB-858', true);

-- P0 preflight: refuse on drift of anything the view reads, or if the view already exists
do $pre$
declare v_bad text;
begin
  select pg_catalog.concat_ws(', ',
    case when pg_catalog.to_regclass('public.v_unrouted_approved_work') is not null then 'view_exists' end,
    case when (select pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_phb_job_projects'::regclass))) is distinct from '1a1966b9cc19d1b1b8af76675c626435' then 'v_phb_job_projects' end,
    case when (select pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_phb_coverage'::regclass))) is distinct from 'bbbbbce110521b528f5bc96d76fa0766' then 'v_phb_coverage' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_is_approved(public.work_items)'::regprocedure) is distinct from 'd46c0ab42202730eb8cd7bb8006ff65f' then 'phb_is_approved' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_link_unmet(uuid)'::regprocedure) is distinct from '63ab398dd683333804e00dac23eb3261' then 'phb_link_unmet' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_dep_codes_unmet(uuid)'::regprocedure) is distinct from '63c73e427f912a63e57e314778869887' then 'phb_dep_codes_unmet' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_profile_agents(jsonb,text)'::regprocedure) is distinct from '1e812415fb48f922ab444cbcdc2d198d' then 'phb_profile_agents' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-858 preflight failed: %', v_bad;
  end if;
end
$pre$;

create view public.v_unrouted_approved_work with (security_invoker = true) as
with lanes as (
  -- enabled lanes: a cloud job in v_phb_job_projects whose mode is live and whose registry row is enabled
  select jp.job, jp.project_id, jp.kind, jp.project_heartbeat_id
    from public.v_phb_job_projects jp
    join public.scheduled_job_registry r on r.job = jp.job
   where r.enabled and jp.mode = 'live' and jp.lane = 'cloud'
), roles as (
  -- roster roles of every heartbeat (any status) that covers a project, for the assignee class only
  select c.project_id, x.role, x.agent_id
    from public.v_phb_coverage c
    join public.project_heartbeats ph on ph.id = c.project_heartbeat_id
    cross join lateral (
      select 'architect'::text as role, e.agent_id from public.phb_profile_agents(ph.profile, 'architect') e
      union all
      select 'pm'::text, e.agent_id from public.phb_profile_agents(ph.profile, 'pm') e
      union all
      select 'qa'::text, e.agent_id from public.phb_profile_agents(ph.profile, 'qa') e) x
), base as (
  select w.id as work_item_id, w.ticket_code, w.status, w.authority_level, w.project_id,
         w.assigned_agent_id, w.assignee, a.name as agent_name, p.project_key,
         (p.domain = 'family' or p.project_key = 'FAM'
          or exists (select 1 from public.projects pp where pp.id = p.parent_project_id and pp.project_key = 'FAM')) as is_fam,
         case
           when w.type = 'epic' or coalesce(w.meta ->> 'tracker', 'false') = 'true' then 'tracker'
           when w.action_category = 'test_execution' or coalesce(w.title, '') ~* '^\s*QA:\s' then 'test'
           when w.action_category in ('project_plan', 'pm_coverage_rebalance', 'ticket_creation', 'ticket_closure', 'ticket_cancellation')
                or coalesce(w.title, '') ~ '^\s*(ESCALATION|TRACKING|TRACKER|NOTE)\s*:' then 'plan'
           when w.action_category in ('architecture_change', 'workflow_design', 'technical_approach_selection', 'process_change',
                                      'documentation', 'research', 'analysis', 'knowledge_organization')
                or coalesce(w.title, '') ~ '^\s*(DESIGN|ADR|PROCESS|DECISION)\M'
                or (w.type in ('requirement', 'spike') and w.action_category is distinct from 'draft_writing') then 'design'
           else 'build'
         end as work_type,
         (select l.job from lanes l where l.project_id = w.project_id order by (l.kind = 'phb') desc, l.job limit 1) as job
    from public.work_items w
    join public.projects p on p.id = w.project_id
    left join public.agents a on a.id = w.assigned_agent_id
   where not w.archived
     and w.status in ('todo', 'in_progress')
     and w.held_by_gate is null
     and public.phb_is_approved(w)
     and not public.phb_link_unmet(w.id)
     and not public.phb_dep_codes_unmet(w.id)
)
select b.job,
       b.project_key,
       b.work_item_id,
       b.ticket_code,
       b.status,
       b.authority_level,
       b.work_type,
       case when b.is_fam then null::text else coalesce(b.agent_name, b.assignee) end as assignee,
       case
         when b.assigned_agent_id is null and coalesce(b.assignee, '') ilike 'jason%' then 'Jason'
         when b.assigned_agent_id is null then 'none'
         when b.agent_name ilike 'JARVIS%' then 'JARVIS'
         when exists (select 1 from roles r where r.project_id = b.project_id and r.agent_id = b.assigned_agent_id and r.role = 'architect') then 'architect'
         when exists (select 1 from roles r where r.project_id = b.project_id and r.agent_id = b.assigned_agent_id and r.role = 'pm') then 'PM'
         when exists (select 1 from roles r where r.project_id = b.project_id and r.agent_id = b.assigned_agent_id and r.role = 'qa') then 'QA'
         when b.agent_name ~* '\mArchitect\M' then 'architect'
         when b.agent_name ~* '(\mPM\M|Project Manager)' then 'PM'
         when b.agent_name ~* '(\mQA\M|verification|playtester)' then 'QA'
         else 'off-roster'
       end as assignee_class,
       case b.work_type when 'build' then 'engineer' when 'test' then 'QA' when 'design' then 'architect' else 'PM' end as suggested_route,
       case
         when b.job is null then 'NO_ENABLED_LANE'
         when b.assigned_agent_id is null and coalesce(b.assignee, '') ilike 'jason%' then 'JASON_HELD'
         when b.assigned_agent_id is null then 'UNASSIGNED'
         else 'NOT_LANE_ENGINEER'
       end as reason_code,
       case
         when b.job is null then 'approved and unblocked, but no enabled live heartbeat lane covers this project'
         when b.assigned_agent_id is null and coalesce(b.assignee, '') ilike 'jason%' then 'approved and unblocked, held by Jason: never offered to a lane'
         when b.assigned_agent_id is null then 'approved and unblocked, no assignee: invisible to v_phb_candidates'
         else 'approved and unblocked, assignee is not a roster engineer of the covering lane: invisible to v_phb_candidates'
       end as reason
  from base b
 where not (b.assigned_agent_id is not null
            and exists (select 1
                          from lanes l
                         where l.project_id = b.project_id
                           and (l.kind = 'residual'
                                or exists (select 1
                                             from public.project_heartbeats ph
                                            cross join lateral public.phb_profile_agents(ph.profile, 'engineers') e
                                            where ph.id = l.project_heartbeat_id and e.agent_id = b.assigned_agent_id))));

revoke all on public.v_unrouted_approved_work from public, anon, authenticated, service_role;
comment on view public.v_unrouted_approved_work is
  'SB-858: open todo/in_progress tickets, approved for their level and unblocked, that no enabled live heartbeat lane will pick up (no enabled lane covers the project, or the assignee is not a roster engineer of the covering lane). FAM rows carry codes only. Read-only.';

-- P1 post-checks; any failure rolls the migration back
do $post$
declare v_bad text;
begin
  select pg_catalog.concat_ws(', ',
    case when (select c.relkind from pg_catalog.pg_class c where c.oid = 'public.v_unrouted_approved_work'::regclass) <> 'v' then 'relkind' end,
    case when not coalesce((select c.reloptions::text from pg_catalog.pg_class c where c.oid = 'public.v_unrouted_approved_work'::regclass) like '%security_invoker=true%', false) then 'security_invoker' end,
    case when (select c.relacl::text from pg_catalog.pg_class c where c.oid = 'public.v_unrouted_approved_work'::regclass) is distinct from '{postgres=arwdDxtm/postgres}' then 'acl' end,
    case when has_table_privilege('anon', 'public.v_unrouted_approved_work', 'select')
           or has_table_privilege('authenticated', 'public.v_unrouted_approved_work', 'select')
           or has_table_privilege('service_role', 'public.v_unrouted_approved_work', 'select') then 'unwanted_select' end,
    case when exists (select 1 from public.v_unrouted_approved_work v where v.project_key = 'FAM' and v.assignee is not null) then 'fam_assignee' end,
    case when exists (select 1 from public.v_unrouted_approved_work v group by v.work_item_id having count(*) > 1) then 'duplicate_rows' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-858 post-check failed: %', v_bad;
  end if;
  raise notice 'SB-858 build record: viewdef md5 %, rows %',
    pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_unrouted_approved_work'::regclass)),
    (select count(*) from public.v_unrouted_approved_work);
end
$post$;
;
