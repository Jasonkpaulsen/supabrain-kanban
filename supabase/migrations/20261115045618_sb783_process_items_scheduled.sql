-- SB-783 (W46 wave 1): approved PROCESS items get scheduled. Process Engineer package md5 b50debcb. Applied on Jason's words 2026-11-14 23:46 ET.
select set_config('application_name', 'attended:jarvis:SB-783', true) ;
do $pre$ begin
  if md5(pg_get_viewdef('public.v_backlog_grooming_queue'::regclass)) <> 'bd3037a1915cb523dd63b2fffccdb657' then
    raise exception 'SB-783: v_backlog_grooming_queue is not the reviewed pre-state (md5 %). Nothing changed.', md5(pg_get_viewdef('public.v_backlog_grooming_queue'::regclass));
  end if;
end $pre$;

create or replace view public.v_backlog_grooming_queue with (security_invoker = true) as
 WITH last_groom AS (
         SELECT grooming_cadence.project_id,
            max(grooming_cadence.groomed_at) AS last_groomed_at
           FROM grooming_cadence
          GROUP BY grooming_cadence.project_id
        ), priority_rank AS (
         SELECT unnest(ARRAY['critical'::text, 'high'::text, 'medium'::text, 'low'::text]) AS p,
            generate_series(1, 4) AS p_rank
        )
 SELECT wi.id,
    wi.ticket_code,
    wi.title,
    wi.type,
    wi.priority,
    wi.status,
    wi.assignee,
    wi.created_at,
    wi.updated_at,
    p.project_key,
    p.name AS project_name,
    lg.last_groomed_at,
    (EXTRACT(day FROM (now() - wi.created_at)))::integer AS age_days,
        CASE
            WHEN (p.project_key = 'CIP'::text) THEN 0
            ELSE 1
        END AS project_sort,
    COALESCE(pr.p_rank, 5) AS priority_sort,
        CASE
            WHEN (lg.last_groomed_at IS NULL) THEN true
            WHEN (wi.created_at > lg.last_groomed_at) THEN true
            WHEN (wi.updated_at > lg.last_groomed_at) THEN true
            ELSE false
        END AS needs_grooming
   FROM (((work_items wi
     JOIN projects p ON ((p.id = wi.project_id)))
     LEFT JOIN last_groom lg ON ((lg.project_id = wi.project_id)))
     LEFT JOIN priority_rank pr ON ((pr.p = wi.priority)))
  WHERE ((wi.status = 'backlog'::text) AND (p.archived = false))
  ORDER BY
        CASE
            WHEN ((wi.approval_status = 'approved'::text) AND ((wi.title ~~* 'PROCESS:%'::text) OR ((wi.meta ->> 'proposal_type'::text) = 'process_improvement'::text))) THEN 0
            ELSE 1
        END,
        CASE
            WHEN (p.project_key = 'CIP'::text) THEN 0
            ELSE 1
        END,
        CASE
            WHEN (lg.last_groomed_at IS NULL) THEN 0
            WHEN (wi.created_at > lg.last_groomed_at) THEN 0
            ELSE 1
        END, COALESCE(pr.p_rank, 5), wi.created_at;

comment on view public.v_backlog_grooming_queue is 'Backlog grooming queue. SB-783: approved PROCESS items (title PROCESS: or meta.proposal_type process_improvement) sort first, then CIP, then never-groomed, priority, age.';

create or replace view public.v_process_promotion_due with (security_invoker = true) as
 SELECT wi.id,
    wi.ticket_code,
    wi.title,
    wi.status,
    wi.priority,
    wi.authority_level,
    wi.assignee,
    p.project_key,
    wi.approved_at,
    (wi.approved_at + '14 days'::interval) AS promote_due,
    round((EXTRACT(epoch FROM (now() - wi.approved_at)) / 86400.0), 1) AS days_since_approval,
    (now() > (wi.approved_at + '14 days'::interval)) AS past_due,
    (wi.meta -> 'process_promotion_deferred'::text) AS deferral,
    ((wi.meta -> 'process_promotion_deferred'::text) IS NOT NULL
      AND COALESCE(NULLIF((wi.meta -> 'process_promotion_deferred'::text) ->> 'revisit_on'::text, ''), '9999-12-31')::date >= CURRENT_DATE) AS deferral_current,
    ((now() > (wi.approved_at + '14 days'::interval))
      AND NOT ((wi.meta -> 'process_promotion_deferred'::text) IS NOT NULL
      AND COALESCE(NULLIF((wi.meta -> 'process_promotion_deferred'::text) ->> 'revisit_on'::text, ''), '9999-12-31')::date >= CURRENT_DATE)) AS violation
   FROM (work_items wi
     JOIN projects p ON ((p.id = wi.project_id)))
  WHERE ((wi.status = 'backlog'::text) AND (wi.archived = false) AND (p.archived = false)
     AND (wi.approval_status = 'approved'::text)
     AND ((wi.title ~~* 'PROCESS:%'::text) OR ((wi.meta ->> 'proposal_type'::text) = 'process_improvement'::text)))
  ORDER BY (now() > (wi.approved_at + '14 days'::interval)) DESC, wi.approved_at, wi.ticket_code;

comment on view public.v_process_promotion_due is 'SB-783 rule: an approved PROCESS item is promoted backlog->todo within 14 days of approval, or meta.process_promotion_deferred {reason, by, at, revisit_on} records why not. violation = past due with no current deferral. Read by the biweekly grooming pass and the PE daily audit.';

revoke all on public.v_process_promotion_due from anon, public ;
revoke insert, update, delete, truncate, references, trigger on public.v_process_promotion_due from authenticated ;;
