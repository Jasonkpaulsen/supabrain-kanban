-- ============================================================================
-- SB-905 migration_PROD.sql: sb905_attended_apply_review_v2, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-13.
-- SB-905 v2 (L2): new public.attended_apply_to_review(text,text,text) 5a6dfc88 (an attended apply moves its ticket to review in the same transaction; a phb ATTENDED_ONLY park is released) and public.attended_applied_not_in_review(uuid) b871c05f (read-only AC2 check, on_hold included). No existing object changed.
-- Design: SB-905 scope and AC (Jason S7 (b) 2026-12-11 20:20 ET, approved d26a694c); spec in sprint_l3/SB-905/README.md section 1, changed per the System Architect review sprint_l3/SB-905/architect-review-2026-12-13.md 5fd916d1; Jason 2026-12-13 15:45 ET (words/jason-2026-12-13-1545-roll-now.txt 0dfe5d03). Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb905_attended_apply_review_v2 with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-905', true);

-- WORDS (basis words, as SB-889; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words recorded with public.audit_record_jason_decision on SB-905, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-905 production apply of sprint_l3/SB-905 (md5sums.txt 10a012b8, MANIFEST.txt ed58ab81): migration_PROD.sql md5 cd44c650, after JARVIS mirrors TEST versions 20261213213051, 20261213213130 and 20261213213232 (sb905_attended_apply_review_v2, TEST stored 9c8e23cd), taking attended_apply_to_review from absent to 5a6dfc88 and attended_applied_not_in_review from absent to b871c05f; if attended_apply_to_review moves a ticket wrongly or refuses a valid apply, roll back with rollback_PROD.sql md5 10e62e38, which makes it inert (22a25f8f) and keeps the check; this line is good for 72 hours.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-13T16:39:00-05:00'::timestamptz;
  v_id    uuid;
  v_wins  integer[];
  v_hours integer;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-905: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-905', '5a6dfc88', 'b871c05f']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-905: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-905', '5a6dfc88', 'b871c05f'], ', ') using errcode = '22023';
  end if;
  -- ===== SB-911 APPLY WINDOW (package template v2) =====
  -- The apply window the quote names (fill.py WINDOW_RX, the same three patterns byte for byte), else 24 h. Two different
  -- windows, or one outside 1..72 h, refuse (never clipped). Then a stop Jason recorded on SB-905 after said_at refuses.
  select pg_catalog.array_agg(distinct m.a[1]::integer order by m.a[1]::integer) into v_wins
    from pg_catalog.unnest(array[
           '(?<![a-z0-9])(?:good|valid) for ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9])window of ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9.])([0-9]{1,3})(?: |-)?(?:h|hr|hour) (?:apply )?window(?![a-z0-9])']) p (rx)
         cross join lateral pg_catalog.regexp_matches(pg_catalog.lower(v_quote), p.rx, 'g') m (a);
  if pg_catalog.cardinality(v_wins) > 1 then
    raise exception 'SB-905: migration_PROD.sql: the quote names more than one apply window (% h). Nothing was applied.', pg_catalog.array_to_string(v_wins, ' h, ') using errcode = '22023';
  end if;
  v_hours := coalesce(v_wins[1], 24);
  if v_hours < 1 or v_hours > 72 then
    raise exception 'SB-905: migration_PROD.sql: the quote names an apply window of % h; the most is 72 h (refused, not clipped). Nothing was applied.', v_hours using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - pg_catalog.make_interval(hours => v_hours) then
    raise exception 'SB-905: migration_PROD.sql: said_at % is not within the last % hours (the apply window) and at most 5 minutes ahead. Nothing was applied.', v_said, v_hours using errcode = '22023';
  end if;
  if exists (select 1 from public.governance_audit s
              where s.work_item_id = 'e9967dad-8ff5-4983-a83b-81e36a0e49d0'::uuid and s.decided_by = 'Jason Paulsen' and s.created_at > v_said
                and (s.decision in ('revoked', 'stop', 'stopped', 'un_approve', 'rejected', 'cancelled')
                     or s.notes ~* ('quote: *stop +' || 'SB-905' || '(?![0-9])'))) then
    raise exception 'SB-905: migration_PROD.sql: a stop by Jason on SB-905 is recorded after said_at %; the words no longer authorise an apply. Nothing was applied.', v_said using errcode = '42501';
  end if;
  -- ===== SB-911 END APPLY WINDOW =====
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-905: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('e9967dad-8ff5-4983-a83b-81e36a0e49d0'::uuid, 2, 'process_change', 'approved', v_quote, v_said,
                                             'SB-905 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-905 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-905: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-905: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-905: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '9c8e23cdde27f2605be86a5f7d70b821'
     and l.migration_name ~ '^sb905_attended_apply_review_v2(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-905): no TEST migration with stored md5 9c8e23cd named like ^sb905_attended_apply_review_v2(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb905_attended_apply_review_v2_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-905): TEST was rolled back after % (%); re-apply on TEST (sb905_attended_apply_review_v2_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-905): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb905_attended_apply_review_v2 (SB-905 L2 process_change, v2 after the System Architect's review 5fd916d1).
