-- ============================================================================
-- migration_PROD_v2.sql : sb857_f3_park_response_guard (SB-857 Part A), PRODUCTION template
-- Apply ONLY via the attended management-API path (application_name must not start with cloud:),
-- as ONE migration named sb857_f3_park_response_guard. Fill the two placeholders first:
--   <JASON_APPLY_WORDS>  Jason's exact apply words (inside the $w$ quotes; no quote escaping needed)
--   <JASON_SAID_AT>      when he said them, ISO-8601 with offset
-- Left unfilled, ddl_arm_override refuses (null quote / bad timestamp) and nothing is written.
-- v2 (2026-11-28): everything below the PRODUCTION GATE is byte-identical to the TEST-applied migration_TEST.sql body
-- EXCEPT the P1b dedupe_acl pin (1 comment line added, 1 line changed; see README). Reason: SB-863 default-privilege gap.
-- ============================================================================
select public.ddl_arm_override('95632c49-d3c9-4010-aa3e-8e51e0d1ff31'::uuid, nullif($w$file the core v1.5 ticket, apply SB-857 Part A to production$w$,'<JASON'||'_APPLY_WORDS>'), '2026-11-27T23:53:00-05:00'::timestamptz);

-- PRODUCTION GATE: refuse on TEST (TEST carries _env.marker; production has none)
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-857: migration_PROD.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

-- ===== BODY (shared with migration_TEST.sql) =====
-- sb857_f3_park_response_guard  (SB-857 Part A)
-- PRODUCTION: the first statement in the same transaction must be
--   select public.ddl_arm_override('95632c49-d3c9-4010-aa3e-8e51e0d1ff31'::uuid,
--          'file the core v1.5 ticket, apply SB-857 Part A to production',
--          '2026-11-27 23:53:00-05'::timestamptz);
-- TEST: arm on TOPS-001 ('7e570000-0000-4000-8000-000000001001') with quote
--   'TEST rehearsal for SB-857 Part A on Jason''s words "file the core v1.5 ticket, apply SB-857 Part A to production" (chat 2026-11-27 23:53 ET)'
--   (SB-857 does not exist on TEST; this follows the SB-860 TEST precedent).
-- application_name must not start with cloud: (ddl_arm_override refuses scheduled sessions; precedent app = mgmt-api).

set local lock_timeout = '5s';
set local statement_timeout = '120s';

-- P0 preflight: refuse to run on drifted objects or while a sweep/heartbeat is writing
do $pre$
declare v_n integer;
begin
  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') = '' then
    raise exception 'SB-857 preflight: ddl_arm_override not armed in this transaction';
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.heartbeat_instructions_guard()'::regprocedure)
     <> '1b256839c1f23905c2a0209ab5e8e1ba' then
    raise exception 'SB-857 preflight: heartbeat_instructions_guard drifted';
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
     <> '017506d1a3c3647ee5796cff621deb2a' then
    raise exception 'SB-857 preflight: ddl_guard drifted';
  end if;
  if exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'heartbeat_instructions' and column_name = 'park_id')
     or pg_catalog.to_regprocedure('public.phb_instruction_dedupe()') is not null
     or pg_catalog.to_regprocedure('public.fleet_f3_issue(text,uuid,uuid,text,integer)') is not null
     or pg_catalog.to_regprocedure('public.fleet_f3_park_routes(text)') is not null then
    raise exception 'SB-857 preflight: Part A objects already present';
  end if;
  if (select pg_catalog.array_agg(t.tgname::text order by t.tgname) from pg_catalog.pg_trigger t
       where t.tgrelid = 'public.heartbeat_instructions'::regclass and not t.tgisinternal) <> array['trg_heartbeat_instructions_guard'] then
    raise exception 'SB-857 preflight: unexpected triggers on heartbeat_instructions';
  end if;
  if exists (select 1 from public.agent_runs r where r.status = 'running' and r.started_at > pg_catalog.now() - interval '2 hours'
              and coalesce(r.run_metadata->>'job', r.run_metadata->>'registry_job') ~ '^(jarvis-(morning|midday|evening)|phb-)') then
    raise exception 'SB-857 preflight: a jarvis sweep or phb heartbeat is running; apply between slots';
  end if;
  select count(*) into v_n from public.heartbeat_instructions i
   where i.work_item_id is not null
     and exists (select 1 from public.phb_parks k where k.work_item_id = i.work_item_id and i.created_at >= k.parked_at
                  and (k.cleared_at is null or i.created_at < k.cleared_at));
  perform pg_catalog.set_config('sb857.backfill_expected', v_n::text, true);
