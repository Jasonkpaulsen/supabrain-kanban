-- ============================================================================
-- migration_PROD.sql : sb862_ticket_requests (SB-862), PRODUCTION template. NOT APPLIED.
-- Needs Jason's own apply words (decision 82dffb87 J9: "SB-862 build apply"); "build SB-862" is not apply words.
-- Apply ONLY via the attended management-API path (application_name must not start with cloud:), as ONE migration
-- named sb862_ticket_requests, between slots (09:15-12:45, 15:15-18:45 or after ~19:30 ET). Fill the placeholders first:
--   <JASON_APPLY_WORDS>  Jason's exact apply words (inside the $w$ quotes; no quote escaping needed)
--   <JASON_SAID_AT>      when he said them, ISO-8601 with offset
-- Left unfilled, ddl_arm_override refuses (null quote / bad timestamp) and nothing is written.
-- The registry stamp (meta.ticket_requests_mode_set) copies the quote and said_at from this token.
-- Everything below the SHARED BODY marker is byte-identical to migration_TEST.sql (applied on TEST) and to
-- ../migration_body.sql (md5 a65b4f8ea3b3f6665c00fbdb110c720d).
-- ============================================================================
select public.ddl_arm_override('1cb0b67d-bdf2-4902-b641-c6aad2a83031'::uuid, nullif($w$Sb-862 Drop the unqualified fallback, and apply worlds for three production migrations$w$, '<JASON'||'_APPLY_WORDS>'), '2026-11-29T12:32:00-05:00'::timestamptz);

-- PRODUCTION GATE: refuse on TEST (TEST carries _env.marker; production has none)
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-862: migration_PROD.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb862_ticket_requests (SB-862) -- shared body. The environment header (ddl_arm_override + env gate) comes first, written by the builder.
set local lock_timeout = '5s';
set local statement_timeout = '120s';

-- P0 preflight: refuse on drift, on an unarmed transaction, or while a sweep/heartbeat runs
do $pre$
declare
  v_bad text;
begin
  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') = '' then
    raise exception 'SB-862 preflight: ddl_arm_override not armed in this transaction';
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure)
              is distinct from '7a6432f1dd235609f081985ce6b3a43e' then 'phb_begin' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
              is distinct from '017506d1a3c3647ee5796cff621deb2a' then 'ddl_guard' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamptz)'::regprocedure)
              is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b' then 'ddl_arm_override' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_append_only_guard()'::regprocedure)
              is distinct from '9d0ba191ebc8ac98208cda3999b159cc' then 'phb_append_only_guard' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_role_agent(text,text)'::regprocedure)
              is distinct from 'd53f4f7dfe7620b3e451ff66b5ee2952' then 'phb_role_agent' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_profile_agents(jsonb,text)'::regprocedure)
              is distinct from '1e812415fb48f922ab444cbcdc2d198d' then 'phb_profile_agents' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure)
              is distinct from 'ae5c0b8e8dba9ce5f255a1f7ebbb7806' then 'fleet_review_mode' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure)
              is distinct from 'b6f6ca9886462a79f92d033af560ab95' then 'phb_instruction_dedupe' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_human_approval()'::regprocedure)
              is distinct from 'def1f6ecc2f200d98587b53bc21b4eee' then 'enforce_human_approval' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_authority_governance()'::regprocedure)
              is distinct from 'c4501d736f50c71871a161eceaf6cfe5' then 'enforce_authority_governance' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_epic_linkage()'::regprocedure)
              is distinct from '84df4fe27a81cf381d927928e9d0a3b9' then 'enforce_epic_linkage' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_assignee_integrity()'::regprocedure)
              is distinct from '10bd691ad8e58562dc0c89f22603088a' then 'enforce_assignee_integrity' end,
    case when pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_phb_ticket_verdicts'::regclass))
              is distinct from '72965e44d56c6b263a7d362e7b4d7cb2' then 'v_phb_ticket_verdicts' end,
    case when pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_phb_job_projects'::regclass))
              is distinct from '1a1966b9cc19d1b1b8af76675c626435' then 'v_phb_job_projects' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(m.action_category || ':' || m.default_level, ',' order by m.action_category))
                 from public.authority_action_map m) is distinct from '1c89dc8df80add34268fb3f25e29715c' then 'authority_action_map' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || p.proname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname))
                 from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid
                where t.tgrelid = 'public.work_items'::regclass and not t.tgisinternal)
              is distinct from '63d7fe10980b50cbc2d8b50e38175ecf' then 'work_items_triggers' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(c.column_name || ':' || c.data_type || ':' || c.is_nullable || ':' || coalesce(c.column_default, ''), ',' order by c.ordinal_position))
                 from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'work_items')
              is distinct from 'bff63bab107671b2e83122c0f168cc76' then 'work_items_columns' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(c.column_name || ':' || c.data_type || ':' || c.is_nullable || ':' || coalesce(c.column_default, ''), ',' order by c.ordinal_position))
                 from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'heartbeat_instructions')
              is distinct from '3dd5944dd2dabf7a678177fbf012e273' then 'heartbeat_instructions_columns(park_id)' end,
    case when (select pg_catalog.pg_get_constraintdef(c.oid) from pg_catalog.pg_constraint c where c.conname = 'activity_log_action_check')
              is distinct from 'CHECK ((action = ANY (ARRAY[''created''::text, ''updated''::text, ''archived''::text, ''commented''::text, ''moved''::text, ''shared''::text, ''unshared''::text])))'
              then 'activity_log_action_check' end,
    case when (select pg_catalog.pg_get_constraintdef(c.oid) from pg_catalog.pg_constraint c where c.conname = 'work_item_links_link_type_check')
              is distinct from 'CHECK ((link_type = ANY (ARRAY[''blocks''::text, ''blocked_by''::text, ''relates_to''::text, ''duplicates''::text])))'
              then 'work_item_links_link_type_check' end,
    case when not exists (select 1 from pg_catalog.pg_extension e where e.extname = 'pg_trgm' and e.extnamespace = 'extensions'::regnamespace)
              then 'pg_trgm_in_extensions' end,
    case when pg_catalog.to_regclass('public.phb_ticket_requests') is not null
           or pg_catalog.to_regclass('public.v_ticket_requests_open') is not null
           or pg_catalog.to_regclass('public.v_ticket_requests_for_jason') is not null
           or pg_catalog.to_regclass('public.v_ticket_requests_expired') is not null
           or exists (select 1 from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace
                       and p.proname in ('phb_request_ticket', 'phb_convert_ticket_request', 'enforce_phb_no_ticket_insert', 'phb_ticket_requests_guard'))
              then 'objects_already_present' end,
    case when exists (select 1 from public.scheduled_job_registry j where j.meta ? 'ticket_requests_mode') then 'registry_key_present' end,
    case when exists (select 1 from public.agent_runs r where r.status = 'running' and r.started_at > pg_catalog.now() - interval '2 hours'
                       and coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ~ '^(jarvis-(morning|midday|evening)|phb-)')
              then 'run_in_progress' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-862 preflight failed: %', v_bad;
  end if;
end
$pre$;

-- ===== BODY (sb862_ticket_requests) =====
-- 1 table ------------------------------------------------------------------------------------------------
create table public.phb_ticket_requests (
  id                         uuid primary key default gen_random_uuid(),
  user_id                    uuid not null,
  project_id                 uuid not null references public.projects (id),
  source_work_item_id        uuid not null references public.work_items (id),
  park_id                    uuid null references public.phb_parks (id),
  kind                       text not null,
  status                     text not null default 'open',
  route                      text null,
  requested_run_id           uuid not null references public.agent_runs (id),
  requested_job              text not null,
  requested_role             text null,
  pm_job                     text null,
  title                      text null,
  summary                    text null,
  acceptance_criteria        text null,
  proposed_type              text null,
  proposed_level             integer null,
  proposed_category          text null references public.authority_action_map (action_category),
  blocks_source              boolean not null default false,
  possible_duplicate_of      uuid null references public.work_items (id),
  dedupe_key                 text not null,
  refusal_reason             text null,
  refused_count              integer not null default 0,
  last_refused_at            timestamptz null,
  route_level                integer null,
  route_category             text null references public.authority_action_map (action_category),
  route_changed_run_id       uuid null references public.agent_runs (id),
  route_changed_at           timestamptz null,
  converted_work_item_id     uuid null references public.work_items (id),
  duplicate_of_work_item_id  uuid null references public.work_items (id),
  decided_by                 text null,
  decided_run_id             uuid null references public.agent_runs (id),
  decided_at                 timestamptz null,
  decision_note              text null,
  decision_quote             text null,
  decision_said_at           timestamptz null,
  expires_at                 timestamptz not null default (pg_catalog.now() + interval '14 days'),
  expired_at                 timestamptz null,
  meta                       jsonb not null default '{}'::jsonb,
  created_at                 timestamptz not null default pg_catalog.now(),
  updated_at                 timestamptz not null default pg_catalog.now(),
  constraint phb_ticket_requests_status_check
    check (status in ('open', 'refused', 'converted', 'declined', 'duplicate', 'expired')),
  constraint phb_ticket_requests_kind_check
    check (status = 'refused' or kind in ('split', 'child', 'follow_up', 'defect', 'spec_derived_build', 'park_outcome')),
  constraint phb_ticket_requests_kind_len check (char_length(kind) <= 40),
  constraint phb_ticket_requests_route_check check (route is null or route in ('pm', 'jason')),
  constraint phb_ticket_requests_role_check
    check (requested_role is null or requested_role in ('pm', 'architect', 'engineer', 'qa', 'fleet')),
  constraint phb_ticket_requests_type_check
    check (proposed_type is null or proposed_type in ('task', 'bug', 'user_story', 'spike', 'chore', 'requirement')),
  constraint phb_ticket_requests_level_check check (proposed_level is null or proposed_level between 0 and 4),
  constraint phb_ticket_requests_route_level_check
    check (route_level is null or (route_level between 0 and 4 and route_level >= proposed_level)),
  constraint phb_ticket_requests_refused_count_check check (refused_count >= 0),
  constraint phb_ticket_requests_text_len check (
        (title is null or char_length(title) <= 200)
    and (summary is null or char_length(summary) <= 2000)
    and (acceptance_criteria is null or char_length(acceptance_criteria) <= 4000)
    and (decision_note is null or char_length(decision_note) <= 1000)
    and (decision_quote is null or char_length(decision_quote) <= 1000)
    and (refusal_reason is null or char_length(refusal_reason) <= 60)),
  constraint phb_ticket_requests_shape check (
    status = 'refused'
    or (route is not null and requested_role is not null and pm_job is not null and title is not null
        and acceptance_criteria is not null and proposed_type is not null and proposed_level is not null
        and proposed_category is not null)),
  constraint phb_ticket_requests_refused_shape check (status <> 'refused' or (route is null and refusal_reason is not null)),
  constraint phb_ticket_requests_park_shape check (status = 'refused' or kind <> 'park_outcome' or park_id is not null),
  constraint phb_ticket_requests_decided_shape check (
        (status <> 'converted' or converted_work_item_id is not null)
    and (status <> 'duplicate' or duplicate_of_work_item_id is not null)
    and (status not in ('converted', 'declined', 'duplicate') or (decided_by is not null and decided_at is not null))
    and (status <> 'expired' or expired_at is not null)),
  constraint phb_ticket_requests_meta_object check (jsonb_typeof(meta) = 'object')
);

