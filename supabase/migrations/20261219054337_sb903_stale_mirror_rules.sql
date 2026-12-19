-- ============================================================================
-- SB-903 migration_PROD.sql: sb903_stale_mirror_rules, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-16.
-- SB-903 Part A: pe_governance_drift_checks stale-mirror rules A1-A5 (8 hunks, region fff4ac1c); production c94e4291 -> 340463ce (TEST 5764f7e6 -> 85742200); H15 holder pin row.
-- Design: spec sprint_l3/SB-903/spec-2026-12-13.md Part A (System Architect 58a8ccf9); Jason 2026-12-16 00:28 ET item 3 and 2026-12-13 15:56 ET; SCOPE.md. Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb903_stale_mirror_rules with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-903', true);

-- ARM (basis arm; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words on SB-903 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('d51ea96a-1fc3-43c3-86ad-9bc15ee36df9'::uuid,
  nullif($w$I approve SB-903 Part A on production after template v4 is installed and not before 2026-12-18 20:23 ET, from sprint_l3/SB-903/partA (md5sums.txt 485b8155, MANIFEST.txt 8a2adf57): migration_PROD.sql 165c5fef, after JARVIS mirrors TEST versions 20261216155624, 20261216164753 and 20261216165018, changes pe_governance_drift_checks c94e4291 to 340463ce with the SB-903 stale-mirror rules (region fff4ac1c: no registry-updated_at reason, 8/30-day tiers, disabled or retired jobs as info, an S2 violation past 21/45 days that skips C-E, needs_refresh, and the live-task comparison pe-daily may pass) and its H15 holder pin row at 340463ce (pin-row state d2bea49e), knowing that the six filled v3 rollback files that assert holder c94e4291 (SB-908, SB-885, 11a, SB-920 P1, SB-920 P2 and SB-920 P3), whose lines will all have lapsed by then, refuse until rebuilt on v4; if it goes wrong, roll back with rollback_PROD.sql e9fbb0d0, which reverses only the SB-903 region; this line is good for 72 hours.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-19T00:29:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text; v_wins integer[]; v_hours integer;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-903: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from 'd51ea96a-1fc3-43c3-86ad-9bc15ee36df9'::uuid then
    raise exception 'SB-903: migration_PROD.sql: the override is not armed on SB-903. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-903: migration_PROD.sql: SB-903 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-903', 'c94e4291', '340463ce', 'fff4ac1c']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-903: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-903', 'c94e4291', '340463ce', 'fff4ac1c'], ', ') using errcode = '22023';
  end if;
  -- ===== SB-911 APPLY WINDOW (package template v2) =====
  -- The apply window the quote names (fill.py WINDOW_RX, the same three patterns byte for byte), else 24 h. Two different
  -- windows, or one outside 1..72 h, refuse (never clipped). Then a stop Jason recorded on SB-903 after said_at refuses.
  select pg_catalog.array_agg(distinct m.a[1]::integer order by m.a[1]::integer) into v_wins
    from pg_catalog.unnest(array[
           '(?<![a-z0-9])(?:good|valid) for ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9])window of ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9.])([0-9]{1,3})(?: |-)?(?:h|hr|hour) (?:apply )?window(?![a-z0-9])']) p (rx)
         cross join lateral pg_catalog.regexp_matches(pg_catalog.lower(v_quote), p.rx, 'g') m (a);
  if pg_catalog.cardinality(v_wins) > 1 then
    raise exception 'SB-903: migration_PROD.sql: the quote names more than one apply window (% h). Nothing was applied.', pg_catalog.array_to_string(v_wins, ' h, ') using errcode = '22023';
  end if;
  v_hours := coalesce(v_wins[1], 24);
  if v_hours < 1 or v_hours > 72 then
    raise exception 'SB-903: migration_PROD.sql: the quote names an apply window of % h; the most is 72 h (refused, not clipped). Nothing was applied.', v_hours using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - pg_catalog.make_interval(hours => v_hours) then
    raise exception 'SB-903: migration_PROD.sql: said_at % is not within the last % hours (the apply window) and at most 5 minutes ahead. Nothing was applied.', v_said, v_hours using errcode = '22023';
  end if;
  if exists (select 1 from public.governance_audit s
              where s.work_item_id = 'd51ea96a-1fc3-43c3-86ad-9bc15ee36df9'::uuid and s.decided_by = 'Jason Paulsen' and s.created_at > v_said
                and (s.decision in ('revoked', 'stop', 'stopped', 'un_approve', 'rejected', 'cancelled')
                     or s.notes ~* ('quote: *stop +' || 'SB-903' || '(?![0-9])'))) then
    raise exception 'SB-903: migration_PROD.sql: a stop by Jason on SB-903 is recorded after said_at %; the words no longer authorise an apply. Nothing was applied.', v_said using errcode = '42501';
  end if;
  -- ===== SB-911 END APPLY WINDOW =====
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = 'd51ea96a-1fc3-43c3-86ad-9bc15ee36df9'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-903: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-903: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-903: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-903: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
  end if;
end
$envgate$;

-- ===== F1 SB-868 PRE-APPLY (package template fixed block F1, apply variant) =====
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '82db132f2821d2a7e0776caf211fa0b9'
     and l.migration_name ~ '^sb903_stale_mirror_rules(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-903): no TEST migration with stored md5 82db132f named like ^sb903_stale_mirror_rules(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb903_stale_mirror_rules_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-903): TEST was rolled back after % (%); re-apply on TEST (sb903_stale_mirror_rules_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-903): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb903_stale_mirror_rules (SB-903 Part A, spec sprint_l3/SB-903/spec-2026-12-13.md; scope sprint_l3/SB-903/partA/SCOPE.md). One transaction:
-- pe_governance_drift_checks: 8 hunks (A1-A5, work/hunks.py), every new text between '-- SB-903 BEGIN' and '-- SB-903 END'
-- (own region md5 fff4ac1c); h15_fn pin lines untouched; the H15 holder pin row. Guarded object: armed above. No DROP.
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
  v_pin record;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-903 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) not in (7606130613603586966::bigint, 7706653922824905954::bigint) then
    v_bad := v_bad || 'system identifier is neither production nor TEST'::text;
  end if;
  for v_pin in select * from (values
      ('public.ddl_guard()', '3faabe369fca665c18ffb9b4d0050273'),
      ('public.ddl_arm_override(uuid,text,timestamp with time zone)', 'a317ad603219350b0a763c18cf6fc6f0'),
      ('public.pe_governance_drift_summary(jsonb,uuid)', '3e46d14b7786082345db06d074d7a790')) v (sig, m) loop
    if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(v_pin.sig)) is distinct from v_pin.m then
      v_bad := v_bad || (v_pin.sig || ' is not ' || pg_catalog.left(v_pin.m, 8));
    end if;
  end loop;
  if (select pg_catalog.md5(pg_catalog.string_agg(r.m[1], '' order by r.n)) from pg_catalog.regexp_matches((select p.prosrc from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), $rx$-- SB-903 BEGIN(.*?)-- SB-903 END$rx$, 'g') with ordinality r (m, n)) is not null then
    v_bad := v_bad || 'an SB-903 region is already in the holder'::text;
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0
     or coalesce((select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), '') !~ '^pass: [0-9]+ functions and [0-9]+ triggers match the pins [(]sb801_h15_pins_and_append_only_audit 2026-11-07[)]$' then
    v_bad := v_bad || 'H15 is not one pass row'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-903 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sb903a.s_props', (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || p.prolang::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), true);
  perform pg_catalog.set_config('sb903a.s_other', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code not in ('S', 'S2', 'C', 'D', 'E')), true);
  perform pg_catalog.set_config('sb903a.s_h15', (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all'), true);
end
$preflight$;

-- pe_governance_drift_checks: counted hunk edit from a known starting body only, result md5 asserted
do $sb903a_hold$
declare
  v_src  text;
  v_from text;
  v_to   text;
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$  mode as (select (p_sweep_prompts is null) as use_mirror),
$o01$,
$o02$  mirror_age as (
    select sw.job, sw.trigger_id, sw.updated_at, sw.pm,
      case when (sw.pm->>'synced_at') ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}' then (sw.pm->>'synced_at')::timestamptz end as synced_at
    from sweeps sw where (select m.use_mirror from mode m) and sw.prompt is not null),
  stale as (
    select ma.job, array_remove(array[
        case when ma.synced_at is null then 'synced_at missing or unreadable' end,
        case when ma.synced_at < ma.updated_at then 'registry row updated ' || to_char(ma.updated_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z after the mirror sync ' || to_char(ma.synced_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z' end,
        case when ma.synced_at < now() - interval '8 days' then 'mirror older than 8 days' end,
        case when coalesce(ma.pm->>'trigger_id', '') is distinct from coalesce(ma.trigger_id, '') then 'mirror trigger_id ' || coalesce(ma.pm->>'trigger_id', '(none)') || ' is not the registry trigger_id ' || coalesce(ma.trigger_id, '(none)') end,
        case when (ma.pm->>'md5') is distinct from md5(ma.pm->>'text') then 'stored md5 does not match the mirror text' end
      ]::text[], null) as reasons
    from mirror_age ma),
$o02$,
$o03$    select 'S', 'Sweep prompt mirror is fresh', st.job, false, 'warning',
      'mirror may be stale: ' || array_to_string(st.reasons, ', ') || '. Checks C-E ran on the mirror text. Refresh it in an attended session.'
    from stale st where cardinality(st.reasons) > 0
    union all
    select 'S', 'Sweep prompt mirror is fresh', 'all', false, 'info', 'pass: ' || count(*) || ' prompt mirrors fresh'
    from stale st having count(*) filter (where cardinality(st.reasons) > 0) = 0 and count(*) > 0
$o03$,
$o04$    from sweeps sw where sw.prompt is not null),
$o04$,
$o05$    select sw.job as subject, sw.prompt from sweeps sw where sw.prompt is not null
$o05$,
$o06$    from sweeps s where s.needs_domain_summary and s.prompt is not null and not (s.prompt ilike '%domain summar%' or s.prompt ilike '%domain_summaries%')
$o06$,
$o07$    from sweeps s where s.needs_domain_summary and s.prompt is not null and s.prompt !~* '(match_memories|\mmemor(y|ies)\M)'
$o07$,
$o08$    from sweeps s where s.needs_domain_summary and s.prompt is not null
    having$o08$];
  c_new text[] := array[
$n01$  -- SB-903 BEGIN A5a (Jason 2026-12-13 15:56 ET: pe-daily may read the live scheduled-task prompts, read-only, to detect stale
  -- mirrors). An object argument {"live": [{"trigger_id", "updated_at"[, "prompt"]}]} keeps the mirror text for C-E (use_mirror)
  -- and adds the live comparison to S; null and array arguments behave as before.
  mode as (select (p_sweep_prompts is null or jsonb_typeof(p_sweep_prompts) = 'object') as use_mirror),
  live as (
    select nullif(btrim(e->>'trigger_id'), '') as trigger_id,
      case when pg_catalog.pg_input_is_valid(e->>'updated_at', 'timestamptz') then (e->>'updated_at')::timestamptz end as updated_at,
      case when jsonb_typeof(e->'prompt') = 'string' then e->>'prompt' end as prompt
    from jsonb_array_elements(case when jsonb_typeof(p_sweep_prompts) = 'object' and jsonb_typeof(p_sweep_prompts->'live') = 'array'
                                   then p_sweep_prompts->'live' else '[]'::jsonb end) e),
  -- SB-903 END A5a
$n01$,
$n02$  -- SB-903 BEGIN A1-A5 (spec sprint_l3/SB-903/spec-2026-12-13.md Part A). A1: the 'registry row updated after the mirror sync'
  -- reason is gone; meta.prompt_mirror.needs_refresh = true is a reason. A2: age tiers, gov_tier jobs warn past 8 days and all
  -- others past 30 days (changing gov_tier is a holder edit). A3: a disabled or retired row (SB-882 retired_at predicate) is info.
  -- A4: an enabled row past the hard ceiling (gov_tier 21 days, others 45 days) is S2 and leaves C-E (sweeps_ce). A5: with the
  -- live list, a task updated after its mirror, or whose supplied text differs from it, is a reason.
  gov_tier as (
    select x.job from (values ('jarvis-morning'::text), ('jarvis-midday'), ('jarvis-evening'), ('jarvis-weekly'), ('phb-sb'), ('phb-lce'),
      ('pe-daily'), ('management-sweep'), ('backlog-grooming-biweekly')) as x (job)),
  mirror_age as (
    select sw.job, sw.trigger_id, sw.updated_at, sw.pm,
      case when (sw.pm->>'synced_at') ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}' then (sw.pm->>'synced_at')::timestamptz end as synced_at,
      case when pg_catalog.pg_input_is_valid(sw.pm->>'trigger_updated_at', 'timestamptz') then (sw.pm->>'trigger_updated_at')::timestamptz end as mirror_trigger_at,
      exists (select 1 from gov_tier t where t.job = sw.job) as gov,
      not exists (select 1 from reg_all g
                   where g.job = sw.job and g.enabled
                     and not case when pg_catalog.pg_input_is_valid(g.meta->>'retired_at', 'timestamptz')
                                  then (g.meta->>'retired_at')::timestamptz <= now() else false end) as inactive
    from sweeps sw where (select m.use_mirror from mode m) and sw.prompt is not null),
  stale as (
    select ma.job, ma.inactive, array_remove(array[
        case when ma.synced_at is null then 'synced_at missing or unreadable' end,
        case when ma.gov and ma.synced_at < now() - interval '8 days' then 'mirror older than 8 days (governance tier)'
             when not ma.gov and ma.synced_at < now() - interval '30 days' then 'mirror older than 30 days' end,
        case when coalesce(ma.pm->>'trigger_id', '') is distinct from coalesce(ma.trigger_id, '') then 'mirror trigger_id ' || coalesce(ma.pm->>'trigger_id', '(none)') || ' is not the registry trigger_id ' || coalesce(ma.trigger_id, '(none)') end,
        case when (ma.pm->>'md5') is distinct from md5(ma.pm->>'text') then 'stored md5 does not match the mirror text' end,
        case when (ma.pm->>'needs_refresh') = 'true' then 'meta.prompt_mirror.needs_refresh is true (the prompt changed without a mirror re-sync)' end,
        case when lv.prompt is not null and md5(lv.prompt) is distinct from (ma.pm->>'md5')
             then 'live prompt md5 ' || left(md5(lv.prompt), 8) || ' is not the mirror md5 ' || coalesce(left(ma.pm->>'md5', 8), '(none)') end,
        case when lv.prompt is null and lv.updated_at > coalesce(ma.mirror_trigger_at, ma.synced_at)
             then 'scheduled task updated ' || to_char(lv.updated_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI:SS') || 'Z after the mirror ('
                  || case when ma.mirror_trigger_at is not null then 'trigger_updated_at ' || to_char(ma.mirror_trigger_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI:SS')
                          else 'synced_at ' || to_char(ma.synced_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI:SS') end || 'Z)' end
      ]::text[], null) as reasons
    from mirror_age ma
    left join lateral (select l.prompt, l.updated_at from live l where l.trigger_id = ma.trigger_id
                        order by l.updated_at desc nulls last limit 1) lv on true),
  s2 as (
    select ma.job, ma.gov, ma.synced_at from mirror_age ma
    where not ma.inactive and ma.synced_at < now() - case when ma.gov then interval '21 days' else interval '45 days' end),
  sweeps_ce as (
    select sw.* from sweeps sw where not exists (select 1 from s2 where s2.job = sw.job)),
  -- SB-903 END A1-A5
$n02$,
$n03$    -- SB-903 BEGIN A3-A5 rows (S warning or info, S pass, S2, S live)
    select 'S', 'Sweep prompt mirror is fresh', st.job, false, case when st.inactive then 'info' else 'warning' end,
      case when st.inactive then 'disabled/retired: refresh before re-enable (' || array_to_string(st.reasons, ', ') || ').'
           else 'mirror may be stale: ' || array_to_string(st.reasons, ', ') || '. Checks C-E ran on the mirror text'
                || case when exists (select 1 from s2 where s2.job = st.job) then ' except where S2 skipped them' else '' end
                || '. Refresh it in an attended session.' end
    from stale st where cardinality(st.reasons) > 0
    union all
    select 'S', 'Sweep prompt mirror is fresh', 'all', false, 'info',
      'pass: ' || count(*) filter (where cardinality(st.reasons) = 0) || ' prompt mirrors fresh'
        || case when count(*) filter (where cardinality(st.reasons) > 0 and st.inactive) > 0
                then '; ' || count(*) filter (where cardinality(st.reasons) > 0 and st.inactive) || ' disabled/retired (info)' else '' end
    from stale st having count(*) filter (where cardinality(st.reasons) > 0 and not st.inactive) = 0 and count(*) > 0
    union all
    select 'S2', 'Sweep prompt mirror past hard ceiling', s.job, true, case when s.gov then 'high' else 'medium' end,
      'mirror synced ' || to_char(s.synced_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z, ' || round(extract(epoch from now() - s.synced_at) / 86400.0, 1)
        || ' days ago, past the ' || case when s.gov then '21-day (governance tier)' else '45-day' end
        || ' ceiling: checks C-E skipped for this sweep (fail closed, SB-903 A4). Refresh the mirror in an attended session (list_triggers, read-only).'
    from s2 s
    union all
    select 'S', 'Sweep prompt mirror is fresh', 'live', false, 'info',
      'live check (SB-903 A5): ' || (select count(*) from live) || ' scheduled tasks supplied; '
        || (select count(*) from mirror_age ma where exists (select 1 from live l where l.trigger_id = ma.trigger_id)) || ' of '
        || (select count(*) from mirror_age) || ' in-scope mirrors compared'
        || coalesce('; enabled, not in the list: ' || (select string_agg(ma.job, ', ' order by ma.job) from mirror_age ma
                                                        where not ma.inactive and not exists (select 1 from live l where l.trigger_id = ma.trigger_id)), '')
    where jsonb_typeof(p_sweep_prompts) = 'object'
    -- SB-903 END A3-A5 rows
$n03$,
$n04$    -- SB-903 BEGIN A4 d_hits: C-E read sweeps_ce (S2 jobs left out)
    from sweeps_ce sw where sw.prompt is not null),
    -- SB-903 END A4 d_hits
$n04$,
$n05$    -- SB-903 BEGIN A4 e_prompts: C-E read sweeps_ce (S2 jobs left out)
    select sw.job as subject, sw.prompt from sweeps_ce sw where sw.prompt is not null
    -- SB-903 END A4 e_prompts
$n05$,
$n06$    -- SB-903 BEGIN A4 C1: C-E read sweeps_ce (S2 jobs left out)
    from sweeps_ce s where s.needs_domain_summary and s.prompt is not null and not (s.prompt ilike '%domain summar%' or s.prompt ilike '%domain_summaries%')
    -- SB-903 END A4 C1
$n06$,
$n07$    -- SB-903 BEGIN A4 C2: C-E read sweeps_ce (S2 jobs left out)
    from sweeps_ce s where s.needs_domain_summary and s.prompt is not null and s.prompt !~* '(match_memories|\mmemor(y|ies)\M)'
    -- SB-903 END A4 C2
$n07$,
$n08$    -- SB-903 BEGIN A4 C-all: C-E read sweeps_ce (S2 jobs left out)
    from sweeps_ce s where s.needs_domain_summary and s.prompt is not null
    -- SB-903 END A4 C-all
    having$n08$];
begin
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)');
  v_from := pg_catalog.md5(v_src);
  v_to := case v_from
    when 'c94e429105502a2719266a6e37823acd' then '340463cef75c0d91f5e95c9db88ac746'  -- production now
    when '07645047fb8cb7955dea9dacac2ec6da' then 'da19e1b89f4ae54070505c17dd57b12e'  -- production after SB-921 B
    when '5764f7e6db5e81840e18653c0a0b0d49' then '85742200c7f4233fff05d80ee2cceaa2'  -- TEST now = production after SB-921 B+A
  end;
  if v_to is null then
    raise exception 'SB-903: public.pe_governance_drift_checks(jsonb,uuid) is %, not a known starting body. Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_src) - pg_catalog.length(pg_catalog.replace(v_src, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> 1 then
      raise exception 'SB-903: hunk % of public.pe_governance_drift_checks(jsonb,uuid) matches % times, expected 1. Nothing was applied.', i, v_n;
    end if;
    v_src := pg_catalog.replace(v_src, c_old[i], c_new[i]);
  end loop;
  if pg_catalog.md5(v_src) is distinct from v_to then
    raise exception 'SB-903: rebuilt public.pe_governance_drift_checks(jsonb,uuid) is %, expected % (from %). Nothing was applied.', pg_catalog.md5(v_src), v_to, v_from;
  end if;
  perform pg_catalog.set_config('sb903a.s_hold_from', v_from, true);
  perform pg_catalog.set_config('sb903a.s_hold_to', v_to, true);
  execute $hdr$create or replace function public.pe_governance_drift_checks(p_sweep_prompts jsonb default null::jsonb, p_user_id uuid default '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid)
 returns table(check_code text, check_name text, subject text, is_violation boolean, severity text, detail text)
 language plpgsql
 stable
 set search_path to 'public'$hdr$ || ' as ' || pg_catalog.quote_literal(v_src);
end
$sb903a_hold$;

-- the H15 holder pin row naming this transaction's override token (SB-877 R1, GR-1 rule E); refuses without one
do $sb903pin$
declare
  v_n integer;
begin
  insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
  select t.work_item_id, 2, 'process_change',
         case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
         'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 ' || pg_catalog.current_setting('sb903a.s_hold_to')
         || ' | sb903_stale_mirror_rules: stale-mirror rules A1-A5, own region fff4ac1c (holder ' || pg_catalog.left(pg_catalog.current_setting('sb903a.s_hold_from'), 8) || ' -> '
         || pg_catalog.left(pg_catalog.current_setting('sb903a.s_hold_to'), 8) || ') | override token ' || t.id::text
         || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
         || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 TEST arm (JARVIS, TOPS-001) for the TEST build of SB-903 under Jason 2026-12-16 00:28 ET item 3 (words/jason-2026-12-16-0028-kickoff.txt)' else 'Jason''s words in the token quote' end
    from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  get diagnostics v_n = row_count;
  if v_n <> 1 then
    raise exception 'SB-903 sb903_stale_mirror_rules: no override token armed in this transaction (% rows); the H15 holder pin cannot be written. Nothing was applied.', v_n using errcode = '55000';
  end if;
end
$sb903pin$;

do $postcheck$
declare
  v_bad text[] := '{}';
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from pg_catalog.current_setting('sb903a.s_hold_to') then
    v_bad := v_bad || 'holder is not the rebuilt body'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.string_agg(r.m[1], '' order by r.n)) from pg_catalog.regexp_matches((select p.prosrc from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), $rx$-- SB-903 BEGIN(.*?)-- SB-903 END$rx$, 'g') with ordinality r (m, n)) is distinct from 'fff4ac1cc9a372e83a19086652df69f3' then
    v_bad := v_bad || 'SB-903 region md5 is not fff4ac1c'::text;
  end if;
  if pg_catalog.md5(pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(pg_catalog.replace(pg_catalog.replace((select p.prosrc from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), $vn$    -- SB-903 BEGIN A4 C-all: C-E read sweeps_ce (S2 jobs left out)
    from sweeps_ce s where s.needs_domain_summary and s.prompt is not null
    -- SB-903 END A4 C-all
    having$vn$, $vo$    from sweeps s where s.needs_domain_summary and s.prompt is not null
    having$vo$), $vn$    -- SB-903 BEGIN A4 C2: C-E read sweeps_ce (S2 jobs left out)
    from sweeps_ce s where s.needs_domain_summary and s.prompt is not null and s.prompt !~* '(match_memories|\mmemor(y|ies)\M)'
    -- SB-903 END A4 C2
$vn$, $vo$    from sweeps s where s.needs_domain_summary and s.prompt is not null and s.prompt !~* '(match_memories|\mmemor(y|ies)\M)'
$vo$), $vn$    -- SB-903 BEGIN A4 C1: C-E read sweeps_ce (S2 jobs left out)
    from sweeps_ce s where s.needs_domain_summary and s.prompt is not null and not (s.prompt ilike '%domain summar%' or s.prompt ilike '%domain_summaries%')
    -- SB-903 END A4 C1
$vn$, $vo$    from sweeps s where s.needs_domain_summary and s.prompt is not null and not (s.prompt ilike '%domain summar%' or s.prompt ilike '%domain_summaries%')
$vo$), $vn$    -- SB-903 BEGIN A4 e_prompts: C-E read sweeps_ce (S2 jobs left out)
    select sw.job as subject, sw.prompt from sweeps_ce sw where sw.prompt is not null
    -- SB-903 END A4 e_prompts
$vn$, $vo$    select sw.job as subject, sw.prompt from sweeps sw where sw.prompt is not null
$vo$), $vn$    -- SB-903 BEGIN A4 d_hits: C-E read sweeps_ce (S2 jobs left out)
    from sweeps_ce sw where sw.prompt is not null),
    -- SB-903 END A4 d_hits
