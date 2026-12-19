-- ============================================================================
-- SB-694 migration_PROD.sql: sb694_wip_gates_definer, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-14.
-- SB-694 lineage, wip gates definer: enforce_wip_limit, enforce_review_wip_limit and release_gate_holds_on_exit become SECURITY DEFINER with search_path pg_catalog, public, pg_temp. No body change, no grant, no row change.
-- Design: Jason 2026-12-14 22:39 ET (words/jason-2026-12-14-2239-11a.txt 87eeebd3) after QA 5ec41c99 A2/A3 on the superseded wip-capacity-grant; scope SCOPE.md; spec in work/build_wip_gates_definer.py docstring. Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb694_wip_gates_definer with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-694', true);

-- ARM (basis arm; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words on SB-694 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('2b123662-7f40-4b15-bed9-06763567a475'::uuid,
  nullif($w$I approve SB-694 wip gates on production from sprint_l3/wip-gates-definer (md5sums.txt df2b8b1d, MANIFEST.txt b5afc265): migration_PROD.sql 84c9fc58, after JARVIS mirrors TEST versions 20261215035230, 20261215035508 and 20261215035703, makes enforce_wip_limit (definition 4c9c2c60 to 908bd7c0), enforce_review_wip_limit (8dad1331 to 03ec07ea) and release_gate_holds_on_exit (124e025b to 67389039) SECURITY DEFINER with search_path pg_catalog, public, pg_temp, with no body change and no new grants, so my moves, an editor's moves and held-ticket release are checked with owner rights, and the daily exposure audit will then list the two gates as anon-executable definer functions; if it goes wrong, roll back with rollback_PROD.sql aa29f2a9, which restores SECURITY INVOKER and search_path public; this line is good for 72 hours.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-15T11:09:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text; v_wins integer[]; v_hours integer;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-694: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from '2b123662-7f40-4b15-bed9-06763567a475'::uuid then
    raise exception 'SB-694: migration_PROD.sql: the override is not armed on SB-694. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-694: migration_PROD.sql: SB-694 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-694', 'enforce_wip_limit', 'enforce_review_wip_limit', 'release_gate_holds_on_exit']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-694: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-694', 'enforce_wip_limit', 'enforce_review_wip_limit', 'release_gate_holds_on_exit'], ', ') using errcode = '22023';
  end if;
  -- ===== SB-911 APPLY WINDOW (package template v2) =====
  -- The apply window the quote names (fill.py WINDOW_RX, the same three patterns byte for byte), else 24 h. Two different
  -- windows, or one outside 1..72 h, refuse (never clipped). Then a stop Jason recorded on SB-694 after said_at refuses.
  select pg_catalog.array_agg(distinct m.a[1]::integer order by m.a[1]::integer) into v_wins
    from pg_catalog.unnest(array[
           '(?<![a-z0-9])(?:good|valid) for ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9])window of ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9.])([0-9]{1,3})(?: |-)?(?:h|hr|hour) (?:apply )?window(?![a-z0-9])']) p (rx)
         cross join lateral pg_catalog.regexp_matches(pg_catalog.lower(v_quote), p.rx, 'g') m (a);
  if pg_catalog.cardinality(v_wins) > 1 then
    raise exception 'SB-694: migration_PROD.sql: the quote names more than one apply window (% h). Nothing was applied.', pg_catalog.array_to_string(v_wins, ' h, ') using errcode = '22023';
  end if;
  v_hours := coalesce(v_wins[1], 24);
  if v_hours < 1 or v_hours > 72 then
    raise exception 'SB-694: migration_PROD.sql: the quote names an apply window of % h; the most is 72 h (refused, not clipped). Nothing was applied.', v_hours using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - pg_catalog.make_interval(hours => v_hours) then
    raise exception 'SB-694: migration_PROD.sql: said_at % is not within the last % hours (the apply window) and at most 5 minutes ahead. Nothing was applied.', v_said, v_hours using errcode = '22023';
  end if;
  if exists (select 1 from public.governance_audit s
              where s.work_item_id = '2b123662-7f40-4b15-bed9-06763567a475'::uuid and s.decided_by = 'Jason Paulsen' and s.created_at > v_said
                and (s.decision in ('revoked', 'stop', 'stopped', 'un_approve', 'rejected', 'cancelled')
                     or s.notes ~* ('quote: *stop +' || 'SB-694' || '(?![0-9])'))) then
    raise exception 'SB-694: migration_PROD.sql: a stop by Jason on SB-694 is recorded after said_at %; the words no longer authorise an apply. Nothing was applied.', v_said using errcode = '42501';
  end if;
  -- ===== SB-911 END APPLY WINDOW =====
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = '2b123662-7f40-4b15-bed9-06763567a475'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-694: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-694: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-694: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-694: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '291fb885195f9713f43b59e64779b40e'
     and l.migration_name ~ '^sb694_wip_gates_definer(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-694): no TEST migration with stored md5 291fb885 named like ^sb694_wip_gates_definer(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb694_wip_gates_definer_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-694): TEST was rolled back after % (%); re-apply on TEST (sb694_wip_gates_definer_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-694): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb694_wip_gates_definer (SB-694 lineage; Jason 2026-12-14 22:39 ET): the two WIP gates and the release trigger on work_items run as
-- SECURITY DEFINER (owner postgres) with search_path pinned to pg_catalog, public, pg_temp, so every move is checked with owner rights:
-- capacity and load are the same for every caller, and the release after a slot is freed runs wip_release as owner.
-- No body change (prosrc md5s unchanged), no GRANT or REVOKE, EXECUTE grants unchanged, no row change.
-- pg_catalog first and public second resolve every unqualified name exactly as today; pg_temp last keeps a session's
-- temporary objects out of name resolution.
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
  v_f   record;
begin
  select p.prosecdef, p.proconfig, pg_catalog.pg_get_userbyid(p.proowner) as own, pg_catalog.md5(p.prosrc) as src,
         pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def into v_f
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_wip_limit()');
  if not found then
    v_bad := v_bad || 'public.enforce_wip_limit() is absent'::text;
  elsif v_f.src is distinct from '554eda35d368c693b2f77a0e08844919' or v_f.prosecdef is distinct from false or v_f.proconfig is distinct from array['search_path=public']::text[]
        or v_f.own is distinct from 'postgres' or v_f.def is distinct from '4c9c2c60887b8636d2d2dba33f4a90cc' then
    v_bad := v_bad || ('public.enforce_wip_limit() is not the before state (prosrc ' || v_f.src || ', definer ' || v_f.prosecdef || ', config '
                       || coalesce(pg_catalog.array_to_string(v_f.proconfig, ';'), 'none') || ', owner ' || v_f.own || ', definition ' || v_f.def
                       || '; expected 554eda35 / false / search_path=public / postgres / 4c9c2c60)');
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and t.tgname = 'trg_enforce_wip_limit'
                  and t.tgfoid = pg_catalog.to_regprocedure('public.enforce_wip_limit()') and t.tgenabled = 'O') then
    v_bad := v_bad || 'trigger trg_enforce_wip_limit on work_items is not present and enabled for public.enforce_wip_limit()'::text;
  end if;
  select p.prosecdef, p.proconfig, pg_catalog.pg_get_userbyid(p.proowner) as own, pg_catalog.md5(p.prosrc) as src,
         pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def into v_f
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_review_wip_limit()');
  if not found then
    v_bad := v_bad || 'public.enforce_review_wip_limit() is absent'::text;
  elsif v_f.src is distinct from '1bfc22b04574dc0f730d971db3dd67d4' or v_f.prosecdef is distinct from false or v_f.proconfig is distinct from array['search_path=public']::text[]
        or v_f.own is distinct from 'postgres' or v_f.def is distinct from '8dad1331807d04f1f96117bd84ac5d4b' then
    v_bad := v_bad || ('public.enforce_review_wip_limit() is not the before state (prosrc ' || v_f.src || ', definer ' || v_f.prosecdef || ', config '
                       || coalesce(pg_catalog.array_to_string(v_f.proconfig, ';'), 'none') || ', owner ' || v_f.own || ', definition ' || v_f.def
                       || '; expected 1bfc22b0 / false / search_path=public / postgres / 8dad1331)');
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and t.tgname = 'trg_zy_review_wip_limit'
                  and t.tgfoid = pg_catalog.to_regprocedure('public.enforce_review_wip_limit()') and t.tgenabled = 'O') then
    v_bad := v_bad || 'trigger trg_zy_review_wip_limit on work_items is not present and enabled for public.enforce_review_wip_limit()'::text;
  end if;
  select p.prosecdef, p.proconfig, pg_catalog.pg_get_userbyid(p.proowner) as own, pg_catalog.md5(p.prosrc) as src,
         pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def into v_f
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.release_gate_holds_on_exit()');
  if not found then
    v_bad := v_bad || 'public.release_gate_holds_on_exit() is absent'::text;
  elsif v_f.src is distinct from '536074061cbd19e0f8f6b7b7876509cf' or v_f.prosecdef is distinct from false or v_f.proconfig is distinct from array['search_path=public']::text[]
        or v_f.own is distinct from 'postgres' or v_f.def is distinct from '124e025bff8f0865a57c3b6e852ab657' then
    v_bad := v_bad || ('public.release_gate_holds_on_exit() is not the before state (prosrc ' || v_f.src || ', definer ' || v_f.prosecdef || ', config '
                       || coalesce(pg_catalog.array_to_string(v_f.proconfig, ';'), 'none') || ', owner ' || v_f.own || ', definition ' || v_f.def
                       || '; expected 53607406 / false / search_path=public / postgres / 124e025b)');
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and t.tgname = 'trg_zz_release_gate_holds'
                  and t.tgfoid = pg_catalog.to_regprocedure('public.release_gate_holds_on_exit()') and t.tgenabled = 'O') then
    v_bad := v_bad || 'trigger trg_zz_release_gate_holds on work_items is not present and enabled for public.release_gate_holds_on_exit()'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'c94e429105502a2719266a6e37823acd' then
    v_bad := v_bad || 'pe_governance_drift_checks (G1 holder) is not c94e4291'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-694 wip gates definer preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('wipdef.acl_pre', (select pg_catalog.jsonb_object_agg(p.proname, coalesce(p.proacl::text, '<default>')) from pg_catalog.pg_proc p where p.oid = any (array['public.enforce_wip_limit()'::pg_catalog.regprocedure, 'public.enforce_review_wip_limit()'::pg_catalog.regprocedure, 'public.release_gate_holds_on_exit()'::pg_catalog.regprocedure]::oid[]))::text, true);
  perform pg_catalog.set_config('wipdef.trg_pre', (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || '|' || t.tgenabled::text || '|' || pg_catalog.pg_get_triggerdef(t.oid), E'\n' order by t.tgname))
       from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal), true);
  perform pg_catalog.set_config('wipdef.anon_secdef_pre', (select coalesce(pg_catalog.jsonb_agg(s.x order by s.x), '[]'::jsonb) from (select f.proname::text || '(' || pg_catalog.pg_get_function_identity_arguments(f.oid) || ')' as x
       from pg_catalog.pg_proc f where f.pronamespace = 'public'::pg_catalog.regnamespace and f.prosecdef
        and pg_catalog.has_function_privilege('anon', f.oid, 'EXECUTE')) s)::text, true);
  perform pg_catalog.set_config('wipdef.g1_pre', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.subject || '|' || d.is_violation::text || '|' || d.severity || '|' || d.detail, E'\n' order by d.subject, d.detail), ''))
       from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject <> 'all'), true);
