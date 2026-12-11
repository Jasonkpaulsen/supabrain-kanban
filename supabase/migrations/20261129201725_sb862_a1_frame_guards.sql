-- ============================================================================
-- migration_PROD_A1.sql : sb862_a1_frame_guards (SB-862 amendment A1), PRODUCTION template. NOT APPLIED.
-- Apply ONLY right after migration_PROD.sql (sb862_ticket_requests, v1), in the same attended window (OPEN-A1-6),
-- as ONE migration named sb862_a1_frame_guards, via the attended management-API path (application_name must not start
-- with cloud:). Needs Jason's AC1 confirmation of spec v2 and his apply words. Fill the placeholders first:
--   <JASON_APPLY_WORDS>  Jason's exact apply words (inside the $w$ quotes; no quote escaping needed)
--   <JASON_SAID_AT>      when he said them, ISO-8601 with offset
-- Left unfilled, ddl_arm_override refuses (null quote / bad timestamp) and nothing is written.
-- A1-2 (decision a76759fb) is folded into this migration, so production stays at three migrations. TEST carries the same
-- result as two migrations: sb862_a1_frame_guards (migration_TEST_A1.sql) then sb862_a1_2_qualified_frames_only
-- (migration_TEST_A1_2.sql). The guard and B5 function bodies here are byte-identical to migration_TEST_A1_2.sql; the
-- request and convert bodies are byte-identical to migration_TEST_A1.sql; so the deployed md5s match TEST (see README).
-- ============================================================================
select public.ddl_arm_override('1cb0b67d-bdf2-4902-b641-c6aad2a83031'::uuid, nullif($w$Sb-862 Drop the unqualified fallback, and apply worlds for three production migrations$w$, '<JASON'||'_APPLY_WORDS>'), '2026-11-29T12:32:00-05:00'::timestamptz);

-- PRODUCTION GATE: refuse on TEST (TEST carries _env.marker; production has none)
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-862: migration_PROD_A1.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

-- ===== SHARED BODY (A1 + A1-2; TEST applied it as migration_TEST_A1.sql then migration_TEST_A1_2.sql) =====
-- sb862_a1_frame_guards (SB-862 amendment A1; Jason, chat 2026-11-29 10:28 ET, "fix SB-862 as recommended", governance_audit ad46d175).
-- Built to spec.md v2 (74b66846) and spec_amendment_A1.md (d19e09f3). Runs after sb862_ticket_requests (v1).
-- (a) frame check in place of session markers; (b) the request-table guard applies to every session; (c) heartbeat work_items
-- inserts only from the convert insert frame (pin C-w), plus the catch-all epic directly over it (pin E-1); (d) family refusal
-- rows store codes only (every family refusal, OPEN-A1-3). Not in this body: OPEN-A1-1 (ddl_guard) and the TEST-only fixture writer.
-- A1-2 (Jason, chat 2026-11-29 12:32 ET, "Sb-862 Drop the unqualified fallback, and apply worlds for three production migrations",
-- governance_audit 551b44c2, decision a76759fb): the two guards accept the request, convert and fixture frames schema-qualified
-- only; E-1 keeps its unqualified form, only directly over the qualified C-w frame. On TEST this is sb862_a1_2_qualified_frames_only.
set local lock_timeout = '5s';
set local statement_timeout = '120s';

-- P0 preflight (A1 delta): armed; v1 exactly as built; shared objects unchanged; nothing running
do $pre$
declare
  v_bad text;
  v_test boolean := pg_catalog.to_regclass('_env.marker') is not null;
