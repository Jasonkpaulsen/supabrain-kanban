-- SB-745 jmh_v1.3.2 (option A): F4 status-move step of the JARVIS evening fleet review moved into SQL.
-- Migration name: sb745_fleet_f4_functions. System Architect (58a8ccf9-560b-49ba-8127-2ecb364521de), 2026-11-19.
-- Revision R1 (Process Engineer review 9b1f7ded): an L3/L4 ticket with action_category null routes PM_UNCATEGORIZED
-- and the M1 UPDATE requires action_category is not null (C1 must not fail open on uncategorized tickets).
-- Authority: Jason, 2026-11-19, to JARVIS: "Implement now- fully execute sb-745" (option A, AA-1..AA-4).
--
-- Additive only: 3 new functions, no table change, no drop, no OR REPLACE, no GRANT.
--   * GRANT is an override-only tag of the SB-778 ddl_guard (ddl_command_start), so this file has none.
--     The owner (postgres, the role the scheduled sweeps connect as) keeps EXECUTE as owner; the
--     postgres default ACL in public already grants new functions to postgres only.
--   * REVOKE below is belt and braces (SB-838 posture: no anon/authenticated/service_role/PUBLIC execute).
--   * Names start with fleet_f4_, which matches no SB-778 protected prefix.
-- SECURITY INVOKER on purpose (see DESIGN_CHANGES.md): the only caller is postgres, so DEFINER would add
-- no privilege the caller lacks, only a second privileged entry point. Every write still passes the
-- work_items gate triggers (enforce_authority_governance, enforce_human_approval, ...) exactly as the
-- v1.3.1 prose statements did. search_path is pinned to '' and every name is schema-qualified.
--
-- Safety properties (v1.3.1 F4 -> here): evening only (22023 for any other slot); C1 HUMAN_ONLY /
-- FORBIDDEN filter first (view blockers plus the direct 21-category list; a null category is never asked); only todo -> awaiting_jason,
-- only unapproved L3/L4, compare-and-set UPDATE carrying every M1 guard; one cloud:jarvis-evening:fleet
-- governance_audit row per move; one proposed decisions row per ask (AA-4); 3 asks per ET day enforced
-- under an advisory lock; dry run (fleet_review_mode() not exactly 'live', or missing) writes nothing;
-- FAM rows return ids, codes, counts and reason codes only, and FAM decision text is generated here.
-- Never: approval fields, *_exempt / wip_override / qa_gate_exempt, held_by_gate, authority_level,
-- action_category, deletes, test_runs, approve/decide. The functions write work_items.status (one column)
-- and insert into governance_audit and decisions. Nothing else.

-- 1. Candidates (read only): Q2 + Q3 with routes, today's cap and ask rank.
create function public.fleet_f4_candidates(p_slot text)
returns table (
  ask text,              -- 'move' (ticket) or 'enroll' (dormant project)
  route text,            -- HELD | PM_UNCATEGORIZED | LIST_APPROVAL_STATE | PACKAGE_OPEN | ASK | ENROLL | DORMANT_QUIET
  ask_rank integer,      -- 1.. for ASK then ENROLL rows, in route order; null otherwise
  would_ask boolean,     -- ask_rank within today's remaining cap
  target_id uuid,        -- work_items.id (move) or projects.id (enroll)
  code text,             -- ticket_code (move) or project_key (enroll)
  project_key text,
  fam boolean,
  authority_level integer,
  action_category text,
  approval_status text,
  verdicts text,
  owner text,            -- assigned agent name; always null when fam
  wake jsonb             -- enroll rows: {approved_todo, oldest_days, review_n}
)
language plpgsql
stable
security invoker
set search_path = ''
as $fn$
#variable_conflict use_column
declare
  c_user constant uuid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  c_c1 constant text[] := array['production_deployment', 'credential_change', 'data_deletion', 'schema_change_breaking',
    'new_automation', 'banking_connection', 'financial_transaction', 'purchase', 'large_expenditure', 'external_commitment',
    'public_communication', 'third_party_integration', 'security_policy_change', 'governance_change', 'ethical_decision',
    'hiring', 'legal_matter', 'long_term_priorities', 'personal_matter', 'privacy_matter', 'project_strategy'];
  v_mid timestamptz := (pg_catalog.date_trunc('day', pg_catalog.now() at time zone 'America/New_York') at time zone 'America/New_York');
  v_left integer;
