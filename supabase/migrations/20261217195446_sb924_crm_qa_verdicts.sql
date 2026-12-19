-- ============================================================================
-- SB-924 migration_PROD.sql: sb924_crm_qa_verdicts, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-16.
-- SB-924: new public.crm_steward_record_verdict_qa(uuid,text,text) absent -> e8af0fc4 (SECURITY INVOKER, search_path '', EXECUTE postgres only): SupaBrain QA records CRM steward QA verdicts for the owner; each wrong verdict opens a For-Jason card. crm_steward_record_verdict 614c6865 and every other crm_steward function unchanged.
-- Design: sprint_l3/crm-qa-verdicts/DESIGN.md 80794eae; SB-924 approved by Jason 2026-12-16 20:45 ET (words 6c97e902, governance_audit 108fb043) on his 20:39 ET words (655068e6); J2 accepted 20:50 ET (words 3c6bfc2f); SCOPE.md. Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb924_crm_qa_verdicts with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-924', true);

-- WORDS (basis words, as SB-889; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words recorded with public.audit_record_jason_decision on SB-924, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve sitting 2026-12-17-thu as listed in sprint_l3/SB-913/sitting-2026-12-17/draft-sb924-sb914/SITTING.txt (00b231f3): each package below on its own gates and in this order, a refusal halting only that package and any package after it that depends on it: [1] the release in sprint_l3/crm-qa-verdicts/package (md5sums.txt 518b06ab, MANIFEST.txt e1a751ab): migration_PROD.sql 25812ef2 adds crm_steward_record_verdict_qa (function_src e8af0fc4, function_acl e1c8c734, EXECUTE for postgres only) so SupaBrain QA records the CRM steward QA verdicts and each wrong one comes to me as a For-Jason card, and it moves SB-924 to review; it mirrors TEST versions 20261217020443, 20261217020555 and 20261217020705; if it goes wrong, roll back with rollback_PROD.sql acee305b, which leaves an inert function in its place; [2] SB-914 from sprint_l3/SB-914/env-parity-drift (md5sums.txt 5abfc2ca, MANIFEST.txt 3a29a80b): JARVIS creates the env-parity-drift scheduled task with prompt 35adb955 per create_trigger_args.json c53cc144 (daily 19:37 ET, production and SupaBase TEST connectors only, TEST read-only, writing only its own run telemetry), I detach every other connector in its settings, and once list_triggers shows exactly those two connectors and prompt 35adb955, JARVIS registers it with registry_PROD.sql 54015595, which also moves SB-914 to review; TEST evidence is the read-only drift-list proof TEST-PROOF.md f2e13869; if a run writes anything but its run telemetry or fails twice, roll back with update_trigger_disable_args.json 73250dc3 and disable_PROD.sql 9aa4f0f1; this line is good for 72 hours.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-17T14:30:00-05:00'::timestamptz;
  v_id    uuid;
  v_wins  integer[];
  v_hours integer;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-924: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-924', 'crm_steward_record_verdict_qa']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-924: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-924', 'crm_steward_record_verdict_qa'], ', ') using errcode = '22023';
  end if;
  -- ===== SB-911 APPLY WINDOW (package template v2) =====
  -- The apply window the quote names (fill.py WINDOW_RX, the same three patterns byte for byte), else 24 h. Two different
  -- windows, or one outside 1..72 h, refuse (never clipped). Then a stop Jason recorded on SB-924 after said_at refuses.
  select pg_catalog.array_agg(distinct m.a[1]::integer order by m.a[1]::integer) into v_wins
    from pg_catalog.unnest(array[
           '(?<![a-z0-9])(?:good|valid) for ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9])window of ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9.])([0-9]{1,3})(?: |-)?(?:h|hr|hour) (?:apply )?window(?![a-z0-9])']) p (rx)
         cross join lateral pg_catalog.regexp_matches(pg_catalog.lower(v_quote), p.rx, 'g') m (a);
  if pg_catalog.cardinality(v_wins) > 1 then
    raise exception 'SB-924: migration_PROD.sql: the quote names more than one apply window (% h). Nothing was applied.', pg_catalog.array_to_string(v_wins, ' h, ') using errcode = '22023';
  end if;
  v_hours := coalesce(v_wins[1], 24);
  if v_hours < 1 or v_hours > 72 then
    raise exception 'SB-924: migration_PROD.sql: the quote names an apply window of % h; the most is 72 h (refused, not clipped). Nothing was applied.', v_hours using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - pg_catalog.make_interval(hours => v_hours) then
    raise exception 'SB-924: migration_PROD.sql: said_at % is not within the last % hours (the apply window) and at most 5 minutes ahead. Nothing was applied.', v_said, v_hours using errcode = '22023';
  end if;
  if exists (select 1 from public.governance_audit s
              where s.work_item_id = '2a245ea1-48a7-4a25-ab47-52e6278ae870'::uuid and s.decided_by = 'Jason Paulsen' and s.created_at > v_said
                and (s.decision in ('revoked', 'stop', 'stopped', 'un_approve', 'rejected', 'cancelled')
                     or s.notes ~* ('quote: *stop +' || 'SB-924' || '(?![0-9])'))) then
    raise exception 'SB-924: migration_PROD.sql: a stop by Jason on SB-924 is recorded after said_at %; the words no longer authorise an apply. Nothing was applied.', v_said using errcode = '42501';
  end if;
  -- ===== SB-911 END APPLY WINDOW =====
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-924: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('2a245ea1-48a7-4a25-ab47-52e6278ae870'::uuid, 3, 'security_hardening_internal', 'approved', v_quote, v_said,
                                             'SB-924 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-924 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-924: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-924: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-924: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '16c32eaaa0ddfabe71e284c23b4dfe1b'
     and l.migration_name ~ '^sb924_crm_qa_verdicts(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-924): no TEST migration with stored md5 16c32eaa named like ^sb924_crm_qa_verdicts(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb924_crm_qa_verdicts_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-924): TEST was rolled back after % (%); re-apply on TEST (sb924_crm_qa_verdicts_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-924): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- SB-924 (DESIGN.md 80794eae sections 2, 3, 5): public.crm_steward_record_verdict_qa(uuid,text,text), SECURITY INVOKER,
-- search_path '', EXECUTE for postgres only (no GRANT; REVOKE from public, anon, authenticated, service_role). SupaBrain QA
-- records a CRM steward QA verdict for the owner (actor = the SupaBrain QA agent, never Jason); each wrong verdict opens a
-- For-Jason card (awaiting_jason, L2) in the same transaction. Jason's J2 (20:50 ET, 3c6bfc2f): QA is recognised by the
-- attended:qa:/cloud:qa: session name plus postgres-only EXECUTE, with one activity_log row per call.
-- Pre-assert: the crm_steward functions at their design md5/ACL; the new function absent, or exactly this package's own
-- inert rollback body (33eca1a8, SCOPE F-1). Post-assert: body e8af0fc4, ACL, invoker, search_path, no EXCEPTION clause.
set local lock_timeout = '5s';
do $sb924pre$
declare
  v_bad text[];
begin
  select pg_catalog.array_agg(k.sig || ' is ' || coalesce(pg_catalog.left(pg_catalog.md5(p.prosrc), 8), 'absent') || ' acl ' || coalesce(p.proacl::text, 'null') order by k.sig)
    into v_bad
    from (values
      ('public.crm_steward_record_verdict(uuid,text,text)', '614c68654a54ae4b9b79006b46328b9d'),
      ('public.crm_steward_suspended()', '682c4f9317bc2786ecf9b325d9038aba'),
      ('public.crm_steward_digest(boolean)', '856b6b050ac46ec3aa453b0ce14287fa'),
      ('public.crm_steward_qa_sample(integer)', '2db52bfdf26524e54c5db71795bf9b8c'),
      ('public.crm_steward_run(boolean,integer)', '0036d89bb9bf776719545afc158b0716'),
      ('public.crm_steward_scheduled(text)', '0af7bad08249ad450ea7ded120c3918c'),
      ('public.crm_policy_confirm_person(uuid,text)', '1593b54052da3bca964772bcacd94bfb')) k (sig, want)
    left join pg_catalog.pg_proc p on p.oid = pg_catalog.to_regprocedure(k.sig)
   where p.oid is null or pg_catalog.md5(p.prosrc) is distinct from k.want or p.proacl::text is distinct from '{postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres}';
  if v_bad is not null then
    raise exception 'SB-924 pre-assert: crm_steward functions not at their design md5/ACL: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ') using errcode = '55000';
  end if;
  if (select p.oid from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.crm_steward_record_verdict_qa(uuid,text,text)')) is not null and not exists (select 1 from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.crm_steward_record_verdict_qa(uuid,text,text)')
       and pg_catalog.md5(p.prosrc) = '33eca1a8d292fd3a91a1858ceadb73f5' and p.proacl::text = '{postgres=X/postgres}' and not p.prosecdef) then
    raise exception 'SB-924 pre-assert: public.crm_steward_record_verdict_qa(uuid,text,text) exists and is not this package''s inert rollback body; nothing is replaced. Nothing was applied.' using errcode = '55000';
  end if;