begin
  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') = '' then
    raise exception 'SB-862 A1 preflight: ddl_arm_override not armed in this transaction';
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_ticket_requests_guard()'))
              is distinct from 'bff76cdf38a861870f035d030a654ae2' then 'phb_ticket_requests_guard_not_v1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)'))
              is distinct from 'c55e9c13f793c8b32d51f5243c2fab3a' then 'phb_request_ticket_not_v1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamptz)'))
              is distinct from '77a60c915f8126d4d6a198ae8f145e80' then 'phb_convert_ticket_request_not_v1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_phb_no_ticket_insert()'))
              is distinct from '48d7b4ea32a4b7602915b6ff5fd5fa25' then 'enforce_phb_no_ticket_insert_not_v1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_epic_linkage()'::regprocedure)
              is distinct from '84df4fe27a81cf381d927928e9d0a3b9' then 'enforce_epic_linkage(E-1 source)' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
              is distinct from '017506d1a3c3647ee5796cff621deb2a' then 'ddl_guard' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamptz)'::regprocedure)
              is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b' then 'ddl_arm_override' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_begin(text,text,text)'::regprocedure)
              is distinct from '127cc5e6a535920d7aac014f7742599f' then 'phb_begin_not_sb862_v1' end,
    case when not exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid
                           where t.tgrelid = 'public.work_items'::regclass and t.tgname = 'enforce_aa_phb_no_ticket_insert'
                             and p.proname = 'enforce_phb_no_ticket_insert' and t.tgenabled = 'O') then 'b5_trigger' end,
    case when (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || p.proname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname))
                 from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid
                where t.tgrelid = 'public.work_items'::regclass and not t.tgisinternal and t.tgname <> 'enforce_aa_phb_no_ticket_insert')
              is distinct from '63d7fe10980b50cbc2d8b50e38175ecf' then 'work_items_other_triggers' end,
    case when (select pg_catalog.array_agg(t.tgname::text order by t.tgname) from pg_catalog.pg_trigger t
                where t.tgrelid = 'public.phb_ticket_requests'::regclass and not t.tgisinternal and t.tgenabled = 'O')
              is distinct from array['trg_phb_ticket_requests_append_only', 'trg_phb_ticket_requests_guard', 'trg_phb_ticket_requests_no_truncate']
              then 'request_triggers' end,
    case when exists (select 1 from pg_catalog.pg_proc p where p.proname = 'phb_ticket_requests_qa_fixture') then 'fixture_writer_present' end,
    case when v_test and (select count(*) from public.phb_ticket_requests) <> 0 then 'test_table_not_empty' end,
    case when exists (select 1 from public.scheduled_job_registry j where j.meta ->> 'ticket_requests_mode' = 'live') then 'registry_live' end,
    case when exists (select 1 from public.agent_runs r where r.status = 'running' and r.started_at > pg_catalog.now() - interval '2 hours'
                       and coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ~ '^(jarvis-(morning|midday|evening)|phb-)')
              then 'run_in_progress' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-862 A1 preflight failed: %', v_bad;
  end if;
end
$pre$;

-- 1 guard (part b): rule 1 is the frame check for every session; rules 2-5 unchanged ----------------------------------
create or replace function public.phb_ticket_requests_guard()
returns trigger
language plpgsql
volatile
security invoker
set search_path = ''
as $fn$
declare
  -- SB-862 A1 pins (amendment 3.2 and 5): md5 of each writing statement's frame text, extracted by the amendment 3.1 rule.
  -- Maintenance rule (amendment 8): an edit to a pinned statement updates its pin here in the same migration. The migration
  -- post-check recomputes every pin from the writer's prosrc and aborts on a mismatch. A stale pin fails closed (42501).
  c_sig_req  constant text := 'phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)';
  c_sig_conv constant text := 'phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamp with time zone)';
  c_sig_fix  constant text := 'phb_ticket_requests_qa_fixture(jsonb)';   -- TEST only (OPEN-A1-2); never exists on production
  c_r_a constant text := '4e660fa0f9f622dc8a8bf6b01d2d5d6d';   -- UPDATE, phb_request_ticket, lazy expiry
  c_r_b constant text := '278d7704715f8245e0de5113946af56a';   -- UPDATE, phb_request_ticket, refusal repeat (by id)
  c_r_c constant text := '2271f4bc76fc406962f586603dc0e89e';   -- INSERT, phb_request_ticket, refused row
  c_r_d constant text := 'db08e8734a3bbdc0d6d81657b2010d6b';   -- INSERT, phb_request_ticket, open row
  c_c_a constant text := 'f92da8419eaf70eb751ea75f1755234e';   -- UPDATE, phb_convert_ticket_request, expiry
  c_c_b constant text := '06c1fe3a54776eabfddf9d07677239e9';   -- UPDATE, phb_convert_ticket_request, route change
  c_c_c constant text := '93bee938aaad015780f47e2a4b2d7dce';   -- UPDATE, phb_convert_ticket_request, converted
  c_c_d constant text := 'f38919d0573b2c93e3ddb6409c5fccf3';   -- UPDATE, phb_convert_ticket_request, declined / duplicate
  c_x_1 constant text := '39c59e8884a5b5b7ab991504b3df1b0d';   -- INSERT, phb_ticket_requests_qa_fixture (TEST only)
  v_ctx text; v_rest text; v_after text; v_pos integer;
  v_sig text; v_md5 text; v_line_ok boolean := false; v_ok boolean := false;
  c_open_mut constant text[] := array['status', 'route', 'route_level', 'route_category', 'route_changed_run_id', 'route_changed_at',
    'converted_work_item_id', 'duplicate_of_work_item_id', 'decided_by', 'decided_run_id', 'decided_at', 'decision_note',
    'decision_quote', 'decision_said_at', 'expired_at', 'meta', 'updated_at'];
  c_refused_mut constant text[] := array['refusal_reason', 'refused_count', 'last_refused_at', 'meta', 'updated_at'];
  c_final_mut constant text[] := array['meta', 'updated_at'];