end
$pre$;

-- P0b preflight (builder addition, SB-857 PE build 2026-11-28): pin the rest of the pre-state this migration touches or relies on.
-- Values read identically on production and TEST at 2026-11-28 ~00:50 ET.
do $pre2$
declare v_bad text;
begin
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_unpark_check(uuid,boolean)'::regprocedure)
              is distinct from '29f5d3f623aca806041202d1b5353074' then 'phb_unpark_check' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure)
              is distinct from 'ae5c0b8e8dba9ce5f255a1f7ebbb7806' then 'fleet_review_mode' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_is_approved(public.work_items)'::regprocedure)
              is distinct from 'd46c0ab42202730eb8cd7bb8006ff65f' then 'phb_is_approved' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_ack_instruction(uuid,uuid,text,text)'::regprocedure)
              is distinct from '838a7759364c0891ca5fdcf7816e4d01' then 'phb_ack_instruction' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamp with time zone)'::regprocedure)
              is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b' then 'ddl_arm_override' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(c.column_name || ':' || c.data_type || ':' || c.is_nullable || ':' || coalesce(c.column_default, ''), ',' order by c.ordinal_position))
                 from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'heartbeat_instructions')
              is distinct from 'f33954c2d42a48c91e2d2c155245a43d' then 'hi_columns' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(x.indexdef, ';' order by x.indexname))
                 from pg_catalog.pg_indexes x where x.schemaname = 'public' and x.tablename = 'heartbeat_instructions')
              is distinct from 'aee2a7874d5863c7b32652a432051253' then 'hi_indexes' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(k.conname || ':' || pg_catalog.pg_get_constraintdef(k.oid), ';' order by k.conname))
                 from pg_catalog.pg_constraint k where k.conrelid = 'public.heartbeat_instructions'::regclass)
              is distinct from 'a52b64c717cd75e85160b91e37658110' then 'hi_constraints' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(y.policyname || ':' || y.cmd || ':' || pg_catalog.array_to_string(y.roles, '|') || ':' || coalesce(y.qual, '') || ':' || coalesce(y.with_check, ''), ';' order by y.policyname))
                 from pg_catalog.pg_policies y where y.schemaname = 'public' and y.tablename = 'heartbeat_instructions')
              is distinct from '2ee88ff749b40a4abfbc3a4cc26aa990' then 'hi_policies' end,
    case when (select c.relacl::text from pg_catalog.pg_class c where c.oid = 'public.heartbeat_instructions'::regclass)
              is distinct from '{postgres=arwdDxtm/postgres,service_role=arwdDxtm/postgres}' then 'hi_acl' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(c.column_name || ':' || c.data_type || ':' || c.is_nullable, ',' order by c.ordinal_position))
                 from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'phb_parks')
              is distinct from '3c2a58d35e7a1213e6f146c9cb8c0d9e' then 'phb_parks_columns' end,
    case when exists (select 1 from public.phb_parks k where k.cleared_at is null group by k.work_item_id having count(*) > 1)
         then 'two_open_parks_on_one_ticket' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-857 preflight (pins): drifted %', v_bad;
  end if;
end
$pre2$;

-- 1 column, FK, index, comment
alter table public.heartbeat_instructions
  add column park_id uuid null references public.phb_parks (id);