-- Two new functions, no existing object changed, no DROP:
--   public.attended_apply_to_review(text,text,text) prosrc 5a6dfc88: moves the ticket to review (SupaBrain QA) and writes
--     meta.attended_applied_at / attended_migration / attended_package / attended_review_move in the calling transaction;
--     from todo, in_progress, review, or on_hold only as a phb 'phb ATTENDED_ONLY:' park (recorded as from_hold);
--     a refusal raises, so the apply rolls back with it; a full review lane leaves it held by enforce_review_wip_limit.
--   public.attended_applied_not_in_review(uuid) prosrc b871c05f: the read-only AC2 check for the PE daily audit
--     (todo, in_progress or on_hold with attended_applied_at set).
-- Starting state: both absent (production); or (after a rollback) the inert body 22a25f8f and the check b871c05f;
-- or the superseded v1 bodies c1032652/e632cb03 (TEST only).
-- EXECUTE: postgres only ({postgres=X/postgres}, the schema default; the revoke from public, anon and authenticated is asserted).
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
  v_a text := coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_apply_to_review(text,text,text)')), 'absent');
  v_c text := coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_applied_not_in_review(uuid)')), 'absent');
begin
  if not ((v_a = 'absent' and v_c = 'absent') or (v_a = '22a25f8f2e0ca088d34593106c517730' and v_c = 'b871c05fab994712b43a06a9dddbefdf') or (v_a = 'c1032652307b547743b4fa6c789b23a6' and v_c = 'e632cb034f3a0e1f6f50b3dce70fed42')) then
    v_bad := v_bad || ('attended_apply_to_review is ' || v_a || ' and attended_applied_not_in_review is ' || v_c
                       || ', not absent/absent, 22a25f8f/b871c05f (after a rollback) or c1032652/e632cb03 (v1, TEST)');
  end if;
  if (select count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace
        and p.proname in ('attended_apply_to_review', 'attended_applied_not_in_review')) <> (case when v_a = 'absent' then 0 else 2 end) then
    v_bad := v_bad || 'another overload of attended_apply_to_review / attended_applied_not_in_review exists'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-905 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$preflight$;

create or replace function public.attended_apply_to_review(p_ticket text, p_migration_name text, p_package text)
 returns jsonb
 language plpgsql
 volatile
 security invoker
 set search_path to 'public'
as $sb905_apply$
declare
  v_app   text := coalesce(pg_catalog.current_setting('application_name', true), '');
  v_n     integer;
  v_id    uuid;
  v_user  uuid;
  v_from  text;
  v_gate  text;
  v_hold  text;
  v_fhold jsonb;
  v_prior jsonb;
  v_qa    uuid;
  v_meta  jsonb;
  v_mode  text;
  v_row   record;
