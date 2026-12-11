-- SB-786 (W46 wave 1): the SB-451 review-queue SLA takes effect (rescoped 2026-11-08). Process Engineer package md5 08051931. Applied on Jason's words 2026-11-14 23:46 ET.
select set_config('application_name', 'attended:jarvis:SB-786', true) ;
do $pre$ begin
  if md5(pg_get_viewdef('public.v_review_sla_breaches'::regclass)) <> 'e3e7978c' || substr(md5(pg_get_viewdef('public.v_review_sla_breaches'::regclass)), 9) then
    raise exception 'SB-786: v_review_sla_breaches is not the reviewed pre-state (md5 %). Nothing changed.', md5(pg_get_viewdef('public.v_review_sla_breaches'::regclass));
  end if;
  if left(md5(pg_get_functiondef('public.review_sla_sweep()'::regprocedure)), 8) <> '009c579f' then
    raise exception 'SB-786: review_sla_sweep is not the reviewed pre-state (md5 %). Nothing changed.', md5(pg_get_functiondef('public.review_sla_sweep()'::regprocedure));
  end if;
end $pre$;

create or replace view public.v_review_sla_classified with (security_invoker = true) as
 WITH base AS (
         SELECT wi.id,
            wi.ticket_code,
            wi.title,
            wi.user_id,
            wi.project_id,
            p.project_key,
            p.automation_status,
            wi.assignee,
            wi.assigned_agent_id,
            wi.authority_level,
            wi.review_entered_at,
            wi.review_sla_breached_at,
            COALESCE(wi.review_entered_at, wi.updated_at) AS clock_start,
            (wi.review_entered_at IS NULL) AS entry_stamp_missing,
            CASE
                WHEN (p.automation_status = 'paused'::text) THEN 'paused'::text
                WHEN (work_item_wait_state(wi.meta, wi.due_date) IS NOT NULL) THEN 'external'::text
                WHEN ((wi.assigned_agent_id IS NULL) OR (wi.assignee ~~* 'Jason%'::text)) THEN 'human_owner'::text
                WHEN ((COALESCE(wi.authority_level, 0) >= 4) AND (NOT (EXISTS ( SELECT 1
                   FROM test_cases t
                  WHERE ((t.work_item_id = wi.id) AND (t.status IS DISTINCT FROM 'retired'::text) AND (NOT COALESCE(t.archived, false))
                    AND (t.uat_signed_off_by = 'Jason Paulsen'::text) AND (t.uat_signed_off_at IS NOT NULL)
                    AND (wi.review_entered_at IS NOT NULL) AND (t.uat_signed_off_at >= wi.review_entered_at)))))) THEN 'human_signoff'::text
                WHEN ((COALESCE(wi.meta ->> 'needs_human'::text, 'false'::text) = 'true'::text)
                   OR (COALESCE(wi.meta ->> 'qa_attended_only'::text, 'false'::text) = 'true'::text)
                   OR ticket_awaiting_merge(wi.meta)
                   OR (EXISTS ( SELECT 1 FROM phb_blocked_reports b
                  WHERE ((b.work_item_id = wi.id) AND (b.blocker_code = 'NEEDS_HUMAN_PERSISTED'::text) AND (b.cleared_at IS NULL))))) THEN 'human_step'::text
                ELSE 'agent'::text
            END AS wait_class
           FROM (work_items wi
             JOIN projects p ON ((p.id = wi.project_id)))
          WHERE ((wi.status = 'review'::text) AND (wi.archived = false) AND (p.archived = false))
        )
 SELECT base.id,
    base.ticket_code,
    base.title,
    base.user_id,
    base.project_id,
    base.project_key,
    base.automation_status,
    base.assignee,
    base.assigned_agent_id,
    base.authority_level,
    base.review_entered_at,
    base.clock_start,
    base.entry_stamp_missing,
    round((EXTRACT(epoch FROM (now() - base.clock_start)) / (3600)::numeric), 1) AS hours_in_review,
    base.wait_class,
    CASE
        WHEN (base.wait_class <> 'agent'::text) THEN 'excluded'::text
        WHEN ((EXTRACT(epoch FROM (now() - base.clock_start)) / (3600)::numeric) >= (72)::numeric) THEN 'hard'::text
        WHEN ((EXTRACT(epoch FROM (now() - base.clock_start)) / (3600)::numeric) >= (48)::numeric) THEN 'soft'::text
        WHEN ((EXTRACT(epoch FROM (now() - base.clock_start)) / (3600)::numeric) >= (24)::numeric) THEN 'warning'::text
        ELSE 'ok'::text
    END AS sla_level,
    ((base.wait_class = 'agent'::text) AND ((EXTRACT(epoch FROM (now() - base.clock_start)) / (3600)::numeric) >= (48)::numeric)) AS counts_as_breach,
    (base.wait_class LIKE 'human%'::text) AS needs_jason_batch,
    base.review_sla_breached_at
   FROM base
  ORDER BY (base.wait_class = 'agent'::text) DESC, (round((EXTRACT(epoch FROM (now() - base.clock_start)) / (3600)::numeric), 1)) DESC;

comment on view public.v_review_sla_classified is 'SB-786 (rescope of SB-451): every review item with wait_class. Only agent-class items count toward the 48h soft / 72h hard SLA. human_owner (assignee Jason or no agent), human_signoff (L4 without a current sign-off), human_step (needs_human, attended QA, awaiting merge, open NEEDS_HUMAN_PERSISTED) are listed once in the JARVIS evening Needs Jason batch. external = awaiting_external clock; paused = project paused. clock_start falls back to updated_at when review_entered_at is missing.';

revoke all on public.v_review_sla_classified from anon, public ;
revoke insert, update, delete, truncate, references, trigger on public.v_review_sla_classified from authenticated ;