create index heartbeat_instructions_park_id_idx on public.heartbeat_instructions (park_id) where park_id is not null;
comment on column public.heartbeat_instructions.park_id is
  'SB-857: the phb_parks row this instruction answers. Server-set by phb_instruction_dedupe on insert; immutable once set.';

-- 2 backfill (also used verbatim by TC-SB857-7 step 6)
update public.heartbeat_instructions i
   set park_id = (select k.id from public.phb_parks k
                   where k.work_item_id = i.work_item_id and i.created_at >= k.parked_at
                     and (k.cleared_at is null or i.created_at < k.cleared_at)
                   order by k.parked_at desc limit 1)
 where i.park_id is null and i.work_item_id is not null
   and exists (select 1 from public.phb_parks k
                where k.work_item_id = i.work_item_id and i.created_at >= k.parked_at
                  and (k.cleared_at is null or i.created_at < k.cleared_at));

-- 3 dedupe trigger function
create function public.phb_instruction_dedupe()
returns trigger
language plpgsql
volatile
security invoker
set search_path = ''
as $fn$
declare
  v_park_id uuid;
  v_cause text;
  v_parked_at timestamptz;
  v_live integer := 0;
  v_exp integer := 0;
  v_why text;
begin
  if tg_op = 'UPDATE' then
    -- fires only when park_id is in the SET list; acks (phb_ack_instruction) and E1 expiry never list it
    if old.park_id is not null then
      if new.park_id is distinct from old.park_id then
        raise exception using errcode = '23514',
          message = 'SB-857: park_id is immutable once set (heartbeat instruction identity columns are immutable)';
      end if;
      return new;
    end if;
    if new.park_id is not null and not exists (
         select 1 from public.phb_parks k
          where k.id = new.park_id and k.work_item_id = new.work_item_id
            and new.created_at >= k.parked_at and (k.cleared_at is null or new.created_at < k.cleared_at)) then
      raise exception using errcode = '23514',
        message = 'SB-857: park_id must be a park of this ticket whose window holds created_at';
    end if;
    return new;
  end if;

  -- INSERT: server-set park_id
  if new.work_item_id is not null then
    select k.id, k.cause, k.parked_at into v_park_id, v_cause, v_parked_at
      from public.phb_parks k
     where k.work_item_id = new.work_item_id and k.cleared_at is null
     order by k.parked_at desc
     limit 1;
  end if;

  if new.park_id is not null and new.park_id is distinct from v_park_id then
    if new.issued_by = 'Jason Paulsen' then
      raise notice 'SB-857: park_id replaced by the server value';
    else
      raise exception using errcode = '23514',
        message = 'SB-857: park_id is not the open park of this ticket';
    end if;
  end if;
  new.park_id := v_park_id;

  -- A-8: Jason-issued instructions bypass every dedupe rule and are never refused here
  if new.issued_by = 'Jason Paulsen' then
    return new;
  end if;

  if v_park_id is not null then
    perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('phb_instruction_dedupe:park:' || v_park_id::text));
    if v_cause = 'ATTENDED_ONLY' then
      v_why := 'PARK_ATTENDED';
    else
      select (count(*) filter (where i.status <> 'expired'))::integer,
             (count(*) filter (where i.status = 'expired'))::integer
        into v_live, v_exp
        from public.heartbeat_instructions i
       where i.park_id = v_park_id
          or (i.park_id is null and i.work_item_id = new.work_item_id and i.created_at >= v_parked_at);
      if v_live > 0 then
        v_why := 'PARK_RESPONDED';
      elsif v_exp >= 2 then
        v_why := 'PARK_EXPIRED_MAX';
      end if;
    end if;
  elsif new.work_item_id is not null then
    perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext(
      'phb_instruction_dedupe:rubric:' || new.target_agent_id::text || ':' || new.work_item_id::text));
    if exists (select 1 from public.heartbeat_instructions i
                where i.target_agent_id = new.target_agent_id and i.work_item_id = new.work_item_id
                  and i.kind = new.kind and i.status in ('open', 'acknowledged') and i.expires_at > pg_catalog.now()) then
      v_why := 'OPEN_SAME';
    elsif exists (select 1 from public.heartbeat_instructions i
                   where i.target_agent_id = new.target_agent_id and i.work_item_id = new.work_item_id
                     and i.status = 'rejected' and i.created_at > pg_catalog.now() - interval '7 days') then
      v_why := 'REJECTED_7D';
    elsif exists (select 1 from public.heartbeat_instructions i
                   where i.target_agent_id = new.target_agent_id and i.work_item_id = new.work_item_id
                     and i.kind = new.kind and i.status = 'done' and i.created_at > pg_catalog.now() - interval '24 hours') then
      v_why := 'DONE_24H';
    end if;
  end if;

  if v_why is not null then
    -- silent skip: the statement reports 0 rows (live prompts read that as deduped); ids only, safe for family scope
    raise notice 'SB-857 skip %: instruction not written (park %, ticket %)',
      v_why, coalesce(pg_catalog.left(v_park_id::text, 8), '-'), coalesce(pg_catalog.left(new.work_item_id::text, 8), '-');
    return null;
  end if;
  return new;