begin
  if p_slot is distinct from 'evening' then
    raise exception 'SB-745 F4 runs in the evening sweep only (AA-4); slot % refused', coalesce(p_slot, 'null')
      using errcode = '22023';
  end if;

  select greatest(0, 3 - greatest(
           (select count(*) from public.decisions d
             where d.user_id = c_user and 'jmh-ask' = any (d.tags) and d.created_at >= v_mid),
           (select count(*) from public.governance_audit g
             where g.user_id = c_user and g.notes ~ 'cloud:jarvis-(morning|midday|evening):fleet'
               and g.to_status = 'awaiting_jason' and g.created_at >= v_mid)))::integer
    into v_left;

  return query
  with v as (
    select x.work_item_id,
           max(x.agent) as agent,
           bool_or(x.blockers && array['HUMAN_ONLY', 'FORBIDDEN_CATEGORY']) as held,
           string_agg(distinct x.verdict, ',') as verdicts
      from public.v_phb_ticket_verdicts x
     where x.status = 'todo'
       and ((x.authority_level in (3, 4) and x.verdict in ('SKIP_NOT_APPROVED', 'SKIP_HIGH_NOT_APPROVED', 'SKIP_NOT_JASON_APPROVED'))
            or x.verdict = 'SKIP_UNCATEGORIZED')
     group by x.work_item_id
  ), t as (
    select w.id, w.ticket_code, p.project_key, f.fam, w.authority_level, w.action_category, w.approval_status, v.verdicts,
           case when f.fam then null else v.agent end as owner,
           case w.priority when 'critical' then 0 when 'high' then 1 when 'medium' then 2 else 3 end as prio,
           w.created_at,
           -- C1 first: HELD before any approval test (view blockers, plus the direct category list)
           case when v.held or coalesce(w.action_category, '') = any (c_c1) then 'HELD'
                when public.phb_is_approved(w) or w.authority_level < 3 then 'PM_UNCATEGORIZED'
                when w.approval_status not in ('pending', 'not_required') or w.approved_by is not null or w.approved_at is not null then 'LIST_APPROVAL_STATE'
                -- R1 (PE 9b1f7ded): an uncategorized ticket cannot pass C1, so it goes to its PM, never to Jason
                when w.action_category is null then 'PM_UNCATEGORIZED'
                when exists (select 1 from public.decisions d where d.status = 'proposed' and d.work_item_id = w.id) then 'PACKAGE_OPEN'
                else 'ASK' end as route
      from v
      join public.work_items w on w.id = v.work_item_id and w.user_id = c_user
      join public.projects p on p.id = w.project_id
      cross join lateral (select (p.domain = 'family' or p.project_key = 'FAM' or exists (
                            select 1 from public.projects pp where pp.id = p.parent_project_id and pp.project_key = 'FAM')) as fam) f
  ), d as (
    select p.id, p.project_key,
           (p.domain = 'family' or p.project_key = 'FAM' or exists (
              select 1 from public.projects pp where pp.id = p.parent_project_id and pp.project_key = 'FAM')) as fam,
           (count(w.id) filter (where w.status = 'todo' and public.phb_is_approved(w)))::integer as approved_todo,
           round(coalesce(max(extract(epoch from pg_catalog.now() - coalesce(w.approved_at, w.created_at)) / 86400.0)
                 filter (where w.status = 'todo' and public.phb_is_approved(w)), 0)::numeric, 1) as oldest_days,
           (count(w.id) filter (where w.status = 'review'))::integer as review_n,
           exists (select 1 from public.decisions dd where dd.status = 'proposed' and dd.project_id = p.id and dd.meta->>'ask' = 'enroll') as package_open
      from public.projects p
      left join public.work_items w on w.project_id = p.id and not w.archived and w.status in ('todo', 'review')
     where p.user_id = c_user and p.status = 'paused' and not p.archived
     group by p.id
  ), tr as (
    select t.*, case when t.route = 'ASK' then (row_number() over (partition by (t.route = 'ASK') order by t.prio, t.created_at, t.ticket_code))::integer end as rk
      from t
  ), dr as (
    select d.*,
           case when d.package_open and (d.approved_todo >= 3 or d.oldest_days > 5 or d.review_n > 0) then 'PACKAGE_OPEN'
                when d.approved_todo >= 3 or d.oldest_days > 5 or d.review_n > 0 then 'ENROLL'
                else 'DORMANT_QUIET' end as route
      from d
  ), drr as (
    select dr.*, case when dr.route = 'ENROLL'
                      then ((select count(*) from t where t.route = 'ASK')
                            + row_number() over (partition by (dr.route = 'ENROLL') order by dr.project_key))::integer end as rk
      from dr
  )
  select 'move'::text, tr.route, tr.rk, coalesce(tr.rk <= v_left, false), tr.id, tr.ticket_code, tr.project_key, tr.fam,
         tr.authority_level, tr.action_category, tr.approval_status, tr.verdicts, tr.owner, null::jsonb
    from tr
  union all
  select 'enroll'::text, drr.route, drr.rk, coalesce(drr.rk <= v_left, false), drr.id, drr.project_key, drr.project_key, drr.fam,
         null::integer, null::text, null::text, null::text, null::text,
         jsonb_build_object('approved_todo', drr.approved_todo, 'oldest_days', drr.oldest_days, 'review_n', drr.review_n)
    from drr
   order by 3 nulls last, 2, 6;
