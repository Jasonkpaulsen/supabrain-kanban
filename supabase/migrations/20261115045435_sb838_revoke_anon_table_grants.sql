-- SB-838 migration: revoke every anon privilege on public tables and views (DB guide R-7, finding 4).
-- Applied on Jason's words 2026-11-14 23:46 ET (Q3: revoke all 72, no allow-list = yes); auto-expose turned off by Jason 23:49 ET.
-- Pre-check fingerprint d9a95799d8d3c6e1473f436aa405ece0; one transaction.
do $sb838$
declare
  c_objs text[] := array[
    'activities', 'activity_log', 'agent_directs', 'agent_escalation_path',
    'agent_performance_detail', 'agent_projects', 'agent_runs', 'agent_skills',
    'agents', 'articles', 'audit_history_timeline', 'audit_trend_view',
    'authority_action_map', 'authority_levels', 'behavioral_logs', 'build_sessions',
    'care_audit_log', 'care_plans', 'career_experiences', 'career_interview_questions',
    'cip_architecture_memory', 'cip_compliance_matrix', 'condo_contacts', 'condo_units',
    'conversations', 'decisions', 'ef_assessments', 'employer_details',
    'family_events', 'game_vehicle_lifestyle_grants', 'game_vehicle_upgrades', 'game_vehicles',
    'governance_audit', 'grooming_cadence', 'health_events', 'health_providers',
    'image_assets', 'image_requests', 'jarvis_briefings', 'jarvis_ops_metrics',
    'job_applications', 'kanban_board_view', 'labels', 'lce_deletion_log',
    'medications', 'memories', 'process_audits', 'profiles',
    'project_members', 'project_skills', 'project_tree', 'projects',
    'reference_items', 'resume_generations', 'school_assignments', 'school_courses',
    'skills', 'test_cases', 'test_runs', 'v_qa_coverage',
    'v_school_assignment_reconciliation', 'vw_active_projects', 'vw_agent_onboarding_summary', 'vw_approval_compliance',
    'vw_daily_audit_pair', 'vw_latest_sweep_for_pe', 'vw_pipeline_integrity_violations', 'vw_project_architecture',
    'work_item_comments', 'work_item_labels', 'work_item_links', 'work_items'];
  v_fp   text;
  v_obj  text;
  v_left int;
  v_n    int;
  v_del  int;
begin
  select (select md5(string_agg(x.n || ':' || x.p, ';' order by x.n)) from (
      select c.relname::text as n, string_agg(a.privilege_type, ', ' order by a.privilege_type) as p
        from pg_class c, lateral aclexplode(c.relacl) a
       where c.relnamespace = 'public'::regnamespace and a.grantee = 'anon'::regrole group by c.relname) x) into v_fp;
  if v_fp is distinct from 'd9a95799d8d3c6e1473f436aa405ece0' then
    raise exception 'SB-838: anon grants on public relations differ from the 72 recorded on 2026-11-14 (fingerprint %, expected d9a95799d8d3c6e1473f436aa405ece0). Nothing was changed; ask the Platform Engineer to refresh the package.', v_fp;
  end if;
  select count(*) into v_n
    from pg_default_acl d, lateral aclexplode(d.defaclacl) a
   where d.defaclrole = 'postgres'::regrole and d.defaclnamespace in (0, 'public'::regnamespace) and a.grantee = 'anon'::regrole;
  if v_n > 0 then
    raise exception 'SB-838: postgres has % default privilege(s) for anon in public; removing them needs ALTER DEFAULT PRIVILEGES under an SB-778 override. Nothing was changed.', v_n;
  end if;

  foreach v_obj in array c_objs loop
    execute format('revoke all on table public.%I from anon', v_obj);
  end loop;

  select count(*) into v_left
    from pg_class c
   cross join (values ('SELECT'), ('INSERT'), ('UPDATE'), ('DELETE'), ('TRUNCATE'), ('REFERENCES'), ('TRIGGER')) p (p)
   where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
     and has_table_privilege('anon', c.oid, p.p);
  if v_left > 0 then
    raise exception 'SB-838: % anon privilege(s) remain on public relations after the revoke (PUBLIC grant?). Rolled back.', v_left;
  end if;
  if not has_function_privilege('anon', 'public.external_connection_record_auth_refusal(text,uuid)', 'EXECUTE') then
    raise exception 'SB-838: anon lost EXECUTE on external_connection_record_auth_refusal (SB-827 needs it). Rolled back.';
  end if;

  delete from public.security_grant_baseline
   where grantee = 'anon' and object_type = 'table' and object_name = any (c_objs);
  get diagnostics v_del = row_count;
  raise notice 'SB-838 applied: anon privileges revoked on % relations, 0 remain; % anon baseline rows removed', cardinality(c_objs), v_del;
end
$sb838$;;