create unique index phb_ticket_requests_refused_key on public.phb_ticket_requests (dedupe_key) where status = 'refused';
create unique index phb_ticket_requests_park_once on public.phb_ticket_requests (park_id)
  where kind = 'park_outcome' and status <> 'refused';
create unique index phb_ticket_requests_converted_once on public.phb_ticket_requests (converted_work_item_id)
  where converted_work_item_id is not null;
create index phb_ticket_requests_run_idx on public.phb_ticket_requests (requested_run_id);
create index phb_ticket_requests_project_day_idx on public.phb_ticket_requests (project_id, created_at);
create index phb_ticket_requests_open_source_idx on public.phb_ticket_requests (source_work_item_id, kind) where status = 'open';
create index phb_ticket_requests_open_job_idx on public.phb_ticket_requests (pm_job, route, created_at) where status = 'open';
create index phb_ticket_requests_expiry_idx on public.phb_ticket_requests (expires_at) where status in ('open', 'expired');
create index phb_ticket_requests_decided_run_idx on public.phb_ticket_requests (decided_run_id) where decided_run_id is not null;
create index phb_ticket_requests_route_run_idx on public.phb_ticket_requests (route_changed_run_id) where route_changed_run_id is not null;

alter table public.phb_ticket_requests enable row level security;   -- ddl_guard G-F does this too; explicit for the record
-- No policy for anon/authenticated. oauth_client_deny (restrictive) is added by the oauth_client_default_deny event trigger.
revoke all on table public.phb_ticket_requests from public, anon, authenticated, service_role;

comment on table public.phb_ticket_requests is
  'SB-862 (ADR-SB-014 3.4): heartbeat ticket requests. Written only through phb_request_ticket and phb_convert_ticket_request; append-only; refusals recorded once per dedupe_key.';

-- 2 guard trigger ----------------------------------------------------------------------------------------
create function public.phb_ticket_requests_guard()
returns trigger
language plpgsql
volatile
security invoker
set search_path = ''
as $fn$
declare
  v_app text := coalesce(pg_catalog.current_setting('application_name', true), '');
  v_fn  text := coalesce(pg_catalog.current_setting('supabrain.ticket_request_fn', true), '');
  c_open_mut constant text[] := array['status', 'route', 'route_level', 'route_category', 'route_changed_run_id', 'route_changed_at',
    'converted_work_item_id', 'duplicate_of_work_item_id', 'decided_by', 'decided_run_id', 'decided_at', 'decision_note',
    'decision_quote', 'decision_said_at', 'expired_at', 'meta', 'updated_at'];
  c_refused_mut constant text[] := array['refusal_reason', 'refused_count', 'last_refused_at', 'meta', 'updated_at'];
  c_final_mut constant text[] := array['meta', 'updated_at'];
begin
  -- G12: a scheduled (cloud:) session writes this table only from inside the two functions
  if v_app like 'cloud:%' and v_fn not in ('phb_request_ticket', 'phb_convert_ticket_request') then
    raise exception using errcode = '42501',
      message = 'SB-862: phb_ticket_requests is written only through phb_request_ticket and phb_convert_ticket_request';
  end if;

  if tg_op = 'INSERT' then
    if new.status not in ('open', 'refused') then
      raise exception using errcode = '23514', message = 'SB-862: a request is inserted as open or refused';
    end if;
    return new;
  end if;

  -- UPDATE
  if old.status = 'open' then
    if (pg_catalog.to_jsonb(new) - c_open_mut) is distinct from (pg_catalog.to_jsonb(old) - c_open_mut) then
      raise exception using errcode = '23514', message = 'SB-862: request identity columns are immutable';
    end if;
    if new.status not in ('open', 'converted', 'declined', 'duplicate', 'expired') then
      raise exception using errcode = '23514', message = pg_catalog.format('SB-862: status %s -> %s refused', old.status, new.status);
    end if;
    if new.route is distinct from old.route and not (old.route = 'pm' and new.route = 'jason' and new.status = 'open') then
      raise exception using errcode = '23514', message = 'SB-862: route only moves pm -> jason while open';
    end if;
  elsif old.status = 'refused' then
    if (pg_catalog.to_jsonb(new) - c_refused_mut) is distinct from (pg_catalog.to_jsonb(old) - c_refused_mut) then
      raise exception using errcode = '23514', message = 'SB-862: a refused request stays refused; only its count moves';
    end if;
    if new.refused_count < old.refused_count then
      raise exception using errcode = '23514', message = 'SB-862: refused_count never goes down';
    end if;
  else
    if (pg_catalog.to_jsonb(new) - c_final_mut) is distinct from (pg_catalog.to_jsonb(old) - c_final_mut) then
      raise exception using errcode = '23514', message = pg_catalog.format('SB-862: a %s request is final', old.status);
    end if;
  end if;
  if new.status = 'expired' and new.expired_at is null then
    new.expired_at := pg_catalog.now();
  end if;
  new.updated_at := pg_catalog.now();
  return new;
end
$fn$;

revoke all on function public.phb_ticket_requests_guard() from public, anon, authenticated, service_role;

create trigger trg_phb_ticket_requests_guard
  before insert or update on public.phb_ticket_requests
  for each row execute function public.phb_ticket_requests_guard();
create trigger trg_phb_ticket_requests_append_only
  before delete on public.phb_ticket_requests
  for each row execute function public.phb_append_only_guard();
create trigger trg_phb_ticket_requests_no_truncate
  before truncate on public.phb_ticket_requests
  for each statement execute function public.phb_append_only_guard();

-- 3 request function -------------------------------------------------------------------------------------
create function public.phb_request_ticket(p_run_id uuid, p_kind text, p_source_work_item_id uuid, p_title text,
                                          p_summary text, p_acceptance_criteria text, p_fields jsonb)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $fn$
declare
  c_user      constant uuid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  c_run_cap   constant integer := 3;          -- J6
  c_day_cap   constant integer := 10;         -- J6, per project per America/New_York day
  c_ttl       constant interval := interval '14 days';   -- J6
  c_sim       constant real := 0.6;
  c_kinds     constant text[] := array['split', 'child', 'follow_up', 'defect', 'spec_derived_build', 'park_outcome'];
  c_roles     constant text[] := array['pm', 'architect', 'engineer', 'qa'];
  c_types     constant text[] := array['task', 'bug', 'user_story', 'spike', 'chore', 'requirement'];
  -- the same two lists as v_phb_ticket_verdicts (md5 72965e44)
  c_forbidden constant text[] := array['production_deployment', 'credential_change', 'data_deletion', 'schema_change_breaking',
    'new_automation', 'banking_connection', 'financial_transaction', 'purchase', 'large_expenditure', 'external_commitment',
    'public_communication', 'third_party_integration', 'security_policy_change', 'governance_change'];
  c_human     constant text[] := array['ethical_decision', 'hiring', 'legal_matter', 'long_term_priorities', 'personal_matter',
    'privacy_matter', 'project_strategy'];
  v_t0 timestamptz := pg_catalog.clock_timestamp();
  v_out jsonb := jsonb_build_object('fn', 'phb_request_ticket', 'rule', 'SB-862');
  v_res jsonb;
  r public.agent_runs;
  v_hb public.project_heartbeats;
  w public.work_items;
  v_job text; v_caller text; v_run_mode text; v_reg_mode text; v_fleet_mode text; v_mode text := 'dry_run';
  v_pkey text; v_fam boolean := false; v_pm_job text; v_prof jsonb;
  v_kind text; v_role text; v_type text; v_cat text; v_def integer; v_level integer; v_blocks boolean := false;
  v_park uuid; v_title text; v_summary text; v_ac text; v_norm text; v_key text;
  v_reason text; v_record boolean := false;
  v_run_n integer; v_day_n integer; v_dup uuid; v_sim uuid; v_route text;
  v_id uuid; v_rc integer; v_expired integer := 0; v_agent text;
  v_state text; v_msg text;