$vn$, $vo$    from sweeps sw where sw.prompt is not null),
$vo$), $vn$    -- SB-903 BEGIN A3-A5 rows (S warning or info, S pass, S2, S live)
    select 'S', 'Sweep prompt mirror is fresh', st.job, false, case when st.inactive then 'info' else 'warning' end,
      case when st.inactive then 'disabled/retired: refresh before re-enable (' || array_to_string(st.reasons, ', ') || ').'
           else 'mirror may be stale: ' || array_to_string(st.reasons, ', ') || '. Checks C-E ran on the mirror text'
                || case when exists (select 1 from s2 where s2.job = st.job) then ' except where S2 skipped them' else '' end
                || '. Refresh it in an attended session.' end
    from stale st where cardinality(st.reasons) > 0
    union all
    select 'S', 'Sweep prompt mirror is fresh', 'all', false, 'info',
      'pass: ' || count(*) filter (where cardinality(st.reasons) = 0) || ' prompt mirrors fresh'
        || case when count(*) filter (where cardinality(st.reasons) > 0 and st.inactive) > 0
                then '; ' || count(*) filter (where cardinality(st.reasons) > 0 and st.inactive) || ' disabled/retired (info)' else '' end
    from stale st having count(*) filter (where cardinality(st.reasons) > 0 and not st.inactive) = 0 and count(*) > 0
    union all
    select 'S2', 'Sweep prompt mirror past hard ceiling', s.job, true, case when s.gov then 'high' else 'medium' end,
      'mirror synced ' || to_char(s.synced_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z, ' || round(extract(epoch from now() - s.synced_at) / 86400.0, 1)
        || ' days ago, past the ' || case when s.gov then '21-day (governance tier)' else '45-day' end
        || ' ceiling: checks C-E skipped for this sweep (fail closed, SB-903 A4). Refresh the mirror in an attended session (list_triggers, read-only).'
    from s2 s
    union all
    select 'S', 'Sweep prompt mirror is fresh', 'live', false, 'info',
      'live check (SB-903 A5): ' || (select count(*) from live) || ' scheduled tasks supplied; '
        || (select count(*) from mirror_age ma where exists (select 1 from live l where l.trigger_id = ma.trigger_id)) || ' of '
        || (select count(*) from mirror_age) || ' in-scope mirrors compared'
        || coalesce('; enabled, not in the list: ' || (select string_agg(ma.job, ', ' order by ma.job) from mirror_age ma
                                                        where not ma.inactive and not exists (select 1 from live l where l.trigger_id = ma.trigger_id)), '')
    where jsonb_typeof(p_sweep_prompts) = 'object'
    -- SB-903 END A3-A5 rows
$vn$, $vo$    select 'S', 'Sweep prompt mirror is fresh', st.job, false, 'warning',
      'mirror may be stale: ' || array_to_string(st.reasons, ', ') || '. Checks C-E ran on the mirror text. Refresh it in an attended session.'
    from stale st where cardinality(st.reasons) > 0
    union all
    select 'S', 'Sweep prompt mirror is fresh', 'all', false, 'info', 'pass: ' || count(*) || ' prompt mirrors fresh'
    from stale st having count(*) filter (where cardinality(st.reasons) > 0) = 0 and count(*) > 0
$vo$), $vn$  -- SB-903 BEGIN A1-A5 (spec sprint_l3/SB-903/spec-2026-12-13.md Part A). A1: the 'registry row updated after the mirror sync'
  -- reason is gone; meta.prompt_mirror.needs_refresh = true is a reason. A2: age tiers, gov_tier jobs warn past 8 days and all
  -- others past 30 days (changing gov_tier is a holder edit). A3: a disabled or retired row (SB-882 retired_at predicate) is info.
  -- A4: an enabled row past the hard ceiling (gov_tier 21 days, others 45 days) is S2 and leaves C-E (sweeps_ce). A5: with the
  -- live list, a task updated after its mirror, or whose supplied text differs from it, is a reason.
  gov_tier as (
    select x.job from (values ('jarvis-morning'::text), ('jarvis-midday'), ('jarvis-evening'), ('jarvis-weekly'), ('phb-sb'), ('phb-lce'),
      ('pe-daily'), ('management-sweep'), ('backlog-grooming-biweekly')) as x (job)),
  mirror_age as (
    select sw.job, sw.trigger_id, sw.updated_at, sw.pm,
      case when (sw.pm->>'synced_at') ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}' then (sw.pm->>'synced_at')::timestamptz end as synced_at,
      case when pg_catalog.pg_input_is_valid(sw.pm->>'trigger_updated_at', 'timestamptz') then (sw.pm->>'trigger_updated_at')::timestamptz end as mirror_trigger_at,
      exists (select 1 from gov_tier t where t.job = sw.job) as gov,
      not exists (select 1 from reg_all g
                   where g.job = sw.job and g.enabled
                     and not case when pg_catalog.pg_input_is_valid(g.meta->>'retired_at', 'timestamptz')
                                  then (g.meta->>'retired_at')::timestamptz <= now() else false end) as inactive
    from sweeps sw where (select m.use_mirror from mode m) and sw.prompt is not null),
  stale as (
    select ma.job, ma.inactive, array_remove(array[
        case when ma.synced_at is null then 'synced_at missing or unreadable' end,
        case when ma.gov and ma.synced_at < now() - interval '8 days' then 'mirror older than 8 days (governance tier)'
             when not ma.gov and ma.synced_at < now() - interval '30 days' then 'mirror older than 30 days' end,
        case when coalesce(ma.pm->>'trigger_id', '') is distinct from coalesce(ma.trigger_id, '') then 'mirror trigger_id ' || coalesce(ma.pm->>'trigger_id', '(none)') || ' is not the registry trigger_id ' || coalesce(ma.trigger_id, '(none)') end,
        case when (ma.pm->>'md5') is distinct from md5(ma.pm->>'text') then 'stored md5 does not match the mirror text' end,
        case when (ma.pm->>'needs_refresh') = 'true' then 'meta.prompt_mirror.needs_refresh is true (the prompt changed without a mirror re-sync)' end,
        case when lv.prompt is not null and md5(lv.prompt) is distinct from (ma.pm->>'md5')
             then 'live prompt md5 ' || left(md5(lv.prompt), 8) || ' is not the mirror md5 ' || coalesce(left(ma.pm->>'md5', 8), '(none)') end,
        case when lv.prompt is null and lv.updated_at > coalesce(ma.mirror_trigger_at, ma.synced_at)
             then 'scheduled task updated ' || to_char(lv.updated_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI:SS') || 'Z after the mirror ('
                  || case when ma.mirror_trigger_at is not null then 'trigger_updated_at ' || to_char(ma.mirror_trigger_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI:SS')
                          else 'synced_at ' || to_char(ma.synced_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI:SS') end || 'Z)' end
      ]::text[], null) as reasons
    from mirror_age ma
    left join lateral (select l.prompt, l.updated_at from live l where l.trigger_id = ma.trigger_id
                        order by l.updated_at desc nulls last limit 1) lv on true),
  s2 as (
    select ma.job, ma.gov, ma.synced_at from mirror_age ma
    where not ma.inactive and ma.synced_at < now() - case when ma.gov then interval '21 days' else interval '45 days' end),
  sweeps_ce as (
    select sw.* from sweeps sw where not exists (select 1 from s2 where s2.job = sw.job)),
  -- SB-903 END A1-A5
$vn$, $vo$  mirror_age as (
    select sw.job, sw.trigger_id, sw.updated_at, sw.pm,
      case when (sw.pm->>'synced_at') ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}' then (sw.pm->>'synced_at')::timestamptz end as synced_at
    from sweeps sw where (select m.use_mirror from mode m) and sw.prompt is not null),
  stale as (
    select ma.job, array_remove(array[
        case when ma.synced_at is null then 'synced_at missing or unreadable' end,
        case when ma.synced_at < ma.updated_at then 'registry row updated ' || to_char(ma.updated_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z after the mirror sync ' || to_char(ma.synced_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z' end,
        case when ma.synced_at < now() - interval '8 days' then 'mirror older than 8 days' end,
        case when coalesce(ma.pm->>'trigger_id', '') is distinct from coalesce(ma.trigger_id, '') then 'mirror trigger_id ' || coalesce(ma.pm->>'trigger_id', '(none)') || ' is not the registry trigger_id ' || coalesce(ma.trigger_id, '(none)') end,
        case when (ma.pm->>'md5') is distinct from md5(ma.pm->>'text') then 'stored md5 does not match the mirror text' end
      ]::text[], null) as reasons
    from mirror_age ma),
$vo$), $vn$  -- SB-903 BEGIN A5a (Jason 2026-12-13 15:56 ET: pe-daily may read the live scheduled-task prompts, read-only, to detect stale
  -- mirrors). An object argument {"live": [{"trigger_id", "updated_at"[, "prompt"]}]} keeps the mirror text for C-E (use_mirror)
  -- and adds the live comparison to S; null and array arguments behave as before.
  mode as (select (p_sweep_prompts is null or jsonb_typeof(p_sweep_prompts) = 'object') as use_mirror),
  live as (
    select nullif(btrim(e->>'trigger_id'), '') as trigger_id,
      case when pg_catalog.pg_input_is_valid(e->>'updated_at', 'timestamptz') then (e->>'updated_at')::timestamptz end as updated_at,
      case when jsonb_typeof(e->'prompt') = 'string' then e->>'prompt' end as prompt
    from jsonb_array_elements(case when jsonb_typeof(p_sweep_prompts) = 'object' and jsonb_typeof(p_sweep_prompts->'live') = 'array'
                                   then p_sweep_prompts->'live' else '[]'::jsonb end) e),
  -- SB-903 END A5a
$vn$, $vo$  mode as (select (p_sweep_prompts is null) as use_mirror),
$vo$)) is distinct from pg_catalog.current_setting('sb903a.s_hold_from') then
    v_bad := v_bad || 'the inverse edit does not give back the starting body'::text;
  end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || p.prolang::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from pg_catalog.current_setting('sb903a.s_props') then
    v_bad := v_bad || 'holder properties (volatility, security, config, ACL, owner, result, arguments, language) changed'::text;
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0
     or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all') is distinct from pg_catalog.current_setting('sb903a.s_h15') then
    v_bad := v_bad || 'H15 is not the same single pass row'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code not in ('S', 'S2', 'C', 'D', 'E')) is distinct from pg_catalog.current_setting('sb903a.s_other') then
    v_bad := v_bad || 'drift rows other than S, S2, C, D and E changed (AC6)'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-903 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-903 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-903';
  c_wi       constant uuid := 'd51ea96a-1fc3-43c3-86ad-9bc15ee36df9';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^function:public\.pe_governance_drift_checks\(p_sweep_prompts jsonb, p_user_id uuid\)$';
  c_objempty constant boolean := false;
  c_unfilled constant text := '165c5fefc1c9cc6c92eeb3656a1cb48e';
  v_cap      text;
  v_quote    text;
  v_audit    uuid;
  v_tok      uuid;
  v_objs     jsonb;