end
$preflight$;

alter function public.enforce_wip_limit() security definer set search_path = pg_catalog, public, pg_temp;
alter function public.enforce_review_wip_limit() security definer set search_path = pg_catalog, public, pg_temp;
alter function public.release_gate_holds_on_exit() security definer set search_path = pg_catalog, public, pg_temp;

do $postcheck$
declare
  v_bad  text[] := '{}';
  v_f    record;
  v_anon jsonb;
begin
  select p.prosecdef, p.proconfig, pg_catalog.pg_get_userbyid(p.proowner) as own, pg_catalog.md5(p.prosrc) as src,
         pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def into v_f
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_wip_limit()');
  if not found then
    v_bad := v_bad || 'public.enforce_wip_limit() is absent'::text;
  elsif v_f.src is distinct from '554eda35d368c693b2f77a0e08844919' or v_f.prosecdef is distinct from true or v_f.proconfig is distinct from array['search_path=pg_catalog, public, pg_temp']::text[]
        or v_f.own is distinct from 'postgres' or v_f.def is distinct from '908bd7c00eb383217f78f55cd20f62ed' then
    v_bad := v_bad || ('public.enforce_wip_limit() is not the after state (prosrc ' || v_f.src || ', definer ' || v_f.prosecdef || ', config '
                       || coalesce(pg_catalog.array_to_string(v_f.proconfig, ';'), 'none') || ', owner ' || v_f.own || ', definition ' || v_f.def
                       || '; expected 554eda35 / true / search_path=pg_catalog, public, pg_temp / postgres / 908bd7c0)');
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and t.tgname = 'trg_enforce_wip_limit'
                  and t.tgfoid = pg_catalog.to_regprocedure('public.enforce_wip_limit()') and t.tgenabled = 'O') then
    v_bad := v_bad || 'trigger trg_enforce_wip_limit on work_items is not present and enabled for public.enforce_wip_limit()'::text;
  end if;
  select p.prosecdef, p.proconfig, pg_catalog.pg_get_userbyid(p.proowner) as own, pg_catalog.md5(p.prosrc) as src,
         pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def into v_f
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_review_wip_limit()');
  if not found then
    v_bad := v_bad || 'public.enforce_review_wip_limit() is absent'::text;
  elsif v_f.src is distinct from '1bfc22b04574dc0f730d971db3dd67d4' or v_f.prosecdef is distinct from true or v_f.proconfig is distinct from array['search_path=pg_catalog, public, pg_temp']::text[]
        or v_f.own is distinct from 'postgres' or v_f.def is distinct from '03ec07eaa46039ac25aa48052a18179c' then
    v_bad := v_bad || ('public.enforce_review_wip_limit() is not the after state (prosrc ' || v_f.src || ', definer ' || v_f.prosecdef || ', config '
                       || coalesce(pg_catalog.array_to_string(v_f.proconfig, ';'), 'none') || ', owner ' || v_f.own || ', definition ' || v_f.def
                       || '; expected 1bfc22b0 / true / search_path=pg_catalog, public, pg_temp / postgres / 03ec07ea)');
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and t.tgname = 'trg_zy_review_wip_limit'
                  and t.tgfoid = pg_catalog.to_regprocedure('public.enforce_review_wip_limit()') and t.tgenabled = 'O') then
    v_bad := v_bad || 'trigger trg_zy_review_wip_limit on work_items is not present and enabled for public.enforce_review_wip_limit()'::text;
  end if;
  select p.prosecdef, p.proconfig, pg_catalog.pg_get_userbyid(p.proowner) as own, pg_catalog.md5(p.prosrc) as src,
         pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def into v_f
    from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.release_gate_holds_on_exit()');
  if not found then
    v_bad := v_bad || 'public.release_gate_holds_on_exit() is absent'::text;
  elsif v_f.src is distinct from '536074061cbd19e0f8f6b7b7876509cf' or v_f.prosecdef is distinct from true or v_f.proconfig is distinct from array['search_path=pg_catalog, public, pg_temp']::text[]
        or v_f.own is distinct from 'postgres' or v_f.def is distinct from '6738903906276e7578bb6f6be93a9ecb' then
    v_bad := v_bad || ('public.release_gate_holds_on_exit() is not the after state (prosrc ' || v_f.src || ', definer ' || v_f.prosecdef || ', config '
                       || coalesce(pg_catalog.array_to_string(v_f.proconfig, ';'), 'none') || ', owner ' || v_f.own || ', definition ' || v_f.def
                       || '; expected 53607406 / true / search_path=pg_catalog, public, pg_temp / postgres / 67389039)');
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and t.tgname = 'trg_zz_release_gate_holds'
                  and t.tgfoid = pg_catalog.to_regprocedure('public.release_gate_holds_on_exit()') and t.tgenabled = 'O') then
    v_bad := v_bad || 'trigger trg_zz_release_gate_holds on work_items is not present and enabled for public.release_gate_holds_on_exit()'::text;
  end if;
  if (select pg_catalog.jsonb_object_agg(p.proname, coalesce(p.proacl::text, '<default>')) from pg_catalog.pg_proc p where p.oid = any (array['public.enforce_wip_limit()'::pg_catalog.regprocedure, 'public.enforce_review_wip_limit()'::pg_catalog.regprocedure, 'public.release_gate_holds_on_exit()'::pg_catalog.regprocedure]::oid[]))::text is distinct from pg_catalog.current_setting('wipdef.acl_pre') then
    v_bad := v_bad || ('the ACL of the 3 functions changed: ' || (select pg_catalog.jsonb_object_agg(p.proname, coalesce(p.proacl::text, '<default>')) from pg_catalog.pg_proc p where p.oid = any (array['public.enforce_wip_limit()'::pg_catalog.regprocedure, 'public.enforce_review_wip_limit()'::pg_catalog.regprocedure, 'public.release_gate_holds_on_exit()'::pg_catalog.regprocedure]::oid[]))::text)::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || '|' || t.tgenabled::text || '|' || pg_catalog.pg_get_triggerdef(t.oid), E'\n' order by t.tgname))
       from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) is distinct from pg_catalog.current_setting('wipdef.trg_pre') then
    v_bad := v_bad || 'a work_items trigger definition or enabled state changed'::text;
  end if;
  v_anon := (select coalesce(pg_catalog.jsonb_agg(s.x order by s.x), '[]'::jsonb) from (select f.proname::text || '(' || pg_catalog.pg_get_function_identity_arguments(f.oid) || ')' as x
       from pg_catalog.pg_proc f where f.pronamespace = 'public'::pg_catalog.regnamespace and f.prosecdef
        and pg_catalog.has_function_privilege('anon', f.oid, 'EXECUTE')) s);
  if v_anon is distinct from ((select pg_catalog.jsonb_agg(x order by x) from (select pg_catalog.jsonb_array_elements_text(pg_catalog.current_setting('wipdef.anon_secdef_pre')::jsonb) x union select pg_catalog.unnest(array['enforce_review_wip_limit()', 'enforce_wip_limit()']::text[])) s)) then
    v_bad := v_bad || ('anon-executable SECURITY DEFINER set is ' || v_anon::text || ', expected ' || ((select pg_catalog.jsonb_agg(x order by x) from (select pg_catalog.jsonb_array_elements_text(pg_catalog.current_setting('wipdef.anon_secdef_pre')::jsonb) x union select pg_catalog.unnest(array['enforce_review_wip_limit()', 'enforce_wip_limit()']::text[])) s))::text);
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.subject || '|' || d.is_violation::text || '|' || d.severity || '|' || d.detail, E'\n' order by d.subject, d.detail), ''))
       from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject <> 'all') is distinct from pg_catalog.current_setting('wipdef.g1_pre') then
    v_bad := v_bad || 'G1 rows changed'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-694 wip gates definer post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-694 wip gates definer record: 3 functions SECURITY DEFINER, search_path pg_catalog, public, pg_temp, bodies and grants unchanged; definitions %', (select pg_catalog.string_agg(p.proname || ' ' || pg_catalog.left(pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)), 8), ', ' order by p.proname) from pg_catalog.pg_proc p where p.oid = any (array['public.enforce_wip_limit()'::pg_catalog.regprocedure, 'public.enforce_review_wip_limit()'::pg_catalog.regprocedure, 'public.release_gate_holds_on_exit()'::pg_catalog.regprocedure]::oid[]));
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-694 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-694';
  c_wi       constant uuid := '2b123662-7f40-4b15-bed9-06763567a475';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^function_attr:public\.(enforce_wip_limit|enforce_review_wip_limit|release_gate_holds_on_exit)\(\)$';
  c_objempty constant boolean := false;
  c_unfilled constant text := '84c9fc5837cb576b170c419906338fea';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/wip-gates-definer', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