begin
  <<work>>
  begin
    -- R1 caller: a running phb-* heartbeat run or a running fleet sweep run
    select * into r from public.agent_runs ar where ar.id = p_run_id;
    if p_run_id is null or r.id is null or r.user_id is distinct from c_user or r.status <> 'running' then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_A_HEARTBEAT_RUN', 'recorded', false); exit work;
    end if;
    v_job := coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job');
    v_run_mode := r.run_metadata ->> 'mode';
    if v_job ~ '^phb-' then
      select * into v_hb from public.project_heartbeats ph where ph.job = v_job or ph.mac_job = v_job;
      if v_hb.id is null or v_hb.status not in ('dry_run', 'live') or lower(coalesce(v_hb.profile ->> 'class', '')) = 'dormant' then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_A_HEARTBEAT_RUN', 'recorded', false); exit work;
      end if;
      v_caller := 'heartbeat';
    elsif v_job in ('jarvis-morning', 'jarvis-midday', 'jarvis-evening') then
      v_caller := 'fleet';
    else
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_A_HEARTBEAT_RUN', 'recorded', false); exit work;
    end if;

    -- R2 mode (SB-860 pattern): off | live only when registry, run and heartbeat (fleet: fleet_review_mode) are all live | else dry_run
    select j.meta ->> 'ticket_requests_mode' into v_reg_mode from public.scheduled_job_registry j where j.job = v_job;
    if v_caller = 'fleet' and pg_catalog.to_regprocedure('public.fleet_review_mode()') is not null then
      execute 'select public.fleet_review_mode()::text' into v_fleet_mode;
    end if;
    v_mode := case when v_reg_mode = 'off' then 'off'
                   when v_reg_mode = 'live' and v_run_mode = 'live'
                        and ((v_caller = 'heartbeat' and v_hb.status = 'live') or (v_caller = 'fleet' and v_fleet_mode = 'live')) then 'live'
                   else 'dry_run' end;
    v_out := v_out || jsonb_build_object('job', v_job, 'caller', v_caller, 'mode', v_mode, 'registry_mode', v_reg_mode);
    if v_mode = 'off' then
      v_res := jsonb_build_object('outcome', 'OFF', 'recorded', false); exit work;
    end if;

    -- R3 source and coverage
    select * into w from public.work_items x where x.id = p_source_work_item_id;
    if p_source_work_item_id is null or w.id is null or w.user_id is distinct from c_user then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NO_SOURCE', 'recorded', false); exit work;
    end if;
    select p.project_key,
           (p.domain = 'family' or p.project_key = 'FAM'
            or exists (select 1 from public.projects pp where pp.id = p.parent_project_id and pp.project_key = 'FAM'))
      into v_pkey, v_fam
      from public.projects p where p.id = w.project_id;
    v_fam := coalesce(v_fam, false);
    v_out := v_out || jsonb_build_object('code', w.ticket_code, 'project_key', v_pkey, 'fam', v_fam);
    v_record := true;                                   -- from here on a refusal is recorded (live mode)
    if v_mode = 'live' then
      perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('phb_ticket_requests:' || w.project_id::text));
      perform pg_catalog.set_config('supabrain.ticket_request_fn', 'phb_request_ticket', true);
      update public.phb_ticket_requests t set status = 'expired', expired_at = pg_catalog.now()
       where t.project_id = w.project_id and t.status = 'open' and t.expires_at <= pg_catalog.now();
      get diagnostics v_expired = row_count;
      perform pg_catalog.set_config('supabrain.ticket_request_fn', '', true);
    end if;

    v_kind := lower(btrim(coalesce(p_kind, '')));
    v_title := nullif(btrim(regexp_replace(coalesce(p_title, ''), '\s+', ' ', 'g')), '');
    v_norm := btrim(regexp_replace(regexp_replace(regexp_replace(lower(coalesce(v_title, '')), '[^[:alnum:]]+', ' ', 'g'),
                                                  '\m(a|an|the|for|of|to|and|on|in|with)\M', ' ', 'g'), '\s+', ' ', 'g'));
    v_key := pg_catalog.md5(left(v_kind, 40) || '|' || w.id::text || '|' || v_norm);

    if v_caller = 'heartbeat' then
      if not exists (select 1 from public.v_phb_job_projects jp where jp.job = v_job and jp.project_id = w.project_id) then
        v_reason := 'OUT_OF_COVERAGE';
      else
        v_pm_job := v_hb.job; v_prof := v_hb.profile;
      end if;
    elsif v_fam then
      v_reason := 'FAM_FLEET';
    else
      select jp.job into v_pm_job from public.v_phb_job_projects jp
       where jp.project_id = w.project_id and jp.kind = 'phb' and jp.lane = 'cloud' order by jp.job limit 1;
      if v_pm_job is null then
        v_reason := 'OUT_OF_COVERAGE';
      else
        select ph.profile into v_prof from public.project_heartbeats ph where ph.job = v_pm_job;
      end if;
    end if;

    -- R4 kind rules (role is needed here)
    if v_reason is null then
      if p_fields is null or jsonb_typeof(p_fields) <> 'object' then
        v_reason := 'BAD_FIELDS:fields';
      elsif not (v_kind = any (c_kinds)) then
        v_reason := 'BAD_KIND';
      else
        v_role := case when v_caller = 'fleet' then 'fleet' else lower(btrim(p_fields ->> 'role')) end;
        if v_caller = 'heartbeat' and (v_role is null or not (v_role = any (c_roles))) then
          v_reason := 'BAD_FIELDS:role';
        elsif v_caller = 'fleet' and v_kind <> 'park_outcome' then
          v_reason := 'BAD_KIND';
        elsif v_kind = 'child' and w.type is distinct from 'epic' then
          v_reason := 'BAD_KIND';
        elsif v_kind = 'split' and (w.type = 'epic' or w.status in ('done', 'cancelled') or w.archived) then
          v_reason := 'BAD_KIND';
        elsif v_kind = 'spec_derived_build' and v_role <> 'architect' then
          v_reason := 'BAD_KIND';
        elsif v_kind = 'defect' and v_role = 'pm' then
          v_reason := 'BAD_KIND';
        elsif v_kind = 'park_outcome' then
          select k.id into v_park from public.phb_parks k
           where k.work_item_id = w.id and k.cleared_at is null order by k.parked_at desc limit 1;
          if v_park is null then
            v_reason := 'BAD_KIND';
          elsif p_fields ? 'park_id' and not (pg_catalog.pg_input_is_valid(p_fields ->> 'park_id', 'uuid')
                                              and (p_fields ->> 'park_id')::uuid = v_park) then
            v_reason := 'BAD_FIELDS:park_id';
          end if;
        end if;
      end if;
    end if;

    -- R5 fields (T5: unknown category or a level below its default is refused here)
    if v_reason is null then
      v_type := coalesce(lower(nullif(btrim(p_fields ->> 'type'), '')), case when v_kind = 'defect' then 'bug' else 'task' end);
      v_cat := nullif(btrim(p_fields ->> 'category'), '');
      select m.default_level into v_def from public.authority_action_map m where m.action_category = v_cat;
      v_summary := nullif(btrim(p_summary), '');
      v_ac := nullif(btrim(p_acceptance_criteria), '');
      if not (v_type = any (c_types)) then
        v_reason := 'BAD_FIELDS:type';
      elsif v_cat is null or v_def is null then
        v_reason := 'BAD_FIELDS:category';
      elsif jsonb_typeof(p_fields -> 'level') is distinct from 'number' or (p_fields ->> 'level') !~ '^[0-4]$' then
        v_reason := 'BAD_FIELDS:level';
      elsif (p_fields ->> 'level')::integer < v_def then
        v_reason := 'BAD_FIELDS:level';
      elsif p_fields ? 'blocks_source' and jsonb_typeof(p_fields -> 'blocks_source') <> 'boolean' then
        v_reason := 'BAD_FIELDS:blocks_source';
      elsif v_title is null or char_length(v_title) > 200 or v_title ~* '^\s*ESCALATION' then
        v_reason := 'BAD_FIELDS:title';
      elsif v_summary is null or char_length(v_summary) > 2000 then
        v_reason := 'BAD_FIELDS:summary';
      elsif v_ac is null or char_length(v_ac) > 4000 then
        v_reason := 'BAD_FIELDS:acceptance_criteria';
      else
        v_level := (p_fields ->> 'level')::integer;
        v_blocks := coalesce((p_fields ->> 'blocks_source')::boolean, false);
      end if;
    end if;

    -- R6 caps (refused rows never count)
    if v_reason is null then
      select count(*)::integer into v_run_n from public.phb_ticket_requests t
       where t.requested_run_id = p_run_id and t.status <> 'refused';
      select count(*)::integer into v_day_n from public.phb_ticket_requests t
       where t.project_id = w.project_id and t.status <> 'refused'
         and t.created_at >= (date_trunc('day', pg_catalog.now() at time zone 'America/New_York') at time zone 'America/New_York')
         and t.created_at <  ((date_trunc('day', pg_catalog.now() at time zone 'America/New_York') + interval '1 day') at time zone 'America/New_York');
      v_out := v_out || jsonb_build_object('run_count', v_run_n, 'project_day_count', v_day_n);
      if v_run_n >= c_run_cap then
        v_reason := 'CAP_RUN';
      elsif v_day_n >= c_day_cap then
        v_reason := 'CAP_PROJECT_DAY';
      end if;
    end if;

    -- refusal: recorded once per dedupe_key (live), never a second row
    if v_reason is not null then
      if v_mode = 'live' and v_record then
        perform pg_catalog.set_config('supabrain.ticket_request_fn', 'phb_request_ticket', true);
        update public.phb_ticket_requests t
           set refused_count = t.refused_count + 1, last_refused_at = pg_catalog.now(), refusal_reason = v_reason
         where t.dedupe_key = v_key and t.status = 'refused'
        returning t.id, t.refused_count into v_id, v_rc;
        if v_id is null then
          insert into public.phb_ticket_requests (user_id, project_id, source_work_item_id, park_id, kind, status, route,
                 requested_run_id, requested_job, requested_role, pm_job, title, proposed_type, proposed_level, proposed_category,
                 dedupe_key, refusal_reason, refused_count, last_refused_at, meta)
          values (c_user, w.project_id, w.id, v_park, left(v_kind, 40), 'refused', null,
                  p_run_id, v_job, case when v_role = any (c_roles || array['fleet']) then v_role end, v_pm_job, left(v_title, 200),
                  case when v_type = any (c_types) then v_type end,
                  case when v_def is not null and (p_fields ->> 'level') ~ '^[0-4]$' then (p_fields ->> 'level')::integer end,
                  case when v_def is not null then v_cat end,
                  v_key, v_reason, 0, pg_catalog.now(),
                  jsonb_build_object('raw', jsonb_build_object('kind', left(p_kind, 40),
                                                               'level', left(p_fields ->> 'level', 10),
                                                               'category', left(p_fields ->> 'category', 60))))
          returning id into v_id;
          v_rc := 0;
        end if;
        perform pg_catalog.set_config('supabrain.ticket_request_fn', '', true);
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', v_reason, 'recorded', true, 'request_id', v_id, 'refused_count', v_rc);
      else
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', v_reason, 'recorded', false);
      end if;
      exit work;
    end if;

    -- R7 duplicates: the existing request is returned, nothing is written
    if v_kind = 'park_outcome' then
      select t.id into v_dup from public.phb_ticket_requests t
       where t.park_id = v_park and t.kind = 'park_outcome' and t.status <> 'refused' order by t.created_at limit 1;
    end if;
    if v_dup is null then
      select t.id into v_dup from public.phb_ticket_requests t
       where t.source_work_item_id = w.id and t.kind = v_kind and t.status = 'open' and t.expires_at > pg_catalog.now()
         and (v_kind not in ('child', 'split') or t.dedupe_key = v_key)          -- OPEN-2
       order by t.created_at limit 1;
    end if;
    if v_dup is not null then
      v_res := jsonb_build_object('outcome', 'DUPLICATE', 'request_id', v_dup, 'recorded', false); exit work;
    end if;

    -- R8 similar open ticket in the project: flagged, never refused
    select x.id into v_sim
      from (select y.id, y.created_at,
                   btrim(regexp_replace(regexp_replace(regexp_replace(lower(coalesce(y.title, '')), '[^[:alnum:]]+', ' ', 'g'),
                                                       '\m(a|an|the|for|of|to|and|on|in|with)\M', ' ', 'g'), '\s+', ' ', 'g')) as n
              from public.work_items y
             where y.project_id = w.project_id and y.id <> w.id and not y.archived
               and y.status not in ('done', 'cancelled') and y.user_id = c_user) x
     where v_norm <> '' and (x.n = v_norm or extensions.similarity(x.n, v_norm) >= c_sim)
     order by (x.n = v_norm) desc, extensions.similarity(x.n, v_norm) desc, x.created_at
     limit 1;

    -- R9 route (server-computed): pm for L0/L1 ordinary categories, jason otherwise
    v_route := case when v_level >= 2 or v_cat = any (c_forbidden) or v_cat = any (c_human)
                         or (jsonb_typeof(v_prof -> 'human_only') = 'array' and (v_prof -> 'human_only') ? v_cat)
                    then 'jason' else 'pm' end;

    -- R10 dry run answers, live writes
    if v_mode <> 'live' then
      v_res := jsonb_build_object('outcome', 'WOULD_REQUEST', 'route', v_route, 'kind', v_kind, 'level', v_level,
                                  'category', v_cat, 'park_id', v_park, 'possible_duplicate_of', v_sim, 'recorded', false);
      exit work;
    end if;
    perform pg_catalog.set_config('supabrain.ticket_request_fn', 'phb_request_ticket', true);
    insert into public.phb_ticket_requests (user_id, project_id, source_work_item_id, park_id, kind, status, route,
           requested_run_id, requested_job, requested_role, pm_job, title, summary, acceptance_criteria, proposed_type,
           proposed_level, proposed_category, blocks_source, possible_duplicate_of, dedupe_key, expires_at)
    values (c_user, w.project_id, w.id, v_park, v_kind, 'open', v_route,
            p_run_id, v_job, v_role, v_pm_job, v_title, v_summary, v_ac, v_type,
            v_level, v_cat, v_blocks, v_sim, v_key, pg_catalog.now() + c_ttl)
    returning id into v_id;
    perform pg_catalog.set_config('supabrain.ticket_request_fn', '', true);
    v_agent := case when v_caller = 'fleet' then 'JARVIS'
                    else (select a.name from public.agents a where a.id = public.phb_role_agent(v_job, v_role)) end;
    insert into public.activity_log (project_id, user_id, agent_name, action, target_table, target_id, summary, meta)
    values (w.project_id, c_user, v_agent, 'created', 'phb_ticket_requests', v_id,
            'SB-862 ticket request ' || left(v_id::text, 8) || ' (' || v_kind || ', L' || v_level || ', route ' || v_route
              || ') on ' || coalesce(w.ticket_code, left(w.id::text, 8)),
            jsonb_build_object('event', 'ticket_requested', 'rule', 'SB-862', 'request_id', v_id, 'code', w.ticket_code,
                               'kind', v_kind, 'route', v_route, 'level', v_level, 'category', v_cat,
                               'job', v_job, 'run_id', p_run_id));
    v_res := jsonb_build_object('outcome', 'REQUESTED', 'request_id', v_id, 'route', v_route, 'kind', v_kind,
                                'level', v_level, 'category', v_cat, 'park_id', v_park, 'possible_duplicate_of', v_sim,
                                'expires_at', pg_catalog.now() + c_ttl, 'recorded', true);
  exception when others then
    get stacked diagnostics v_state = returned_sqlstate, v_msg = message_text;
    v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'ERROR', 'sqlstate', v_state, 'recorded', false,
                                'message', case when v_fam then null else left(v_msg, 200) end);
  end work;
  return v_out || v_res || jsonb_build_object('expired_now', v_expired,
           'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
end
$fn$;

revoke all on function public.phb_request_ticket(uuid, text, uuid, text, text, text, jsonb) from public, anon, authenticated, service_role;
comment on function public.phb_request_ticket(uuid, text, uuid, text, text, text, jsonb) is
  'SB-862: heartbeat/fleet ticket request (ADR-SB-014 3.4). Outcomes REQUESTED, DUPLICATE, WOULD_REQUEST, OFF, REFUSED <reason>. 3 per run, 10 per project per ET day, refusals recorded once. Never raises.';

-- 4 convert function -------------------------------------------------------------------------------------
create function public.phb_convert_ticket_request(p_run_id uuid, p_request_id uuid, p_decision text, p_note text,
                                                  p_overrides jsonb default '{}'::jsonb, p_quote text default null,
                                                  p_said_at timestamptz default null)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $fn$
declare
  c_user      constant uuid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  c_cap       constant integer := 5;           -- J6: PM decides at most 5 per run
  c_forbidden constant text[] := array['production_deployment', 'credential_change', 'data_deletion', 'schema_change_breaking',
    'new_automation', 'banking_connection', 'financial_transaction', 'purchase', 'large_expenditure', 'external_commitment',
    'public_communication', 'third_party_integration', 'security_policy_change', 'governance_change'];
  c_human     constant text[] := array['ethical_decision', 'hiring', 'legal_matter', 'long_term_priorities', 'personal_matter',
    'privacy_matter', 'project_strategy'];
  c_keys      constant text[] := array['title', 'priority', 'level', 'category', 'assignee', 'duplicate_of'];
  v_t0 timestamptz := pg_catalog.clock_timestamp();
  v_out jsonb;
  v_res jsonb;
  v_app text := coalesce(pg_catalog.current_setting('application_name', true), '');
  r public.agent_runs;
  v_hb public.project_heartbeats;
  q public.phb_ticket_requests;
  s public.work_items;
  v_path text; v_job text; v_reg_mode text; v_mode text := 'dry_run';
  v_decision text := lower(btrim(coalesce(p_decision, '')));
  v_ov jsonb := coalesce(p_overrides, '{}'::jsonb);
  v_fam boolean := false; v_pkey text; v_prof jsonb;
  v_k text; v_n integer;
  v_title text; v_priority text := 'medium'; v_level integer; v_cat text; v_def integer;
  v_assignee uuid; v_dup_of uuid; v_route text;
  v_status text; v_appr text; v_parent uuid; v_desc text; v_meta jsonb;
  v_new uuid; v_code text; v_by text; v_note text; v_quote text; v_expired integer := 0;
  v_state text; v_msg text;
begin
  v_out := jsonb_build_object('fn', 'phb_convert_ticket_request', 'rule', 'SB-862', 'request_id', p_request_id, 'decision', v_decision);
  <<work>>
  begin
    -- C1 caller: a running phb-* run (PM path) or an attended session with Jason's quote (Jason path)
    if p_run_id is not null then
      select * into r from public.agent_runs ar where ar.id = p_run_id;
      v_job := coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job');
      if r.id is null or r.user_id is distinct from c_user or r.status <> 'running' or v_job !~ '^phb-' then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_A_HEARTBEAT_RUN'); exit work;
      end if;
      select * into v_hb from public.project_heartbeats ph where ph.job = v_job or ph.mac_job = v_job;
      if v_hb.id is null or v_hb.status not in ('dry_run', 'live') then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_A_HEARTBEAT_RUN'); exit work;
      end if;
      v_path := 'pm';
      -- C2 mode from the run's job
      select j.meta ->> 'ticket_requests_mode' into v_reg_mode from public.scheduled_job_registry j where j.job = v_job;
      v_mode := case when v_reg_mode = 'off' then 'off'
                     when v_reg_mode = 'live' and r.run_metadata ->> 'mode' = 'live' and v_hb.status = 'live' then 'live'
                     else 'dry_run' end;
    else
      if v_app like 'cloud:%' then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_ATTENDED'); exit work;
      end if;
      if nullif(btrim(p_quote), '') is null or p_said_at is null then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'QUOTE_REQUIRED'); exit work;
      end if;
      if p_said_at > pg_catalog.now() + interval '5 minutes' then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_SAID_AT'); exit work;
      end if;
      v_path := 'jason';
    end if;
    v_out := v_out || jsonb_build_object('path', v_path, 'job', v_job);

    if v_path = 'pm' then
      v_out := v_out || jsonb_build_object('mode', v_mode, 'registry_mode', v_reg_mode);
      if v_mode = 'off' then
        v_res := jsonb_build_object('outcome', 'OFF'); exit work;
      end if;
    end if;

    -- C3 decision and overrides shape
    if v_decision not in ('convert', 'decline', 'duplicate') then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_DECISION'); exit work;
    end if;
    if jsonb_typeof(v_ov) <> 'object' then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES'); exit work;
    end if;
    select k into v_k from jsonb_object_keys(v_ov) k where not (k = any (c_keys)) limit 1;
    if v_k is not null then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:' || left(v_k, 40)); exit work;
    end if;

    -- C4 the request
    select * into q from public.phb_ticket_requests t where t.id = p_request_id for update;
    if p_request_id is null or q.id is null or q.user_id is distinct from c_user then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_FOUND'); exit work;
    end if;
    select * into s from public.work_items x where x.id = q.source_work_item_id;
    select p.project_key,
           (p.domain = 'family' or p.project_key = 'FAM'
            or exists (select 1 from public.projects pp where pp.id = p.parent_project_id and pp.project_key = 'FAM'))
      into v_pkey, v_fam
      from public.projects p where p.id = q.project_id;
    v_fam := coalesce(v_fam, false);
    v_out := v_out || jsonb_build_object('code', s.ticket_code, 'project_key', v_pkey, 'fam', v_fam, 'route', q.route, 'kind', q.kind);
    if v_path = 'jason' then
      select j.meta ->> 'ticket_requests_mode' into v_reg_mode from public.scheduled_job_registry j where j.job = q.pm_job;
      v_mode := case when v_reg_mode = 'off' then 'off' when v_reg_mode = 'live' then 'live' else 'dry_run' end;
      v_out := v_out || jsonb_build_object('mode', v_mode, 'registry_mode', v_reg_mode);
      if v_mode = 'off' then
        v_res := jsonb_build_object('outcome', 'OFF'); exit work;
      end if;
    end if;
    if q.status <> 'open' then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_OPEN', 'status', q.status); exit work;
    end if;
    if q.expires_at <= pg_catalog.now() then
      if v_mode = 'live' then
        perform pg_catalog.set_config('supabrain.ticket_request_fn', 'phb_convert_ticket_request', true);
        update public.phb_ticket_requests t set status = 'expired', expired_at = pg_catalog.now() where t.id = q.id;
        perform pg_catalog.set_config('supabrain.ticket_request_fn', '', true);
        v_expired := 1;
      end if;
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'EXPIRED'); exit work;
    end if;

    -- C5 PM-path rules
    if v_path = 'pm' then
      if q.pm_job is distinct from v_hb.job then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOT_THIS_JOB'); exit work;
      end if;
      if q.requested_run_id = p_run_id then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'SAME_RUN'); exit work;
      end if;
      if q.route = 'jason' then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'ROUTE_JASON'); exit work;
      end if;
      if v_mode = 'live' then
        perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('phb_convert_ticket_request:' || p_run_id::text));
      end if;
      select count(*)::integer into v_n from public.phb_ticket_requests t
       where t.decided_run_id = p_run_id or t.route_changed_run_id = p_run_id;
      v_out := v_out || jsonb_build_object('run_decisions', v_n);
      if v_n >= c_cap then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'CAP_CONVERT'); exit work;
      end if;
    end if;

    -- C6 overrides
    v_prof := (select ph.profile from public.project_heartbeats ph where ph.job = q.pm_job);
    v_title := q.title;
    v_level := coalesce(q.route_level, q.proposed_level);
    v_cat := coalesce(q.route_category, q.proposed_category);
    if v_ov ? 'title' then
      v_title := nullif(btrim(regexp_replace(coalesce(v_ov ->> 'title', ''), '\s+', ' ', 'g')), '');
      if v_title is null or char_length(v_title) > 200 or v_title ~* '^\s*ESCALATION' then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:title'); exit work;
      end if;
    end if;
    if v_ov ? 'priority' then
      v_priority := lower(btrim(v_ov ->> 'priority'));
      if v_priority is null or v_priority not in ('critical', 'high', 'medium', 'low') then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:priority'); exit work;
      end if;
    end if;
    if v_ov ? 'category' then
      v_cat := nullif(btrim(v_ov ->> 'category'), '');
      if v_cat is null or not exists (select 1 from public.authority_action_map m where m.action_category = v_cat) then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:category'); exit work;
      end if;
    end if;
    if v_ov ? 'level' then
      if jsonb_typeof(v_ov -> 'level') is distinct from 'number' or (v_ov ->> 'level') !~ '^[0-4]$'
         or (v_ov ->> 'level')::integer < coalesce(q.route_level, q.proposed_level) then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:level'); exit work;   -- level only goes up
      end if;
      v_level := (v_ov ->> 'level')::integer;
    end if;
    select m.default_level into v_def from public.authority_action_map m where m.action_category = v_cat;
    if v_level < v_def then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:level'); exit work;
    end if;
    if v_ov ? 'assignee' then
      select pa.agent_id into v_assignee
        from public.phb_profile_agents(v_prof, 'roster') pa
       where pa.agent_id::text = (v_ov ->> 'assignee') or pa.agent_name = (v_ov ->> 'assignee')
       limit 1;
      if v_assignee is null then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:assignee'); exit work;
      end if;
    end if;
    if v_decision = 'duplicate' then
      if not (pg_catalog.pg_input_is_valid(v_ov ->> 'duplicate_of', 'uuid')) then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:duplicate_of'); exit work;
      end if;
      select x.id into v_dup_of from public.work_items x
       where x.id = (v_ov ->> 'duplicate_of')::uuid and x.project_id = q.project_id and x.id <> q.source_work_item_id
         and x.user_id = c_user;
      if v_dup_of is null then
        v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:duplicate_of'); exit work;
      end if;
    elsif v_ov ? 'duplicate_of' then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_OVERRIDES:duplicate_of'); exit work;
    end if;
    v_note := nullif(btrim(p_note), '');
    if v_decision = 'decline' and v_note is null then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NOTE_REQUIRED'); exit work;
    end if;
    if v_note is not null and char_length(v_note) > 1000 then
      v_note := left(v_note, 1000);
    end if;
    v_quote := case when v_path = 'jason' then left(btrim(p_quote), 1000) end;
    v_by := case when v_path = 'jason' then 'JARVIS on Jason''s words'
                 else coalesce((select a.name from public.agents a where a.id = public.phb_role_agent(q.pm_job, 'pm')), 'PM') end;

    -- C7 route re-check after overrides (PM path, convert): a raise into Jason's lane moves the request, no ticket
    v_route := case when v_level >= 2 or v_cat = any (c_forbidden) or v_cat = any (c_human)
                         or (jsonb_typeof(v_prof -> 'human_only') = 'array' and (v_prof -> 'human_only') ? v_cat)
                    then 'jason' else 'pm' end;
    if v_path = 'pm' and v_decision = 'convert' and v_route = 'jason' then
      if v_mode <> 'live' then
        v_res := jsonb_build_object('outcome', 'WOULD_ROUTE_CHANGE', 'level', v_level, 'category', v_cat); exit work;
      end if;
      perform pg_catalog.set_config('supabrain.ticket_request_fn', 'phb_convert_ticket_request', true);
      update public.phb_ticket_requests t
         set route = 'jason', route_level = v_level, route_category = v_cat, route_changed_run_id = p_run_id,
             route_changed_at = pg_catalog.now(),
             meta = t.meta || jsonb_build_object('route_change', jsonb_build_object('by', v_by, 'note', case when v_fam then null else v_note end))
       where t.id = q.id;
      perform pg_catalog.set_config('supabrain.ticket_request_fn', '', true);
      v_res := jsonb_build_object('outcome', 'ROUTE_CHANGED', 'route', 'jason', 'level', v_level, 'category', v_cat); exit work;
    end if;

    -- C8 dry run
    if v_mode <> 'live' then
      v_res := jsonb_build_object('outcome', 'WOULD_' || upper(v_decision), 'level', v_level, 'category', v_cat); exit work;
    end if;

    -- C9 decide
    if v_decision = 'convert' then
      if v_assignee is null then
        v_assignee := case
          when s.assigned_agent_id in (select pa.agent_id from public.phb_profile_agents(v_prof, 'roster') pa) then s.assigned_agent_id
          when q.kind in ('defect', 'spec_derived_build') then public.phb_role_agent(q.pm_job, 'engineer')
          else public.phb_role_agent(q.pm_job, 'pm') end;                                              -- OPEN-4
      end if;
      if q.route = 'jason' or v_route = 'jason' then
        v_status := 'backlog'; v_appr := 'pending';                                                     -- J5: filed pending
      else
        v_status := 'todo'; v_appr := 'not_required';
      end if;
      v_parent := case q.kind when 'child' then q.source_work_item_id when 'split' then s.parent_id else null end;
      v_desc := coalesce(q.summary, '') || E'\n\nAcceptance criteria:\n' || coalesce(q.acceptance_criteria, '')
             || E'\n\nFrom ticket request ' || left(q.id::text, 8) || ' (' || q.kind || ', requested by '
             || coalesce(q.requested_role, '?') || ' in ' || q.requested_job || ' run ' || left(q.requested_run_id::text, 8)
             || ', source ' || coalesce(s.ticket_code, left(s.id::text, 8)) || '). Converted by ' || v_by || ' (SB-862).';
      v_meta := jsonb_build_object(
        'created_via', 'ticket_request',
        'ticket_request', jsonb_build_object('id', q.id, 'kind', q.kind, 'route', q.route, 'requested_job', q.requested_job,
                                             'requested_run_id', q.requested_run_id, 'requested_role', q.requested_role,
                                             'source', s.ticket_code, 'decided_run_id', p_run_id),
        'filed_by', v_by);
      if v_path = 'jason' then
        v_meta := v_meta || jsonb_build_object('filing_quote', v_quote, 'said_at', p_said_at, 'filing_is_not_approval', true);
      end if;
      perform pg_catalog.set_config('supabrain.ticket_request_convert', q.id::text, true);
      insert into public.work_items (user_id, project_id, title, description, status, priority, type, parent_id,
                                     assigned_agent_id, approval_status, approved_by, approved_at, authority_level,
                                     action_category, meta)
      values (c_user, q.project_id, v_title, v_desc, v_status, v_priority, q.proposed_type, v_parent,
              v_assignee, v_appr, null, null, v_level, v_cat, v_meta)
      returning id, ticket_code into v_new, v_code;
      perform pg_catalog.set_config('supabrain.ticket_request_convert', '', true);
      insert into public.work_item_links (user_id, from_item_id, to_item_id, link_type)
      values (c_user, q.source_work_item_id, v_new, 'relates_to')
      on conflict (from_item_id, to_item_id, link_type) do nothing;
      if q.blocks_source then
        insert into public.work_item_links (user_id, from_item_id, to_item_id, link_type)
        values (c_user, v_new, q.source_work_item_id, 'blocks')
        on conflict (from_item_id, to_item_id, link_type) do nothing;
      end if;
      perform pg_catalog.set_config('supabrain.ticket_request_fn', 'phb_convert_ticket_request', true);
      update public.phb_ticket_requests t
         set status = 'converted', converted_work_item_id = v_new, decided_by = v_by, decided_run_id = p_run_id,
             decided_at = pg_catalog.now(), decision_note = v_note, decision_quote = v_quote, decision_said_at = p_said_at
       where t.id = q.id;
      perform pg_catalog.set_config('supabrain.ticket_request_fn', '', true);
      insert into public.activity_log (project_id, user_id, agent_name, action, target_table, target_id, summary, meta)
      values (q.project_id, c_user, v_by, 'created', 'work_items', v_new,
              'SB-862 ' || coalesce(v_code, left(v_new::text, 8)) || ' created from ticket request ' || left(q.id::text, 8)
                || ' (' || q.kind || ', L' || v_level || ') on ' || coalesce(s.ticket_code, left(s.id::text, 8)),
              jsonb_build_object('event', 'ticket_request_converted', 'rule', 'SB-862', 'request_id', q.id, 'code', v_code,
                                 'source', s.ticket_code, 'path', v_path, 'run_id', p_run_id));
      v_res := jsonb_build_object('outcome', 'CONVERTED', 'work_item_id', v_new, 'ticket_code', v_code, 'status', v_status,
                                  'approval_status', v_appr, 'level', v_level, 'category', v_cat);
    else
      if v_decision = 'duplicate' then
        insert into public.work_item_links (user_id, from_item_id, to_item_id, link_type)
        values (c_user, q.source_work_item_id, v_dup_of, 'duplicates')
        on conflict (from_item_id, to_item_id, link_type) do nothing;
      end if;
      perform pg_catalog.set_config('supabrain.ticket_request_fn', 'phb_convert_ticket_request', true);
      update public.phb_ticket_requests t
         set status = case when v_decision = 'decline' then 'declined' else 'duplicate' end,
             duplicate_of_work_item_id = v_dup_of, decided_by = v_by, decided_run_id = p_run_id, decided_at = pg_catalog.now(),
             decision_note = v_note, decision_quote = v_quote, decision_said_at = p_said_at
       where t.id = q.id;
      perform pg_catalog.set_config('supabrain.ticket_request_fn', '', true);
      insert into public.activity_log (project_id, user_id, agent_name, action, target_table, target_id, summary, meta)
      values (q.project_id, c_user, v_by, 'updated', 'phb_ticket_requests', q.id,
              'SB-862 ticket request ' || left(q.id::text, 8) || ' ' || case when v_decision = 'decline' then 'declined' else 'duplicate' end
                || ' (' || q.kind || ') on ' || coalesce(s.ticket_code, left(s.id::text, 8)),
              jsonb_build_object('event', 'ticket_request_decided', 'rule', 'SB-862', 'request_id', q.id, 'decision', v_decision,
                                 'duplicate_of', v_dup_of, 'path', v_path, 'run_id', p_run_id));
      v_res := jsonb_build_object('outcome', case when v_decision = 'decline' then 'DECLINED' else 'DUPLICATE' end,
                                  'duplicate_of', v_dup_of);
    end if;
  exception when others then
    get stacked diagnostics v_state = returned_sqlstate, v_msg = message_text;
    v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'ERROR', 'sqlstate', v_state,
                                'message', case when v_fam then null else left(v_msg, 200) end);
  end work;
  return v_out || v_res || jsonb_build_object('expired_now', v_expired,
           'ms', round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
end
$fn$;

revoke all on function public.phb_convert_ticket_request(uuid, uuid, text, text, jsonb, text, timestamptz)
  from public, anon, authenticated, service_role;
comment on function public.phb_convert_ticket_request(uuid, uuid, text, text, jsonb, text, timestamptz) is
  'SB-862: decide a ticket request (convert | decline | duplicate). PM path: route pm, earlier run, 5 per run. Jason path: attended, quote required, L2+ filed backlog/pending. Never raises.';

-- 5 B5: no work_items insert from a heartbeat session outside the convert function --------------------------
create function public.enforce_phb_no_ticket_insert()
returns trigger
language plpgsql
volatile
security definer
set search_path = ''
as $fn$
declare
  v_app text := coalesce(pg_catalog.current_setting('application_name', true), '');
  v_req text := nullif(pg_catalog.current_setting('supabrain.ticket_request_convert', true), '');
  v_ok  boolean := false;
begin
  if v_app !~ '^cloud:phb-' then
    return new;
  end if;
  if v_req is not null and pg_catalog.pg_input_is_valid(v_req, 'uuid') then
    select true into v_ok from public.phb_ticket_requests t
     where t.id = v_req::uuid and t.status = 'open' and t.project_id = new.project_id;
    if coalesce(v_ok, false) and (
         (new.meta ->> 'created_via' = 'ticket_request' and new.meta -> 'ticket_request' ->> 'id' = v_req)
         or (pg_catalog.pg_trigger_depth() > 1 and new.type = 'epic' and new.meta ->> 'catch_all' = 'true')) then
      return new;     -- the convert insert itself, or the catch-all epic enforce_epic_linkage creates for it
    end if;
  end if;
  raise exception using errcode = '42501', message = 'SB-861: heartbeats may not insert work_items',
    hint = 'Request the ticket with public.phb_request_ticket (core C10); the PM converts it in a later run.';
end
$fn$;

revoke all on function public.enforce_phb_no_ticket_insert() from public, anon, authenticated, service_role;

create trigger enforce_aa_phb_no_ticket_insert
  before insert on public.work_items
  for each row execute function public.enforce_phb_no_ticket_insert();

-- 6 views (security_invoker; family rows carry codes only; no summary column) ------------------------------
create view public.v_ticket_requests_open with (security_invoker = true) as
select t.id as request_id,
       w.ticket_code as code,
       p.project_key,
       f.fam,
       t.kind,
       coalesce(t.route_level, t.proposed_level) as level,
       coalesce(t.route_category, t.proposed_category) as category,
       case when f.fam then null else t.title end as title,
       t.proposed_type as type,
       t.possible_duplicate_of,
       d.ticket_code as possible_duplicate_code,
       t.route,
       t.pm_job as job,
       t.requested_job,
       t.requested_run_id,
       t.requested_role,
       t.park_id,
       t.blocks_source,
       t.source_work_item_id,
       t.created_at,
       t.expires_at,
       round((extract(epoch from (now() - t.created_at)) / 86400.0)::numeric, 1) as age_days,
       pr.n as pm_runs_since,
       (t.route = 'pm' and pr.n >= 2) as pm_stale                                    -- 993e3c20 C5(d)
  from public.phb_ticket_requests t
  join public.work_items w on w.id = t.source_work_item_id
  join public.projects p on p.id = t.project_id
  left join public.work_items d on d.id = t.possible_duplicate_of
  cross join lateral (select (p.domain = 'family' or p.project_key = 'FAM'
                              or exists (select 1 from public.projects pp where pp.id = p.parent_project_id and pp.project_key = 'FAM')) as fam) f
  cross join lateral (select count(*)::integer as n from public.agent_runs ar
                       where coalesce(ar.run_metadata ->> 'job', ar.run_metadata ->> 'registry_job') = t.pm_job
                         and ar.status = 'completed' and ar.started_at > t.created_at) pr
 where t.status = 'open' and t.expires_at > now();

create view public.v_ticket_requests_for_jason with (security_invoker = true) as
select o.request_id, o.code, o.project_key, o.fam, o.kind, o.level, o.category, o.title, o.type,
       o.possible_duplicate_of, o.possible_duplicate_code, o.job, o.requested_job, o.requested_role, o.park_id,
       o.created_at, o.expires_at, o.age_days,
       round((extract(epoch from (o.expires_at - now())) / 86400.0)::numeric, 1) as days_left,
       max(o.age_days) over () as oldest_age_days,                                   -- 993e3c20 C5(b)
       count(*) over () as open_count,
       (o.age_days >= 10) as list_in_full                                            -- 993e3c20 C5(b), OPEN-6
  from public.v_ticket_requests_open o
 where o.route = 'jason';

create view public.v_ticket_requests_expired with (security_invoker = true) as
select t.id as request_id,
       w.ticket_code as code,
       p.project_key,
       t.kind,
       t.route,
       coalesce(t.route_level, t.proposed_level) as level,
       coalesce(t.route_category, t.proposed_category) as category,
       t.pm_job as job,
       t.status,
       t.created_at,
       t.expires_at,
       (t.expires_at > coalesce((select max(ar.started_at) from public.agent_runs ar
                                  where coalesce(ar.run_metadata ->> 'job', ar.run_metadata ->> 'registry_job') = 'jarvis-evening'
                                    and ar.status = 'completed'),
                                now() - interval '24 hours')) as since_last_evening   -- 993e3c20 C5(c)
  from public.phb_ticket_requests t
  join public.work_items w on w.id = t.source_work_item_id
  join public.projects p on p.id = t.project_id
 where t.status in ('open', 'expired') and t.expires_at <= now() and t.expires_at > now() - interval '30 days';

revoke all on table public.v_ticket_requests_open, public.v_ticket_requests_for_jason, public.v_ticket_requests_expired
  from public, anon, authenticated, service_role;
comment on view public.v_ticket_requests_open is 'SB-862: open, unexpired ticket requests; job = the converting PM''s heartbeat; pm_stale = route pm and open after 2 completed PM runs (993e3c20 C5(d)). Family rows: title null.';
comment on view public.v_ticket_requests_for_jason is 'SB-862: open route-jason requests with oldest_age_days and list_in_full (age >= 10 d) for the evening list (993e3c20 C5(b)). Family rows: title null.';
comment on view public.v_ticket_requests_expired is 'SB-862: requests past expires_at in the last 30 days, by code only; since_last_evening marks the ones the evening list must report (993e3c20 C5(c)).';

-- 7 phb_begin: T2 (bundle.instructions[].park_id) and bundle.ticket_requests. Live prosrc 7a6432f1 -> 127cc5e6 (diff in spec section 8).
--   CREATE OR REPLACE keeps the owner and the ACL {postgres=X/postgres,service_role=X/postgres}; SECURITY DEFINER and the
--   search_path clause are restated exactly as live.
create or replace function public.phb_begin(p_job text, p_trigger_id text default null::text, p_host text default null::text)
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public', 'pg_temp'
as $function$
declare
  v_hb public.project_heartbeats ;
  v_reg public.scheduled_job_registry ;
  v_claim jsonb ;
  v_run uuid ;
  v_slot text ;
  v_mode text ;
  v_lane text ;
  v_caps jsonb ;
  v_budget integer ;
  v_stale record ;
  v_aborted jsonb := '[]'::jsonb ;
  v_expired integer ;
  v_unpark jsonb ;
  v_bundle jsonb ;
  v_promo jsonb ;
  v_promo_msg text ;
  v_promo_state text ;
  v_trm text ;
  v_tr jsonb ;
begin
  select * into v_hb from public.project_heartbeats ph where ph.job = p_job or ph.mac_job = p_job ;
  if not found or v_hb.status not in ('dry_run', 'live') or lower(coalesce(v_hb.profile ->> 'class', '')) = 'dormant' then
    select * into v_reg from public.scheduled_job_registry j where j.job = p_job ;
    insert into public.scheduled_slot_rejections (job, trigger_id, host, computed_slot_key, outcome, detail)
    values (p_job, coalesce(p_trigger_id, v_reg.trigger_id), coalesce(p_host, v_reg.host), null, 'PAUSED',
            jsonb_build_object('enrolled', v_hb.id is not null, 'status', v_hb.status, 'class', v_hb.profile ->> 'class')) ;
    return jsonb_build_object('outcome', 'PAUSED', 'job', p_job, 'status', v_hb.status, 'run_id', null) ;
  end if ;

  v_mode := v_hb.status ;
  v_lane := case when p_job = v_hb.mac_job then 'mac' else 'cloud' end ;
  v_claim := public.claim_scheduled_slot(p_job, p_trigger_id, p_host) ;
  if v_claim ->> 'outcome' is distinct from 'OK' then
    return v_claim || jsonb_build_object('mode', v_mode, 'project_key', v_hb.project_key) ;
  end if ;
  v_run := (v_claim ->> 'run_id')::uuid ;
  v_slot := v_claim ->> 'slot_key' ;
  update public.agent_runs ar
     set run_metadata = ar.run_metadata || jsonb_build_object('mode', v_mode, 'lane', v_lane, 'project_heartbeat_id', v_hb.id,
                                                              'class', lower(coalesce(v_hb.profile ->> 'class', 'code')),
                                                              'acting_agents', '[]'::jsonb)
   where ar.id = v_run ;
  v_caps := public.phb_run_caps(v_run) ;
  v_budget := (v_caps ->> 'build_budget_min')::int ;

  -- Stale running runs of this job: finished as failed, outcome ABORTED, journal row
  -- built from their server log so nothing they decided is lost (H-1).
  for v_stale in
    select r.id, r.run_metadata from public.agent_runs r
     where coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') = p_job
       and r.status = 'running' and r.id <> v_run
       and r.started_at < now() - make_interval(mins => v_budget + 20)
  loop
    if not public.log_scheduled_run_finish(v_stale.id, 'failed', 'ABORTED by phb_begin: running beyond build budget + 20 min', null, null,
                                           jsonb_build_object('outcome', 'ABORTED', 'aborted_by_run', v_run)) then
      update public.agent_runs ar
         set status = 'failed', finished_at = now(), error_message = 'ABORTED by phb_begin: running beyond build budget + 20 min',
             run_metadata = ar.run_metadata || jsonb_build_object('outcome', 'ABORTED', 'aborted_by_run', v_run)
       where ar.id = v_stale.id and ar.status = 'running' ;
    end if ;
    insert into public.project_heartbeat_journal (project_heartbeat_id, run_id, slot_key, mode, outcome, summary, metrics)
    values (v_hb.id, v_stale.id, v_stale.run_metadata ->> 'slot_key',
            case when v_stale.run_metadata ->> 'mode' in ('dry_run', 'live') then v_stale.run_metadata ->> 'mode' else v_mode end,
            'ABORTED', public.phb_run_summary(v_stale.id), jsonb_build_object('aborted_by_run', v_run))
    on conflict (run_id) do nothing ;
    v_aborted := v_aborted || to_jsonb(v_stale.id) ;
  end loop ;

  -- Profile drift (H-3): journal, finish, stop.
  if v_hb.approved_profile_md5 is null or md5(v_hb.profile::text) <> v_hb.approved_profile_md5
     or v_hb.profile_approved_by is distinct from 'Jason Paulsen' then
    insert into public.project_heartbeat_journal (project_heartbeat_id, run_id, slot_key, mode, outcome, summary, metrics)
    values (v_hb.id, v_run, v_slot, v_mode, 'PROFILE_DRIFT', '{}'::jsonb,
            jsonb_build_object('approved_profile_md5', v_hb.approved_profile_md5, 'profile_md5', md5(v_hb.profile::text))) ;
    perform public.log_scheduled_run_finish(v_run, 'failed', 'PROFILE_DRIFT: profile md5 differs from approved_profile_md5', 0, 0,
                                            jsonb_build_object('outcome', 'PROFILE_DRIFT', 'mode', v_mode)) ;
    return jsonb_build_object('outcome', 'PROFILE_DRIFT', 'job', p_job, 'run_id', v_run, 'slot_key', v_slot, 'mode', v_mode, 'aborted_runs', v_aborted) ;
  end if ;

  -- Housekeeping: lazy instruction expiry for this heartbeat's projects and roster, unpark check.
  update public.heartbeat_instructions i
     set status = 'expired'
   where i.status in ('open', 'acknowledged') and i.expires_at < now()
     and (i.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)
          or (i.project_id is null and i.target_agent_id in (select pa.agent_id from public.phb_profile_agents(v_hb.profile, 'roster') pa))) ;
  get diagnostics v_expired = row_count ;
  v_unpark := public.phb_unpark_check(v_hb.project_id, v_mode = 'dry_run') ;

  -- SB-860: promote up to 3 ready backlog build tickets to todo before candidates are read. Never fails the run.
  perform set_config('supabrain.phb_begin_run', v_run::text, true) ;
  begin
    v_promo := public.phb_promote_backlog(v_run) ;
  exception when others then
    get stacked diagnostics v_promo_state = returned_sqlstate, v_promo_msg = message_text ;
    v_promo := jsonb_build_object('rule', 'SB-860', 'outcome', 'ERROR', 'error', left(v_promo_state || ' ' || v_promo_msg, 280)) ;
    begin
      update public.agent_runs ar set run_metadata = ar.run_metadata || jsonb_build_object('backlog_promotion', v_promo)
       where ar.id = v_run ;
    exception when others then null ;
    end ;
  end ;
  perform set_config('supabrain.phb_begin_run', '', true) ;

  -- SB-862: ticket-request switch from registry meta.ticket_requests_mode. Absent or unknown = dry_run; off = no bundle key.
  select j.meta ->> 'ticket_requests_mode' into v_trm from public.scheduled_job_registry j where j.job = p_job ;
  if v_trm is distinct from 'off' then
    v_tr := jsonb_build_object('rule', 'SB-862', 'registry_mode', v_trm,
                               'mode', case when v_trm = 'live' and v_mode = 'live' then 'live' else 'dry_run' end) ;
  end if ;

  v_bundle := jsonb_build_object(
    'outcome', 'OK', 'job', p_job, 'run_id', v_run, 'slot_key', v_slot, 'mode', v_mode, 'lane', v_lane,
    'wave', public.phb_slot_wave(right(v_slot, 5)), 'project_key', v_hb.project_key, 'project_heartbeat_id', v_hb.id,
    'caps', v_caps,
    'profile', v_hb.profile,
    'state', coalesce((select to_jsonb(s) - 'project_heartbeat_id' from public.project_heartbeat_state s where s.project_heartbeat_id = v_hb.id),
                      jsonb_build_object('version', null)),
    'recent_journal', coalesce((select jsonb_agg(jsonb_build_object('run_id', j.run_id, 'outcome', j.outcome, 'slot_key', j.slot_key,
                                                                    'handoff', j.handoff, 'summary', j.summary, 'at', j.created_at) order by j.created_at desc)
                                  from (select * from public.project_heartbeat_journal x where x.project_heartbeat_id = v_hb.id and x.run_id <> v_run
                                         order by x.created_at desc limit 3) j), '[]'::jsonb),
    'instructions', coalesce((select jsonb_agg(jsonb_build_object('id', i.id, 'kind', i.kind, 'work_item_id', i.work_item_id, 'park_id', i.park_id,
                                                                  'ticket_code', w.ticket_code, 'priority', i.priority, 'status', i.status,
                                                                  'target_agent_id', i.target_agent_id, 'expires_at', i.expires_at,
                                                                  'body_is_data', true, 'body', i.body) order by i.priority, i.created_at)
                                from public.heartbeat_instructions i
                                left join public.work_items w on w.id = i.work_item_id
                               where i.status in ('open', 'acknowledged')
                                 and (i.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)
                                      or (i.project_id is null and i.target_agent_id in (select pa.agent_id from public.phb_profile_agents(v_hb.profile, 'roster') pa)))),
                             '[]'::jsonb),
    'review_queue', public.phb_review_queue(v_run),
    'review_headroom', public.phb_review_headroom(v_hb.profile, v_hb.user_id),
    'agent_headroom', coalesce((select jsonb_agg(jsonb_build_object('agent_id', pa.agent_id, 'agent', pa.agent_name,
                                    'build_free', public.wip_capacity('build', pa.agent_id, pa.agent_name, v_hb.user_id) - public.wip_load('build', pa.agent_name, v_hb.user_id, null),
                                    'review_free', public.wip_capacity('review', pa.agent_id, pa.agent_name, v_hb.user_id) - public.wip_load('review', pa.agent_name, v_hb.user_id, null))
                                  order by pa.ord)
                                  from public.phb_profile_agents(v_hb.profile, 'roster') pa), '[]'::jsonb),
    'candidates', coalesce((select jsonb_agg(jsonb_build_object('work_item_id', c.work_item_id, 'ticket_code', c.ticket_code, 'kind', c.kind,
                                                                'rework_reason', c.rework_reason, 'authority_level', c.authority_level,
                                                                'lane', c.lane, 'attended_reason', c.attended_reason, 'agent', c.agent,
                                                                'priority', c.priority, 'rank', c.rank) order by c.rank)
                              from public.v_phb_candidates c where c.job = p_job and c.rank <= 15), '[]'::jsonb),
    'blocked_summary', coalesce((select jsonb_object_agg(b.blocker_code, b.n)
                                   from (select x.blocker_code, count(*) as n from public.v_phb_blocked x where x.job = p_job group by x.blocker_code) b), '{}'::jsonb),
    'stale_in_progress', coalesce((select jsonb_agg(jsonb_build_object('ticket_code', w.ticket_code, 'assignee', w.assignee,
                                                                      'last_activity', public.wip_last_activity_at(w.id)) order by w.ticket_code)
                                     from public.work_items w
                                    where w.status = 'in_progress' and not w.archived
                                      and w.project_id in (select jp.project_id from public.v_phb_job_projects jp where jp.job = p_job)
                                      and public.wip_last_activity_at(w.id) < now() - interval '48 hours'), '[]'::jsonb),
    'attended_packages', coalesce((select jsonb_agg(jsonb_build_object('ticket_code', w.ticket_code, 'parked_at', k.parked_at, 'clear_rule', k.clear_rule))
                                     from public.phb_parks k join public.work_items w on w.id = k.work_item_id
                                    where k.cleared_at is null and k.cause = 'ATTENDED_ONLY'
                                      and w.project_id in (select c.project_id from public.v_phb_coverage c where c.project_heartbeat_id = v_hb.id)), '[]'::jsonb),
    'profile_qa_gaps', public.phb_profile_qa_gaps(v_hb.id),
    'aborted_runs', v_aborted,
    'instructions_expired', v_expired,
    'unpark', v_unpark,
    'backlog_promotion', v_promo) ;
  if v_tr is not null then
    v_bundle := v_bundle || jsonb_build_object('ticket_requests', v_tr) ;
  end if ;
  return v_bundle ;