begin
  select pg_catalog.md5(p.prosrc) into v_cap from pg_catalog.pg_proc p
   where p.oid = pg_catalog.to_regprocedure('public.audit_env_migration_capture()');
  if v_cap is distinct from '955949e65f37353fec51d7e6a7663a18' then
    raise exception 'SB-887 F2 (%): audit_env_migration_capture() is %, not the SB-887 body 955949e6; apply SB-887 first. Nothing was applied.', c_ticket, coalesce(v_cap, 'absent') using errcode = '55000';
  end if;
  if c_unfilled !~ '^[0-9a-f]{32}$' then
    raise exception 'SB-887 F2 (%): % is not filled (the file-md5 placeholder must hold its unfilled md5; use fill.py). Nothing was applied.', c_ticket, c_file using errcode = '22023';
  end if;
  if coalesce(pg_catalog.current_setting('sb887.annotation', true), '') <> '' then
    raise exception 'SB-887 F2 (%): sb887.annotation is already set in this transaction. Nothing was applied.', c_ticket using errcode = '55000';
  end if;
  if c_basis = 'arm' then
    select t.id, t.quote into v_tok, v_quote from public.ddl_override_tokens t
     where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
       and t.txid = pg_catalog.txid_current() and t.work_item_id = c_wi;
    if v_tok is null then
      raise exception 'SB-887 F2 (%): basis arm, but no override is armed on % in this transaction. Nothing was applied.', c_ticket, c_wi using errcode = '42501';
    end if;
    select a.id into v_audit from public.governance_audit a
     where a.work_item_id = c_wi and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%'
     order by a.created_at desc limit 1;
  elsif c_basis = 'words' then
    v_audit := nullif(coalesce(pg_catalog.current_setting('sb887.words_audit', true), ''), '')::uuid;
    v_quote := nullif(coalesce(pg_catalog.current_setting('sb887.words_quote', true), ''), '');
  elsif c_basis = 'binding' then
    v_audit := nullif(coalesce(pg_catalog.current_setting('sb887.binding_audit', true), ''), '')::uuid;
    v_quote := null;
  else
    raise exception 'SB-887 F2 (%): unknown basis %. Nothing was applied.', c_ticket, c_basis using errcode = '22023';
  end if;
  if v_audit is null or not exists (select 1 from public.governance_audit a where a.id = v_audit and a.work_item_id = c_wi) then
    raise exception 'SB-887 F2 (%): no governance_audit row for basis % on % in this transaction (%). Nothing was applied.', c_ticket, c_basis, c_wi, coalesce(v_audit::text, 'none') using errcode = '42501';
  end if;
  if c_basis in ('arm', 'words') then
    if public.is_blank_text(v_quote) then
      raise exception 'SB-887 F2 (%): basis % needs Jason''s quote; it is blank. Nothing was applied.', c_ticket, c_basis using errcode = '22023';
    end if;
    if pg_catalog.strpos(v_quote, pg_catalog.left(c_unfilled, 8)) = 0 then
      raise exception 'SB-887 F2 (%): Jason''s words do not name % md5 %. Nothing was applied.', c_ticket, c_file, pg_catalog.left(c_unfilled, 8) using errcode = '22023';
    end if;
  end if;
  select coalesce(pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object('category', o.category, 'object_key', o.object_key, 'fp', o.fp)
                                       order by o.category, o.object_key), '[]'::jsonb)
    into v_objs
    from public.audit_env_fp_objects() o
   where (o.category || ':' || o.object_key) ~ c_objre;
  if pg_catalog.jsonb_array_length(v_objs) = 0 and not c_objempty then
    raise exception 'SB-887 F2 (%): no audit_env_fp_objects() row matches %. Nothing was applied.', c_ticket, c_objre using errcode = '55000';
  end if;
  perform pg_catalog.set_config('sb887.annotation', pg_catalog.jsonb_build_object(
    'ticket_code', c_ticket, 'file_md5', c_unfilled, 'jason_quote', v_quote, 'governance_audit_id', v_audit,
    'actor', 'Supabase Platform Engineer', 'actor_agent_id', 'cf702c67-e5ad-4ce2-a3d4-51fc0c0b3121',
    'objects', v_objs,
    'evidence', pg_catalog.format('%s (unfilled %s), basis %s, governance_audit %s; form: same-transaction (SB-887)', c_file, c_unfilled, c_basis, v_audit),
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-903/partA', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