end
$fn$;

revoke all on function public.phb_instruction_dedupe() from public, anon, authenticated;
comment on function public.phb_instruction_dedupe() is
  'SB-857 Part A: sets heartbeat_instructions.park_id; one response per park (any status), at most 2 expired, none on ATTENDED_ONLY; rubric dedupe OPEN_SAME / REJECTED_7D / DONE_24H; Jason bypasses. Skips return NULL with a NOTICE.';

create trigger trg_heartbeat_instructions_zz_dedupe
  before insert or update of park_id on public.heartbeat_instructions
  for each row execute function public.phb_instruction_dedupe();

-- 4 routes
create function public.fleet_f3_park_routes(p_slot text)
returns table (park_id uuid, work_item_id uuid, ticket_code text, project_id uuid, project_key text, fam boolean,
               cause text, job text, owner_agent_id uuid, owner text, age_days numeric,
               responses_live integer, responses_expired integer, last_status text, route text)
language plpgsql
stable
security definer
set search_path = ''
as $fn$
#variable_conflict use_column
declare
  c_user constant uuid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  c_c1 constant text[] := array['production_deployment', 'credential_change', 'data_deletion', 'schema_change_breaking',
    'new_automation', 'banking_connection', 'financial_transaction', 'purchase', 'large_expenditure', 'external_commitment',
    'public_communication', 'third_party_integration', 'security_policy_change', 'governance_change', 'ethical_decision',
    'hiring', 'legal_matter', 'long_term_priorities', 'personal_matter', 'privacy_matter', 'project_strategy'];
  c_young constant interval := interval '24 hours';