end
$function$;

-- 8 registry switch (82dffb87 / PE section 3 step 3b): dry_run for phb-sb and phb-lce. Production: 2 rows. TEST: 0 rows (no such jobs).
--   The quote and said_at are read from this transaction's armed override token, so the body needs no placeholders.
update public.scheduled_job_registry j
   set meta = j.meta || jsonb_build_object(
         'ticket_requests_mode', 'dry_run',
         'ticket_requests_mode_set', jsonb_build_object('at', pg_catalog.now(), 'by', 'Supabase Platform Engineer (SB-862 apply)',
                                                        'quote', o.quote, 'said_at', o.said_at, 'override_id', o.id,
                                                        'basis', 'SB-862; decisions 82dffb87, 993e3c20'))
  from public.ddl_override_tokens o
 where o.id::text = pg_catalog.current_setting('supabrain.ddl_override', true) and o.txid = pg_catalog.txid_current()
   and j.job in ('phb-sb', 'phb-lce') and not (j.meta ? 'ticket_requests_mode');

-- 9 meta keys the convert function writes on work_items (SB-860 precedent: backlog_promotion)
insert into public.meta_key_registry (table_name, key_name, owner, reason)
select v.t, v.k, 'System Architect', v.r
  from (values ('work_items', 'created_via', 'SB-862: ''ticket_request'' on tickets made by phb_convert_ticket_request (B5 integrity audit key)'),
               ('work_items', 'ticket_request', 'SB-862: back-reference {id, kind, route, requested_job, requested_run_id, requested_role, source, decided_run_id}')) v(t, k, r)
 where not exists (select 1 from public.meta_key_registry m where m.table_name = v.t and m.key_name = v.k);