end
$sb924pre$;

create or replace function public.crm_steward_record_verdict_qa(p_decision uuid, p_verdict text, p_reason text)
returns jsonb language plpgsql security invoker set search_path = '' as $fn$
declare
  v_app text := coalesce(pg_catalog.current_setting('application_name', true), '');
  v_d record; v_s record; v_t record;
  v_n int; v_wrong int; v_rate numeric; v_susp_before boolean; v_susp boolean := false;
  v_qa uuid; v_vid uuid; v_card uuid; v_card_code text; v_audit uuid; v_cnt int;
begin
  if v_app !~ '^(attended|cloud):qa:' then
    raise exception 'SB-924: crm_steward_record_verdict_qa runs only in a SupaBrain QA session (application_name attended:qa:... or cloud:qa:...), not %. Nothing was recorded.', coalesce(nullif(v_app, ''), 'none') using errcode = '42501';
  end if;
  if auth.uid() is not null then
    raise exception 'SB-924: the QA path runs without a signed-in user; a signed-in owner uses crm_steward_record_verdict. Nothing was recorded.' using errcode = '42501';
  end if;
  if coalesce(pg_catalog.current_setting('crm.steward_run_id', true), '') <> '' then
    raise exception 'SB-924: not inside a steward run. Nothing was recorded.' using errcode = '42501';
  end if;
  if current_user <> 'postgres' then
    raise exception 'SB-924: runs only as postgres, not %. Nothing was recorded.', current_user using errcode = '42501';
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.crm_steward_record_verdict(uuid,text,text)'::pg_catalog.regprocedure) is distinct from '614c68654a54ae4b9b79006b46328b9d'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.crm_steward_suspended()'::pg_catalog.regprocedure) is distinct from '682c4f9317bc2786ecf9b325d9038aba' then
    raise exception 'SB-924: crm_steward_record_verdict or crm_steward_suspended changed; the QA path copies their rate and suspension logic and must be rebuilt with them. Nothing was recorded.' using errcode = '55000';
  end if;
  if p_verdict is null or p_verdict not in ('correct', 'wrong') then
    raise exception 'SB-924: verdict must be correct or wrong. Nothing was recorded.' using errcode = '22023';
  end if;
  if p_reason is null or p_reason !~ '^[a-z0-9_]{3,64}$' then
    raise exception 'SB-924: a reason code (^[a-z0-9_]{3,64}$) is required. Nothing was recorded.' using errcode = '22023';
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('crm_steward_record_verdict_qa:' || p_decision::text, 0));
  select d.id, d.user_id, d.decision, d.rule, d.entity_type, d.entity_id, d.merge_log_id into v_d
    from public.crm_steward_decisions d where d.id = p_decision;
  if v_d.id is null then
    raise exception 'SB-924: decision % not found. Nothing was recorded.', p_decision using errcode = 'P0002';
  end if;
  if v_d.decision not in ('auto_confirm', 'auto_merge', 'auto_resolve', 'auto_expire', 'auto_dismiss') then
    raise exception 'SB-924: verdicts apply only to the steward''s automatic decisions; % is %. Nothing was recorded.', p_decision, v_d.decision using errcode = '22023';
  end if;
  select s.run_id into v_s from public.crm_steward_decisions s
   where s.user_id = v_d.user_id and s.decision = 'qa_sample' and s.refers_to = p_decision order by s.seq desc limit 1;
  if not found then
    raise exception 'SB-924: decision % is in no QA sample. Nothing was recorded.', p_decision using errcode = '22023';
  end if;
  select count(*) into v_cnt from public.work_items w
   where w.user_id = v_d.user_id and w.meta ->> 'issue_type' = 'crm_steward_qa_sample'
     and w.meta ->> 'run_id' = v_s.run_id::text and not w.archived and w.status not in ('done', 'cancelled');
  if v_cnt <> 1 then
    raise exception 'SB-924: sample run % has % open sample tickets, not 1. Nothing was recorded.', v_s.run_id, v_cnt using errcode = '55000';
  end if;
  select w.id, w.ticket_code, w.project_id, w.parent_id into v_t from public.work_items w
   where w.user_id = v_d.user_id and w.meta ->> 'issue_type' = 'crm_steward_qa_sample'
     and w.meta ->> 'run_id' = v_s.run_id::text and not w.archived and w.status not in ('done', 'cancelled');
  if exists (select 1 from public.crm_steward_decisions v where v.decision = 'qa_verdict' and v.refers_to = p_decision) then
    raise exception 'SB-924: decision % already has a verdict; changing it is the owner''s (crm_steward_record_verdict in the app). Nothing was recorded.', p_decision using errcode = '55000';
  end if;
  select a.id into v_qa from public.agents a
   where a.name = 'SupaBrain QA' and a.status = 'active' and a.user_id = v_d.user_id order by a.created_at limit 1;
  if v_qa is null then
    raise exception 'SB-924: no active SupaBrain QA agent for this owner. Nothing was recorded.' using errcode = 'P0002';
  end if;
  v_susp_before := coalesce((select d.decision = 'suspend' from public.crm_steward_decisions d
                              where d.user_id = v_d.user_id and d.decision in ('suspend', 'resume')
                              order by d.seq desc limit 1), false);

  insert into public.crm_steward_decisions (user_id, actor_id, decision, rule, entity_type, entity_id, reason_code, refers_to, qa_verdict)
  values (v_d.user_id, v_qa, 'qa_verdict', 'qa_review', 'crm_steward_decisions', p_decision, p_reason, p_decision, p_verdict)
  returning id into v_vid;

  -- the owner function's rate, v_uid -> owner
  select count(*), count(*) filter (where l.qa_verdict = 'wrong') into v_n, v_wrong
    from (select x.qa_verdict
            from (select distinct on (v.refers_to) v.refers_to, v.qa_verdict, v.seq
                    from public.crm_steward_decisions v
                    join public.crm_steward_decisions t on t.id = v.refers_to and t.user_id = v_d.user_id
                                                       and t.decision = 'auto_merge'
                   where v.user_id = v_d.user_id and v.decision = 'qa_verdict'
                   order by v.refers_to, v.seq desc) x
           order by x.seq desc
           limit 50) l;
  v_rate := case when v_n > 0 then round(v_wrong::numeric / v_n, 4) end;
  if p_verdict = 'wrong' and v_d.decision = 'auto_merge' and v_n > 0 and v_wrong::numeric / v_n > 0.02 and not v_susp_before then
    insert into public.crm_steward_decisions (user_id, actor_id, decision, rule, entity_type, entity_id, reason_code, refers_to)
    values (v_d.user_id, v_qa, 'suspend', 'qa_wrong_merge_rate', 'crm_steward_decisions', v_vid, 'qa_suspend', v_vid);
    v_susp := true;
  end if;

  if p_verdict = 'wrong' then
    insert into public.work_items (project_id, parent_id, type, title, description, status, priority, assignee, user_id,
                                   approval_status, action_category, authority_level, meta)
    values (v_t.project_id, v_t.parent_id, 'task',
            pg_catalog.format('CRM Steward QA: wrong verdict on %s decision %s (sample %s)', v_d.decision, pg_catalog.left(p_decision::text, 8), v_t.ticket_code),
            pg_catalog.format(E'SupaBrain QA recorded ''wrong'' (reason %s) for the CRM Data Steward''s %s decision `%s` (rule %s, %s `%s`) from sample %s (run %s). Verdict row `%s`.%s\n\n'
              || E'Nothing was undone. Your options: agree (approve this card); for a merge, undo it with `crm_unmerge(<undo handle>, <reason>)` only if you decide to. '
              || E'Or overrule: record ''correct'' for decision `%s` in the app (the latest verdict counts) and reject this card. QA closes the card after your decision.\n\nIds only (SB-924).',
              p_reason, v_d.decision, p_decision, v_d.rule, v_d.entity_type, v_d.entity_id, v_t.ticket_code, v_s.run_id, v_vid,
              case when v_d.decision = 'auto_merge'
                   then pg_catalog.format(E' Undo handle `%s`. Wrong-merge rate %s of %s; auto-merge suspended now: %s.', v_d.merge_log_id, v_wrong, v_n,
                                          case when v_susp then 'yes' else 'no' end) else '' end,
              p_decision),
            'awaiting_jason', case when v_d.decision = 'auto_merge' then 'high' else 'medium' end, 'Jason Paulsen', v_d.user_id,
            'pending', 'test_execution', 2,
            pg_catalog.jsonb_build_object('issue_type', 'crm_steward_wrong_verdict', 'flagged_for_jason', true, 'auto_generated', true,
              'generated_by', 'crm_steward_record_verdict_qa', 'originating_agent', 'SupaBrain QA', 'source_ticket', 'SB-924',
              'decision_id', p_decision, 'verdict_id', v_vid, 'rule', v_d.rule, 'entity_type', v_d.entity_type, 'entity_id', v_d.entity_id,
              'merge_log_id', v_d.merge_log_id, 'sample_ticket', v_t.ticket_code, 'sample_run_id', v_s.run_id, 'suspended_now', v_susp))
    returning id, ticket_code into v_card, v_card_code;
  end if;

  insert into public.activity_log (project_id, user_id, agent_name, action, target_table, target_id, summary, meta)
  values (v_t.project_id, v_d.user_id, 'SupaBrain QA', 'created', 'crm_steward_decisions', v_vid,
          pg_catalog.format('CRM steward QA verdict %s on decision %s (sample %s)%s.', p_verdict, p_decision, v_t.ticket_code,
                            case when v_card_code is not null then ', For Jason card ' || v_card_code else '' end),
          pg_catalog.jsonb_build_object('trigger', 'crm_steward_record_verdict_qa', 'source_ticket', 'SB-924', 'decision_id', p_decision,
            'decision', v_d.decision, 'verdict', p_verdict, 'reason_code', p_reason, 'sample_run_id', v_s.run_id,
            'sample_ticket', v_t.ticket_code, 'jason_card', v_card_code, 'suspended_now', v_susp, 'app', v_app,
            'txid', pg_catalog.txid_current()))
  returning id into v_audit;

  return pg_catalog.jsonb_build_object('verdict_id', v_vid, 'decision', v_d.decision, 'verdict', p_verdict,
    'merge_verdicts', v_n, 'wrong_merges', v_wrong, 'wrong_merge_rate', v_rate,
    'suspended_now', v_susp, 'suspended', v_susp or v_susp_before,
    'actor', 'SupaBrain QA', 'actor_agent_id', v_qa, 'sample_ticket', v_t.ticket_code,
    'jason_card', v_card_code, 'audit_id', v_audit, 'txid', pg_catalog.txid_current());