begin
  if p_slot is null or p_slot not in ('morning', 'midday', 'evening') then
    raise exception 'SB-857 fleet_f3_park_routes: slot % refused', coalesce(p_slot, 'null') using errcode = '22023';
  end if;
  return query
  with pk as (
    select k.id as pid, k.work_item_id as wid, k.cause as kcause, k.job as kjob, k.owner_agent_id as kowner, k.parked_at as kat,
           w.ticket_code as code, w.project_id as pjid, w.type as wtype, w.status as wstatus, w.held_by_gate as wgate,
           w.authority_level as al, w.action_category as cat, public.phb_is_approved(w) as approved,
           p.project_key as pkey,
           (p.domain = 'family' or p.project_key = 'FAM'
            or exists (select 1 from public.projects pp where pp.id = p.parent_project_id and pp.project_key = 'FAM')) as is_fam,
           (select ph.profile from public.project_heartbeats ph where ph.job = k.job or ph.mac_job = k.job limit 1) as prof
      from public.phb_parks k
      join public.work_items w on w.id = k.work_item_id
      join public.projects p on p.id = w.project_id
     where k.cleared_at is null and w.user_id = c_user
  ), hist as (
    select pk.pid,
           (count(i.id) filter (where i.status <> 'expired'))::integer as live_n,
           (count(i.id) filter (where i.status = 'expired'))::integer as exp_n,
           coalesce(bool_or(i.status = 'rejected'), false) as any_rej,
           coalesce(bool_or(i.status in ('open', 'acknowledged')), false) as any_open,
           (array_agg(i.status order by i.created_at desc) filter (where i.id is not null))[1] as last_st
      from pk
      left join public.heartbeat_instructions i
        on i.park_id = pk.pid
        or (i.park_id is null and i.work_item_id = pk.wid and i.created_at >= pk.kat)
     group by pk.pid
  )
  select pk.pid, pk.wid, pk.code, pk.pjid, pk.pkey, pk.is_fam, pk.kcause, pk.kjob, pk.kowner,
         case when pk.is_fam then null::text else a.name end,
         pg_catalog.round((extract(epoch from (pg_catalog.now() - pk.kat)) / 86400.0)::numeric, 1),
         hist.live_n, hist.exp_n, hist.last_st,
         case
           when pk.wstatus is distinct from 'on_hold' or pk.wgate is distinct from 'phb' then 'SKIP_SUPERSEDED'
           when pk.kcause = 'ATTENDED_ONLY' then 'ATTENDED'
           when pk.wtype = 'epic' then 'EPIC'
           when coalesce(pk.cat, '') = any (c_c1)
             or (pk.cat is not null and jsonb_typeof(pk.prof -> 'human_only') = 'array' and (pk.prof -> 'human_only') ? pk.cat)
             or (coalesce(pk.al, 0) >= 3 and not pk.approved) then 'JASON'
           when pk.kowner is null then 'NO_OWNER'
           when hist.any_rej then 'REJECTED'
           when hist.any_open then 'SKIP_OPEN'
           when hist.live_n > 0 then 'SKIP_RESPONDED'
           when hist.exp_n >= 2 then 'SKIP_EXPIRED_MAX'
           when pk.kat > pg_catalog.now() - c_young then 'SKIP_YOUNG'
           else 'RESPOND'
         end::text
    from pk
    join hist on hist.pid = pk.pid
    left join public.agents a on a.id = pk.kowner
   order by pk.kat;
end
$fn$;

revoke all on function public.fleet_f3_park_routes(text) from public, anon, authenticated, service_role;
comment on function public.fleet_f3_park_routes(text) is
  'SB-857 Part A: route per open park (SKIP_SUPERSEDED, ATTENDED, EPIC, JASON, NO_OWNER, REJECTED, SKIP_OPEN, SKIP_RESPONDED, SKIP_EXPIRED_MAX, SKIP_YOUNG, RESPOND). Read only; family rows carry no owner name.';

-- 5 issue
create function public.fleet_f3_issue(p_slot text, p_run uuid, p_park uuid, p_note text default null, p_priority integer default 2)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $fn$
declare
  c_user constant uuid := '5ecbd44a-a3e2-4363-9133-dff3851ba0f5';
  c_run_cap constant integer := 12;
  c_project_cap constant integer := 3;
  c_note_max constant integer := 300;
  v_t0 timestamptz := pg_catalog.clock_timestamp();
  v_mode text := 'dry_run';
  v_out jsonb;
  v_res jsonb;
  v_r record;
  v_run_n integer;
  v_proj_n integer;
  v_cap text;
  v_owner text;
  v_note text;
  v_base text;
  v_body text;
  v_id uuid;
  v_pid uuid;
  v_fam boolean := false;
  v_state text;
  v_msg text;