-- P1 post-checks (TC-SB862-12 static part plus build pins); any failure rolls the whole migration back
do $post$
declare
  v_bad text;
  v_test boolean := pg_catalog.to_regclass('_env.marker') is not null;
  v_cfg text := (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure);
begin
  select pg_catalog.concat_ws(', ',
    case when not (select c.relrowsecurity from pg_catalog.pg_class c where c.oid = 'public.phb_ticket_requests'::regclass) then 'rls' end,
    case when exists (select 1 from pg_catalog.pg_policy po where po.polrelid = 'public.phb_ticket_requests'::regclass
                       and po.polname <> 'oauth_client_deny') then 'policies' end,
    case when (select c.relacl::text from pg_catalog.pg_class c where c.oid = 'public.phb_ticket_requests'::regclass)
              is distinct from '{postgres=arwdDxtm/postgres}' then 'table_acl' end,
    case when exists (select 1 from pg_catalog.pg_class c
                       where c.oid in ('public.v_ticket_requests_open'::regclass, 'public.v_ticket_requests_for_jason'::regclass,
                                       'public.v_ticket_requests_expired'::regclass)
                         and (c.relacl::text is distinct from '{postgres=arwdDxtm/postgres}'
                              or not coalesce(c.reloptions::text like '%security_invoker=true%', false))) then 'views' end,
    case when (select pg_catalog.array_agg(t.tgname::text order by t.tgname) from pg_catalog.pg_trigger t
                where t.tgrelid = 'public.phb_ticket_requests'::regclass and not t.tgisinternal and t.tgenabled = 'O')
              is distinct from array['trg_phb_ticket_requests_append_only', 'trg_phb_ticket_requests_guard', 'trg_phb_ticket_requests_no_truncate']
              then 'request_triggers' end,
    case when not exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid
                           where t.tgrelid = 'public.work_items'::regclass and t.tgname = 'enforce_aa_phb_no_ticket_insert'
                             and p.proname = 'enforce_phb_no_ticket_insert' and t.tgenabled = 'O') then 'no_insert_trigger' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || p.proname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname))
                 from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid
                where t.tgrelid = 'public.work_items'::regclass and not t.tgisinternal and t.tgname <> 'enforce_aa_phb_no_ticket_insert')
              is distinct from '63d7fe10980b50cbc2d8b50e38175ecf' then 'work_items_other_triggers_changed' end,
    case when exists (select 1 from pg_catalog.pg_proc p
                       where p.oid in ('public.phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)'::regprocedure,
                                       'public.phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamptz)'::regprocedure,
                                       'public.enforce_phb_no_ticket_insert()'::regprocedure)
                         and (not p.prosecdef or p.proconfig::text is distinct from v_cfg or p.proacl::text is distinct from '{postgres=X/postgres}'))
              then 'definer_functions' end,
    case when (select p.prosecdef or p.proconfig::text is distinct from v_cfg or p.proacl::text is distinct from '{postgres=X/postgres}'
                 from pg_catalog.pg_proc p where p.oid = 'public.phb_ticket_requests_guard()'::regprocedure) then 'guard_function' end,
    case when has_function_privilege('anon', 'public.phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)', 'execute')
           or has_function_privilege('authenticated', 'public.phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)', 'execute')
           or has_function_privilege('anon', 'public.phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamptz)', 'execute')
           or has_function_privilege('authenticated', 'public.phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamptz)', 'execute')
              then 'unwanted_exec' end,
    case when (select pg_catalog.md5(p.prosrc) || '|' || p.prosecdef::text || '|' || p.proconfig::text || '|' || p.proacl::text
                 from pg_catalog.pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure)
              is distinct from '127cc5e6a535920d7aac014f7742599f|true|{"search_path=public, pg_temp"}|{postgres=X/postgres,service_role=X/postgres}'
              then 'phb_begin' end,
    case when v_test and exists (select 1 from public.scheduled_job_registry j where j.meta ? 'ticket_requests_mode') then 'registry_test' end,
    case when not v_test and (select count(*) from public.scheduled_job_registry j
                               where j.job in ('phb-sb', 'phb-lce') and j.meta ->> 'ticket_requests_mode' = 'dry_run'
                                 and j.meta -> 'ticket_requests_mode_set' ->> 'quote' is not null) <> 2 then 'registry_production' end,
    case when not v_test and exists (select 1 from public.scheduled_job_registry j
                                      where j.meta ? 'ticket_requests_mode' and j.job not in ('phb-sb', 'phb-lce')) then 'registry_other_rows' end,
    case when (select count(*) from public.phb_ticket_requests) <> 0 then 'table_not_empty' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-862 post-check failed: %', v_bad;
  end if;
end
$post$;;
