-- ============================================================================
-- migration_PROD.sql : sb867_part_b (SB-867), PRODUCTION template. NOT APPLIED.
-- Apply only after migration_TEST.sql is applied on TEST with QA GO there (change-log rule 3) and on Jason's apply words
-- naming this file's md5 (ticket AC5: guard objects, attended). As ONE migration named sb867_part_b, attended
-- management-API path, between slots (the preflight refuses while a jarvis sweep or phb heartbeat runs).
-- Fill the placeholders; left unfilled, ddl_arm_override refuses (null quote / bad timestamp) and nothing is written.
-- Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('a78563b7-bd20-4d00-b1f2-4bacbe4a1ff1'::uuid, nullif($w$DL-1 (standing instruction, 2026-12-02), until I say "revoke DL-1" or SB-874 replaces part 2:
1. For any ticket I have approved, TEST builds need no words from me. For tickets at L3 or below (the higher of the ticket's level and its category's level), package, prompt and profile md5s, production applies and rehearsed rollbacks need no words either, when the scope is unchanged, QA has given TEST GO and JARVIS's baseline check matches on production and TEST. JARVIS records the md5s and the evidence as its own decision in governance_audit, and may use this text as the quote to arm the ddl override for that apply.
2. The PM decides L2 items and accepts the Architect's recommended spec answers, and QA's recommended test rulings and AC fixes, below L4 when the agents agree. List them daily; I can reverse any.
3. Still mine: L4; any change to a governance object, an approval or identity function, the authority tables, or JARVIS's own prompt; security, money, legal, external or public commitments; new projects; scope changes; disagreements at L4.
4. Backup: until SB-875 recovery is live or 2026-12-16, if the nightly backup has no success for that UTC day by 22:40 ET and no run is queued or running, JARVIS may dispatch backup.yml on main once, that night after 22:40 ET or the next morning 07:15–08:20 ET, then log it and tell me. No other GitHub action.
5. Bring me at most 3 decisions a day in one digest, with what was decided for me and how to reverse it. Interrupt me only for urgent items.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-02T20:33:00-05:00'::timestamptz);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-867: migration_PROD.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb867_part_b (SB-867, SB-857 Part B: C2, C3, C5(a)). Spec: SB-867/spec.md (System Architect, 2026-12-01; amendment A1
-- 2026-12-02: J8 moved to SB-876, so this migration does not change ddl_guard).
-- Method for the three changed functions: the live definition is edited in place (exact anchors, each found once) and the
-- result is pinned by md5 (SB-862 A1-1 precedent). Security, volatility, search_path and ACL are captured before and
-- compared after, so they cannot drift between TEST and production.
set local lock_timeout = '5s';
set local statement_timeout = '120s';

-- P0 preflight
do $pre$
declare v_bad text;
begin
  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') = '' then
    raise exception 'SB-867 preflight: ddl_arm_override not armed in this transaction';
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_unpark_check(uuid,boolean)'::regprocedure) is distinct from '29f5d3f623aca806041202d1b5353074' then 'phb_unpark_check' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure) is distinct from 'b6f6ca9886462a79f92d033af560ab95' then 'phb_instruction_dedupe' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure) is distinct from '569c28e0e32c3da310f5f818335c1826' then 'fleet_f3_park_routes' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_issue(text,uuid,uuid,text,integer)'::regprocedure) is distinct from '2bf288cb087672a3a17a104825c9c42b' then 'fleet_f3_issue' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.heartbeat_instructions_guard()'::regprocedure) is distinct from '1b256839c1f23905c2a0209ab5e8e1ba' then 'heartbeat_instructions_guard' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_ack_instruction(uuid,uuid,text,text)'::regprocedure) is distinct from '838a7759364c0891ca5fdcf7816e4d01' then 'phb_ack_instruction' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_human_touched(uuid,timestamptz)'::regprocedure) is distinct from 'cf616285154382cbb1211aefd3084a30' then 'phb_human_touched' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamptz)'::regprocedure) is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b' then 'ddl_arm_override' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
              <> all (array['734a998497223cab8ea4a1d4bc730eb1', 'f13c12c6d8210fc559f6d82587693a79']) then 'ddl_guard' end,
    case when pg_catalog.to_regprocedure('public.phb_done_ack_counts(uuid,uuid)') is not null then 'helper_present' end,
    case when (select pg_catalog.array_agg(t.tgname::text order by t.tgname) from pg_catalog.pg_trigger t
                where t.tgrelid = 'public.heartbeat_instructions'::regclass and not t.tgisinternal)
              is distinct from array['trg_heartbeat_instructions_guard', 'trg_heartbeat_instructions_zz_dedupe'] then 'hi_triggers' end,
    case when exists (select 1 from public.agent_runs r where r.status = 'running' and r.started_at > pg_catalog.now() - interval '2 hours'
                       and coalesce(r.run_metadata ->> 'job', r.run_metadata ->> 'registry_job') ~ '^(jarvis-(morning|midday|evening)|phb-)')
         then 'run_in_progress' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-867 preflight failed: %', v_bad;
  end if;
  perform pg_catalog.set_config('sb867.props_phb_unpark_check', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = 'public.phb_unpark_check(uuid,boolean)'::regprocedure), true);
  perform pg_catalog.set_config('sb867.props_phb_instruction_dedupe', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure), true);
  perform pg_catalog.set_config('sb867.props_fleet_f3_park_routes', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure), true);
  perform pg_catalog.set_config('sb867.ddl_guard_md5', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure), true);