begin
  v_out := jsonb_build_object('fn', 'fleet_f3_issue', 'slot', p_slot, 'park_id', p_park);
  <<work>>
  begin
    if p_slot is null or p_slot not in ('morning', 'midday', 'evening') then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_SLOT'); exit work;
    end if;
    if p_slot <> 'evening' then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'SLOT_NOT_EVENING'); exit work;   -- J3
    end if;
    if p_priority is null or p_priority not between 1 and 3 then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'BAD_PRIORITY'); exit work;
    end if;
    if p_park is null then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'NO_PARK'); exit work;
    end if;

    if pg_catalog.to_regprocedure('public.fleet_review_mode()') is not null then
      execute 'select public.fleet_review_mode()::text' into v_mode;
    end if;
    v_mode := case when v_mode = 'live' then 'live' else 'dry_run' end;
    v_out := v_out || jsonb_build_object('mode', v_mode);

    if p_run is null or not exists (select 1 from public.agent_runs r
                                     where r.id = p_run and r.user_id = c_user and r.status = 'running') then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'RUN_NOT_RUNNING'); exit work;
    end if;
    if not exists (select 1 from public.agent_runs r
                    where r.id = p_run
                      and coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') = 'jarvis-' || p_slot) then
      v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'RUN_NOT_THIS_SLOT'); exit work;
    end if;

    if v_mode = 'live' then
      perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext('fleet_f3_issue:' || c_user::text));
    end if;

    -- never trust the caller's route
    select r.* into v_r from public.fleet_f3_park_routes(p_slot) r where r.park_id = p_park;
    if not found then
      v_res := jsonb_build_object('outcome', 'SKIPPED', 'reason', 'NOT_OPEN_PARK'); exit work;
    end if;
    v_fam := coalesce(v_r.fam, false);
    v_out := v_out || jsonb_build_object('code', v_r.ticket_code, 'project_key', v_r.project_key, 'fam', v_fam, 'route', v_r.route);
    if v_r.route <> 'RESPOND' then
      v_res := jsonb_build_object('outcome', 'SKIPPED', 'reason', v_r.route); exit work;
    end if;

    select count(*)::integer into v_run_n from public.heartbeat_instructions i where i.issued_run_id = p_run;
    select count(*)::integer into v_proj_n from public.heartbeat_instructions i
     where i.user_id = c_user and i.project_id = v_r.project_id
       and i.status in ('open', 'acknowledged') and i.expires_at > pg_catalog.now();
    v_cap := case when v_run_n >= c_run_cap then 'CAP_RUN' when v_proj_n >= c_project_cap then 'CAP_PROJECT' end;
    v_out := v_out || jsonb_build_object('run_count', v_run_n, 'project_open', v_proj_n);
    if v_cap is not null and v_mode = 'live' then
      v_res := jsonb_build_object('outcome', 'SKIPPED', 'reason', v_cap); exit work;
    end if;

    v_owner := case when v_fam then '<your PM name>' else coalesce(v_r.owner, '<your PM name>') end;
    v_base := 'Park response for ' || coalesce(v_r.ticket_code, 'this ticket') || ' (cause ' || v_r.cause || ', parked '
      || coalesce(v_r.age_days::text, '?') || ' d). Reply in one of two ways, inside your heartbeat write set:' || E'\n'
      || '1) Write a comment on ' || coalesce(v_r.ticket_code, 'this ticket') || ' that starts "[' || v_owner
      || '] Unpark decision:" saying what clears the park, then ack done.' || E'\n'
      || '2) If you cannot clear it yourself, ack rejected with a note that starts NEEDS_TICKET, NEEDS_JASON or NEEDS_ATTENDED'
      || ' and gives one line of reason.' || E'\n'
      || 'Do not create tickets, change status or widen scope for this response. Do not ack done while the ticket must still wait.';
    v_note := case when v_fam then null
                   else nullif(pg_catalog.btrim(pg_catalog.regexp_replace(coalesce(p_note, ''), '\s+', ' ', 'g')), '') end;
    if v_note is not null then
      v_note := pg_catalog.left(v_note, least(c_note_max, greatest(0, 1000 - pg_catalog.char_length(v_base) - 14)));
      v_body := v_base || E'\nJARVIS note: ' || v_note;
    else
      v_body := v_base;
    end if;
    v_body := pg_catalog.left(v_body, 1000);

    if v_mode <> 'live' then
      v_res := jsonb_build_object('outcome', 'WOULD_ISSUE', 'would_cap', v_cap, 'body_len', pg_catalog.char_length(v_body));
      exit work;
    end if;

    insert into public.heartbeat_instructions (user_id, project_id, target_agent_id, issued_by, issued_run_id, kind,
                                               work_item_id, body, priority)
    values (c_user, v_r.project_id, v_r.owner_agent_id, 'JARVIS', p_run, 'unblock_hint',
            v_r.work_item_id, v_body, p_priority::smallint)
    returning id, park_id into v_id, v_pid;
    if v_id is null then
      v_res := jsonb_build_object('outcome', 'SKIPPED', 'reason', 'TRIGGER_DEDUPE'); exit work;
    end if;
    v_res := jsonb_build_object('outcome', 'ISSUED', 'instruction_id', v_id, 'instruction_park_id', v_pid,
                                'body_len', pg_catalog.char_length(v_body));
  exception when others then
    get stacked diagnostics v_state = returned_sqlstate, v_msg = message_text;
    v_res := jsonb_build_object('outcome', 'REFUSED', 'reason', 'ERROR', 'sqlstate', v_state,
                                'message', case when v_fam then null else pg_catalog.left(v_msg, 200) end);
  end work;
  return v_out || v_res
         || jsonb_build_object('ms', pg_catalog.round(extract(epoch from pg_catalog.clock_timestamp() - v_t0) * 1000)::integer);