begin
  -- Rule 1 (A1 part b, every session): the frame directly under this trigger must be one of the pinned writing statements,
  -- running inside its own function (SB-770 fix1 method, amendment 3.1). Callers beneath that frame are ignored.
  get diagnostics v_ctx = pg_context;
  v_pos := pg_catalog.strpos(v_ctx, E'\n');                                  -- drop this trigger's own frame
  if v_pos > 0 then
    v_rest := pg_catalog.substr(v_ctx, v_pos + 1);
    if pg_catalog.left(v_rest, 15) = 'SQL statement "' then
      v_pos := pg_catalog.strpos(v_rest, E'"\nPL/pgSQL function ');          -- first occurrence; no pinned text holds a quote
      if v_pos > 16 then
        v_md5 := pg_catalog.md5(pg_catalog.substr(v_rest, 16, v_pos - 16));
        v_after := pg_catalog.substr(v_rest, v_pos + 20);
        v_pos := pg_catalog.strpos(v_after, ' line ');
        if v_pos > 1 then
          v_sig := pg_catalog.left(v_after, v_pos - 1);
          v_line_ok := pg_catalog.substr(v_after, v_pos + 6) ~ '^[0-9]+ at SQL statement(\n|$)';
        end if;
      end if;
    end if;
  end if;
  -- Schema-qualified frames only (decision a76759fb, OPEN-A1-4 resolved as drop): the writers are SECURITY DEFINER with
  -- search_path '' and always print public.<sig>; an unqualified frame comes from a look-alike reached via search_path.
  v_ok := v_line_ok and (
       (v_sig = 'public.' || c_sig_req
        and ((tg_op = 'UPDATE' and v_md5 in (c_r_a, c_r_b)) or (tg_op = 'INSERT' and v_md5 in (c_r_c, c_r_d))))
    or (v_sig = 'public.' || c_sig_conv and tg_op = 'UPDATE' and v_md5 in (c_c_a, c_c_b, c_c_c, c_c_d))
    or (v_sig = 'public.' || c_sig_fix and tg_op = 'INSERT' and v_md5 = c_x_1));
  if not coalesce(v_ok, false) then
    raise exception using errcode = '42501',
      message = 'SB-862: phb_ticket_requests is written only through phb_request_ticket and phb_convert_ticket_request',
      detail = pg_catalog.format('frame %s, statement md5 %s, op %s', coalesce(v_sig, 'none'), coalesce(v_md5, 'none'), tg_op);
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
comment on function public.phb_ticket_requests_guard() is
  'SB-862 A1: phb_ticket_requests is written only by the pinned writing statements R-a, R-b, R-c, R-d (phb_request_ticket) and C-a, C-b, C-c, C-d (phb_convert_ticket_request), for every session (frame check, SB-770 fix1 method; X-1 is the TEST-only fixture writer). An edit to a pinned statement updates its pin here in the same migration.';