end
$pre$;

-- 1 C2 helper (one definition of "a done ack that may clear a park", used by phb_unpark_check and fleet_f3_park_routes)
create function public.phb_done_ack_counts(p_instruction_id uuid, p_owner_agent_id uuid)
returns boolean
language sql
stable
security invoker
set search_path = ''
as $fn$
  -- SB-867 C2 (decision 993e3c20; Process Engineer 257930e1 #2, 8cf6498f #3). A done ack is a park-clearing answer only when
  -- its note does not start NEEDS_ (any issuer) and, for a JARVIS-issued instruction, the park owner's
  -- "[<owner>] Unpark decision:" comment on the ticket was written at or after the instruction (by any session).
  select coalesce((
    select i.status = 'done'
       and coalesce(i.ack_note, '') !~* '^\s*needs_'
       and (i.issued_by is distinct from 'JARVIS'
            or exists (select 1
                         from public.agents a
                         join public.work_item_comments c on c.work_item_id = i.work_item_id
                        where a.id = p_owner_agent_id
                          and c.created_at >= i.created_at
                          and pg_catalog.strpos(pg_catalog.lower(pg_catalog.ltrim(c.body)),
                                                pg_catalog.lower('[' || a.name || '] Unpark decision:')) = 1))
      from public.heartbeat_instructions i
     where i.id = p_instruction_id), false)
$fn$;
revoke all on function public.phb_done_ack_counts(uuid, uuid) from public, anon, authenticated, service_role;
comment on function public.phb_done_ack_counts(uuid, uuid) is
  'SB-867 C2: true when a done instruction may clear its ticket''s park: ack note not NEEDS_*, and for a JARVIS-issued one the park owner''s "[<owner>] Unpark decision:" comment written at or after it. Used by phb_unpark_check and fleet_f3_park_routes.';

-- 2 C2 phb_unpark_check: a done instruction counts only through phb_done_ack_counts
do $phb_unpark_check_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$    v_instr_done := exists (select 1 from public.heartbeat_instructions i
                             where i.work_item_id = pk.work_item_id and i.status = 'done' and i.created_at >= pk.parked_at) ;
$o0$];
  v_new text[] := array[
    $n0$    -- SB-867 C2 (decision 993e3c20): a done instruction counts only through phb_done_ack_counts: no NEEDS_ note, and a
    -- JARVIS-issued one also needs the owner's "[<owner>] Unpark decision:" comment written at or after it.
    v_instr_done := exists (select 1 from public.heartbeat_instructions i
                             where i.work_item_id = pk.work_item_id and i.status = 'done' and i.created_at >= pk.parked_at
                               and public.phb_done_ack_counts(i.id, pk.owner_agent_id)) ;
$n0$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_unpark_check(uuid,boolean)'::regprocedure)
     is distinct from '29f5d3f623aca806041202d1b5353074' then
    raise exception 'SB-867: phb_unpark_check is not 29f5d3f6 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.phb_unpark_check(uuid,boolean)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-867: phb_unpark_check edit % anchor not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_unpark_check(uuid,boolean)'::regprocedure)
     is distinct from '4b169959cd20ada7fc8665ab5e6879f4' then
    raise exception 'SB-867: phb_unpark_check md5 after the edit is not 4b169959';
  end if;
