-- ============================================================================
-- migration_PROD.sql : sb859_ticket_routing (SB-859), PRODUCTION template. NOT APPLIED.
-- Apply only after: SB-858 on production; migration_TEST.sql applied on TEST with QA GO there (change-log rule 3); Jason's
-- apply words naming this file's md5. As ONE migration named sb859_ticket_routing, attended management-API path
-- (application_name must not start with cloud:), between heartbeat slots (the preflight refuses while a run is active).
-- Fill the placeholders; left unfilled, ddl_arm_override refuses (null quote / bad timestamp) and nothing is written.
-- Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('d3327637-621e-47e7-9c64-ad316d01f9b5'::uuid, nullif($w$DL-1 (standing instruction, 2026-12-02), until I say "revoke DL-1" or SB-874 replaces part 2:
1. For any ticket I have approved, TEST builds need no words from me. For tickets at L3 or below (the higher of the ticket's level and its category's level), package, prompt and profile md5s, production applies and rehearsed rollbacks need no words either, when the scope is unchanged, QA has given TEST GO and JARVIS's baseline check matches on production and TEST. JARVIS records the md5s and the evidence as its own decision in governance_audit, and may use this text as the quote to arm the ddl override for that apply.
2. The PM decides L2 items and accepts the Architect's recommended spec answers, and QA's recommended test rulings and AC fixes, below L4 when the agents agree. List them daily; I can reverse any.
3. Still mine: L4; any change to a governance object, an approval or identity function, the authority tables, or JARVIS's own prompt; security, money, legal, external or public commitments; new projects; scope changes; disagreements at L4.
4. Backup: until SB-875 recovery is live or 2026-12-16, if the nightly backup has no success for that UTC day by 22:40 ET and no run is queued or running, JARVIS may dispatch backup.yml on main once, that night after 22:40 ET or the next morning 07:15–08:20 ET, then log it and tell me. No other GitHub action.
5. Bring me at most 3 decisions a day in one digest, with what was decided for me and how to reverse it. Interrupt me only for urgent items.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-02T20:33:00-05:00'::timestamptz);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-859: migration_PROD.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb859_ticket_routing (SB-859, ROUTING 2/2). Spec: SB-859/tidy-2026-12-02/spec.md (System Architect, 2026-12-01; amendment A1 2026-12-02: SCHEDULED_AGENT guard).
-- Needs SB-858 (v_unrouted_approved_work) applied first on the same project.
set local lock_timeout = '5s';
set local statement_timeout = '120s';

-- P0 preflight
do $pre$
declare v_bad text;
begin
  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') = '' then
    raise exception 'SB-859 preflight: ddl_arm_override not armed in this transaction';
  end if;
  select pg_catalog.concat_ws(', ',
    case when pg_catalog.to_regclass('public.v_unrouted_approved_work') is null then 'sb858_view_missing' end,
    case when pg_catalog.to_regclass('public.phb_ticket_routing_log') is not null
           or pg_catalog.to_regprocedure('public.phb_route_preview(text)') is not null
           or pg_catalog.to_regprocedure('public.phb_route_stranded(uuid)') is not null
           or pg_catalog.to_regprocedure('public.phb_route_reverse(uuid,text,timestamptz)') is not null then 'sb859_objects_present' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure)
              is distinct from '127cc5e6a535920d7aac014f7742599f' then 'phb_begin' end,
    case when (select p.prosecdef::text || '|' || p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure)
              is distinct from 'true|{"search_path=public, pg_temp"}' then 'phb_begin_cfg' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_promote_backlog(uuid)'::regprocedure)
              is distinct from '5b1c060252764cef3cc6c04e337a8b33' then 'phb_promote_backlog' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_append_only_guard()'::regprocedure)
              is distinct from '9d0ba191ebc8ac98208cda3999b159cc' then 'phb_append_only_guard' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_agent_resolve(text)'::regprocedure)
              is distinct from '8c1eee2129d370a700bcf5642601293a' then 'phb_agent_resolve' end,
    case when not exists (select 1 from pg_catalog.pg_attribute a where a.attrelid = 'public.scheduled_job_registry'::regclass
                           and a.attname = 'agent_id' and a.atttypid = 'uuid'::regtype and not a.attisdropped)
           or not exists (select 1 from pg_catalog.pg_constraint k where k.conrelid = 'public.scheduled_job_registry'::regclass
                           and k.contype = 'f' and k.confrelid = 'public.agents'::regclass)
           or not exists (select 1 from pg_catalog.pg_attribute a where a.attrelid = 'public.project_heartbeats'::regclass
                           and a.attname = 'mac_job' and not a.attisdropped) then 'scheduled_agent_source' end,
    case when (select pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_phb_candidates'::regclass))) is distinct from '2a856641780fd7bb72d9fc3d910fcf73' then 'v_phb_candidates' end,
    case when (select pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_phb_ticket_verdicts'::regclass))) is distinct from '72965e44d56c6b263a7d362e7b4d7cb2' then 'v_phb_ticket_verdicts' end,
    case when exists (select 1 from public.agent_runs r where r.status = 'running' and r.started_at > pg_catalog.now() - interval '2 hours'
                       and coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ~ '^(jarvis-(morning|midday|evening)|phb-)')
         then 'run_in_progress' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-859 preflight failed: %', v_bad;
  end if;
end
$pre$;

-- 1 audit table (append-only; written only by phb_route_stranded and phb_route_reverse)
create table public.phb_ticket_routing_log (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null,
  work_item_id    uuid not null references public.work_items (id),
  ticket_code     text,
  job             text not null,
  run_id          uuid references public.agent_runs (id),
  rule            text not null default 'SB-859',
  route           text not null,
  work_type       text,
  from_agent_id   uuid references public.agents (id),
  from_assignee   text,
  to_agent_id     uuid references public.agents (id),
  to_assignee     text,
  reverses_id     uuid references public.phb_ticket_routing_log (id),
  quote           text,
  said_at         timestamptz,
  created_at      timestamptz not null default now(),
  constraint phb_ticket_routing_log_route_chk check (route in ('engineer', 'QA', 'reverse')),
  constraint phb_ticket_routing_log_rule_chk check (rule = 'SB-859'),
  constraint phb_ticket_routing_log_move_chk check (
    (route in ('engineer', 'QA') and to_agent_id is not null and run_id is not null and reverses_id is null and quote is null)
    or (route = 'reverse' and reverses_id is not null and run_id is null
        and pg_catalog.length(pg_catalog.btrim(coalesce(quote, ''))) > 0 and said_at is not null))
);
create unique index phb_ticket_routing_log_reversed_once on public.phb_ticket_routing_log (reverses_id) where reverses_id is not null;
create index phb_ticket_routing_log_ticket_idx on public.phb_ticket_routing_log (work_item_id, created_at);
create index phb_ticket_routing_log_run_idx on public.phb_ticket_routing_log (run_id) where run_id is not null;
alter table public.phb_ticket_routing_log enable row level security;
revoke all on public.phb_ticket_routing_log from public, anon, authenticated, service_role;
create trigger trg_phb_ticket_routing_log_append_only before update or delete on public.phb_ticket_routing_log
  for each row execute function public.phb_append_only_guard();
create trigger trg_phb_ticket_routing_log_no_truncate before truncate on public.phb_ticket_routing_log
  for each statement execute function public.phb_append_only_guard();
comment on table public.phb_ticket_routing_log is
  'SB-859: one row per server reassignment of a stranded ticket (route engineer or QA) and per attended reversal (route reverse). Append-only; the reversal of a move is phb_route_reverse(<id>, <quote>, <said_at>).';

-- 2 preview: the rule, read only (used by phb_route_stranded and by QA)
create function public.phb_route_preview(p_job text)
returns table (work_item_id uuid, ticket_code text, status text, work_type text, suggested_route text,
               from_agent_id uuid, from_agent text, to_agent_id uuid, to_agent text, guard text,
               prio integer, created_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $fn$
#variable_conflict use_column
declare
  c_forbidden constant text[] := array['production_deployment', 'credential_change', 'data_deletion', 'schema_change_breaking',
    'new_automation', 'banking_connection', 'financial_transaction', 'purchase', 'large_expenditure', 'external_commitment',
    'public_communication', 'third_party_integration', 'security_policy_change', 'governance_change'];
  c_human_only constant text[] := array['ethical_decision', 'hiring', 'legal_matter', 'long_term_priorities', 'personal_matter',
    'privacy_matter', 'project_strategy'];
  v_hb public.project_heartbeats;
begin
  select * into v_hb from public.project_heartbeats ph where ph.job = p_job;
  if not found then
    return;
  end if;
  return query
  with eng as (
    select e.ord, e.agent_id from public.phb_profile_agents(v_hb.profile, 'engineers') e
  ), qa as (
    select q.ord, q.agent_id from public.phb_profile_agents(v_hb.profile, 'qa') q
  ), cand as (
    select v.work_item_id as wid, v.ticket_code as code, w.status as wstatus, v.work_type as wtype, v.suggested_route as sroute,
           v.assignee_class as aclass, w.assigned_agent_id as from_id, w.assignee as from_name,
           w.authority_level as al, w.action_category as cat, w.approved_by as appr_by, w.approved_at as appr_at,
           w.held_by_gate as gate, w.priority as wprio, w.created_at as wcreated, public.phb_is_approved(w) as approved,
           (p.domain = 'family' or p.project_key = 'FAM'
            or exists (select 1 from public.projects pp where pp.id = p.parent_project_id and pp.project_key = 'FAM')) as is_fam,
           -- SB-859 A1 (SCHEDULED_AGENT): the holder is the acting agent (scheduled_job_registry.agent_id, FK to agents) of an
           -- enabled registry job that is not a heartbeat lane (heartbeat rows name the lane's owner, whose tickets the lane routes)
           (w.assigned_agent_id is not null
            and exists (select 1 from public.scheduled_job_registry j
                         where j.enabled and j.agent_id = w.assigned_agent_id
                           and not exists (select 1 from public.project_heartbeats hb
                                            where hb.job = j.job or hb.mac_job = j.job))) as sched_agent,
           case
             when v.suggested_route = 'engineer' then coalesce(
               (select public.phb_agent_resolve(v_hb.profile -> 'roster' -> 'engineers' ->> k.lane_key)
                  from (select coalesce(nullif(w.meta ->> 'lane', ''),
                                        case when w.action_category = 'draft_writing' or coalesce(w.meta, '{}'::jsonb) ? 'article_id'
                                             then 'writer' end) as lane_key) k
                 where k.lane_key is not null
                   and pg_catalog.jsonb_typeof(v_hb.profile -> 'roster' -> 'engineers' -> k.lane_key) = 'string'),
               (select e.agent_id from eng e order by e.ord limit 1))
             when v.suggested_route = 'QA' then (select q.agent_id from qa q order by q.ord limit 1)
           end as to_id
      from public.v_unrouted_approved_work v
      join public.work_items w on w.id = v.work_item_id
      join public.projects p on p.id = w.project_id
     where v.job = p_job
  )
  select c.wid, c.code, c.wstatus, c.wtype, c.sroute,
         c.from_id, case when c.is_fam then null::text else c.from_name end,
         c.to_id, case when c.is_fam then null::text else a.name end,
         (case
            when c.wstatus is distinct from 'todo' then 'NOT_TODO'
            when c.gate is not null then 'HELD_BY_GATE'
            when c.aclass = 'Jason' or coalesce(c.from_name, '') ilike 'jason%' then 'JASON_HELD'
            when c.sched_agent then 'SCHEDULED_AGENT'
            when c.wtype = 'tracker' then 'EPIC_OR_TRACKER'
            when not c.approved then 'NOT_APPROVED'
            when coalesce(c.al, 0) >= 3 and (c.appr_by is distinct from 'Jason Paulsen' or c.appr_at is null) then 'NOT_JASON_APPROVED'
            when coalesce(c.cat, '') = any (c_forbidden) then 'FORBIDDEN_CATEGORY'
            when coalesce(c.cat, '') = any (c_human_only)
              or (c.cat is not null and pg_catalog.jsonb_typeof(v_hb.profile -> 'human_only') = 'array'
                  and (v_hb.profile -> 'human_only') ? c.cat) then 'HUMAN_ONLY_CATEGORY'
            when c.wtype = 'design' then 'DESIGN_LISTED_ONLY'
            when c.wtype = 'plan' then 'PLAN_LISTED_ONLY'
            when c.to_id is null then 'NO_TARGET'
            when c.sroute = 'QA' and exists (select 1 from qa q where q.agent_id = c.from_id) then 'ALREADY_ON_ROUTE'
            when c.to_id is not distinct from c.from_id then 'ALREADY_ON_ROUTE'
            when a.status is distinct from 'active' or not coalesce(a.automation_enabled, false) then 'TARGET_DISABLED'
          end)::text,
         (case c.wprio when 'critical' then 1 when 'high' then 2 when 'medium' then 3 else 4 end)::integer,
         c.wcreated
    from cand c
    left join public.agents a on a.id = c.to_id
   order by 11, 12, 2;
end
$fn$;
revoke all on function public.phb_route_preview(text) from public, anon, authenticated, service_role;
comment on function public.phb_route_preview(text) is
  'SB-859: for one heartbeat job, each v_unrouted_approved_work row with the roster agent it would move to and the guard that stops the move (null = movable). SCHEDULED_AGENT: the holder is the agent_id of an enabled non-heartbeat scheduled_job_registry row (A1). Read only; FAM rows carry no names.';

-- 3 the mover, called by phb_begin only
create function public.phb_route_stranded(p_run_id uuid)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $fn$
declare
  c_rule  constant text := 'SB-859';
  c_cap   constant integer := 5;
  c_tries constant integer := 10;
  r public.agent_runs;
  v_hb public.project_heartbeats;
  v_job text; v_run_mode text; v_reg_mode text; v_mode text;
  t record; v_before record; v_after record; v_vd record;
  v_tries integer := 0; v_hit boolean; v_msg text; v_n integer; v_log uuid; v_to_name text;
  v_ok jsonb := '[]'::jsonb; v_refused jsonb := '[]'::jsonb; v_listed jsonb := '{}'::jsonb;
  v_out jsonb;
begin
  -- G0 only from phb_begin, once per running run (SB-860 pattern)
  if pg_catalog.current_setting('supabrain.phb_begin_run', true) is distinct from p_run_id::text then
    return pg_catalog.jsonb_build_object('rule', c_rule, 'outcome', 'REFUSED', 'reason', 'NOT_FROM_PHB_BEGIN');
  end if;
  select * into r from public.agent_runs ar where ar.id = p_run_id for update;
  if not found or r.status <> 'running' then
    return pg_catalog.jsonb_build_object('rule', c_rule, 'outcome', 'REFUSED', 'reason', 'RUN_NOT_RUNNING');
  end if;
  if r.run_metadata ? 'ticket_routing' then
    return pg_catalog.jsonb_build_object('rule', c_rule, 'outcome', 'REFUSED', 'reason', 'ALREADY_RAN');
  end if;
  v_job := coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job');
  select * into v_hb from public.project_heartbeats ph where ph.job = v_job or ph.mac_job = v_job;
  if v_hb.id is null then
    return pg_catalog.jsonb_build_object('rule', c_rule, 'outcome', 'REFUSED', 'reason', 'NOT_PHB_RUN');
  end if;

  -- mode: registry meta.ticket_routing_mode; missing or unknown = dry_run; live needs a live run of a live heartbeat
  v_run_mode := r.run_metadata ->> 'mode';
  select j.meta ->> 'ticket_routing_mode' into v_reg_mode from public.scheduled_job_registry j where j.job = v_job;
  v_mode := case when v_reg_mode = 'off' then 'off'
                 when v_reg_mode = 'live' and v_run_mode = 'live' and v_hb.status = 'live' then 'live'
                 else 'dry_run' end;
  v_out := pg_catalog.jsonb_build_object('rule', c_rule, 'at', pg_catalog.now(), 'job', v_job, 'mode', v_mode, 'cap', c_cap,
                                         'registry_mode', v_reg_mode);
  if v_mode = 'off' or v_job is distinct from v_hb.job then
    v_out := v_out || pg_catalog.jsonb_build_object('outcome', case when v_mode = 'off' then 'OFF' else 'SKIPPED_MAC_LANE' end,
                                                    'considered', 0, 'moved', '[]'::jsonb, 'would_move', '[]'::jsonb,
                                                    'refused', '[]'::jsonb, 'listed', '{}'::jsonb);
    update public.agent_runs ar set run_metadata = ar.run_metadata || pg_catalog.jsonb_build_object('ticket_routing', v_out)
     where ar.id = p_run_id;
    return v_out;
  end if;

  -- what stays listed, by guard (codes and counts only)
  select coalesce(pg_catalog.jsonb_object_agg(g.k, g.n), '{}'::jsonb) into v_listed
    from (select coalesce(pv.guard, 'MOVABLE') as k, count(*) as n from public.phb_route_preview(v_job) pv group by 1) g;

  for t in
    select pv.work_item_id, pv.ticket_code, pv.work_type, pv.suggested_route, pv.from_agent_id, pv.to_agent_id, w.user_id
      from public.phb_route_preview(v_job) pv
      join public.work_items w on w.id = pv.work_item_id
     where pv.guard is null
     order by pv.prio, pv.created_at, pv.ticket_code
     for update of w skip locked
  loop
    exit when pg_catalog.jsonb_array_length(v_ok) >= c_cap or v_tries >= c_tries;
    v_tries := v_tries + 1;
    v_hit := false; v_log := null;
    begin
      select x.status, x.held_by_gate, x.assignee, x.approval_status, x.approved_by, x.approved_at, x.authority_level, x.action_category
        into v_before from public.work_items x where x.id = t.work_item_id;
      update public.work_items x
         set assigned_agent_id = t.to_agent_id
       where x.id = t.work_item_id and x.status = 'todo' and x.held_by_gate is null
         and x.assigned_agent_id is not distinct from t.from_agent_id;
      get diagnostics v_n = row_count;
      if v_n <> 1 then
        raise exception using errcode = 'P0001', message = 'sb859-moved-on';
      end if;
      select x.status, x.held_by_gate, x.assignee, x.assigned_agent_id, x.approval_status, x.approved_by, x.approved_at,
             x.authority_level, x.action_category
        into v_after from public.work_items x where x.id = t.work_item_id;
      if (v_after.status, v_after.held_by_gate, v_after.approval_status, v_after.approved_by, v_after.approved_at,
          v_after.authority_level, v_after.action_category)
         is distinct from
         (v_before.status, v_before.held_by_gate, v_before.approval_status, v_before.approved_by, v_before.approved_at,
          v_before.authority_level, v_before.action_category)
         or v_after.assigned_agent_id is distinct from t.to_agent_id then
        raise exception using errcode = 'P0001', message = 'sb859-side-effect';
      end if;
      if t.suggested_route = 'engineer' then
        v_hit := exists (select 1 from public.v_phb_candidates c where c.job = v_job and c.work_item_id = t.work_item_id);
        if not v_hit then
          select v.verdict, v.blockers, v.cooling into v_vd
            from public.v_phb_ticket_verdicts v where v.job = v_job and v.work_item_id = t.work_item_id limit 1;
          raise exception using errcode = 'P0001', message = 'sb859-undo';
        end if;
      else
        v_hit := true;   -- QA route: QA work is never a build candidate; the move itself is the outcome
      end if;
      if v_mode <> 'live' then
        raise exception using errcode = 'P0001', message = 'sb859-undo';
      end if;
      select a.name into v_to_name from public.agents a where a.id = t.to_agent_id;
      insert into public.phb_ticket_routing_log (user_id, work_item_id, ticket_code, job, run_id, route, work_type,
                                                 from_agent_id, from_assignee, to_agent_id, to_assignee)
      values (t.user_id, t.work_item_id, t.ticket_code, v_job, p_run_id, t.suggested_route, t.work_type,
              t.from_agent_id, v_before.assignee, t.to_agent_id, v_to_name)
      returning id into v_log;
    exception when others then
      get stacked diagnostics v_msg = message_text;
      if v_msg is distinct from 'sb859-undo' then
        v_refused := v_refused || pg_catalog.jsonb_build_object('ticket', t.ticket_code,
                       'reason', case v_msg when 'sb859-moved-on' then 'MOVED_ON' when 'sb859-side-effect' then 'SIDE_EFFECT'
                                            else 'UPDATE_REFUSED' end,
                       'message', case when v_msg like 'sb859-%' then null else pg_catalog.left(v_msg, 280) end);
        continue;
      end if;
    end;
    if v_hit then
      v_ok := v_ok || pg_catalog.jsonb_build_object('ticket', t.ticket_code, 'work_item_id', t.work_item_id, 'route', t.suggested_route,
                                                    'from_agent_id', t.from_agent_id, 'to_agent_id', t.to_agent_id, 'log_id', v_log);
    else
      v_refused := v_refused || pg_catalog.jsonb_build_object('ticket', t.ticket_code, 'reason', 'NOT_CANDIDATE',
                     'verdict', v_vd.verdict, 'blockers', to_jsonb(v_vd.blockers), 'cooling', v_vd.cooling);
    end if;
  end loop;

  v_out := v_out || pg_catalog.jsonb_build_object(
    'outcome', case when pg_catalog.jsonb_array_length(v_ok) = 0 then 'NONE' when v_mode = 'live' then 'MOVED' else 'WOULD_MOVE' end,
    'considered', v_tries,
    'moved', case when v_mode = 'live' then v_ok else '[]'::jsonb end,
    'would_move', case when v_mode = 'live' then '[]'::jsonb else v_ok end,
    'refused', v_refused,
    'listed', v_listed);
  update public.agent_runs ar set run_metadata = ar.run_metadata || pg_catalog.jsonb_build_object('ticket_routing', v_out)
   where ar.id = p_run_id;
  return v_out;
end
$fn$;
revoke all on function public.phb_route_stranded(uuid) from public, anon, authenticated, service_role;
comment on function public.phb_route_stranded(uuid) is
  'SB-859: called by phb_begin only. Moves up to 5 movable rows of phb_route_preview(job) (build to the roster engineer, test to the roster QA agent); an engineer move stands only if the ticket then is a v_phb_candidates row. Registry meta.ticket_routing_mode off | dry_run (default) | live. Every live move is logged in phb_ticket_routing_log.';

-- 4 attended reversal of one logged move
create function public.phb_route_reverse(p_log_id uuid, p_quote text, p_said_at timestamptz)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $fn$
declare
  c_rule constant text := 'SB-859';
  v_app text := coalesce(pg_catalog.current_setting('application_name', true), '');
  l public.phb_ticket_routing_log;
  v_before record; v_after record;
  v_n integer; v_id uuid; v_state text; v_msg text;
  v_res jsonb;
begin
  <<work>>
  begin
    if v_app ~ '^cloud:' then
      v_res := pg_catalog.jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_ATTENDED'); exit work;
    end if;
    if p_quote is null or pg_catalog.btrim(p_quote) = '' or p_said_at is null then
      v_res := pg_catalog.jsonb_build_object('outcome', 'REFUSED', 'reason', 'QUOTE_REQUIRED'); exit work;
    end if;
    if p_said_at > pg_catalog.now() + interval '5 minutes' then
      v_res := pg_catalog.jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_SAID_AT'); exit work;
    end if;
    select * into l from public.phb_ticket_routing_log g where g.id = p_log_id;
    if not found then
      v_res := pg_catalog.jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_FOUND'); exit work;
    end if;
    if l.route = 'reverse' then
      v_res := pg_catalog.jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_A_MOVE'); exit work;
    end if;
    perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('phb_route_reverse:' || l.work_item_id::text));
    if exists (select 1 from public.phb_ticket_routing_log g where g.reverses_id = l.id) then
      v_res := pg_catalog.jsonb_build_object('outcome', 'REFUSED', 'reason', 'ALREADY_REVERSED'); exit work;
    end if;
    select x.status, x.held_by_gate, x.approval_status, x.approved_by, x.approved_at, x.authority_level, x.action_category
      into v_before from public.work_items x where x.id = l.work_item_id;
    update public.work_items x
       set assigned_agent_id = l.from_agent_id,
           assignee = case when l.from_agent_id is null then l.from_assignee else x.assignee end
     where x.id = l.work_item_id and x.status = 'todo' and x.held_by_gate is null
       and x.assigned_agent_id is not distinct from l.to_agent_id;
    get diagnostics v_n = row_count;
    if v_n <> 1 then
      v_res := pg_catalog.jsonb_build_object('outcome', 'REFUSED', 'reason', 'MOVED_ON'); exit work;
    end if;
    select x.status, x.held_by_gate, x.approval_status, x.approved_by, x.approved_at, x.authority_level, x.action_category,
           x.assigned_agent_id
      into v_after from public.work_items x where x.id = l.work_item_id;
    if (v_after.status, v_after.held_by_gate, v_after.approval_status, v_after.approved_by, v_after.approved_at,
        v_after.authority_level, v_after.action_category)
       is distinct from
       (v_before.status, v_before.held_by_gate, v_before.approval_status, v_before.approved_by, v_before.approved_at,
        v_before.authority_level, v_before.action_category)
       or v_after.assigned_agent_id is distinct from l.from_agent_id then
      raise exception using errcode = 'P0001', message = 'SB-859: reversal would change more than the assignee';
    end if;
    insert into public.phb_ticket_routing_log (user_id, work_item_id, ticket_code, job, run_id, route, work_type,
                                               from_agent_id, from_assignee, to_agent_id, to_assignee, reverses_id, quote, said_at)
    values (l.user_id, l.work_item_id, l.ticket_code, l.job, null, 'reverse', l.work_type,
            l.to_agent_id, l.to_assignee, l.from_agent_id, l.from_assignee, l.id, pg_catalog.left(p_quote, 1000), p_said_at)
    returning id into v_id;
    v_res := pg_catalog.jsonb_build_object('outcome', 'REVERSED', 'ticket', l.ticket_code, 'log_id', v_id, 'reverses_id', l.id);
  exception when others then
    get stacked diagnostics v_state = returned_sqlstate, v_msg = message_text;
    v_res := pg_catalog.jsonb_build_object('outcome', 'REFUSED', 'reason', 'ERROR', 'sqlstate', v_state, 'message', pg_catalog.left(v_msg, 280));
  end work;
  return pg_catalog.jsonb_build_object('rule', c_rule, 'fn', 'phb_route_reverse', 'log_id', p_log_id) || v_res;
end
$fn$;
revoke all on function public.phb_route_reverse(uuid, text, timestamptz) from public, anon, authenticated, service_role;
comment on function public.phb_route_reverse(uuid, text, timestamptz) is
  'SB-859: attended only (refuses cloud: sessions). Puts one logged move back (assignee before the move) if the ticket is still todo with the moved-to agent, and logs a reverse row with Jason''s quote. Never raises.';

-- 5 phb_begin: call phb_route_stranded inside the SB-860 marker window and add bundle.ticket_routing
do $begin_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$  v_trm text ;
  v_tr jsonb ;
begin
$o0$,
    $o1$    exception when others then null ;
    end ;
  end ;
  perform set_config('supabrain.phb_begin_run', '', true) ;
$o1$,
    $o2$    'backlog_promotion', v_promo) ;
$o2$];
  v_new text[] := array[
    $n0$  v_trm text ;
  v_tr jsonb ;
  v_route jsonb ;
  v_route_msg text ;
  v_route_state text ;
begin
$n0$,
    $n1$    exception when others then null ;
    end ;
  end ;
  -- SB-859: move up to 5 stranded build/test tickets to this lane's roster engineer / QA agent before candidates are read.
  -- Never fails the run.
  begin
    v_route := public.phb_route_stranded(v_run) ;
  exception when others then
    get stacked diagnostics v_route_state = returned_sqlstate, v_route_msg = message_text ;
    v_route := jsonb_build_object('rule', 'SB-859', 'outcome', 'ERROR', 'error', left(v_route_state || ' ' || v_route_msg, 280)) ;
    begin
      update public.agent_runs ar set run_metadata = ar.run_metadata || jsonb_build_object('ticket_routing', v_route)
       where ar.id = v_run ;
    exception when others then null ;
    end ;
  end ;
  perform set_config('supabrain.phb_begin_run', '', true) ;
$n1$,
    $n2$    'backlog_promotion', v_promo,
    'ticket_routing', v_route) ;
$n2$];
  i integer;
begin
  -- in-place edit of the live definition (SB-862 A1-1 method): each old text must occur exactly once; the result is pinned
  v_def := pg_catalog.pg_get_functiondef('public.phb_begin(text,text,text)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-859: phb_begin edit % anchor not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure)
     is distinct from 'fc1792afc88d6779b8c18115a5a76722' then
    raise exception 'SB-859: phb_begin md5 after the edit is not fc1792af';
  end if;
end
$begin_edit$;

-- 6 registry switch: dry_run for the two live heartbeats (production rows; TEST has neither row, 0 rows there).
--   The stamp copies the quote and said_at of this transaction's override token (SB-862 precedent).
update public.scheduled_job_registry j
   set meta = coalesce(j.meta, '{}'::jsonb) || pg_catalog.jsonb_build_object(
         'ticket_routing_mode', 'dry_run',
         'ticket_routing_mode_set', pg_catalog.jsonb_build_object('at', pg_catalog.now(), 'by', 'Supabase Platform Engineer (SB-859 apply)',
                                                                'quote', o.quote, 'said_at', o.said_at, 'override_id', o.id,
                                                                'basis', 'SB-859; Jason 2026-11-22 approval, governance_audit 908ed29b'))
  from public.ddl_override_tokens o
 where o.id::text = pg_catalog.current_setting('supabrain.ddl_override', true) and o.txid = pg_catalog.txid_current()
   and j.job in ('phb-sb', 'phb-lce') and not (coalesce(j.meta, '{}'::jsonb) ? 'ticket_routing_mode');

-- P1 post-checks; any failure rolls the whole migration back
do $post$
declare
  v_bad text;
  v_test boolean := pg_catalog.to_regclass('_env.marker') is not null;
begin
  select pg_catalog.concat_ws(', ',
    case when not (select c.relrowsecurity from pg_catalog.pg_class c where c.oid = 'public.phb_ticket_routing_log'::regclass) then 'rls' end,
    case when (select c.relacl::text from pg_catalog.pg_class c where c.oid = 'public.phb_ticket_routing_log'::regclass)
              is distinct from '{postgres=arwdDxtm/postgres}' then 'log_acl' end,
    case when (select pg_catalog.array_agg(t.tgname::text order by t.tgname) from pg_catalog.pg_trigger t
                where t.tgrelid = 'public.phb_ticket_routing_log'::regclass and not t.tgisinternal)
              is distinct from array['trg_phb_ticket_routing_log_append_only', 'trg_phb_ticket_routing_log_no_truncate'] then 'log_triggers' end,
    case when exists (select 1 from pg_catalog.pg_policy po where po.polrelid = 'public.phb_ticket_routing_log'::regclass
                       and po.polpermissive) then 'log_permissive_policy' end,
    case when (select pg_catalog.string_agg(p.proname || ':' || p.prosecdef::text || ':' || p.proconfig::text || ':' || coalesce(p.proacl::text, 'null'), ' ' order by p.proname)
                 from pg_catalog.pg_proc p
                where p.oid in ('public.phb_route_preview(text)'::regprocedure, 'public.phb_route_stranded(uuid)'::regprocedure,
                                'public.phb_route_reverse(uuid,text,timestamptz)'::regprocedure))
              is distinct from 'phb_route_preview:true:{"search_path=\"\""}:{postgres=X/postgres} phb_route_reverse:true:{"search_path=\"\""}:{postgres=X/postgres} phb_route_stranded:true:{"search_path=\"\""}:{postgres=X/postgres}' then 'fn_props' end,
    case when (select p.provolatile from pg_catalog.pg_proc p where p.oid = 'public.phb_route_preview(text)'::regprocedure) <> 's' then 'preview_volatility' end,
    case when (select p.prosecdef::text || '|' || p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure)
              is distinct from 'true|{"search_path=public, pg_temp"}' then 'phb_begin_cfg' end,
    case when not v_test and (select count(*) from public.scheduled_job_registry j where j.job in ('phb-sb', 'phb-lce')
                                and j.meta ->> 'ticket_routing_mode' = 'dry_run'
                                and j.meta -> 'ticket_routing_mode_set' ->> 'quote' is not null) <> 2 then 'registry_production' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-859 post-check failed: %', v_bad;
  end if;
  raise notice 'SB-859 build record: phb_route_preview %, phb_route_stranded %, phb_route_reverse %, phb_begin %',
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_route_preview(text)'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_route_stranded(uuid)'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_route_reverse(uuid,text,timestamptz)'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure);
end
$post$;
;
