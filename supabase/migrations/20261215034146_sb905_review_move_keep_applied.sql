-- ============================================================================
-- SB-905 migration_PROD.sql: sb905_review_move_keep_applied, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-14.
-- SB-905 review move (L2): new public.attended_move_to_review(text,text,text) c0b4be17 (QA moves an already-applied ticket to review as attended_apply_to_review does, keeping attended_applied_at and attended_applied_version). No existing object changed.
-- Design: Jason 2026-12-14 16:20 ET (words/jason-2026-12-14-1620-review-move-902.txt 032f410c), after QA review sweep 16:05 ET (SB-901 not movable: attended_apply_to_review overwrites attended_applied_at); spec in sprint_l3/review-move/README.md section 1. Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb905_review_move_keep_applied with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-905', true);

-- WORDS (basis words, as SB-889; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words recorded with public.audit_record_jason_decision on SB-905, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-905 review-move production apply of sprint_l3/review-move (md5sums.txt 61457197, MANIFEST.txt 7030221b): migration_PROD.sql md5 33d09461, after JARVIS mirrors TEST versions 20261214213122, 20261214213315 and 20261214213404 (sb905_review_move_keep_applied_reapply, TEST stored 515ca93c), creating public.attended_move_to_review from absent to c0b4be17 (QA moves an already-applied ticket to review and keeps its attended_applied_at; no anon or authenticated EXECUTE); if it moves a ticket wrongly, roll back with rollback_PROD.sql md5 b03ac963, which makes it inert (70d76e9c); this line is good for 72 hours.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-14T22:36:00-05:00'::timestamptz;
  v_id    uuid;
  v_wins  integer[];
  v_hours integer;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-905: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-905', 'c0b4be17']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-905: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-905', 'c0b4be17'], ', ') using errcode = '22023';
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
     and l.stored_md5 = '515ca93cbe73bf1ee3a6d230c9ed5e71'
     and l.migration_name ~ '^sb905_review_move_keep_applied(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-905): no TEST migration with stored md5 515ca93c named like ^sb905_review_move_keep_applied(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb905_review_move_keep_applied_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-905): TEST was rolled back after % (%); re-apply on TEST (sb905_review_move_keep_applied_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-905): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb905_review_move_keep_applied (SB-905 L2 process_change; Jason 2026-12-14 16:20 ET review move). One new function, no existing object changed, no DROP:
--   public.attended_move_to_review(text,text,text) prosrc c0b4be17: QA (attended:qa:) moves an already-applied ticket to review
--     exactly as attended_apply_to_review does (status review, assignee SupaBrain QA, active QA agent, meta.attended_review_move
--     rule SB-905; phb ATTENDED_ONLY park released; review_wip_hold fallback), but requires meta.attended_applied_at and never
--     changes attended_applied_at / attended_applied_version / attended_migration / attended_package; refuses awaiting_jason.
-- attended_apply_to_review (5a6dfc88) is not touched. Starting state: absent, or (after a rollback) the inert body 70d76e9c.
-- EXECUTE: postgres only ({postgres=X/postgres}, as attended_apply_to_review; the revoke from public, anon and authenticated is asserted).
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
  v_m text := coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_move_to_review(text,text,text)')), 'absent');
begin
  if v_m not in ('absent', '70d76e9c951dec3df05d9578fee3e80c') then
    v_bad := v_bad || ('attended_move_to_review is ' || v_m || ', not absent or the inert body 70d76e9c (after a rollback)');
  end if;
  if (select count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace
        and p.proname = 'attended_move_to_review') <> (case when v_m = 'absent' then 0 else 1 end) then
    v_bad := v_bad || 'another overload of attended_move_to_review exists'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-905 review move preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$preflight$;

create or replace function public.attended_move_to_review(p_ticket text, p_actor text, p_note text)
 returns jsonb
 language plpgsql
 volatile
 security invoker
 set search_path to 'public'
as $rm_move$
declare
  v_app    text := coalesce(pg_catalog.current_setting('application_name', true), '');
  v_n      integer;
  v_id     uuid;
  v_user   uuid;
  v_from   text;
  v_gate   text;
  v_hold   text;
  v_before jsonb;
  v_fhold  jsonb;
  v_actor  uuid;
  v_qa     uuid;
  v_patch  jsonb;
  v_mode   text;
  v_row    record;