end
$phb_unpark_check_edit$;

-- 3 C3 phb_instruction_dedupe: DONE_72H on (target, ticket) from the ack; NEEDS_JASON hold until a human touches the ticket
do $phb_instruction_dedupe_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$  v_why text;
begin$o0$,
    $o1$    elsif exists (select 1 from public.heartbeat_instructions i
                   where i.target_agent_id = new.target_agent_id and i.work_item_id = new.work_item_id
                     and i.kind = new.kind and i.status = 'done' and i.created_at > pg_catalog.now() - interval '24 hours') then
      v_why := 'DONE_24H';
    end if;$o1$];
  v_new text[] := array[
    $n0$  v_why text;
  v_note text;
  v_ack_at timestamptz;
begin$n0$,
    $n1$    elsif exists (select 1 from public.heartbeat_instructions i
                   left join public.agent_runs r on r.id = i.ack_run_id
                   where i.target_agent_id = new.target_agent_id and i.work_item_id = new.work_item_id
                     and i.status = 'done'
                     and greatest(i.created_at, coalesce(r.started_at, i.created_at)) > pg_catalog.now() - interval '72 hours') then
      -- SB-867 C3: the done window is keyed on (target, ticket), any kind, and lasts 72 h from the done ack
      v_why := 'DONE_72H';
    else
      -- SB-867 C3: the ticket's latest answered instruction (any target) says NEEDS_JASON and nobody human has touched
      -- the ticket since: it waits on Jason's list instead of being instructed again
      select i.ack_note, greatest(i.created_at, coalesce(r.started_at, i.created_at))
        into v_note, v_ack_at
        from public.heartbeat_instructions i
        left join public.agent_runs r on r.id = i.ack_run_id
       where i.work_item_id = new.work_item_id and i.status in ('acknowledged', 'done', 'rejected')
       order by greatest(i.created_at, coalesce(r.started_at, i.created_at)) desc, i.created_at desc
       limit 1;
      if coalesce(v_note, '') ~* '^\s*needs_jason' and not public.phb_human_touched(new.work_item_id, v_ack_at) then
        v_why := 'NEEDS_JASON';
      end if;
    end if;$n1$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure)
     is distinct from 'b6f6ca9886462a79f92d033af560ab95' then
    raise exception 'SB-867: phb_instruction_dedupe is not b6f6ca98 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.phb_instruction_dedupe()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-867: phb_instruction_dedupe edit % anchor not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure)
     is distinct from '9ffe1df6f6668495627529ae6e728b76' then
    raise exception 'SB-867: phb_instruction_dedupe md5 after the edit is not 9ffe1df6';
  end if;
end
$phb_instruction_dedupe_edit$;

-- 4 C3 / C5(a) fleet_f3_park_routes: a park whose done answers cannot clear it goes to Jason (route JASON), after REJECTED
do $fleet_f3_park_routes_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$           coalesce(bool_or(i.status in ('open', 'acknowledged')), false) as any_open,
$o0$,
    $o1$           when hist.any_open then 'SKIP_OPEN'
