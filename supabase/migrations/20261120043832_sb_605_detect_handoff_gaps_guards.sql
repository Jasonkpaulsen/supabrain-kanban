select set_config('application_name', 'attended:sb-605', true) ;
CREATE OR REPLACE FUNCTION public.detect_handoff_gaps(p_upstream_assignee text DEFAULT 'System Architect'::text, p_days integer DEFAULT 14, p_design_only boolean DEFAULT true)
 RETURNS TABLE(ticket_code text, title text, ticket_type text, action_category text, completed_at timestamp with time zone, assignee text, developed_by text, qa_status text, has_downstream_link boolean, has_meta_key boolean, finding_type text, verdict text)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
#variable_conflict use_column
BEGIN
  -- SB-605 item 1: input guards (22023) instead of silent empty results or 22008.
  IF p_upstream_assignee IS NULL OR btrim(p_upstream_assignee) = '' THEN
    RAISE EXCEPTION 'detect_handoff_gaps: p_upstream_assignee is required' USING ERRCODE = '22023';
  END IF;
  IF p_days IS NULL OR p_days < 1 OR p_days > 3650 THEN
    RAISE EXCEPTION 'detect_handoff_gaps: p_days must be 1..3650, got %', p_days USING ERRCODE = '22023';
  END IF;
  RETURN QUERY
  with pop as (
    select w.id, w.ticket_code, w.title, w.type, w.action_category, w.completed_at, w.assignee, w.qa_status,
           coalesce(nullif(w.meta->>'developed_by', ''), w.assignee) as developer,
           exists (select 1 from work_item_links l
                    where (l.from_item_id = w.id and l.link_type = 'blocks')
                       or (l.to_item_id = w.id and l.link_type = 'blocked_by')) as has_downstream_link,
           (exists (select 1 from work_items d
                     where d.meta->>'upstream_ticket' = w.ticket_code)
            or coalesce(nullif(w.meta->>'downstream_ticket', ''), '') <> '') as has_meta_key,
           coalesce(w.type = 'spike'
            or w.action_category in ('architecture_change','technical_approach_selection','workflow_design','project_plan'),
            false) as design_work
      from work_items w
     where w.status = 'done'
       and not w.archived
       and w.completed_at >= now() - make_interval(days => p_days)
       and (coalesce(nullif(w.meta->>'developed_by', ''), w.assignee) = p_upstream_assignee
            or w.assignee = p_upstream_assignee)
  ), cls as (
    select p.*,
           public.classify_handoff_finding(p.developer, p_upstream_assignee, p.has_downstream_link,
                                           p.has_meta_key, p.qa_status, p.design_work) as finding_type
      from pop p
     where (not p_design_only) or p.design_work
  )
  select c.ticket_code::text, c.title::text, c.type::text, c.action_category::text, c.completed_at, c.assignee::text, c.developer::text, c.qa_status::text,
         c.has_downstream_link, c.has_meta_key, c.finding_type::text,
         case c.finding_type
           when 'reviewed_only'        then 'Built by another role; the upstream role only reviewed it. Not a handoff gap.'
           when 'linked'               then 'Has a blocks/blocked_by handoff link. Not a gap.'
           when 'legacy_meta_backfill' then 'Linked only through a legacy meta key; backfill work_item_links. Not a gap.'
           when 'design_complete'      then 'Design work built and tested by the upstream role. Informational; no handoff needed.'
           when 'role_boundary'        then 'Upstream role built and tested the work itself. Report as a role-boundary finding, not a handoff gap.'
           when 'shipped_exempt'       then 'Shipped with qa_status exempt. Informational.'
           when 'handoff_gap'          then 'Design work, untested, with no downstream link. Verify, then escalate as a handoff gap.'
           else                             'No handoff expected. Informational.'
         end::text as verdict
    from cls c
   order by c.completed_at desc;
END
$function$ ;
;