create or replace view public.v_review_sla_breaches with (security_invoker = true) as
 SELECT wi.id,
    wi.ticket_code,
    wi.title,
    wi.assignee,
    p.project_key,
    wi.user_id,
    wi.review_entered_at,
    round((EXTRACT(epoch FROM (now() - wi.review_entered_at)) / (3600)::numeric), 1) AS hours_in_review,
        CASE
            WHEN ((EXTRACT(epoch FROM (now() - wi.review_entered_at)) / (3600)::numeric) >= (72)::numeric) THEN 'hard'::text
            ELSE 'soft'::text
        END AS breach_level
   FROM (work_items wi
     JOIN projects p ON ((p.id = wi.project_id)))
  WHERE ((wi.status = 'review'::text) AND (wi.review_entered_at IS NOT NULL) AND ((EXTRACT(epoch FROM (now() - wi.review_entered_at)) / (3600)::numeric) >= (48)::numeric) AND (p.archived = false) AND (p.automation_status <> 'paused'::text) AND (work_item_wait_state(wi.meta, wi.due_date) IS NULL)
     AND (EXISTS ( SELECT 1 FROM v_review_sla_classified c WHERE ((c.id = wi.id) AND (c.wait_class = 'agent'::text)))));

comment on view public.v_review_sla_breaches is 'Work items in review past SLA thresholds (soft=48h, hard=72h). User-scoped via user_id column. SB-786: only agent-class items (v_review_sla_classified.wait_class = agent); human waits are listed in the evening Needs Jason batch instead.';

create or replace function public.review_sla_sweep()
 returns jsonb
 language plpgsql
 security definer
 set search_path to ''
as $function$
DECLARE
  v_breaches jsonb;
  v_over jsonb;
  v_stamped integer;
  v_summary text;
  v_classes jsonb;
  v_human jsonb;
BEGIN
  -- Auto-stamp review_sla_breached_at on agent-class items that hit 72h hard breach (SB-786: human waits excluded)
  UPDATE public.work_items w
  SET review_sla_breached_at = now(),
      updated_at = now()
  WHERE w.status = 'review'
    AND w.review_entered_at IS NOT NULL
    AND w.review_sla_breached_at IS NULL
    AND public.work_item_wait_state(w.meta, w.due_date) IS NULL
    AND EXTRACT(epoch FROM (now() - w.review_entered_at)) / 3600.0 >= 72
    AND EXISTS (SELECT 1 FROM public.v_review_sla_classified c WHERE c.id = w.id AND c.wait_class = 'agent');
  GET DIAGNOSTICS v_stamped = ROW_COUNT;

  -- Collect current breaches (48h+, agent-class only through the view)
  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'ticket', ticket_code,
    'reviewer', assignee,
    'hours', hours_in_review,
    'level', breach_level
  ) ORDER BY hours_in_review DESC), '[]'::jsonb)
  INTO v_breaches
  FROM public.v_review_sla_breaches;

  -- Collect WIP-overloaded flags
  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'ticket', ticket_code,
    'note', meta->>'reviewer_over_wip'
  )), '[]'::jsonb)
  INTO v_over
  FROM public.work_items
  WHERE status = 'review' AND NOT archived AND meta ? 'reviewer_over_wip';

  -- SB-786: class counts and the human-wait list (for the evening Needs Jason batch and the PE audit)
  SELECT coalesce(jsonb_object_agg(wait_class, n), '{}'::jsonb)
  INTO v_classes
  FROM (SELECT wait_class, count(*) AS n FROM public.v_review_sla_classified GROUP BY wait_class) s;

  SELECT coalesce(jsonb_agg(jsonb_build_object(
    'ticket', ticket_code,
    'class', wait_class,
    'assignee', assignee,
    'hours', hours_in_review
  ) ORDER BY hours_in_review DESC), '[]'::jsonb)
  INTO v_human
  FROM public.v_review_sla_classified
  WHERE needs_jason_batch;

  v_summary := CASE
    WHEN jsonb_array_length(v_breaches) = 0 AND jsonb_array_length(v_over) = 0
      THEN format('Review SLA: all clear — no agent-owned breach over 48h, no overloaded reviewer. %s human wait(s) listed for the Needs Jason batch.', jsonb_array_length(v_human))
    ELSE format('Review SLA: %s agent-owned breach(es) (48h+), %s newly stamped at 72h, %s overloaded-reviewer flag(s), %s human wait(s) excluded and listed for the Needs Jason batch.',
                jsonb_array_length(v_breaches), v_stamped, jsonb_array_length(v_over), jsonb_array_length(v_human))
  END;

  INSERT INTO public.activity_log (project_id, user_id, agent_name, action, target_table, summary, meta)
  VALUES (
    'a07a7f3d-722f-468f-81fa-84e2c5fba704',
    '5ecbd44a-a3e2-4363-9133-dff3851ba0f5',
    'System',
    'commented',
    'work_items',
    v_summary,
    jsonb_build_object(
      'artifact', 'review_sla',
      'version', 'SB-786',
      'breaches', v_breaches,
      'overloaded', v_over,
      'auto_stamped_count', v_stamped,
      'classes', v_classes,
      'human_waits', v_human
    )
  );

  RETURN jsonb_build_object(
    'summary', v_summary,
    'breaches', v_breaches,
    'overloaded', v_over,
    'auto_stamped_count', v_stamped,
    'classes', v_classes,
    'human_waits', v_human
  );
END;
$function$;

comment on function public.review_sla_sweep() is 'review-sla-daily (pg_cron 08:00 UTC). SB-786: stamps and counts agent-class review items only (v_review_sla_classified); human waits go to activity_log meta.human_waits for the evening Needs Jason batch.';;