$o1$];
  v_new text[] := array[
    $n0$           coalesce(bool_or(i.status in ('open', 'acknowledged')), false) as any_open,
           coalesce(bool_or(i.status = 'done'), false) as any_done,
           coalesce(bool_or(i.status = 'done' and public.phb_done_ack_counts(i.id, pk.kowner)), false) as done_clears,
$n0$,
    $n1$           when hist.any_open then 'SKIP_OPEN'
           when hist.any_done and not hist.done_clears then 'JASON'
$n1$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure)
     is distinct from '569c28e0e32c3da310f5f818335c1826' then
    raise exception 'SB-867: fleet_f3_park_routes is not 569c28e0 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.fleet_f3_park_routes(text)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-867: fleet_f3_park_routes edit % anchor not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure)
     is distinct from '63f55c9c51a0196f01bc49654c67963a' then
    raise exception 'SB-867: fleet_f3_park_routes md5 after the edit is not 63f55c9c';
  end if;
end
$fleet_f3_park_routes_edit$;

-- P1 post-checks; any failure rolls the whole migration back
do $post$
declare v_bad text;
begin
  select pg_catalog.concat_ws(', ',
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = 'public.phb_unpark_check(uuid,boolean)'::regprocedure) is distinct from pg_catalog.current_setting('sb867.props_phb_unpark_check') then 'phb_unpark_check_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure) is distinct from pg_catalog.current_setting('sb867.props_phb_instruction_dedupe') then 'phb_instruction_dedupe_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure) is distinct from pg_catalog.current_setting('sb867.props_fleet_f3_park_routes') then 'fleet_f3_park_routes_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || p.proconfig::text || '|' || coalesce(p.proacl::text, 'null')
                 from pg_catalog.pg_proc p where p.oid = 'public.phb_done_ack_counts(uuid,uuid)'::regprocedure)
              is distinct from 'false|s|{"search_path=\"\""}|{postgres=X/postgres}' then 'helper_props' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_issue(text,uuid,uuid,text,integer)'::regprocedure)
              is distinct from '2bf288cb087672a3a17a104825c9c42b' then 'fleet_f3_issue_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.heartbeat_instructions_guard()'::regprocedure)
              is distinct from '1b256839c1f23905c2a0209ab5e8e1ba' then 'guard_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
              is distinct from pg_catalog.current_setting('sb867.ddl_guard_md5') then 'ddl_guard_changed' end,
    case when (select pg_catalog.array_agg(t.tgname::text || ':' || t.tgenabled::text order by t.tgname) from pg_catalog.pg_trigger t
                where t.tgrelid = 'public.heartbeat_instructions'::regclass and not t.tgisinternal)
              is distinct from array['trg_heartbeat_instructions_guard:O', 'trg_heartbeat_instructions_zz_dedupe:O'] then 'hi_triggers' end,
    case when (select pg_catalog.array_agg(e.evtname::text || ':' || e.evtenabled::text order by e.evtname) from pg_catalog.pg_event_trigger e
                where e.evtfoid = 'public.ddl_guard()'::regprocedure)
              is distinct from array['ddl_guard_drop:O', 'ddl_guard_end:O', 'ddl_guard_start:O'] then 'ddl_guard_event_triggers' end,
    case when (select count(*) from public.fleet_f3_park_routes('evening')) <> (select count(*) from public.phb_parks k where k.cleared_at is null
                and exists (select 1 from public.work_items w where w.id = k.work_item_id and w.user_id = '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'))
         then 'routes_rowcount' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-867 post-check failed: %', v_bad;
  end if;
  raise notice 'SB-867 build record: phb_done_ack_counts %, phb_unpark_check %, phb_instruction_dedupe %, fleet_f3_park_routes %, ddl_guard % (unchanged)',
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_done_ack_counts(uuid,uuid)'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_unpark_check(uuid,boolean)'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.phb_instruction_dedupe()'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.fleet_f3_park_routes(text)'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure);
end
$post$;
;