end
$fn$;
comment on function public.crm_steward_record_verdict_qa(uuid,text,text) is
  'SB-924: SupaBrain QA records a weekly CRM steward QA verdict (actor SupaBrain QA, never Jason); each wrong verdict opens a For Jason card. Copies the rate/suspension logic of crm_steward_record_verdict 614c6865 and crm_steward_suspended 682c4f93 (pinned at run time): a package that changes either must rebuild this function.';

revoke all on function public.crm_steward_record_verdict_qa(uuid,text,text) from public, anon, authenticated, service_role;

do $sb924post$
declare
  v_bad text[];
  r     record;
begin
  select x.prosrc, x.proacl::text as acl, x.prosecdef, x.proconfig, x.prorettype::regtype::text as rt, l.lanname into r
    from pg_catalog.pg_proc x join pg_catalog.pg_language l on l.oid = x.prolang where x.oid = pg_catalog.to_regprocedure('public.crm_steward_record_verdict_qa(uuid,text,text)');
  if r.prosrc is null or pg_catalog.md5(r.prosrc) <> 'e8af0fc4e2149dce58799ca28cb531b5' or r.acl is distinct from '{postgres=X/postgres}' or r.prosecdef
     or r.proconfig is distinct from array['search_path=""'] or r.rt <> 'jsonb' or r.lanname <> 'plpgsql'
     or r.prosrc ~* 'exception\s+when'
     or pg_catalog.strpos(r.prosrc, '614c68654a54ae4b9b79006b46328b9d') = 0 or pg_catalog.strpos(r.prosrc, '682c4f9317bc2786ecf9b325d9038aba') = 0 then
    raise exception 'SB-924 post-assert: public.crm_steward_record_verdict_qa(uuid,text,text) is % acl % secdef % config % (want e8af0fc4, {postgres=X/postgres}, invoker, search_path "", no EXCEPTION clause). Nothing was applied.',
      coalesce(pg_catalog.left(pg_catalog.md5(r.prosrc), 8), 'absent'), r.acl, r.prosecdef, r.proconfig using errcode = '55000';
  end if;
  select pg_catalog.array_agg(k.sig || ' is ' || coalesce(pg_catalog.left(pg_catalog.md5(p.prosrc), 8), 'absent') || ' acl ' || coalesce(p.proacl::text, 'null') order by k.sig)
    into v_bad
    from (values
      ('public.crm_steward_record_verdict(uuid,text,text)', '614c68654a54ae4b9b79006b46328b9d'),
      ('public.crm_steward_suspended()', '682c4f9317bc2786ecf9b325d9038aba'),
      ('public.crm_steward_digest(boolean)', '856b6b050ac46ec3aa453b0ce14287fa'),
      ('public.crm_steward_qa_sample(integer)', '2db52bfdf26524e54c5db71795bf9b8c'),
      ('public.crm_steward_run(boolean,integer)', '0036d89bb9bf776719545afc158b0716'),
      ('public.crm_steward_scheduled(text)', '0af7bad08249ad450ea7ded120c3918c'),
      ('public.crm_policy_confirm_person(uuid,text)', '1593b54052da3bca964772bcacd94bfb')) k (sig, want)
    left join pg_catalog.pg_proc p on p.oid = pg_catalog.to_regprocedure(k.sig)
   where p.oid is null or pg_catalog.md5(p.prosrc) is distinct from k.want or p.proacl::text is distinct from '{postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres}';
  if v_bad is not null then
    raise exception 'SB-924 post-assert: crm_steward functions not at their design md5/ACL: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ') using errcode = '55000';
  end if;
  raise notice 'SB-924: public.crm_steward_record_verdict_qa(uuid,text,text) at e8af0fc4, ACL {postgres=X/postgres}; crm_steward functions unchanged';