end
$fn$;

revoke all on function public.fleet_f3_issue(text, uuid, uuid, text, integer) from public, anon, authenticated, service_role;
comment on function public.fleet_f3_issue(text, uuid, uuid, text, integer) is
  'SB-857 Part A: writes one server-built park response (Unpark decision or reasoned rejection) for a RESPOND park; evening only; 3 open per project, 12 per run; dry_run writes nothing; never raises.';

-- P1 post-checks (TC-SB857-8 static part); any failure rolls the whole migration back
do $post$
declare v_bad text;
begin
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.array_agg(t.tgname::text order by t.tgname) from pg_catalog.pg_trigger t
                where t.tgrelid = 'public.heartbeat_instructions'::regclass and not t.tgisinternal)
              <> array['trg_heartbeat_instructions_guard', 'trg_heartbeat_instructions_zz_dedupe'] then 'triggers' end,
    case when (select p.prosecdef from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure) then 'dedupe_secdef' end,
    case when (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure)
              <> '{"search_path=\"\""}' then 'dedupe_cfg' end,
    case when not (select p.prosecdef from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure) then 'routes_secdef' end,
    case when not (select p.prosecdef from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_issue(text,uuid,uuid,text,integer)'::regprocedure) then 'issue_secdef' end,
    case when (select p.proacl::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_issue(text,uuid,uuid,text,integer)'::regprocedure)
              <> '{postgres=X/postgres}' then 'issue_acl' end,
    case when has_function_privilege('authenticated', 'public.fleet_f3_issue(text,uuid,uuid,text,integer)', 'execute')
           or has_function_privilege('anon', 'public.fleet_f3_issue(text,uuid,uuid,text,integer)', 'execute')
           or has_function_privilege('authenticated', 'public.fleet_f3_park_routes(text)', 'execute')
           or has_function_privilege('anon', 'public.fleet_f3_park_routes(text)', 'execute') then 'unwanted_exec' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.heartbeat_instructions_guard()'::regprocedure)
              <> '1b256839c1f23905c2a0209ab5e8e1ba' then 'guard_changed' end,
    case when (select count(*) from public.heartbeat_instructions i where i.park_id is null and i.work_item_id is not null
                 and exists (select 1 from public.phb_parks k where k.work_item_id = i.work_item_id and i.created_at >= k.parked_at
                              and (k.cleared_at is null or i.created_at < k.cleared_at))) > 0 then 'legacy_unmapped' end,
    case when (select count(*) from public.heartbeat_instructions i where i.park_id is not null)
              <> pg_catalog.current_setting('sb857.backfill_expected')::bigint then 'backfill_count' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-857 post-check failed: %', v_bad;
  end if;
end
$post$;

-- P1b post-checks (builder addition): pin the built objects. Function md5s are md5(prosrc) of the bodies above (computed
-- from this file before the TEST apply; TEST and production must both produce them).
do $post2$
declare v_bad text;
begin
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure)
              is distinct from 'b6f6ca9886462a79f92d033af560ab95' then 'dedupe_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure)
              is distinct from '569c28e0e32c3da310f5f818335c1826' then 'routes_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_issue(text,uuid,uuid,text,integer)'::regprocedure)
              is distinct from '2bf288cb087672a3a17a104825c9c42b' then 'issue_md5' end,
    case when (select p.proacl::text from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure)
    -- SB-863: production default privileges for postgres in public grant no service_role EXECUTE (TEST's do), so the production result is {postgres=X/postgres}
              is distinct from '{postgres=X/postgres}' then 'dedupe_acl' end,
    case when (select p.proacl::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure)
              is distinct from '{postgres=X/postgres}' then 'routes_acl' end,
    case when (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure)
              is distinct from (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure) then 'routes_cfg' end,
    case when (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_issue(text,uuid,uuid,text,integer)'::regprocedure)
              is distinct from (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure) then 'issue_cfg' end,
    case when (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure)
              is distinct from (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure) then 'dedupe_cfg2' end,
    case when (select pg_catalog.replace(pg_catalog.pg_get_triggerdef(t.oid), 'public.', '') from pg_catalog.pg_trigger t
                where t.tgrelid = 'public.heartbeat_instructions'::regclass and t.tgname = 'trg_heartbeat_instructions_zz_dedupe')
              is distinct from 'CREATE TRIGGER trg_heartbeat_instructions_zz_dedupe BEFORE INSERT OR UPDATE OF park_id ON heartbeat_instructions FOR EACH ROW EXECUTE FUNCTION phb_instruction_dedupe()'
         then 'dedupe_trigger_def' end,
    case when not exists (select 1 from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'heartbeat_instructions'
                            and c.column_name = 'park_id' and c.data_type = 'uuid' and c.is_nullable = 'YES' and c.column_default is null) then 'park_id_column' end,
    case when (select pg_catalog.replace(pg_catalog.pg_get_constraintdef(k.oid), 'public.', '') from pg_catalog.pg_constraint k
                where k.conrelid = 'public.heartbeat_instructions'::regclass and k.conname = 'heartbeat_instructions_park_id_fkey')
              is distinct from 'FOREIGN KEY (park_id) REFERENCES phb_parks(id)' then 'park_id_fk' end,
    case when (select pg_catalog.replace(x.indexdef, 'public.', '') from pg_catalog.pg_indexes x where x.schemaname = 'public' and x.indexname = 'heartbeat_instructions_park_id_idx')
              is distinct from 'CREATE INDEX heartbeat_instructions_park_id_idx ON heartbeat_instructions USING btree (park_id) WHERE (park_id IS NOT NULL)' then 'park_id_idx' end,
    case when (select c.relacl::text from pg_catalog.pg_class c where c.oid = 'public.heartbeat_instructions'::regclass)
              is distinct from '{postgres=arwdDxtm/postgres,service_role=arwdDxtm/postgres}' then 'hi_acl' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
              is distinct from '017506d1a3c3647ee5796cff621deb2a' then 'ddl_guard_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_unpark_check(uuid,boolean)'::regprocedure)
              is distinct from '29f5d3f623aca806041202d1b5353074' then 'phb_unpark_check_changed' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-857 post-check (pins) failed: %', v_bad;
  end if;
end
$post2$;
;