begin
  -- SB-905 review move (Jason 2026-12-14 16:20 ET): QA moves an ALREADY-APPLIED ticket to review without a new apply. It moves
  -- the ticket exactly as attended_apply_to_review does, but keeps meta.attended_applied_at, attended_applied_version,
  -- attended_migration and attended_package as they are. Any refusal raises, so nothing is changed.
  if v_app !~ '^attended:qa:' then
    raise exception 'SB-905 review move: attended_move_to_review runs only in an attended QA session (application_name attended:qa:...), not %. Nothing was changed.',
      coalesce(nullif(v_app, ''), 'none') using errcode = '42501';
  end if;
  if pg_catalog.btrim(coalesce(p_ticket, '')) = '' or pg_catalog.btrim(coalesce(p_actor, '')) = ''
     or pg_catalog.btrim(coalesce(p_note, '')) = '' then
    raise exception 'SB-905 review move: the ticket, the actor and the note are required. Nothing was changed.' using errcode = '22023';
  end if;
  select a.id into v_actor from public.agents a where a.name = p_actor and a.status = 'active' order by a.created_at limit 1;
  if v_actor is null then
    raise exception 'SB-905 review move: the actor % is not an active agent. Nothing was changed.', p_actor using errcode = '22023';
  end if;
  select count(*) into v_n from public.work_items w where w.ticket_code = p_ticket and not w.archived;
  if v_n <> 1 then
    raise exception 'SB-905 review move: % matches % open work items, not 1. Nothing was changed.', p_ticket, v_n using errcode = 'P0002';
  end if;
  select w.id, w.user_id, w.status, w.held_by_gate, w.hold_reason, coalesce(w.meta, '{}'::jsonb)
    into v_id, v_user, v_from, v_gate, v_hold, v_before
    from public.work_items w where w.ticket_code = p_ticket and not w.archived for update;
  if v_from = 'awaiting_jason' then
    raise exception 'SB-905 review move: % is awaiting_jason (GOV-001: a For Jason card leaves only through phb_return_from_jason or a Jason decision). Nothing was changed.',
      p_ticket using errcode = '55000';
  end if;
  if pg_catalog.btrim(coalesce(v_before ->> 'attended_applied_at', '')) = '' then
    raise exception 'SB-905 review move: % has no meta.attended_applied_at, so it was not applied; the normal apply path (attended_apply_to_review in the package) is the right one. Nothing was changed.',
      p_ticket using errcode = '55000';
  end if;
  if v_from = 'on_hold' then
    -- as attended_apply_to_review (Architect review 5fd916d1): only a phb ATTENDED_ONLY park is released; every other hold refuses.
    if v_gate is distinct from 'phb' or not pg_catalog.starts_with(coalesce(v_hold, ''), 'phb ATTENDED_ONLY:') then
      raise exception 'SB-905 review move: % is on_hold (gate %, reason %), not a phb ATTENDED_ONLY park, so it is not moved to review. Nothing was changed.',
        p_ticket, coalesce(v_gate, 'none'), coalesce(pg_catalog.left(v_hold, 60), 'none') using errcode = '55000';
    end if;
    v_fhold := pg_catalog.jsonb_build_object('gate', v_gate, 'reason', pg_catalog.left(v_hold, 200));
  elsif v_from not in ('todo', 'in_progress', 'review') then
    raise exception 'SB-905 review move: % is %, not todo, in_progress, review or a phb ATTENDED_ONLY on_hold, so it is not moved to review. Nothing was changed.',
      p_ticket, v_from using errcode = '55000';
  end if;
  if v_from = 'review' then
    raise notice 'SB-905 review move: % is already in review; nothing written', p_ticket;
    return pg_catalog.jsonb_build_object('ticket', p_ticket, 'from_status', v_from, 'status', v_from, 'mode', 'already_review',
                                         'attended_applied_at', v_before ->> 'attended_applied_at', 'txid', pg_catalog.txid_current());
  end if;
  v_patch := pg_catalog.jsonb_build_object('attended_review_move', pg_catalog.jsonb_strip_nulls(pg_catalog.jsonb_build_object(
               'rule', 'SB-905', 'via', 'attended_move_to_review', 'from_status', v_from, 'from_hold', v_fhold,
               'kept_applied_at', v_before ->> 'attended_applied_at', 'actor', p_actor, 'actor_agent_id', v_actor,
               'note', pg_catalog.left(p_note, 500), 'txid', pg_catalog.txid_current(), 'app', v_app, 'at', pg_catalog.now())));
  if v_before ? 'attended_review_move' then
    v_patch := v_patch || pg_catalog.jsonb_build_object('attended_review_move_prior', v_before -> 'attended_review_move');
  end if;
  select a.id into v_qa from public.agents a
   where a.name = 'SupaBrain QA' and a.status = 'active'
   order by (a.user_id = v_user) desc nulls last, a.created_at
   limit 1;
  if v_qa is null then
    raise exception 'SB-905 review move: no active SupaBrain QA agent to review %. Nothing was changed.', p_ticket using errcode = 'P0002';
  end if;
  update public.work_items w
     set status = 'review', assignee = 'SupaBrain QA', assigned_agent_id = v_qa, meta = coalesce(w.meta, '{}'::jsonb) || v_patch
   where w.id = v_id;
  select w.status, w.assignee, w.held_by_gate, w.review_entered_at, coalesce(w.meta, '{}'::jsonb) as meta into v_row
    from public.work_items w where w.id = v_id;
  if (v_row.meta -> 'attended_applied_at') is distinct from (v_before -> 'attended_applied_at')
     or (v_row.meta -> 'attended_applied_version') is distinct from (v_before -> 'attended_applied_version')
     or (v_row.meta -> 'attended_migration') is distinct from (v_before -> 'attended_migration')
     or (v_row.meta -> 'attended_package') is distinct from (v_before -> 'attended_package') then
    raise exception 'SB-905 review move: % apply record changed in the move (attended_applied_at % -> %). Nothing was changed.', p_ticket,
      coalesce(v_before ->> 'attended_applied_at', 'none'), coalesce(v_row.meta ->> 'attended_applied_at', 'none') using errcode = '55000';
  end if;
  if v_row.status = 'review' then
    v_mode := 'moved';
  elsif v_row.status = 'on_hold' and v_row.held_by_gate = 'enforce_review_wip_limit' then
    v_mode := 'review_wip_hold';   -- the review lane is full: the WIP gate holds it and releases it to review (as attended_apply_to_review)
  else
    raise exception 'SB-905 review move: % ended in status % (gate %), not review. Nothing was changed.', p_ticket, v_row.status,
      coalesce(v_row.held_by_gate, 'none') using errcode = '55000';
  end if;
  raise notice 'SB-905 review move: % % -> % (%), reviewer %, attended_applied_at kept %', p_ticket, v_from, v_row.status, v_mode,
    v_row.assignee, v_before ->> 'attended_applied_at';
  return pg_catalog.jsonb_build_object('ticket', p_ticket, 'from_status', v_from, 'from_hold', v_fhold, 'status', v_row.status, 'mode', v_mode,
                                       'assignee', v_row.assignee, 'held_by_gate', v_row.held_by_gate,
                                       'review_entered_at', v_row.review_entered_at,
                                       'attended_applied_at', v_row.meta ->> 'attended_applied_at', 'txid', pg_catalog.txid_current());
