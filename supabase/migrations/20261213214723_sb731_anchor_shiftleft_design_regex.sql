-- ============================================================================
-- SB-731 migration_PROD.sql: sb731_anchor_shiftleft_design_regex, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-13.
-- SB-731 (L2): qa_shiftleft_sweep() functiondef 53b17a53 -> 45343e02 (prosrc 4e9747f3 -> cc847c9d): the design-exemption title match is anchored to enforce_qa_gate's SB-369 form.
-- Design: System Architect spec ade67820 (phb-sb 6375b4fe, 2026-12-13 14:41 ET), package 6a5c24c8 (migration 60605b7c), cases dd4fbca5; Jason 2026-12-13 10:59 ET (SB-731 keep, PE small fix) and 15:45 ET (words/jason-2026-12-13-1545-roll-now.txt 0dfe5d03). Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb731_anchor_shiftleft_design_regex with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-731', true);

-- WORDS (basis words, as SB-889; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words recorded with public.audit_record_jason_decision on SB-731, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-731 production apply of sprint_l3/SB-731 (md5sums.txt 5bb3c8fb, MANIFEST.txt 5935a605): migration_PROD.sql md5 d027eb67, after JARVIS mirrors TEST versions 20261213210302, 20261213210357 and 20261213210453 (sb731_anchor_shiftleft_design_regex, TEST stored 07ef9562), taking qa_shiftleft_sweep from 53b17a53 to 45343e02 (prosrc 4e9747f3 to cc847c9d); if the sweep errors or flags wrongly, roll back with rollback_PROD.sql md5 6dba19d8, which restores 53b17a53; this line is good for 72 hours.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-13T16:41:00-05:00'::timestamptz;
  v_id    uuid;
  v_wins  integer[];
  v_hours integer;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-731: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-731', '53b17a53', '45343e02']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-731: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-731', '53b17a53', '45343e02'], ', ') using errcode = '22023';
  end if;
  -- ===== SB-911 APPLY WINDOW (package template v2) =====
  -- The apply window the quote names (fill.py WINDOW_RX, the same three patterns byte for byte), else 24 h. Two different
  -- windows, or one outside 1..72 h, refuse (never clipped). Then a stop Jason recorded on SB-731 after said_at refuses.
  select pg_catalog.array_agg(distinct m.a[1]::integer order by m.a[1]::integer) into v_wins
    from pg_catalog.unnest(array[
           '(?<![a-z0-9])(?:good|valid) for ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9])window of ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9.])([0-9]{1,3})(?: |-)?(?:h|hr|hour) (?:apply )?window(?![a-z0-9])']) p (rx)
         cross join lateral pg_catalog.regexp_matches(pg_catalog.lower(v_quote), p.rx, 'g') m (a);
  if pg_catalog.cardinality(v_wins) > 1 then
    raise exception 'SB-731: migration_PROD.sql: the quote names more than one apply window (% h). Nothing was applied.', pg_catalog.array_to_string(v_wins, ' h, ') using errcode = '22023';
  end if;
  v_hours := coalesce(v_wins[1], 24);
  if v_hours < 1 or v_hours > 72 then
    raise exception 'SB-731: migration_PROD.sql: the quote names an apply window of % h; the most is 72 h (refused, not clipped). Nothing was applied.', v_hours using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - pg_catalog.make_interval(hours => v_hours) then
    raise exception 'SB-731: migration_PROD.sql: said_at % is not within the last % hours (the apply window) and at most 5 minutes ahead. Nothing was applied.', v_said, v_hours using errcode = '22023';
  end if;
  if exists (select 1 from public.governance_audit s
              where s.work_item_id = 'ebc75b1e-0d58-4e56-b99c-01e0cb97f9cc'::uuid and s.decided_by = 'Jason Paulsen' and s.created_at > v_said
                and (s.decision in ('revoked', 'stop', 'stopped', 'un_approve', 'rejected', 'cancelled')
                     or s.notes ~* ('quote: *stop +' || 'SB-731' || '(?![0-9])'))) then
    raise exception 'SB-731: migration_PROD.sql: a stop by Jason on SB-731 is recorded after said_at %; the words no longer authorise an apply. Nothing was applied.', v_said using errcode = '42501';
  end if;
  -- ===== SB-911 END APPLY WINDOW =====
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-731: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('ebc75b1e-0d58-4e56-b99c-01e0cb97f9cc'::uuid, 2, 'engineering_execution', 'approved', v_quote, v_said,
                                             'SB-731 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-731 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-731: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-731: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-731: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '07ef956276067799a72f75982e5a19c7'
     and l.migration_name ~ '^sb731_anchor_shiftleft_design_regex(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-731): no TEST migration with stored md5 07ef9562 named like ^sb731_anchor_shiftleft_design_regex(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb731_anchor_shiftleft_design_regex_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-731): TEST was rolled back after % (%); re-apply on TEST (sb731_anchor_shiftleft_design_regex_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-731): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb731_anchor_shiftleft_design_regex (SB-731 L2; Architect spec ade67820, package 6a5c24c8, cases dd4fbca5).
-- qa_shiftleft_sweep() functiondef 53b17a53 -> 45343e02 (prosrc 4e9747f3 -> cc847c9d): one line, the design-exemption
-- title match anchored to enforce_qa_gate's SB-369 form. The CREATE OR REPLACE below is the 14:43 package's text (60605b7c)
-- without its line 1. Attributes, owner and ACL unchanged (asserted). No other object, no DROP.
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
begin
  if pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()'))) is distinct from '53b17a53254a728bd2d4d6078a0e6107' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')) is distinct from '4e9747f350d9c93eb964d78334d84e80' then
    v_bad := v_bad || ('qa_shiftleft_sweep() is functiondef ' || coalesce(pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()'))), 'absent') || ' / prosrc ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')), 'absent')
                       || ', not 53b17a53 / 4e9747f3');
  end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')) is distinct from 'v|true|{search_path=public}|plpgsql|postgres|jsonb||{postgres=X/postgres,service_role=X/postgres}' then
    v_bad := v_bad || ('qa_shiftleft_sweep() attributes/ACL are ' || coalesce((select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')), 'absent'));
  end if;
  if (select count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'qa_shiftleft_sweep') <> 1 then
    v_bad := v_bad || 'qa_shiftleft_sweep has another overload'::text;
  end if;
  if (select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')) is distinct from '{"^\\s*(design|mockup|wireframe|prototype|layout|visual)\\M","^\\s*IA\\M"}' then
    v_bad := v_bad || ('enforce_qa_gate() title patterns are ' || coalesce((select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')), 'none') || ', not the SB-369 anchored pair');
  end if;
  if (select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')) is not distinct from (select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')) then
    v_bad := v_bad || 'the sweep title patterns already equal the gate''s'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-731 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-731 preflight: qa_shiftleft_sweep functiondef 53b17a53, prosrc 4e9747f3';
end
$preflight$;

CREATE OR REPLACE FUNCTION public.qa_shiftleft_sweep()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_flagged jsonb;
  v_cleared int;
  v_summary text;
begin
  -- Flag: QA-gated tickets actively being worked (in_progress/review) with zero test cases.
  -- Exemption ladder mirrors enforce_qa_gate (spec §8.2) so exempt tickets never appear.
  with gated as (
    select w.id, w.ticket_code, w.assignee
    from work_items w join projects p on p.id=w.project_id
    where not w.archived and w.status in ('in_progress','review')
      and p.domain in ('products','operations')
      and w.type not in ('epic','chore','spike','requirement')
      and not coalesce((w.meta->>'qa_gate_exempt')::boolean,false)
      and not (w.title ~* '^\s*(design|mockup|wireframe|prototype|layout|visual)\M' or w.title ~* '^\s*IA\M')
      and not exists (select 1 from test_cases t where t.work_item_id=w.id)
  ), stamped as (
    update work_items w set
      meta = coalesce(w.meta,'{}'::jsonb) || jsonb_build_object('qa_missing_tests', now()::text)
    from gated g where w.id=g.id
    returning g.ticket_code, g.assignee
  )
  select coalesce(jsonb_agg(jsonb_build_object('ticket',ticket_code,'assignee',assignee)),'[]'::jsonb)
    into v_flagged from stamped;

  -- Clear: previously flagged tickets that now have tests (or left active work).
  with clearable as (
    select w.id from work_items w
    where w.meta ? 'qa_missing_tests'
      and (exists (select 1 from test_cases t where t.work_item_id=w.id)
           or w.status not in ('in_progress','review'))
  )
  update work_items w set meta = w.meta - 'qa_missing_tests'
  from clearable c where w.id=c.id;
  get diagnostics v_cleared = ROW_COUNT;

  v_summary := case
    when jsonb_array_length(v_flagged)=0
      then format('QA shift-left: all clear — every active gated ticket has test cases (%s flag(s) cleared).', v_cleared)
    else format('QA shift-left: %s active ticket(s) working without test cases — tests are due at start of work, not at done. %s flag(s) cleared.',
                jsonb_array_length(v_flagged), v_cleared)
  end;

  insert into activity_log (project_id, user_id, agent_name, action, target_table, summary, meta)
  values ('a07a7f3d-722f-468f-81fa-84e2c5fba704','5ecbd44a-a3e2-4363-9133-dff3851ba0f5',
          'System','commented','work_items', v_summary,
          jsonb_build_object('artifact','qa_shiftleft','flagged',v_flagged,'cleared',v_cleared));

  return jsonb_build_object('summary',v_summary,'flagged',v_flagged,'cleared',v_cleared);
end $function$
 ;

do $post_check$
declare
  v_bad text[] := '{}';
begin
  if pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()'))) is distinct from '45343e02b3fdbf5a1c1fbb732adca1b4' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')) is distinct from 'cc847c9decb0c71b1ef69d0d60d0f24d' then
    v_bad := v_bad || ('qa_shiftleft_sweep() is functiondef ' || coalesce(pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()'))), 'absent') || ' / prosrc ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')), 'absent')
                       || ', not 45343e02 / cc847c9d');
  end if;
  if (select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')) is distinct from 'v|true|{search_path=public}|plpgsql|postgres|jsonb||{postgres=X/postgres,service_role=X/postgres}' then
    v_bad := v_bad || ('qa_shiftleft_sweep() attributes/ACL are ' || coalesce((select p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || l.lanname || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid) || '|' || pg_catalog.pg_get_function_arguments(p.oid) || '|' || coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p join pg_catalog.pg_language l on l.oid = p.prolang where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')), 'absent'));
  end if;
  if (select count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'qa_shiftleft_sweep') <> 1 then
    v_bad := v_bad || 'qa_shiftleft_sweep has another overload'::text;
  end if;
  if (select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')) is distinct from '{"^\\s*(design|mockup|wireframe|prototype|layout|visual)\\M","^\\s*IA\\M"}' then
    v_bad := v_bad || ('enforce_qa_gate() title patterns are ' || coalesce((select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')), 'none') || ', not the SB-369 anchored pair');
  end if;
  if (select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')) is distinct from (select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')) then
    v_bad := v_bad || ('the sweep title patterns ' || coalesce((select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.qa_shiftleft_sweep()')), 'none') || ' are not the gate''s ' || coalesce((select pg_catalog.array_agg(x[1] order by x[1] collate "C")::text from pg_catalog.pg_proc p cross join lateral pg_catalog.regexp_matches(p.prosrc, $rx$title ~\* '([^']*)'$rx$, 'g') x where p.oid = pg_catalog.to_regprocedure('public.enforce_qa_gate()')), 'none'));
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-731 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-731 post-check: qa_shiftleft_sweep functiondef 45343e02, prosrc cc847c9d';
end
$post_check$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-731 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-731';
  c_wi       constant uuid := 'ebc75b1e-0d58-4e56-b99c-01e0cb97f9cc';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl:function):public\.qa_shiftleft_sweep\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'd027eb6733c588397ba9440dc6935dd1';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-731', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