end
$fn$;

-- 2. Summary (read only): Q1 + Q4 + Q5 + route counts, code sets and dry-run signals for m.
create function public.fleet_f4_summary(p_slot text)
returns jsonb
language plpgsql
stable
security invoker
set search_path = ''
as $fn$
declare
  c_user constant uuid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  v_t0 timestamptz := pg_catalog.clock_timestamp();
  v_mid timestamptz := (pg_catalog.date_trunc('day', pg_catalog.now() at time zone 'America/New_York') at time zone 'America/New_York');
  v_mode text;
  v_asks integer;
  v_moves integer;
  v_c jsonb;
  v_sets jsonb;
  v_pr text[];
  v_att text[];
  v_changed jsonb := '{}'::jsonb;
  k text;
  v_prev jsonb;
  v_now jsonb;
  v_ch boolean;
begin
  if p_slot is distinct from 'evening' then
    raise exception 'SB-745 F4 runs in the evening sweep only (AA-4); slot % refused', coalesce(p_slot, 'null')
      using errcode = '22023';
  end if;

  v_mode := 'dry_run';
  if pg_catalog.to_regprocedure('public.fleet_review_mode()') is not null then
    execute 'select public.fleet_review_mode()::text' into v_mode;
    v_mode := case when v_mode = 'live' then 'live' else 'dry_run' end;
  end if;

  select count(*) into v_asks from public.decisions d
   where d.user_id = c_user and 'jmh-ask' = any (d.tags) and d.created_at >= v_mid;
  select count(*) into v_moves from public.governance_audit g
   where g.user_id = c_user and g.notes ~ 'cloud:jarvis-(morning|midday|evening):fleet'
     and g.to_status = 'awaiting_jason' and g.created_at >= v_mid;

  with c as materialized (select * from public.fleet_f4_candidates(p_slot))
  select jsonb_build_object(
           'routes', coalesce((select jsonb_object_agg(r.route, r.n) from (select c.route, count(*) as n from c group by c.route) r), '{}'::jsonb),
           'would_ask', (select coalesce(jsonb_agg(c.code order by c.ask_rank), '[]'::jsonb) from c where c.would_ask),
           'held_set', (select coalesce(jsonb_agg(c.code order by c.code), '[]'::jsonb) from c where c.route = 'HELD'),
           'list_set', (select coalesce(jsonb_agg(c.code order by c.code), '[]'::jsonb) from c where c.route = 'LIST_APPROVAL_STATE'),
           'pm_uncat_set', (select coalesce(jsonb_agg(c.code order by c.code), '[]'::jsonb) from c where c.route = 'PM_UNCATEGORIZED'),
           'package_open', (select coalesce(jsonb_agg(c.code order by c.code), '[]'::jsonb) from c where c.route = 'PACKAGE_OPEN'),
           'woken', (select coalesce(jsonb_agg(c.code order by c.code), '[]'::jsonb) from c where c.ask = 'enroll' and c.route in ('ENROLL', 'PACKAGE_OPEN')),
           'paused_projects', (select count(*) from c where c.ask = 'enroll'))
    into v_c;

  select coalesce(array_agg(w.ticket_code order by w.ticket_code) filter (where k2.cause = 'AWAITING_MERGE'), '{}'),
         coalesce(array_agg(w.ticket_code order by w.ticket_code) filter (where k2.cause = 'ATTENDED_ONLY'), '{}')
    into v_pr, v_att
    from public.phb_parks k2
    join public.work_items w on w.id = k2.work_item_id and w.user_id = c_user
   where k2.cleared_at is null and k2.cause in ('AWAITING_MERGE', 'ATTENDED_ONLY');

  v_sets := jsonb_build_object('held_set', v_c->'held_set', 'list_set', v_c->'list_set',
                               'pm_uncat_set', v_c->'pm_uncat_set', 'pr_set', pg_catalog.to_jsonb(v_pr));

  select r.run_metadata into v_prev from public.agent_runs r
   where r.user_id = c_user and r.run_metadata->>'registry_job' = 'jarvis-evening' and r.status = 'completed'
     and r.run_metadata ? 'pr_set'
   order by r.started_at desc limit 1;

  -- changed = differs from last completed evening (no row, null or non-array = differs); compared as sorted sets
  foreach k in array array['held_set', 'list_set', 'pm_uncat_set', 'pr_set'] loop
    v_now := v_sets->k;
    if v_prev is null or pg_catalog.jsonb_typeof(v_prev->k) is distinct from 'array' then
      v_ch := true;
    else
      select (select coalesce(jsonb_agg(e order by e), '[]'::jsonb) from (select distinct jsonb_array_elements_text(v_prev->k) as e) s1)
             is distinct from
             (select coalesce(jsonb_agg(e order by e), '[]'::jsonb) from (select distinct jsonb_array_elements_text(v_now) as e) s2)
        into v_ch;
    end if;
    v_changed := v_changed || jsonb_build_object(k, v_ch);
  end loop;

  return jsonb_build_object(
    'slot', p_slot, 'mode', v_mode, 'fn', 'fleet_f4_summary',
    'et_dow', extract(isodow from pg_catalog.now() at time zone 'America/New_York')::integer,
    'cap', 3, 'asks_today', v_asks, 'moves_today', v_moves, 'cap_left', greatest(0, 3 - greatest(v_asks, v_moves)),
    'routes', v_c->'routes', 'would_ask', v_c->'would_ask', 'package_open', v_c->'package_open',
    'held_set', v_c->'held_set', 'list_set', v_c->'list_set', 'pm_uncat_set', v_c->'pm_uncat_set',
    'pr_set', pg_catalog.to_jsonb(v_pr), 'attended_set', pg_catalog.to_jsonb(v_att),
    'changed', v_changed,
    'dormant', jsonb_build_object('paused', v_c->'paused_projects', 'woken', v_c->'woken'),
    'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
end
$fn$;

-- 3. Apply (one guarded ask): M1+M2+M3 (move) or N1 (enroll) in one subtransaction; dry run writes nothing.
create function public.fleet_f4_apply(p_slot text, p_run uuid, p_target uuid, p_reason text default null)
returns jsonb
language plpgsql
volatile
security invoker
set search_path = ''
as $fn$
declare
  c_user constant uuid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  c_by constant text := 'JARVIS — Master Orchestrator';
  c_c1 constant text[] := array['production_deployment', 'credential_change', 'data_deletion', 'schema_change_breaking',
    'new_automation', 'banking_connection', 'financial_transaction', 'purchase', 'large_expenditure', 'external_commitment',
    'public_communication', 'third_party_integration', 'security_policy_change', 'governance_change', 'ethical_decision',
    'hiring', 'legal_matter', 'long_term_priorities', 'personal_matter', 'privacy_matter', 'project_strategy'];
  v_t0 timestamptz := pg_catalog.clock_timestamp();
  v_mid timestamptz := (pg_catalog.date_trunc('day', pg_catalog.now() at time zone 'America/New_York') at time zone 'America/New_York');
  v_mode text := 'dry_run';
  v_tag text;
  v_c record;
  v_asks integer;
  v_moves integer;
  v_dec text;
  v_why text;
  v_wi uuid;
  v_audit uuid;
  v_decision uuid;
  v_state text;
  v_msg text;
  v_out jsonb;
begin
  if p_slot is distinct from 'evening' then
    raise exception 'SB-745 F4 runs in the evening sweep only (AA-4); slot % refused', coalesce(p_slot, 'null')
      using errcode = '22023';
  end if;
  v_tag := 'cloud:jarvis-' || p_slot || ':fleet';
  v_out := jsonb_build_object('slot', p_slot, 'fn', 'fleet_f4_apply', 'target_id', p_target);

  if pg_catalog.to_regprocedure('public.fleet_review_mode()') is not null then
    execute 'select public.fleet_review_mode()::text' into v_mode;
    v_mode := case when v_mode = 'live' then 'live' else 'dry_run' end;
  end if;
  v_out := v_out || jsonb_build_object('mode', v_mode);

  -- the run must be this evening sweep's own running fleet run (F0 FLEET_RUN)
  if p_run is null or not exists (
       select 1 from public.agent_runs r
        where r.id = p_run and r.user_id = c_user and r.status = 'running'
          and r.run_metadata->>'registry_job' = 'jarvis-' || p_slot) then
    return v_out || jsonb_build_object('outcome', 'REFUSED', 'reason', 'RUN_NOT_RUNNING',
                                      'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
  end if;

  -- live: serialize asks so the 3-per-day cap cannot be passed by two concurrent calls
  if v_mode = 'live' then
    perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('fleet_f4_ask:' || c_user::text));
  end if;

  -- re-derive the route now (C1 filter first, approval state, open package), never trust the caller's list
  select c.* into v_c from public.fleet_f4_candidates(p_slot) c where c.target_id = p_target limit 1;
  if not found then
    return v_out || jsonb_build_object('outcome', 'SKIPPED', 'reason', 'NOT_CANDIDATE',
                                      'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
  end if;
  v_out := v_out || jsonb_build_object('ask', v_c.ask, 'code', v_c.code, 'fam', v_c.fam, 'route', v_c.route, 'ask_rank', v_c.ask_rank);
  if v_c.route not in ('ASK', 'ENROLL') then
    return v_out || jsonb_build_object('outcome', 'SKIPPED', 'reason', v_c.route,
                                      'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
  end if;

  select count(*) into v_asks from public.decisions d
   where d.user_id = c_user and 'jmh-ask' = any (d.tags) and d.created_at >= v_mid;
  select count(*) into v_moves from public.governance_audit g
   where g.user_id = c_user and g.notes ~ 'cloud:jarvis-(morning|midday|evening):fleet'
     and g.to_status = 'awaiting_jason' and g.created_at >= v_mid;
  -- cap: 3 asks per ET day (moves and enroll asks together), asked in route order
  if greatest(v_asks, v_moves) >= 3 or not v_c.would_ask then
    return v_out || jsonb_build_object('outcome', 'SKIPPED', 'reason', 'CAP_REACHED', 'asks_today', v_asks, 'moves_today', v_moves,
                                      'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
  end if;

  -- package text: FAM gets codes only, generated here; the caller's text is used for non-FAM only (max 600 chars)
  if v_c.ask = 'move' then
    v_dec := case when v_c.fam or coalesce(btrim(p_reason), '') = ''
                  then v_c.code || ': decision needed (L' || v_c.authority_level || '). Reason codes: ' || coalesce(v_c.verdicts, 'none')
                       || '; category ' || coalesce(v_c.action_category, 'none') || '.'
                  else left(btrim(p_reason), 600) end;
    v_why := 'verdict ' || coalesce(v_c.verdicts, 'none') || '; level L' || v_c.authority_level || '; category '
             || coalesce(v_c.action_category, 'none') || '; route ASK (C1 HUMAN_ONLY/FORBIDDEN filter passed).';
  else
    v_dec := case when v_c.fam or coalesce(btrim(p_reason), '') = ''
                  then v_c.code || ': enroll in a project heartbeat? Wake counts: approved_todo ' || (v_c.wake->>'approved_todo')
                       || ', oldest_days ' || (v_c.wake->>'oldest_days') || ', review_n ' || (v_c.wake->>'review_n') || '.'
                  else left(btrim(p_reason), 600) end;
    v_why := 'SB-552 dormant project met the wake rule.';
  end if;

  if v_mode <> 'live' then
    -- AA-1: dry run writes nothing (no move, no audit row, no decisions row)
    return v_out || jsonb_build_object('outcome', case when v_c.ask = 'move' then 'WOULD_MOVE' else 'WOULD_ENROLL' end,
                                      'asks_today', v_asks, 'cap_left', 3 - greatest(v_asks, v_moves),
                                      'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
  end if;

  begin
    if v_c.ask = 'move' then
      -- M1: compare-and-set; every guard re-checked at write time
      update public.work_items w set status = 'awaiting_jason'
       where w.id = p_target and w.user_id = c_user and w.status = 'todo' and not w.archived
         and w.authority_level in (3, 4)
         and w.approval_status in ('pending', 'not_required') and w.approved_by is null and w.approved_at is null
         and not public.phb_is_approved(w)
         and w.action_category is not null
         and coalesce(w.action_category, '') <> all (c_c1)
         and not exists (select 1 from public.v_phb_ticket_verdicts x
                          where x.work_item_id = w.id and x.blockers && array['HUMAN_ONLY', 'FORBIDDEN_CATEGORY'])
         and not exists (select 1 from public.decisions d where d.status = 'proposed' and d.work_item_id = w.id)
         and (select count(*) from public.decisions d
               where d.user_id = c_user and 'jmh-ask' = any (d.tags) and d.created_at >= v_mid) < 3
         and (select count(*) from public.governance_audit g
               where g.user_id = c_user and g.notes ~ 'cloud:jarvis-(morning|midday|evening):fleet'
                 and g.to_status = 'awaiting_jason' and g.created_at >= v_mid) < 3
      returning w.id into v_wi;
      if v_wi is null then
        return v_out || jsonb_build_object('outcome', 'SKIPPED', 'reason', 'GUARD_FAILED',
                                          'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
      end if;

      -- M2: the H9-visible fleet audit row
      insert into public.governance_audit (user_id, work_item_id, authority_level, action_category, decided_by, decision,
                                           from_status, to_status, notes)
      select w.user_id, w.id, w.authority_level, w.action_category, c_by, 'escalated', 'todo', 'awaiting_jason',
             v_tag || ' run ' || p_run::text || ' decision package'
        from public.work_items w where w.id = v_wi and w.status = 'awaiting_jason'
      returning id into v_audit;

      -- M3: the decision package (AA-4)
      insert into public.decisions (user_id, project_id, work_item_id, title, decision, reasoning, tags, status, meta)
      select w.user_id, w.project_id, w.id, w.ticket_code || ': decision needed (L' || w.authority_level || ')', v_dec, v_why,
             array['decision-package', 'awaiting-jason', 'jmh-ask', lower(w.ticket_code)], 'proposed',
             jsonb_build_object('ask', 'move', 'fleet_run', p_run::text, 'slot', p_slot, 'prepared_by', c_by,
                                'authority_level', w.authority_level, 'action_category', w.action_category, 'via', 'fleet_f4_apply')
        from public.work_items w
       where w.id = v_wi and w.status = 'awaiting_jason'
         and not exists (select 1 from public.decisions d where d.status = 'proposed' and d.work_item_id = w.id)
      returning id into v_decision;

      if v_audit is null or v_decision is null then
        -- all or nothing: undo the move rather than leave package_missing
        raise exception 'SB-745 F4: move without audit row or package for %', v_c.code using errcode = 'P0001';
      end if;
      v_out := v_out || jsonb_build_object('outcome', 'MOVED', 'audit_id', v_audit, 'decision_id', v_decision);
    else
      -- N1: enroll ask
      insert into public.decisions (user_id, project_id, title, decision, reasoning, tags, status, meta)
      select p.user_id, p.id, p.project_key || ': enroll in a project heartbeat?', v_dec, v_why,
             array['decision-package', 'awaiting-jason', 'jmh-ask', 'enroll', lower(p.project_key)], 'proposed',
             jsonb_build_object('ask', 'enroll', 'fleet_run', p_run::text, 'slot', p_slot, 'prepared_by', c_by, 'via', 'fleet_f4_apply')
        from public.projects p
       where p.id = p_target and p.user_id = c_user and p.status = 'paused' and not p.archived
         and not exists (select 1 from public.decisions d where d.status = 'proposed' and d.project_id = p.id and d.meta->>'ask' = 'enroll')
         and (select count(*) from public.decisions d
               where d.user_id = c_user and 'jmh-ask' = any (d.tags) and d.created_at >= v_mid) < 3
      returning id into v_decision;
      if v_decision is null then
        return v_out || jsonb_build_object('outcome', 'SKIPPED', 'reason', 'GUARD_FAILED',
                                          'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
      end if;
      v_out := v_out || jsonb_build_object('outcome', 'ENROLL_ASKED', 'decision_id', v_decision);
    end if;
  exception when others then
    -- the subtransaction is rolled back: no move, no audit row, no package. Recorded once, never retried.
    get stacked diagnostics v_state = returned_sqlstate, v_msg = message_text;
    return v_out || jsonb_build_object('outcome', 'REFUSED', 'sqlstate', v_state,
                                      'message', case when v_c.fam then null else left(v_msg, 200) end,
                                      'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
  end;

  return v_out || jsonb_build_object('asks_today', v_asks + 1,
                                    'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
end
$fn$;

revoke all on function public.fleet_f4_candidates(text) from public, anon, authenticated, service_role;
revoke all on function public.fleet_f4_summary(text) from public, anon, authenticated, service_role;
revoke all on function public.fleet_f4_apply(text, uuid, uuid, text) from public, anon, authenticated, service_role;

comment on function public.fleet_f4_candidates(text) is
  'SB-745 jmh_v1.3.2 F4 (evening only): read-only candidates. C1 HUMAN_ONLY/FORBIDDEN routed HELD first; routes, ask rank, would_ask within 3 asks/ET day. FAM: owner null, codes only.';
comment on function public.fleet_f4_summary(text) is
  'SB-745 jmh_v1.3.2 F4 (evening only): read-only counts, code sets, changed flags vs last evening, mode and ms for m.';
comment on function public.fleet_f4_apply(text, uuid, uuid, text) is
  'SB-745 jmh_v1.3.2 F4 (evening only): one guarded ask. Live: compare-and-set todo->awaiting_jason for unapproved L3/L4 + cloud:jarvis-evening:fleet governance_audit row + proposed decisions row, or an enroll decisions row; all or nothing. Dry run: writes nothing.';
;