begin
  -- SB-905: an attended apply moves its ticket to review in the same transaction. Called from the apply's migration
  -- (package template, PROD file), after the shared body. Any refusal raises, so the whole apply rolls back with it.
  if v_app !~ '^attended:' then
    raise exception 'SB-905: attended_apply_to_review runs only inside an attended apply (application_name attended:...), not %. Nothing was changed.',
      coalesce(nullif(v_app, ''), 'none') using errcode = '42501';
  end if;
  if pg_catalog.btrim(coalesce(p_ticket, '')) = '' or pg_catalog.btrim(coalesce(p_migration_name, '')) = ''
     or pg_catalog.btrim(coalesce(p_package, '')) = '' then
    raise exception 'SB-905: the ticket, the migration name and the package are required. Nothing was changed.' using errcode = '22023';
  end if;
  select count(*) into v_n from public.work_items w where w.ticket_code = p_ticket and not w.archived;
  if v_n <> 1 then
    raise exception 'SB-905: % matches % open work items, not 1. Nothing was changed.', p_ticket, v_n using errcode = 'P0002';
  end if;
  select w.id, w.user_id, w.status, w.held_by_gate, w.hold_reason, w.meta -> 'attended_package'
    into v_id, v_user, v_from, v_gate, v_hold, v_prior
    from public.work_items w where w.ticket_code = p_ticket and not w.archived for update;
  if v_from = 'on_hold' then
    -- Architect review 2026-12-13 (5fd916d1): only a phb ATTENDED_ONLY park waits for an attended apply, so the apply releases
    -- it. Every other hold (a person, gate null; phb REPEATED_DROP / STALE_IN_PROGRESS / other; enforce_review_wip_limit) refuses.
    if v_gate is distinct from 'phb' or not pg_catalog.starts_with(coalesce(v_hold, ''), 'phb ATTENDED_ONLY:') then
      raise exception 'SB-905: % is on_hold (gate %, reason %), not a phb ATTENDED_ONLY park, so it is not moved to review and the apply is rolled back with it. Nothing was changed.',
        p_ticket, coalesce(v_gate, 'none'), coalesce(pg_catalog.left(v_hold, 60), 'none') using errcode = '55000';
    end if;
    v_fhold := pg_catalog.jsonb_build_object('gate', v_gate, 'reason', pg_catalog.left(v_hold, 200));
  elsif v_from not in ('todo', 'in_progress', 'review') then
    raise exception 'SB-905: % is %, not todo, in_progress, review or a phb ATTENDED_ONLY on_hold, so it is not moved to review and the apply is rolled back with it. Nothing was changed.',
      p_ticket, v_from using errcode = '55000';
  end if;
  v_meta := pg_catalog.jsonb_build_object(
    'attended_applied_at', pg_catalog.to_char(pg_catalog.now() at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
    'attended_migration', p_migration_name,
    'attended_package', p_package,
    'attended_review_move', pg_catalog.jsonb_strip_nulls(pg_catalog.jsonb_build_object('rule', 'SB-905', 'from_status', v_from,
                                                          'from_hold', v_fhold, 'txid', pg_catalog.txid_current(),
                                                          'app', v_app, 'at', pg_catalog.now())));
  if v_prior is not null and v_prior is distinct from pg_catalog.to_jsonb(p_package) then
    v_meta := v_meta || pg_catalog.jsonb_build_object('attended_package_prior', v_prior);
  end if;
  if v_from = 'review' then
    update public.work_items w set meta = coalesce(w.meta, '{}'::jsonb) || v_meta where w.id = v_id;
  else
    select a.id into v_qa from public.agents a
     where a.name = 'SupaBrain QA' and a.status = 'active'
     order by (a.user_id = v_user) desc nulls last, a.created_at
     limit 1;
    if v_qa is null then
      raise exception 'SB-905: no active SupaBrain QA agent to review %. Nothing was changed.', p_ticket using errcode = 'P0002';
    end if;
    update public.work_items w
       set status = 'review', assignee = 'SupaBrain QA', assigned_agent_id = v_qa, meta = coalesce(w.meta, '{}'::jsonb) || v_meta
     where w.id = v_id;
  end if;
  select w.status, w.assignee, w.held_by_gate, w.review_entered_at into v_row from public.work_items w where w.id = v_id;
  if v_row.status = 'review' then
    v_mode := case when v_from = 'review' then 'already_review' else 'moved' end;
  elsif v_row.status = 'on_hold' and v_row.held_by_gate = 'enforce_review_wip_limit' then
    v_mode := 'review_wip_hold';   -- the review lane is full: the WIP gate holds it and releases it to review (documented fallback)
  else
    raise exception 'SB-905: % ended in status % (gate %), not review. Nothing was changed.', p_ticket, v_row.status,
      coalesce(v_row.held_by_gate, 'none') using errcode = '55000';
  end if;
  raise notice 'SB-905: % % -> % (%), reviewer %', p_ticket, v_from, v_row.status, v_mode, v_row.assignee;
  return pg_catalog.jsonb_build_object('ticket', p_ticket, 'from_status', v_from, 'from_hold', v_fhold, 'status', v_row.status, 'mode', v_mode,
                                       'assignee', v_row.assignee, 'held_by_gate', v_row.held_by_gate,
                                       'review_entered_at', v_row.review_entered_at, 'txid', pg_catalog.txid_current());
end
$sb905_apply$;

create or replace function public.attended_applied_not_in_review(p_user_id uuid default null::uuid)
 returns table(ticket_code text, status text, attended_applied_at text, attended_migration text, reason text)
 language sql
 stable
 security invoker
 set search_path to 'public'
as $sb905_check$
  -- SB-905 AC2 (PE daily audit): open tickets with meta.attended_applied_at set whose status is still todo, in_progress or
  -- on_hold (any gate: applied, then parked or held again; Architect review 2026-12-13, QA G5).
  -- Each row needs a reason (meta.attended_review_note) or a move to review.
  select w.ticket_code, w.status, w.meta ->> 'attended_applied_at', w.meta ->> 'attended_migration',
         nullif(pg_catalog.btrim(coalesce(w.meta ->> 'attended_review_note', '')), '')
    from public.work_items w
   where not w.archived
     and w.status in ('todo', 'in_progress', 'on_hold')
     and coalesce(w.meta ->> 'attended_applied_at', '') <> ''
     and (p_user_id is null or w.user_id = p_user_id)
   order by w.meta ->> 'attended_applied_at' desc, w.ticket_code
$sb905_check$;

revoke all on function public.attended_apply_to_review(text,text,text) from public, anon, authenticated;
revoke all on function public.attended_applied_not_in_review(uuid) from public, anon, authenticated;

do $postcheck$
declare
  v_bad text[] := '{}';
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_apply_to_review(text,text,text)')) is distinct from '5a6dfc88fb34ae354f252f93c3aa9512' then v_bad := v_bad || 'attended_apply_to_review md5'::text; end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_applied_not_in_review(uuid)')) is distinct from 'b871c05fab994712b43a06a9dddbefdf' then v_bad := v_bad || 'attended_applied_not_in_review md5'::text; end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.attended_apply_to_review(text,text,text)')) is distinct from 'v|false|{search_path=public}|plpgsql|postgres|jsonb|p_ticket text, p_migration_name text, p_package text' then
    v_bad := v_bad || ('attended_apply_to_review attributes ' || coalesce((select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.attended_apply_to_review(text,text,text)')), 'absent'));
  end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.attended_applied_not_in_review(uuid)')) is distinct from 's|false|{search_path=public}|sql|postgres|TABLE(ticket_code text, status text, attended_applied_at text, attended_migration text, reason text)|p_user_id uuid DEFAULT NULL::uuid' then
    v_bad := v_bad || ('attended_applied_not_in_review attributes ' || coalesce((select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.attended_applied_not_in_review(uuid)')), 'absent'));
  end if;
  if (select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_apply_to_review(text,text,text)')) is distinct from '{postgres=X/postgres}'
     or pg_catalog.has_function_privilege('anon', 'public.attended_apply_to_review(text,text,text)', 'execute') or pg_catalog.has_function_privilege('authenticated', 'public.attended_apply_to_review(text,text,text)', 'execute') then
    v_bad := v_bad || ('ACL of public.attended_apply_to_review(text,text,text) is ' || coalesce((select p.proacl::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_apply_to_review(text,text,text)')), '<default>') || ', not {postgres=X/postgres}');
  end if;
  if (select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_applied_not_in_review(uuid)')) is distinct from '{postgres=X/postgres}'
     or pg_catalog.has_function_privilege('anon', 'public.attended_applied_not_in_review(uuid)', 'execute') or pg_catalog.has_function_privilege('authenticated', 'public.attended_applied_not_in_review(uuid)', 'execute') then
    v_bad := v_bad || ('ACL of public.attended_applied_not_in_review(uuid) is ' || coalesce((select p.proacl::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_applied_not_in_review(uuid)')), '<default>') || ', not {postgres=X/postgres}');
  end if;
  if (select count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace
        and p.proname in ('attended_apply_to_review', 'attended_applied_not_in_review')) <> 2 then
    v_bad := v_bad || 'another overload of attended_apply_to_review / attended_applied_not_in_review exists'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-905 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-905 build record: attended_apply_to_review %, attended_applied_not_in_review %', '5a6dfc88', 'b871c05f';
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-905 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-905';
  c_wi       constant uuid := 'e9967dad-8ff5-4983-a83b-81e36a0e49d0';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl:function):public\.(attended_apply_to_review|attended_applied_not_in_review)\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'cd44c650f9e7193debbad5d7f1dbfefe';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-905', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