end
$rm_move$;

revoke all on function public.attended_move_to_review(text,text,text) from public, anon, authenticated;

do $postcheck$
declare
  v_bad text[] := '{}';
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_move_to_review(text,text,text)')) is distinct from 'c0b4be172112997f864ffbeac2f794f2' then v_bad := v_bad || 'attended_move_to_review md5'::text; end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.attended_move_to_review(text,text,text)')) is distinct from 'v|false|{search_path=public}|plpgsql|postgres|jsonb|p_ticket text, p_actor text, p_note text' then
    v_bad := v_bad || ('attended_move_to_review attributes ' || coalesce((select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.attended_move_to_review(text,text,text)')), 'absent'));
  end if;
  if (select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_move_to_review(text,text,text)')) is distinct from '{postgres=X/postgres}'
     or pg_catalog.has_function_privilege('anon', 'public.attended_move_to_review(text,text,text)', 'execute') or pg_catalog.has_function_privilege('authenticated', 'public.attended_move_to_review(text,text,text)', 'execute') then
    v_bad := v_bad || ('ACL of public.attended_move_to_review(text,text,text) is ' || coalesce((select p.proacl::text from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.attended_move_to_review(text,text,text)')), '<default>') || ', not {postgres=X/postgres}');
  end if;
  if (select count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace
        and p.proname = 'attended_move_to_review') <> 1 then
    v_bad := v_bad || 'another overload of attended_move_to_review exists'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-905 review move post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-905 review move build record: attended_move_to_review %', 'c0b4be17';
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
  c_objre    constant text := '^(function|function_attr|acl:function):public\.attended_move_to_review\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := '33d09461d0eb1f915788dc8d3ed9e8ba';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/review-move', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