end
$sb924post$;
-- ===== END SHARED BODY =====

-- ===== F3 SB-905 REVIEW MOVE (package template fixed block F3, v4.1; migration_PROD only, after the shared body, directly before F2) =====
-- The attended apply moves its ticket to review in the same transaction (SB-905): public.attended_apply_to_review(ticket, migration
-- name, package) 5a6dfc88. A refusal raises, so nothing is applied. Never in rollback_PROD or a TEST file. Included only when
-- package.json sets "review_move": "F3" (render var F3_PROD_BLOCK = F3_review_move_PROD; otherwise NO_F3). Fails closed after an
-- SB-905 rollback (the inert function returns sb905_rolled_back): every F3 package refuses until SB-905 is reapplied.
do $sb905$
declare v_res jsonb;
begin
  if pg_catalog.to_regprocedure('public.attended_apply_to_review(text,text,text)') is null then
    raise exception 'SB-905 F3 (SB-924): public.attended_apply_to_review is not installed; apply SB-905 first or build without F3. Nothing was applied.' using errcode = '55000';
  end if;
  v_res := public.attended_apply_to_review('SB-924', 'sb924_crm_qa_verdicts', 'sprint_l3/crm-qa-verdicts/package');
  if v_res ->> 'mode' not in ('moved', 'already_review', 'review_wip_hold') then
    raise exception 'SB-905 F3 (SB-924): the review move returned %. Nothing was applied.', v_res using errcode = '55000';
  end if;
  raise notice 'SB-905 F3 (SB-924): %', v_res;
end
$sb905$;

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-924 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-924';
  c_wi       constant uuid := '2a245ea1-48a7-4a25-ab47-52e6278ae870';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^function[a-z_]*:public[.]crm_steward_record_verdict_qa[(]p_decision uuid, p_verdict text, p_reason text[)]$';
  c_objempty constant boolean := false;
  c_unfilled constant text := '25812ef2dbb621c14f06dc07ea012a0d';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/crm-qa-verdicts/package', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