-- 2 request function (parts a, b, d) -----------------------------------------------------------------------------
create or replace function public.phb_request_ticket(p_run_id uuid, p_kind text, p_source_work_item_id uuid, p_title text,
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
  v_rkey text; v_r_kind text; v_r_title text; v_r_type text; v_r_level integer; v_r_cat text; v_r_meta jsonb;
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
      -- SB-862 A1 pin R-a: phb_ticket_requests_guard pins this statement's md5; edit it only together with the pin, same migration
      update public.phb_ticket_requests t set status = 'expired', expired_at = pg_catalog.now()
       where t.project_id = w.project_id and t.status = 'open' and t.expires_at <= pg_catalog.now();
      get diagnostics v_expired = row_count;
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
        -- A1 part d (82dffb87 3.4 "family: codes only"): a refused row on a family source stores codes and ids only:
        -- no title, proposed_*, raw inputs or free-text kind, and its refusal key is not derived from the title.
        -- Non-family refused rows keep the v1 values and the v1 dedupe key.
        v_r_kind := case when not v_fam then left(v_kind, 40) when v_kind = any (c_kinds) then v_kind else 'other' end;
        v_rkey := case when v_fam then pg_catalog.md5(v_r_kind || '|' || w.id::text || '|fam') else v_key end;
        v_r_title := case when v_fam then null else left(v_title, 200) end;
        v_r_type := case when v_fam then null when v_type = any (c_types) then v_type end;
        v_r_level := case when v_fam then null
                          when v_def is not null and (p_fields ->> 'level') ~ '^[0-4]$' then (p_fields ->> 'level')::integer end;
        v_r_cat := case when v_fam then null when v_def is not null then v_cat end;
        v_r_meta := case when v_fam then '{}'::jsonb
                         else jsonb_build_object('raw', jsonb_build_object('kind', left(p_kind, 40),
                                                                           'level', left(p_fields ->> 'level', 10),
                                                                           'category', left(p_fields ->> 'category', 60))) end;
        -- refusal repeat: lock and read the refused row (no trigger fires), then update it by id (R-b)
        select t.id, t.refused_count + 1 into v_id, v_rc from public.phb_ticket_requests t
         where t.dedupe_key = v_rkey and t.status = 'refused'
           for update;
        if v_id is not null then
          -- SB-862 A1 pin R-b: phb_ticket_requests_guard pins this statement's md5; edit it only together with the pin, same migration
          update public.phb_ticket_requests t
             set refused_count = t.refused_count + 1, last_refused_at = pg_catalog.now(), refusal_reason = v_reason
           where t.id = v_id;
        else
          v_id := pg_catalog.gen_random_uuid();
          -- SB-862 A1 pin R-c: phb_ticket_requests_guard pins this statement's md5; edit it only together with the pin, same migration
          insert into public.phb_ticket_requests (id, user_id, project_id, source_work_item_id, park_id, kind, status, route,
                 requested_run_id, requested_job, requested_role, pm_job, title, proposed_type, proposed_level, proposed_category,
                 dedupe_key, refusal_reason, refused_count, last_refused_at, meta)
          values (v_id, c_user, w.project_id, w.id, v_park, v_r_kind, 'refused', null,
                  p_run_id, v_job, case when v_role = any (c_roles || array['fleet']) then v_role end, v_pm_job, v_r_title,
                  v_r_type, v_r_level, v_r_cat,
                  v_rkey, v_reason, 0, pg_catalog.now(), v_r_meta);
          v_rc := 0;
        end if;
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
    v_id := pg_catalog.gen_random_uuid();
    -- SB-862 A1 pin R-d: phb_ticket_requests_guard pins this statement's md5; edit it only together with the pin, same migration
    insert into public.phb_ticket_requests (id, user_id, project_id, source_work_item_id, park_id, kind, status, route,
           requested_run_id, requested_job, requested_role, pm_job, title, summary, acceptance_criteria, proposed_type,
           proposed_level, proposed_category, blocks_source, possible_duplicate_of, dedupe_key, expires_at)
    values (v_id, c_user, w.project_id, w.id, v_park, v_kind, 'open', v_route,
            p_run_id, v_job, v_role, v_pm_job, v_title, v_summary, v_ac, v_type,
            v_level, v_cat, v_blocks, v_sim, v_key, pg_catalog.now() + c_ttl);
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
  'SB-862: heartbeat/fleet ticket request (ADR-SB-014 3.4). Outcomes REQUESTED, DUPLICATE, WOULD_REQUEST, OFF, REFUSED <reason>. 3 per run, 10 per project per ET day, refusals recorded once. Never raises. A1: writes only through pinned statements R-a..R-d (phb_ticket_requests_guard); family refusal rows store codes only.';

-- 3 convert function (parts a, b, c) -----------------------------------------------------------------------------
create or replace function public.phb_convert_ticket_request(p_run_id uuid, p_request_id uuid, p_decision text, p_note text,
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
        -- SB-862 A1 pin C-a: phb_ticket_requests_guard pins this statement's md5; edit it only together with the pin, same migration
        update public.phb_ticket_requests t set status = 'expired', expired_at = pg_catalog.now() where t.id = q.id;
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
      -- SB-862 A1 pin C-b: phb_ticket_requests_guard pins this statement's md5; edit it only together with the pin, same migration
      update public.phb_ticket_requests t
         set route = 'jason', route_level = v_level, route_category = v_cat, route_changed_run_id = p_run_id,
             route_changed_at = pg_catalog.now(),
             meta = t.meta || jsonb_build_object('route_change', jsonb_build_object('by', v_by, 'note', case when v_fam then null else v_note end))
       where t.id = q.id;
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
      -- the id is supplied here, so the insert needs no RETURNING (A1: a pinned statement must not accept a trailing alias);
      -- generate_ticket_code still sets ticket_code BEFORE INSERT, read back by the SELECT below (no trigger fires on it)
      v_new := pg_catalog.gen_random_uuid();
      -- SB-862 A1 pin C-w: enforce_phb_no_ticket_insert pins this statement's md5; edit it only together with the pin, same migration
      insert into public.work_items (id, user_id, project_id, title, description, status, priority, type, parent_id,
                                     assigned_agent_id, approval_status, approved_by, approved_at, authority_level,
                                     action_category, meta)
      values (v_new, c_user, q.project_id, v_title, v_desc, v_status, v_priority, q.proposed_type, v_parent,
              v_assignee, v_appr, null, null, v_level, v_cat, v_meta);
      select x.ticket_code into v_code from public.work_items x where x.id = v_new;
      insert into public.work_item_links (user_id, from_item_id, to_item_id, link_type)
      values (c_user, q.source_work_item_id, v_new, 'relates_to')
      on conflict (from_item_id, to_item_id, link_type) do nothing;
      if q.blocks_source then
        insert into public.work_item_links (user_id, from_item_id, to_item_id, link_type)
        values (c_user, v_new, q.source_work_item_id, 'blocks')
        on conflict (from_item_id, to_item_id, link_type) do nothing;
      end if;
      -- SB-862 A1 pin C-c: phb_ticket_requests_guard pins this statement's md5; edit it only together with the pin, same migration
      update public.phb_ticket_requests t
         set status = 'converted', converted_work_item_id = v_new, decided_by = v_by, decided_run_id = p_run_id,
             decided_at = pg_catalog.now(), decision_note = v_note, decision_quote = v_quote, decision_said_at = p_said_at
       where t.id = q.id;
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
      -- SB-862 A1 pin C-d: phb_ticket_requests_guard pins this statement's md5; edit it only together with the pin, same migration
      update public.phb_ticket_requests t
         set status = case when v_decision = 'decline' then 'declined' else 'duplicate' end,
             duplicate_of_work_item_id = v_dup_of, decided_by = v_by, decided_run_id = p_run_id, decided_at = pg_catalog.now(),
             decision_note = v_note, decision_quote = v_quote, decision_said_at = p_said_at
       where t.id = q.id;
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
  'SB-862: decide a ticket request (convert | decline | duplicate). PM path: route pm, earlier run, 5 per run. Jason path: attended, quote required, L2+ filed backlog/pending. Never raises. A1: writes only through pinned statements C-a..C-d (phb_ticket_requests_guard) and C-w (enforce_phb_no_ticket_insert).';

-- 4 B5 (part c) ---------------------------------------------------------------------------------------------------
create or replace function public.enforce_phb_no_ticket_insert()
returns trigger
language plpgsql
volatile
security definer
set search_path = ''
as $fn$
declare
  v_app text := coalesce(pg_catalog.current_setting('application_name', true), '');
  -- SB-862 A1 pins (amendment 4.2). C-w: phb_convert_ticket_request's work_items insert. E-1: enforce_epic_linkage's
  -- catch-all epic insert (SB-231). E-1 is a cross-object pin: a migration that replaces enforce_epic_linkage must update
  -- E-1 here in the same migration. The migration post-check recomputes both from prosrc and aborts on a mismatch.
  c_sig_conv constant text := 'phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamp with time zone)';
  c_sig_epic constant text := 'enforce_epic_linkage()';
  c_c_w constant text := '8dd0bba31712640e1c0cbbf09df033d1';
  c_e_1 constant text := 'fa9283d1b7c60bd5918c150cc7d2d6a2';
  v_ctx text; v_rest text; v_after text; v_pos integer; v_i integer; v_req text;
  v_sig text[] := array[null, null]::text[];
  v_md5 text[] := array[null, null]::text[];
  v_line_ok boolean[] := array[false, false];
begin
  if v_app !~ '^cloud:phb-' then
    return new;
  end if;
  -- Frame parser (amendment 3.1), inline: frame 1 is directly under this trigger; frame 2 is the one directly beneath
  -- frame 1 (used only by accept B). Anything beneath the frame that decides is ignored.
  get diagnostics v_ctx = pg_context;
  v_pos := pg_catalog.strpos(v_ctx, E'\n');                                  -- drop this trigger's own frame
  v_rest := case when v_pos > 0 then pg_catalog.substr(v_ctx, v_pos + 1) end;
  for v_i in 1 .. 2 loop
    exit when v_rest is null or pg_catalog.left(v_rest, 15) <> 'SQL statement "';
    v_pos := pg_catalog.strpos(v_rest, E'"\nPL/pgSQL function ');            -- first occurrence; no pinned text holds a quote
    exit when v_pos <= 16;
    v_md5[v_i] := pg_catalog.md5(pg_catalog.substr(v_rest, 16, v_pos - 16));
    v_after := pg_catalog.substr(v_rest, v_pos + 20);
    v_pos := pg_catalog.strpos(v_after, ' line ');
    exit when v_pos <= 1;
    v_sig[v_i] := pg_catalog.left(v_after, v_pos - 1);
    v_after := pg_catalog.substr(v_after, v_pos + 6);
    v_line_ok[v_i] := v_after ~ '^[0-9]+ at SQL statement(\n|$)';
    exit when not v_line_ok[v_i];
    v_pos := pg_catalog.strpos(v_after, E'\n');
    v_rest := case when v_pos > 0 then pg_catalog.substr(v_after, v_pos + 1) end;   -- the tail beneath this frame
  end loop;

  -- Accept A: the convert function's own work_items insert (pin C-w); secondary check (OPEN-A1-5): the row names an
  -- open request in its own project. Convert frames are accepted schema-qualified only (decision a76759fb, OPEN-A1-4);
  -- E-1 keeps both forms because enforce_epic_linkage prints unqualified, and only directly over the qualified C-w frame.
  if v_line_ok[1] and v_sig[1] = 'public.' || c_sig_conv and v_md5[1] = c_c_w then
    v_req := new.meta -> 'ticket_request' ->> 'id';
    if new.meta ->> 'created_via' = 'ticket_request' and pg_catalog.pg_input_is_valid(v_req, 'uuid') then
      if exists (select 1 from public.phb_ticket_requests t
                  where t.id = v_req::uuid and t.status = 'open' and t.project_id = new.project_id) then
        return new;
      end if;
    end if;
  -- Accept B: the catch-all epic that enforce_epic_linkage creates (pin E-1), only directly over the convert insert (pin C-w)
  elsif v_line_ok[1] and v_line_ok[2] and pg_catalog.pg_trigger_depth() > 1
        and new.type = 'epic' and new.meta ->> 'catch_all' = 'true'
        and v_sig[1] in (c_sig_epic, 'public.' || c_sig_epic) and v_md5[1] = c_e_1
        and v_sig[2] = 'public.' || c_sig_conv and v_md5[2] = c_c_w then
    return new;
  end if;
  raise exception using errcode = '42501', message = 'SB-861: heartbeats may not insert work_items',
    detail = pg_catalog.format('frame %s, statement md5 %s, op %s', coalesce(v_sig[1], 'none'), coalesce(v_md5[1], 'none'), tg_op),
    hint = 'Request the ticket with public.phb_request_ticket (core C10); the PM converts it in a later run.';
end
$fn$;
revoke all on function public.enforce_phb_no_ticket_insert() from public, anon, authenticated, service_role;
comment on function public.enforce_phb_no_ticket_insert() is
  'SB-861 AC2 / SB-862 A1: a cloud:phb-* session inserts work_items only through phb_convert_ticket_request''s pinned insert C-w (with an open request named in meta), plus the catch-all epic that enforce_epic_linkage creates directly over it (pin E-1, cross-object). No session setting is trusted.';

-- 5 cross-object pin note (amendment section 8 rule 3). enforce_epic_linkage is NOT changed; it had no comment before.
comment on function public.enforce_epic_linkage() is
  'SB-862 A1 cross-object pin: the catch-all epic INSERT in this function is pinned as E-1 (md5 of its frame text) in enforce_phb_no_ticket_insert. A migration that replaces this function must update E-1 there in the same migration.';

-- P1 post-check (A1): every pin recomputed from prosrc; any failure rolls the whole migration back
do $post$
declare
  v_bad text[] := '{}';
  v_test boolean := pg_catalog.to_regclass('_env.marker') is not null;
  v_cfg text := (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure);
  v_req text := (select p.prosrc from pg_catalog.pg_proc p where p.oid = 'public.phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)'::regprocedure);
  v_conv text := (select p.prosrc from pg_catalog.pg_proc p where p.oid = 'public.phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamptz)'::regprocedure);
  v_guard text := (select p.prosrc from pg_catalog.pg_proc p where p.oid = 'public.phb_ticket_requests_guard()'::regprocedure);
  v_b5 text := (select p.prosrc from pg_catalog.pg_proc p where p.oid = 'public.enforce_phb_no_ticket_insert()'::regprocedure);
  v_eel text := (select p.prosrc from pg_catalog.pg_proc p where p.oid = 'public.enforce_epic_linkage()'::regprocedure);
  k record; v_src text; v_holder text; v_stmt text; v_lit text; v_n integer;
begin
  -- (i) pins: statement = first token after the pin comment up to the ';', INTO clause removed, trailing white space trimmed
  for k in select * from (values
      ('R-a', 'req', 'guard', 'c_r_a'), ('R-b', 'req', 'guard', 'c_r_b'), ('R-c', 'req', 'guard', 'c_r_c'), ('R-d', 'req', 'guard', 'c_r_d'),
      ('C-a', 'conv', 'guard', 'c_c_a'), ('C-b', 'conv', 'guard', 'c_c_b'), ('C-c', 'conv', 'guard', 'c_c_c'), ('C-d', 'conv', 'guard', 'c_c_d'),
      ('C-w', 'conv', 'b5', 'c_c_w')) t(pin, src, holder, const) loop
    v_src := case k.src when 'req' then v_req else v_conv end;
    v_holder := case k.holder when 'guard' then v_guard else v_b5 end;
    v_n := pg_catalog.regexp_count(v_src, '-- SB-862 A1 pin ' || k.pin || ':');
    if v_n <> 1 then
      v_bad := v_bad || (k.pin || ' marker count ' || v_n); continue;
    end if;
    v_stmt := pg_catalog.substring(v_src, '-- SB-862 A1 pin ' || k.pin || E':[^\\n]*\\n\\s*([^;]*);');
    v_stmt := pg_catalog.regexp_replace(pg_catalog.regexp_replace(v_stmt, E'\\s+into\\s+[a-z_0-9, ]+$', '', 'i'), E'\\s+$', '');
    v_lit := pg_catalog.substring(v_holder, k.const || $r$\s+constant text := '([0-9a-f]{32})'$r$);
    if v_lit is distinct from pg_catalog.md5(v_stmt) then
      v_bad := v_bad || (k.pin || ' pin ' || coalesce(v_lit, 'missing') || ' <> recomputed ' || coalesce(pg_catalog.md5(v_stmt), 'none'));
    end if;
    -- (iii) non-injectable: no RETURNING, and no double quote (the parser uses the first quote-newline delimiter)
    if v_stmt ~* 'returning' or pg_catalog.strpos(v_stmt, '"') > 0 then
      v_bad := v_bad || (k.pin || ' injectable text');
    end if;
  end loop;
  -- E-1, cross-object: recomputed from enforce_epic_linkage (unchanged, 84df4fe2) and compared with B5's literal
  if pg_catalog.regexp_count(v_eel, 'INSERT INTO work_items') <> 1 then
    v_bad := v_bad || 'E-1 source shape'::text;
  else
    v_stmt := pg_catalog.substring(v_eel, E'(INSERT INTO work_items \\(project_id[^;]*);');
    v_stmt := pg_catalog.regexp_replace(pg_catalog.regexp_replace(v_stmt, E'\\s+INTO\\s+v_epic\\s*$', '', 'i'), E'\\s+$', '');
    v_lit := pg_catalog.substring(v_b5, $r$c_e_1\s+constant text := '([0-9a-f]{32})'$r$);
    if v_lit is distinct from pg_catalog.md5(v_stmt) or pg_catalog.strpos(v_stmt, '"') > 0 then
      v_bad := v_bad || ('E-1 pin ' || coalesce(v_lit, 'missing') || ' <> recomputed ' || coalesce(pg_catalog.md5(v_stmt), 'none'));
    end if;
  end if;
  -- X-1 (TEST-only fixture writer): the literal is carried on both projects for parity; recomputed by the TEST fixture migration
  if pg_catalog.substring(v_guard, $r$c_x_1\s+constant text := '([0-9a-f]{32})'$r$) is distinct from '39c59e8884a5b5b7ab991504b3df1b0d' then
    v_bad := v_bad || 'X-1 literal'::text;
  end if;
  -- (ii) no session marker is read or set any more
  if pg_catalog.strpos(v_req || v_conv || v_guard || v_b5, 'supabrain.ticket_request_fn') > 0
     or pg_catalog.strpos(v_req || v_conv || v_guard || v_b5, 'supabrain.ticket_request_convert') > 0 then
    v_bad := v_bad || 'session_marker_left'::text;
  end if;
  -- (iv) the fixture writer never exists on production (on TEST it is created by the separate sb862_a1_test_fixture migration)
  if not v_test and exists (select 1 from pg_catalog.pg_proc p where p.proname = 'phb_ticket_requests_qa_fixture') then
    v_bad := v_bad || 'fixture_writer_on_production'::text;
  end if;
  -- (v) build record: production must equal TEST
  if pg_catalog.md5(v_guard) is distinct from '4262c820c21d2ae819ff9faf5e255285' then v_bad := v_bad || ('guard md5 ' || pg_catalog.md5(v_guard)); end if;
  if pg_catalog.md5(v_req) is distinct from '495e557064e34d4092ccaf839b46a90d' then v_bad := v_bad || ('request md5 ' || pg_catalog.md5(v_req)); end if;
  if pg_catalog.md5(v_conv) is distinct from 'e968dbf6d30deb21da9e5acaea5e7d47' then v_bad := v_bad || ('convert md5 ' || pg_catalog.md5(v_conv)); end if;
  if pg_catalog.md5(v_b5) is distinct from 'e0d035e797fc62c707ae04d319cf2538' then v_bad := v_bad || ('b5 md5 ' || pg_catalog.md5(v_b5)); end if;
  -- (vi) OPEN-A1-4 dropped (decision a76759fb): no unqualified form is accepted for the request, convert or fixture frames
  if pg_catalog.strpos(v_guard || v_b5, ', c_sig_req)') > 0 or pg_catalog.strpos(v_guard || v_b5, ', c_sig_conv)') > 0
     or pg_catalog.strpos(v_guard || v_b5, ', c_sig_fix)') > 0
     or pg_catalog.regexp_count(v_guard, $r$v_sig = 'public\.' \|\| c_sig_(req|conv|fix)$r$) <> 3
     or pg_catalog.regexp_count(v_b5, $r$v_sig\[[12]\] = 'public\.' \|\| c_sig_conv$r$) <> 2 then
    v_bad := v_bad || 'unqualified_fallback_left'::text;
  end if;
  if pg_catalog.md5(v_eel) is distinct from '84df4fe27a81cf381d927928e9d0a3b9' then v_bad := v_bad || 'enforce_epic_linkage_changed'::text; end if;
  -- v1 properties that CREATE OR REPLACE must keep
  if exists (select 1 from pg_catalog.pg_proc p
              where p.oid in ('public.phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)'::regprocedure,
                              'public.phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamptz)'::regprocedure,
                              'public.enforce_phb_no_ticket_insert()'::regprocedure)
                and (not p.prosecdef or p.proconfig::text is distinct from v_cfg or p.proacl::text is distinct from '{postgres=X/postgres}')) then
    v_bad := v_bad || 'definer_functions'::text;
  end if;
  if (select p.prosecdef or p.proconfig::text is distinct from v_cfg or p.proacl::text is distinct from '{postgres=X/postgres}'
        from pg_catalog.pg_proc p where p.oid = 'public.phb_ticket_requests_guard()'::regprocedure) then
    v_bad := v_bad || 'guard_function'::text;
  end if;
  if has_function_privilege('anon', 'public.phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)', 'execute')
     or has_function_privilege('authenticated', 'public.phb_request_ticket(uuid,text,uuid,text,text,text,jsonb)', 'execute')
     or has_function_privilege('anon', 'public.phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamptz)', 'execute')
     or has_function_privilege('authenticated', 'public.phb_convert_ticket_request(uuid,uuid,text,text,jsonb,text,timestamptz)', 'execute') then
    v_bad := v_bad || 'unwanted_exec'::text;
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid
                  where t.tgrelid = 'public.work_items'::regclass and t.tgname = 'enforce_aa_phb_no_ticket_insert'
                    and p.proname = 'enforce_phb_no_ticket_insert' and t.tgenabled = 'O') then
    v_bad := v_bad || 'no_insert_trigger'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || p.proname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname))
        from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid
       where t.tgrelid = 'public.work_items'::regclass and not t.tgisinternal and t.tgname <> 'enforce_aa_phb_no_ticket_insert')
     is distinct from '63d7fe10980b50cbc2d8b50e38175ecf' then
    v_bad := v_bad || 'work_items_other_triggers_changed'::text;
  end if;
  if (select pg_catalog.array_agg(t.tgname::text order by t.tgname) from pg_catalog.pg_trigger t
       where t.tgrelid = 'public.phb_ticket_requests'::regclass and not t.tgisinternal and t.tgenabled = 'O')
     is distinct from array['trg_phb_ticket_requests_append_only', 'trg_phb_ticket_requests_guard', 'trg_phb_ticket_requests_no_truncate'] then
    v_bad := v_bad || 'request_triggers'::text;
  end if;
  if v_test and (select count(*) from public.phb_ticket_requests) <> 0 then
    v_bad := v_bad || 'test_table_not_empty'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-862 A1 post-check failed: %', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$post$;;
