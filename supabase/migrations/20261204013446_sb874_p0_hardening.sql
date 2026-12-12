-- ============================================================================
-- migration_PROD.sql : sb874_p0_hardening (SB-874 M1, Phase 0), PRODUCTION template. NOT APPLIED.
-- L4 governance_change: Jason's own words, attended override on SB-874. DL-1 does not cover it (point 3: governance
-- objects, approval and identity functions, the authority tables) and the gate below refuses the DL-1 text.
-- The words must name 0bc14df5 and da61b11a; said_at within 24 hours.
-- As ONE migration named sb874_p0_hardening with apply_migration, attended, between slots.
-- Fill the two bracketed placeholders on the arm line (his exact words and when he said them; the only bracketed tokens).
-- Unfilled, the arm refuses and nothing is written. Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('e8fa9503-bf5a-4333-88e7-cf97a542b3b3'::uuid,
  nullif($w$I approve the SB-874 M1 production apply with ddl_arm_override: migration_PROD.sql 4ef854aa, ddl_arm_override 9f7d34fd to 0bc14df5 and pe_governance_drift_checks c8cde566 to da61b11a. QA may arm one TEST-only override on these words inside a rolled-back block for TC-SB874-M1v24-27J and -30J.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-03T19:54:00-05:00'::timestamptz);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-874: migration_PROD.sql refused, _env.marker exists (this is TEST, or a marker was created on production: report it)';
  end if;
  -- v2 (QA D7): production is this exact cluster (system identifier read 2026-12-03); anything else is refused
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-874: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
end
$envgate$;

do $quotegate$
declare v_quote text; v_said timestamptz;
begin
  select t.quote, t.said_at into v_quote, v_said from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-874: migration_PROD.sql: ddl_arm_override is not armed in this transaction';
  end if;
  -- v2 (QA D3): also refuses text close to DL-1 (the arm itself may still be the pre-M1 9f7d34fd here, which does not)
  if pg_catalog.md5(v_quote) = 'f5dc18f5f1e55dc85dd50448e802385b'
     or exists (select 1 from (select pg_catalog.lower(pg_catalog.regexp_replace(v_quote, '[^A-Za-z0-9]+', '', 'g')) as x) a,
                              pg_catalog.generate_series(1, pg_catalog.length(a.x) - 39) g (i)
                 where pg_catalog.md5(pg_catalog.substr(a.x, g.i, 40)) in ('7caee2160bedb6bb9814b5e152851008', '5534c2a894570a200c6604c724d9445d', '3ca5a6591f81a95d9ffbc25feff97784', '4fc1f28aecb984852b6b69cd90c2596a', 'd92d3830a8070e154b17f30e547da47e', '8c6920c90e5347938abb36ea2922597f', '3345f0a7730c2ef8ae3d240c0484902e', 'e81a1a7c4b729107cdda979ef026e02e', '711b4f98115ebf9a128b6cc12202a15f', 'fcb70596c162c215bbb71039cab59bd1', '6d7acb586ce0109956dbbb59b70c8ed3', 'f1311fcf31435e7bf5cef9c949c88d1c', 'a8a97401a229b8d483d93a3ef2e2db05', '972947d2346d412b2c547764797d2eac', '20e42e266c0a5b0914f819cb8d65806d', '18620c85274ba05977ab0d82ab0926f7', 'd50c9b1d44c7f61ce945a2cc3b582e6e', '0fb4007809e70ef69e38b6fde9165d67', '69baaea8782bf7ff0c385fcfb6fcd9f6', '49afc3cdb0281999178724d866f8c6c7', 'db9071305432ec53d34f3b0356ebe063', '871479cdbd938eab67658d3144fb77be', 'a8ed59fa348c095f5d63f8fa1b1426da', '7c56fe9c914f680cce6020a8fae44651', '3aed331f499ce18041940a16f76e54a6', '861c5c43309b0f7e361f1f78951f4caf', 'cca0314df6cfab715e29a5c27e131c27', '87e6e2cf61ac247a51e060aa6eea29bd', '8e78856f1042a7a631e6f3581d745d0c', 'e57338c805d1e4e7f95a515f5e269211')) then
    raise exception 'SB-874: migration_PROD.sql: SB-874 is L4 (governance objects); DL-1 point 3 keeps it with Jason, so production needs his own words, not the DL-1 text or text close to it';
  end if;
  if pg_catalog.strpos(v_quote, '0bc14df5') = 0 or pg_catalog.strpos(v_quote, 'da61b11a') = 0 then
    raise exception 'SB-874: migration_PROD.sql: the armed quote must name 0bc14df5 and da61b11a';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-874: migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()'))
       is distinct from 'c9e68054069c19fe0faaa629237a49fe'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)'))
       is distinct from 'c8cde5665b38507db8bce0e526a3e412' then
    raise exception 'SB-874 M1: GR-1 (SB-876) is not in production yet (ddl_guard must be c9e68054 and pe_governance_drift_checks c8cde566). Apply GR-1 production first.';
  end if;
end
$quotegate$;

-- SB-868 pre-apply (spec 7, from go-live 20261203144321): name the TEST migration this production file mirrors and run
-- public.audit_env_preapply_assert(test_versions, name) before any DDL. The TEST version is found here, on the production
-- copy of the TEST ledger, by content and name: the newest persisted TEST migration with stored_md5 a6f4a02ba06d31309bc9ac9e96435942
-- (the md5 of this package's filled TEST file) and a name matching ^sb874_p0_hardening(_reapply[0-9]*)?$.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = 'a6f4a02ba06d31309bc9ac9e96435942'
     and l.migration_name ~ '^sb874_p0_hardening(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (M1): no TEST migration with stored md5 a6f4a02b named like ^sb874_p0_hardening(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb874_p0_hardening_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (M1): TEST was rolled back after % (%); re-apply on TEST and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (M1): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;


-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb874_p0_hardening (SB-874 M1, Phase 0 P0-2/P0-3/P0-4 and the ddl_arm_override label rule). Design: SB-874/design_v3.2.md.
-- Built on GR-1 v3's post-state (ddl_guard c9e68054, pe_governance_drift_checks c8cde566, H15 pass 10 functions and
-- 3 triggers). The arm quote was checked by the file's own header (TEST: DL-1; production: Jason's words).
-- Method: new functions by full text pinned by md5; ddl_arm_override replaced in full (9f7d34fd -> 0bc14df5);
-- the H15 holder edited in place by exact anchors (each found once) and pinned by md5 (SB-862 A1-1), with its new pin row
-- naming this transaction's override token (GR-1 rule E) in the same migration (SB-877 R1).
set local lock_timeout = '5s';
set local statement_timeout = '300s';

-- P0 preflight: session, override, baseline md5s (GR-1 v3 in place), event triggers, H15 green, nothing of M1 present
do $pre$
declare
  v_bad   text;
  v_used  integer;
  v_viol  integer;
  v_pass  integer;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-874 M1 preflight: session_user is %, ddl_guard acts only for postgres sessions', session_user;
  end if;
  if coalesce(pg_catalog.current_setting('application_name', true), '') like 'supabase/dashboard%' then
    raise exception 'SB-874 M1 preflight: application_name starts with supabase/dashboard, so ddl_guard would skip this session (SB-869)';
  end if;
  select t.used_count into v_used
    from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
     and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-874 M1 preflight: ddl_arm_override is not armed in this transaction';
  end if;
  if v_used <> 0 then
    raise exception 'SB-874 M1 preflight: the override token was already used (%) before this package', v_used;
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from 'c9e68054069c19fe0faaa629237a49fe' then 'ddl_guard_not_c9e68054_GR1_missing' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'c8cde5665b38507db8bce0e526a3e412' then 'holder_not_c8cde566_GR1_missing' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamp with time zone)')) is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b' then 'ddl_arm_override' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_api_login()')) is distinct from '72207654ff944077e74b6d46706f4eaa' then 'approval_api_login' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_decision_target(text,text,integer,jsonb,text)')) is distinct from '0e88a4bd9e2b6f6950f5c8fe974b9825' then 'approval_decision_target' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_jason_session()')) is distinct from '64e3872fd4ce35661d869f36b8435575' then 'is_jason_session' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.oauth_client_id()')) is distinct from '24a72ec089eea1769a60aad8f592dbc0' then 'oauth_client_id' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)')) is distinct from 'c0d914dc6b64566305cb6a14df6787aa' then 'decide_work_item_chat (frame)' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)')) is distinct from '12740885e3400dfd0e9e4f96164c1419' then 'signoff_test_case_uat (frame)' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')) is distinct from 'ce022c336ac73a8903f93c32a8e4ec92' then 'audit_approval_decision (frame)' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')) is distinct from 'b416b0392e5339a59b5ed19ca25507d5' then 'audit_authority_governance (frame)' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_reversal()')) is distinct from 'b056e2c98c33774a8e14822331fa94e0' then 'audit_approval_reversal (frame)' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')) is distinct from 'def1f6ecc2f200d98587b53bc21b4eee' then 'enforce_human_approval' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.governance_audit_append_only()')) is distinct from '6501dba4d12c1e19b9d5d9ac70086456' then 'governance_audit_append_only' end,
    case when (select pg_catalog.array_agg(e.evtname::text || ':' || e.evtenabled::text order by e.evtname) from pg_catalog.pg_event_trigger e where e.evtfoid = 'public.ddl_guard()'::regprocedure)
              is distinct from array['ddl_guard_drop:O', 'ddl_guard_end:O', 'ddl_guard_start:O'] then 'ddl_guard_event_triggers' end,
    case when pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)') is not null then 'phb_dl1_quote_class_exists' end,
    case when pg_catalog.to_regprocedure('public.phb_is_test_env()') is not null then 'phb_is_test_env_exists' end,
    case when pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)') is not null then 'phb_effective_level_exists' end,
    case when pg_catalog.to_regprocedure('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)') is not null then 'audit_record_jason_decision_exists' end,
    case when pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)') is not null then 'audit_record_binding_exists' end,
    case when pg_catalog.to_regprocedure('public.phb_set_jarvis_delegation(boolean,text)') is not null then 'phb_set_jarvis_delegation_exists' end,
    case when pg_catalog.to_regprocedure('public.enforce_authority_tables_jason_only()') is not null then 'enforce_authority_tables_jason_only_exists' end,
    case when pg_catalog.to_regprocedure('public.enforce_authority_floor()') is not null then 'enforce_authority_floor_exists' end,
    case when pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()') is not null then 'enforce_governance_audit_insert_exists' end,
    case when pg_catalog.to_regprocedure('public.enforce_ddl_override_tokens_write()') is not null then 'enforce_ddl_override_tokens_write_exists' end,
    case when pg_catalog.to_regprocedure('public.decide_work_item_jarvis(uuid,text,text,numeric)') is not null then 'decide_work_item_jarvis_exists' end,
    case when exists (select 1 from pg_catalog.pg_attribute a where a.attrelid = 'public.authority_levels'::regclass and a.attname = 'jarvis_delegation_enabled' and not a.attisdropped) then 'column_authority_levels.jarvis_delegation_enabled_exists' end,
    case when exists (select 1 from pg_catalog.pg_attribute a where a.attrelid = 'public.authority_action_map'::regclass and a.attname = 'jarvis_delegable' and not a.attisdropped) then 'column_authority_action_map.jarvis_delegable_exists' end,
    case when exists (select 1 from pg_catalog.pg_trigger t where t.tgname in ('enforce_authority_tables_jason_only', 'enforce_authority_tables_jason_only_truncate', 'enforce_ab_authority_floor', 'enforce_governance_audit_insert', 'enforce_ddl_override_tokens_write', 'enforce_ddl_override_tokens_write_truncate') and not t.tgisinternal) then 'm1_triggers_exist' end,
    case when (select pg_catalog.array_agg(t.tgname::text || ':' || t.tgenabled::text order by t.tgname) from pg_catalog.pg_trigger t where t.tgrelid = 'public.governance_audit'::regclass and t.tgname in ('trg_governance_audit_append_only', 'trg_governance_audit_no_truncate'))
              is distinct from array['trg_governance_audit_append_only:O', 'trg_governance_audit_no_truncate:O'] then 'governance_audit_append_only_triggers' end,
    case when (select count(*) from public.authority_action_map m where m.action_category in ('banking_connection', 'credential_change', 'external_commitment', 'financial_transaction', 'public_communication', 'purchase', 'security_policy_change', 'third_party_integration') and m.default_level = 3) <> 8 then 'recut_categories_not_all_at_L3' end,
    case when (select count(*) from public.authority_action_map m where m.action_category in ('ai_model_change', 'new_automation', 'production_deployment', 'schema_change_breaking', 'schema_change_minor', 'technical_approach_selection')) <> 6 then 'delegable_categories_missing' end,
    case when not exists (select 1 from public.authority_levels l where l.level = 3) then 'authority_level_3_missing' end,
    case when exists (select 1 from public.governance_audit a where a.notes like 'JARVIS L3 decision |%') then 'jarvis_l3_rows_exist' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-874 M1 preflight failed (baseline moved or GR-1 v3 not applied here; rebuild or apply GR-1 first): %', v_bad;
  end if;
  select count(*) filter (where d.is_violation),
         count(*) filter (where d.subject = 'all' and not d.is_violation and d.detail like 'pass: 10 functions and 3 triggers match the pins%')
    into v_viol, v_pass
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15';
  if v_viol <> 0 or v_pass <> 1 then
    raise exception 'SB-874 M1 preflight: H15 is not green on the GR-1 v3 state (% violations, % pass rows); GR-1 must be applied and green first', v_viol, v_pass;
  end if;
  perform pg_catalog.set_config('sb874.props_arm', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamp with time zone)'::regprocedure), true);
  perform pg_catalog.set_config('sb874.props_holder', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure), true);
  raise notice 'SB-874 M1 preflight ok: GR-1 v3 state, H15 pass 10 functions and 3 triggers';
end
$pre$;

-- 1 ddl_arm_override: decided_by follows the quote basis (JARVIS for the DL-1 text with a binding row from the last hour,
--   Jason only for his own words); fail closed. 9f7d34fd -> 0bc14df5
CREATE OR REPLACE FUNCTION public.ddl_arm_override(p_work_item_id uuid, p_quote text, p_said_at timestamp with time zone)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_id      uuid ;
  v_app     text := coalesce(pg_catalog.current_setting('application_name', true), '') ;
  v_test    boolean := public.phb_is_test_env() ;
  v_class   text ;
  v_binding uuid ;
  v_by      text ;
  v_basis   text ;
begin
  if v_app ~ '^cloud:' then
    raise exception 'SB-778: overrides are attended only; a scheduled session (%) cannot arm one', v_app using errcode = '42501';
  end if;
  if p_quote is null or pg_catalog.btrim(p_quote) = '' then
    raise exception 'SB-778: an override needs Jason''s exact words' using errcode = '22023';
  end if;
  if not exists (select 1 from public.work_items w where w.id = p_work_item_id) then
    raise exception 'SB-778: work item % not found', p_work_item_id using errcode = 'P0002';
  end if;
  -- SB-874 M1 (comment b03e0516, ruling ad960641): the arm row's decided_by follows the quote's basis. The DL-1 text
  -- (md5 f5dc18f5) is JARVIS's decision under DL-1 point 1, never Jason's words: it is accepted only when JARVIS's
  -- DL-1 BINDING row for this work item (written by public.audit_record_binding, the only writer the governance_audit
  -- insert guard allows for that prefix) is from the last hour; on production the binding must have scope PRODUCTION,
  -- which audit_record_binding refuses above effective L3. Any other quote is recorded as Jason's own words. Fail closed.
  -- v2 (QA D3): the quote is compared after normalisation (public.phb_dl1_quote_class): text that is DL-1 with other
  -- whitespace, case or punctuation, or that contains DL-1's opening or closing, is refused; only the byte-exact text
  -- arms under DL-1, so every md5-based rule downstream (insert guard, H15, pe-daily G3) stays exact.
  -- v2 (QA D7): TEST is public.phb_is_test_env() (the marker AND the pinned TEST system identifier), not the marker alone.
  v_class := public.phb_dl1_quote_class(p_quote) ;
  if v_class = 'near' then
    raise exception 'SB-874: the quote is close to the DL-1 text but not byte-identical (whitespace, case, punctuation, or DL-1 inside other words). A DL-1 arm needs the verbatim text (md5 f5dc18f5, no trailing newline); Jason''s own words must not quote DL-1. Nothing was armed.'
      using errcode = '22023' ;
  end if ;
  if v_class = 'exact' then
    select a.id into v_binding
      from public.governance_audit a
     where a.work_item_id = p_work_item_id
       and a.decided_by = 'JARVIS — Master Orchestrator'
       and a.notes like 'DL-1 BINDING (JARVIS decision) | scope %'
       and (v_test or pg_catalog.strpos(a.notes, '| scope PRODUCTION |') > 0)
       and a.created_at >= pg_catalog.now() - interval '1 hour'
       and a.created_at <= pg_catalog.now()
     order by a.created_at desc, a.id desc
     limit 1 ;
    if v_binding is null then
      raise exception 'SB-874: an override armed with the DL-1 text needs JARVIS''s DL-1 BINDING row for this work item from the last hour (public.audit_record_binding, scope %). Nothing was armed.',
        case when v_test then 'TEST' else 'PRODUCTION' end using errcode = '42501' ;
    end if ;
    v_by    := 'JARVIS — Master Orchestrator' ;
    v_basis := 'DL-1 standing instruction (governance_audit 4d4ad087), JARVIS binding ' || v_binding::text ;
  else
    v_by    := 'Jason Paulsen' ;
    v_basis := 'Jason''s own words in the quote' ;
  end if ;
  -- v2.1 (QA D14): the token row's only writer is this statement (public.enforce_ddl_override_tokens_write pins its md5);
  -- the id is generated first so the statement ends at ')' and no hand-written copy can append a quoted alias to it.
  v_id := pg_catalog.gen_random_uuid() ;
  insert into public.ddl_override_tokens (id, work_item_id, quote, said_at, txid, app)
  values (v_id, p_work_item_id, p_quote, p_said_at, pg_catalog.txid_current(), v_app);
  insert into public.governance_audit (user_id, work_item_id, authority_level, action_category, decided_by, decision, notes)
  select w.user_id, w.id, w.authority_level, w.action_category, v_by, 'approved',
         pg_catalog.format('SB-778 DDL override armed | token %s | txid %s | app %s | said_at %s | basis: %s | quote: %s', v_id, pg_catalog.txid_current(), v_app, p_said_at, v_basis, p_quote)
    from public.work_items w where w.id = p_work_item_id;
  perform pg_catalog.set_config('supabrain.ddl_override', v_id::text, true);
  return v_id;
end
$function$;
do $arm_pin$
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamp with time zone)'::regprocedure)
     is distinct from '0bc14df5a8c4cf965c542edd916f65ed' then
    raise exception 'SB-874 M1: ddl_arm_override md5 after the replacement is not 0bc14df5';
  end if;
end
$arm_pin$;

-- 2 authority tables (P0-3 data, written BEFORE the Jason-only trigger exists): kill switch and delegable columns, the
--   approved category recut (decision-load 2.3), the six D2 "wide" categories, and the L3 description
alter table public.authority_levels add column jarvis_delegation_enabled boolean not null default false;
alter table public.authority_action_map add column jarvis_delegable boolean not null default false;
do $authority_data$
declare v_n integer;
begin
  update public.authority_action_map
     set default_level = 4,
         notes = coalesce(notes, '') || ' | SB-874 M1 recut (decision-load 2.3, approved as written by Jason 2026-12-02 18:42 ET, governance_audit 8c8261f6): L3 -> L4',
         updated_at = pg_catalog.now()
   where action_category in ('banking_connection', 'credential_change', 'external_commitment', 'financial_transaction', 'public_communication', 'purchase', 'security_policy_change', 'third_party_integration') and default_level = 3;
  get diagnostics v_n = row_count;
  if v_n <> 8 then raise exception 'SB-874 M1: recut changed % rows, expected 8', v_n; end if;
  update public.authority_action_map set jarvis_delegable = true where action_category in ('ai_model_change', 'new_automation', 'production_deployment', 'schema_change_breaking', 'schema_change_minor', 'technical_approach_selection');
  get diagnostics v_n = row_count;
  if v_n <> 6 then raise exception 'SB-874 M1: delegable flag set on % rows, expected 6', v_n; end if;
  update public.authority_levels set description = coalesce(description, '') || ' SB-874: or JARVIS at effective L3 through decide_work_item_jarvis, in the six delegable categories, while jarvis_delegation_enabled is on (Jason alone switches it, in his app).' where level = 3;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'SB-874 M1: L3 description update hit % rows', v_n; end if;
end
$authority_data$;

-- 3 new functions (each name is ddl_guard-protected: phb_, audit_, enforce_)
create function public.phb_dl1_quote_class(p_quote text)
 returns text
 language sql
 immutable
 set search_path to ''
as $fn$
  -- SB-874 M1 v2 (QA D3), v2.1 (QA D16): classifies an override or decision quote against the DL-1 standing text without
  -- holding it. 'exact': byte-identical DL-1 (md5 f5dc18f5). 'near': not byte-identical, but its lower-case ASCII letters
  -- and digits contain one of DL-1's 40-character blocks (the aligned blocks and the last 40), so any quote holding 79 or
  -- more consecutive characters of DL-1 (DL-1 with other whitespace, CRLF, case or punctuation, DL-1 inside other words,
  -- its opening, its closing, or one of its points alone). 'other': anything else (Jason's own words).
  -- Callers refuse 'near' (ddl_arm_override) or anything but 'other' (audit_record_jason_decision).
  select case
           when p_quote is null then 'other'
           when pg_catalog.md5(p_quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'exact'
           when exists (select 1
                          from pg_catalog.generate_series(1, pg_catalog.length(a.x) - 39) g (i)
                         where pg_catalog.md5(pg_catalog.substr(a.x, g.i, 40)) in ('7caee2160bedb6bb9814b5e152851008', '5534c2a894570a200c6604c724d9445d', '3ca5a6591f81a95d9ffbc25feff97784', '4fc1f28aecb984852b6b69cd90c2596a', 'd92d3830a8070e154b17f30e547da47e', '8c6920c90e5347938abb36ea2922597f', '3345f0a7730c2ef8ae3d240c0484902e', 'e81a1a7c4b729107cdda979ef026e02e', '711b4f98115ebf9a128b6cc12202a15f', 'fcb70596c162c215bbb71039cab59bd1', '6d7acb586ce0109956dbbb59b70c8ed3', 'f1311fcf31435e7bf5cef9c949c88d1c', 'a8a97401a229b8d483d93a3ef2e2db05', '972947d2346d412b2c547764797d2eac', '20e42e266c0a5b0914f819cb8d65806d', '18620c85274ba05977ab0d82ab0926f7', 'd50c9b1d44c7f61ce945a2cc3b582e6e', '0fb4007809e70ef69e38b6fde9165d67', '69baaea8782bf7ff0c385fcfb6fcd9f6', '49afc3cdb0281999178724d866f8c6c7', 'db9071305432ec53d34f3b0356ebe063', '871479cdbd938eab67658d3144fb77be', 'a8ed59fa348c095f5d63f8fa1b1426da', '7c56fe9c914f680cce6020a8fae44651', '3aed331f499ce18041940a16f76e54a6', '861c5c43309b0f7e361f1f78951f4caf', 'cca0314df6cfab715e29a5c27e131c27', '87e6e2cf61ac247a51e060aa6eea29bd', '8e78856f1042a7a631e6f3581d745d0c', 'e57338c805d1e4e7f95a515f5e269211'))
             then 'near'
           else 'other'
         end
    from (select pg_catalog.lower(pg_catalog.regexp_replace(p_quote, '[^A-Za-z0-9]+', '', 'g')) as x) a
$fn$;
create function public.phb_is_test_env()
 returns boolean
 language sql
 stable security definer
 set search_path to ''
as $fn$
  -- SB-874 M1 v2 (QA D7): "this is TEST" for the governance functions = the _env.marker table exists AND this cluster's
  -- system identifier is TEST's (7706653922824905954, jrrmuiqtljmgqcgztxrd, read 2026-12-03). Creating _env.marker on
  -- production (ungated DDL) no longer makes production look like TEST. Anything unknown counts as production, the
  -- stricter side: if TEST is ever re-created with a new identifier, DL-1 arms there are refused until an L4 re-pin.
  select pg_catalog.to_regclass('_env.marker') is not null
     and (select c.system_identifier from pg_catalog.pg_control_system() c) = 7706653922824905954::bigint
$fn$;
create function public.phb_effective_level(w public.work_items)
 returns integer
 language sql
 stable security definer
 set search_path to ''
as $fn$
  -- SB-874 (decision-load 2.3, design v3 3.2): effective level = the highest of the ticket's level, its category's
  -- default level (an unknown category counts as 4), 4 for any escalation reason on the ticket (meta.escalation_reasons,
  -- sticky: only Jason removes one) or meta.flagged_for_jason = true, and 4 for a governance surface (governance_change,
  -- meta.guard_objects named, or the title/description naming a governance object). Null level or null category: null
  -- (not eligible for any delegation until the PM classifies it).
  select case
           when w.authority_level is null or w.action_category is null then null::integer
           else greatest(
             w.authority_level,
             coalesce((select m.default_level from public.authority_action_map m where m.action_category = w.action_category), 4),
             case when pg_catalog.jsonb_typeof(w.meta -> 'escalation_reasons') = 'array'
                       and pg_catalog.jsonb_array_length(w.meta -> 'escalation_reasons') > 0 then 4 else 0 end,
             case when coalesce(w.meta ->> 'flagged_for_jason', '') = 'true' then 4 else 0 end,
             case when w.action_category = 'governance_change'
                       or (pg_catalog.jsonb_typeof(w.meta -> 'guard_objects') = 'array'
                           and pg_catalog.jsonb_array_length(w.meta -> 'guard_objects') > 0)
                       or (coalesce(w.title, '') || ' ' || coalesce(w.description, '')) ~* '\m(ddl_guard|ddl_arm_override|ddl_override_tokens|pe_governance_drift_(checks|summary)|governance_pins|governance_principal|enforce_human_approval|enforce_authority_[a-z_]+|enforce_l4_acceptance_gate|enforce_uat_guard|enforce_governance_audit_insert|phb_is_approved|phb_effective_level|phb_jarvis_[a-z_]+|phb_set_jarvis_delegation|phb_dl1_quote_class|phb_is_test_env|audit_approval_(decision|reversal)|audit_authority_governance|decide_work_item[a-z_]*|approval_decision_target|approval_api_login|is_jason_session|oauth_client_id|signoff_test_case_uat|authority_levels|authority_action_map|audit_record_jason_decision|audit_record_binding|jarvis_delegation_enabled|jarvis_delegable)\M'
                       or (coalesce(w.title, '') || ' ' || coalesce(w.description, '')) ~* '\mjarvis\M[^.]{0,60}\m(system[ _]prompt|constraints)\M'
                  then 4 else 0 end)
         end
$fn$;
create function public.audit_record_jason_decision(p_work_item_id uuid, p_level integer, p_category text, p_decision text, p_quote text, p_said_at timestamp with time zone, p_notes text default null)
 returns uuid
 language plpgsql
 security definer
 set search_path to ''
as $fn$
declare
  v_id    uuid := gen_random_uuid() ;
  v_app   text := coalesce(current_setting('application_name', true), '') ;
  v_role  text := coalesce(auth.role(), '') ;
  v_dec   text := btrim(coalesce(p_decision, '')) ;
  v_quote text := btrim(coalesce(p_quote, '')) ;
begin
  -- SB-874 M1 P0-2: the one writer for "Recorded by JARVIS" rows in Jason's name (his own words in an attended chat).
  -- The governance_audit insert guard refuses any other agent-written row whose decided_by names Jason.
  if v_role in ('authenticated','anon') or not (session_user::text = 'postgres' or v_role = 'service_role') then
    raise exception 'SB-874: audit_record_jason_decision is for the JARVIS server-side connection; Jason''s own login writes his decisions directly' using errcode = '42501' ;
  end if ;
  if v_app ~ '^cloud:' then
    raise exception 'SB-874: Jason''s words are recorded only in an attended session; a scheduled session (%) cannot record them', v_app using errcode = '42501' ;
  end if ;
  if v_quote = '' then
    raise exception 'SB-874: a recorded decision needs Jason''s exact words in p_quote. Nothing was written.' using errcode = '22023' ;
  end if ;
  if public.phb_dl1_quote_class(p_quote) <> 'other' or public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-874: the quote is (or contains, or is close to) the DL-1 text, a standing instruction, not a decision of Jason''s on this item; what JARVIS decides under it is recorded in JARVIS''s own name. Nothing was written.' using errcode = '22023' ;
  end if ;
  if p_said_at is null or p_said_at > now() + interval '5 minutes' or p_said_at < now() - interval '7 days' then
    raise exception 'SB-874: p_said_at (%) must be within the last 7 days and not in the future. Nothing was written.', coalesce(p_said_at::text, 'null') using errcode = '22023' ;
  end if ;
  if v_dec = '' or length(v_dec) > 40 then
    raise exception 'SB-874: p_decision must be a short decision word (approved, rejected, deferred, revoked, ...). Nothing was written.' using errcode = '22023' ;
  end if ;
  if p_level is not null and p_level not between 0 and 4 then
    raise exception 'SB-874: p_level must be 0 to 4 or null. Nothing was written.' using errcode = '22023' ;
  end if ;
  if p_work_item_id is not null and not exists (select 1 from public.work_items w where w.id = p_work_item_id) then
    raise exception 'SB-874: work item % not found. Nothing was written.', p_work_item_id using errcode = 'P0002' ;
  end if ;
  insert into public.governance_audit (id, work_item_id, authority_level, action_category, decided_by, decision, confidence, notes)
  values (v_id, p_work_item_id, p_level, nullif(btrim(coalesce(p_category, '')), ''), 'Jason Paulsen', v_dec, null,
          format('channel: attended chat | recorded_by: JARVIS — Master Orchestrator via audit_record_jason_decision | app: %s | said_at: %s | note: %s | quote: %s',
                 v_app, p_said_at, coalesce(nullif(btrim(coalesce(p_notes, '')), ''), '-'), v_quote)) ;
  return v_id ;
end
$fn$;
create function public.audit_record_binding(p_work_item_id uuid, p_scope text, p_package text, p_files text, p_evidence text, p_confidence numeric)
 returns uuid
 language plpgsql
 security definer
 set search_path to ''
as $fn$
declare
  v_id    uuid := gen_random_uuid() ;
  v_app   text := coalesce(current_setting('application_name', true), '') ;
  v_role  text := coalesce(auth.role(), '') ;
  v_scope text := upper(btrim(coalesce(p_scope, ''))) ;
  v_test  boolean := public.phb_is_test_env() ;
  v_eff   integer ;
  w       public.work_items%rowtype ;
begin
  -- SB-874 M1 (decision-load 3.3, Phase B form of the DL-1 binding row): JARVIS's DL-1 binding, the only writer of
  -- 'DL-1 BINDING' rows. ddl_arm_override accepts the DL-1 text only with such a row from the last hour.
  if v_role in ('authenticated','anon') or not (session_user::text = 'postgres' or v_role = 'service_role') then
    raise exception 'SB-874: audit_record_binding is for the JARVIS server-side connection' using errcode = '42501' ;
  end if ;
  -- v2 (QA D9): a binding is JARVIS's attended decision, as the other two writers require
  if v_app ~ '^cloud:' then
    raise exception 'SB-874: a DL-1 binding is written only in an attended session; a scheduled session (%) cannot write one', v_app using errcode = '42501' ;
  end if ;
  if v_scope not in ('TEST', 'PRODUCTION') then
    raise exception 'SB-874: p_scope must be TEST or PRODUCTION (got %). Nothing was written.', p_scope using errcode = '22023' ;
  end if ;
  if v_scope = 'PRODUCTION' and v_test then
    raise exception 'SB-874: this is TEST (phb_is_test_env); a PRODUCTION binding is written on production. Nothing was written.' using errcode = '22023' ;
  end if ;
  if btrim(coalesce(p_package, '')) = '' or btrim(coalesce(p_files, '')) = '' or btrim(coalesce(p_evidence, '')) = '' then
    raise exception 'SB-874: a binding names the package, every file md5 and the evidence (E1-E7). Nothing was written.' using errcode = '22023' ;
  end if ;
  if p_confidence is null or p_confidence < 0.7 or p_confidence > 1 then
    raise exception 'SB-874: binding confidence must be between 0.7 and 1 (got %); below 0.7 it goes to Jason. Nothing was written.', p_confidence using errcode = '22023' ;
  end if ;
  select * into w from public.work_items where id = p_work_item_id ;
  if not found then
    raise exception 'SB-874: work item % not found. Nothing was written.', p_work_item_id using errcode = 'P0002' ;
  end if ;
  v_eff := public.phb_effective_level(w) ;
  if v_scope = 'PRODUCTION' then
    -- DL-1 point 1 covers production applies only at effective L3 or below; point 3 keeps governance surfaces with Jason.
    if v_eff is null or v_eff > 3 then
      raise exception 'SB-874: % is at effective level % (level %, category %); DL-1 covers production applies only at effective L3 or below. Jason''s words are needed. Nothing was written.',
        coalesce(w.ticket_code, w.id::text), coalesce(v_eff::text, 'null'), coalesce(w.authority_level::text, 'null'), coalesce(w.action_category, 'null') using errcode = '42501' ;
    end if ;
    if not public.phb_is_approved(w) then
      raise exception 'SB-874: % is not approved (E1). Nothing was written.', coalesce(w.ticket_code, w.id::text) using errcode = '42501' ;
    end if ;
  end if ;
  insert into public.governance_audit (id, user_id, work_item_id, authority_level, action_category, decided_by, decision, confidence, notes)
  values (v_id, w.user_id, w.id, w.authority_level, w.action_category, 'JARVIS — Master Orchestrator', 'approved', p_confidence,
          format('DL-1 BINDING (JARVIS decision) | scope %s | ticket %s | effective level %s | package %s | files %s | evidence %s | basis: DL-1 point 1 (governance_audit 4d4ad087, text md5 f5dc18f5) | app: %s | via audit_record_binding',
                 v_scope, coalesce(w.ticket_code, w.id::text), coalesce(v_eff::text, 'null'), btrim(p_package), btrim(p_files), btrim(p_evidence), v_app)) ;
  return v_id ;
end
$fn$;
create function public.phb_set_jarvis_delegation(p_enabled boolean, p_note text default null)
 returns jsonb
 language plpgsql
 security definer
 set search_path to ''
as $fn$
declare
  v_was boolean ;
  v_id  uuid := gen_random_uuid() ;
begin
  -- SB-874 kill switch (design 3.6): authority_levels L3 jarvis_delegation_enabled. Jason alone, from his own login
  -- (his app calls this RPC). JARVIS and every agent session are refused here and by the authority-table trigger.
  if not public.is_jason_session() then
    raise exception 'SB-874: only Jason switches JARVIS L3 delegation on or off, in his app. Nothing was changed.' using errcode = '42501' ;
  end if ;
  if p_enabled is null then
    raise exception 'SB-874: p_enabled must be true or false' using errcode = '22023' ;
  end if ;
  select l.jarvis_delegation_enabled into v_was from public.authority_levels l where l.level = 3 for update ;
  update public.authority_levels set jarvis_delegation_enabled = p_enabled where level = 3 ;
  insert into public.governance_audit (id, user_id, authority_level, action_category, decided_by, decision, notes)
  values (v_id, auth.uid(), 4, 'governance_change', 'Jason Paulsen', case when p_enabled then 'delegation_on' else 'delegation_off' end,
          format('SB-874 kill switch: JARVIS L3 delegation %s by Jason in his app (was %s) | note: %s',
                 case when p_enabled then 'switched ON' else 'switched OFF' end, coalesce(v_was::text, 'null'),
                 coalesce(nullif(btrim(coalesce(p_note, '')), ''), '-'))) ;
  return jsonb_build_object('jarvis_delegation_enabled', p_enabled, 'was', v_was, 'audit_id', v_id) ;
end
$fn$;
create function public.enforce_authority_tables_jason_only()
 returns trigger
 language plpgsql
 security definer
 set search_path to ''
as $fn$
begin
  -- SB-874 M1 P0-3 (QA C3): authority_levels and authority_action_map change only from Jason's own login. No override
  -- door: ddl_arm_override does not open it. Changing the rule needs DDL on these protected tables (ddl_guard) in an L4
  -- migration on Jason's words; H15 pins this function and its four triggers.
  if public.is_jason_session() then
    if tg_level = 'STATEMENT' then return null ; end if ;
    if tg_op = 'DELETE' then return old ; end if ;
    return new ;
  end if ;
  raise exception 'SB-874 P0-3: % on public.% is Jason''s alone (his own login). Nothing was changed. Do not retry: ask Jason in the digest.', tg_op, tg_table_name
    using errcode = '42501' ;
end
$fn$;
create function public.enforce_authority_floor()
 returns trigger
 language plpgsql
 security definer
 set search_path to ''
as $fn$
declare
  v_def_new integer ;
  v_def_old integer ;
  v_raise   integer ;
begin
  -- SB-874 M1 P0-4 (QA H, AC5): no level games. A new ticket filed below its category's default level is raised to it
  -- (server-stamped in meta.floor_raised). On an update, lowering authority_level, clearing it, or changing the category
  -- so that the higher of level and category default drops, is Jason's alone; a category change that lifts the default
  -- above the level raises the level with it. Escalation reasons (meta.escalation_reasons) are sticky: any writer may add
  -- one, only Jason removes one. Raising is always allowed.
  select m.default_level into v_def_new from public.authority_action_map m where m.action_category = new.action_category ;
  if tg_op = 'UPDATE' and not public.is_jason_session() then
    if old.authority_level is not null
       and (new.authority_level is null or new.authority_level < old.authority_level) then
      raise exception 'SB-874 P0-4: ticket % authority level L% cannot be lowered or cleared (to %) except by Jason. Nothing was changed.',
        coalesce(new.ticket_code, new.id::text), old.authority_level, coalesce(new.authority_level::text, 'null') using errcode = '42501' ;
    end if ;
    if new.action_category is distinct from old.action_category then
      select m.default_level into v_def_old from public.authority_action_map m where m.action_category = old.action_category ;
      if greatest(coalesce(new.authority_level, -1), coalesce(v_def_new, -1)) < greatest(coalesce(old.authority_level, -1), coalesce(v_def_old, -1)) then
        raise exception 'SB-874 P0-4: ticket % category % to % lowers its floor (L% to L%); only Jason makes that change. Nothing was changed.',
          coalesce(new.ticket_code, new.id::text), coalesce(old.action_category, 'null'), coalesce(new.action_category, 'null'),
          greatest(coalesce(old.authority_level, -1), coalesce(v_def_old, -1)), greatest(coalesce(new.authority_level, -1), coalesce(v_def_new, -1)) using errcode = '42501' ;
      end if ;
    end if ;
    if jsonb_typeof(old.meta -> 'escalation_reasons') = 'array'
       and exists (select 1 from jsonb_array_elements_text(old.meta -> 'escalation_reasons') r (x)
                    where not (case when jsonb_typeof(new.meta -> 'escalation_reasons') = 'array' then new.meta -> 'escalation_reasons' else '[]'::jsonb end) ? r.x) then
      raise exception 'SB-874 P0-4: ticket % escalation reasons are sticky; only Jason removes one. Nothing was changed.', coalesce(new.ticket_code, new.id::text) using errcode = '42501' ;
    end if ;
  end if ;
  if new.authority_level is not null and v_def_new is not null and new.authority_level < v_def_new
     and (tg_op = 'INSERT' or new.authority_level is distinct from old.authority_level or new.action_category is distinct from old.action_category) then
    v_raise := new.authority_level ;
    new.authority_level := v_def_new ;
    new.meta := coalesce(new.meta, '{}'::jsonb) || jsonb_build_object('floor_raised',
                  jsonb_build_object('from', v_raise, 'to', v_def_new, 'category', new.action_category, 'at', now(), 'by', 'enforce_authority_floor (SB-874 P0-4)')) ;
  end if ;
  return new ;
end
$fn$;
create function public.enforce_governance_audit_insert()
 returns trigger
 language plpgsql
 security definer
 set search_path to ''
as $fn$
declare
  -- Writer frames (SB-770 fix1 pattern): the frame right under this trigger must be one of these functions running the
  -- statement whose text md5 is pinned here. Pinned statements end where a quoted alias cannot follow, except the two
  -- marked RETURNING below (residual, design v3 section 4.2). Editing a pinned statement needs this list updated with it.
  c_sig constant text[] := array['public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', 'public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)', 'public.ddl_arm_override(uuid,text,timestamp with time zone)', 'public.audit_approval_decision()', 'public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)', 'public.audit_record_binding(uuid,text,text,text,text,numeric)', 'public.phb_set_jarvis_delegation(boolean,text)', 'public.audit_authority_governance()', 'public.audit_authority_governance()', 'public.audit_approval_reversal()'] ;
  c_md5 constant text[] := array['8fe1c68dded00604e97596e4273d57a6', '30c59d878cec5ae14330623dec23f684', 'babe007482ec6e53644e0c2fd40523c2', '07bc17ccdfa02a8119c0a723b64c583f', '906cfeee769a1a95f8f947d05ec761e5', 'e5a191b5fabdc5ecd5e0a70a1f90eea0', '486b737b72ca5fa3828641c34ee742f0', '97b6de13ff2cd504a8959c2415736193', '7cf0f78042c3e0e17ec552afa46553fe', '180e439afca980b1c6449db8b4ae9d51'] ;
  c_who constant text[] := array['decide_work_item_chat', 'signoff_test_case_uat', 'ddl_arm_override', 'audit_approval_decision', 'audit_record_jason_decision', 'audit_record_binding', 'phb_set_jarvis_delegation', 'audit_authority_governance', 'audit_authority_governance', 'audit_approval_reversal'] ;
  v_by    text := coalesce(new.decided_by, '') ;
  v_notes text := coalesce(new.notes, '') ;
  v_ctx   text ;
  v_cut   integer ;
  v_frame text ;
  v_ov    text ;
  v_quote text ;
  v_names_tok boolean := false ;
  v_basis_ok  boolean := false ;
  i       integer ;
begin
  -- SB-874 P0-2 (QA C2). (1) created_at is the server's: a supplied value is overwritten, never trusted.
  new.created_at := now() ;

  get diagnostics v_ctx = pg_context ;
  v_ctx := substr(v_ctx, position(E'\n' in v_ctx) + 1) ;
  if left(v_ctx, 15) = 'SQL statement "' then
    for i in 1 .. array_length(c_sig, 1) loop
      v_cut := position(E'"\nPL/pgSQL function ' || c_sig[i] || ' line ' in v_ctx) ;
      -- v2.2 (QA D13): every entry is schema-qualified (the trusted writers run with search_path '', so plpgsql always names
      -- them public.<name>(); a copy elsewhere prints its own schema). The unqualified branch below is kept only as defence
      -- in depth and matches nothing in the list.
      if v_cut > 16 and md5(substr(v_ctx, 16, v_cut - 16)) = c_md5[i]
         and (left(c_sig[i], 7) = 'public.'
              or not exists (select 1 from pg_catalog.pg_proc p
                              where p.proname = split_part(c_sig[i], '(', 1) and p.pronamespace <> 'public'::regnamespace)) then
        v_frame := c_who[i] ;
        exit ;
      end if ;
    end loop ;
  end if ;

  -- (2) reserved notes prefixes: the server reads these rows, so each has exactly one writer
  if v_notes like 'SB-778 DDL override armed |%' and v_frame is distinct from 'ddl_arm_override' then
    raise exception 'SB-874 P0-2: an "SB-778 DDL override armed" row is written only by public.ddl_arm_override. Nothing was written.' using errcode = '42501' ;
  end if ;
  if v_notes like 'DL-1 BINDING%' and v_frame is distinct from 'audit_record_binding' then
    raise exception 'SB-874 P0-2: a DL-1 BINDING row is written only by public.audit_record_binding(work_item, scope, package, files, evidence, confidence). Nothing was written.' using errcode = '42501' ;
  end if ;
  if v_notes like 'JARVIS L3 decision |%' and v_frame is distinct from 'decide_work_item_jarvis' then
    raise exception 'SB-874 P0-2: a "JARVIS L3 decision" row is written only by public.decide_work_item_jarvis. Nothing was written.' using errcode = '42501' ;
  end if ;
  -- v2 (QA D12): the kill-switch record is read back by H17 (switch state = Jason's last setter row), so it has one writer
  if v_notes like 'SB-874 kill switch:%' and v_frame is distinct from 'phb_set_jarvis_delegation' then
    raise exception 'SB-874 P0-2: an "SB-874 kill switch" row is written only by public.phb_set_jarvis_delegation (Jason''s login). Nothing was written.' using errcode = '42501' ;
  end if ;
  -- (3) rows a migration writes under its own override: a row that names the ddl override token armed in this
  -- transaction is labelled by that token's basis (JARVIS for the DL-1 text, Jason only for his own words; GR-1 v3 rule E).
  -- An H15 holder pin row must be such a row.
  -- v2.1 (QA D14): the token counts only with its own arm row (one writer: ddl_arm_override) from this transaction.
  v_ov := coalesce(current_setting('supabrain.ddl_override', true), '') ;
  if v_ov <> '' then
    select t.quote into v_quote from public.ddl_override_tokens t
     where t.id::text = v_ov and t.txid = txid_current()
       and exists (select 1 from public.governance_audit a
                    where a.notes like 'SB-778 DDL override armed | token ' || v_ov || ' |%'
                      and a.created_at = now() and a.work_item_id is not distinct from t.work_item_id) ;
    -- v2.2 (QA D19): and the citing row is on the token's own work item
    v_names_tok := v_quote is not null and strpos(v_notes, '| override token ' || v_ov || ' |') > 0
                   and new.work_item_id is not distinct from (select t.work_item_id from public.ddl_override_tokens t where t.id::text = v_ov) ;
    v_basis_ok := v_names_tok
                  and ((v_by = 'Jason Paulsen' and md5(v_quote) <> 'f5dc18f5f1e55dc85dd50448e802385b')
                    or (v_by = 'JARVIS — Master Orchestrator' and md5(v_quote) = 'f5dc18f5f1e55dc85dd50448e802385b')) ;
  end if ;
  if v_notes like 'H15 holder pin |%' then
    if not v_names_tok then
      raise exception 'SB-874 P0-2: an H15 holder pin row must name the ddl override token armed in this transaction. Nothing was written.' using errcode = '42501' ;
    end if ;
    if not v_basis_ok then
      raise exception 'SB-874 P0-2: an H15 holder pin row is labelled by its token''s basis (JARVIS for the DL-1 text, Jason only for his own words); got %. Nothing was written.', v_by using errcode = '42501' ;
    end if ;
    return new ;
  end if ;

  -- (4) Jason's name: only his own login, or a server writer that records his words or his own app actions
  if v_by ~* 'jason' then
    if v_frame in ('audit_approval_decision', 'audit_approval_reversal', 'audit_authority_governance', 'audit_record_jason_decision', 'ddl_arm_override', 'decide_work_item_chat', 'signoff_test_case_uat') or v_basis_ok then
      return new ;
    end if ;
    if public.is_jason_session() then
      return new ;
    end if ;
    raise exception 'SB-874 P0-2: a governance_audit row in Jason''s name (decided_by "%") is written only by his own login or by a server writer. To record his words from an attended chat use public.audit_record_jason_decision(work_item, level, category, decision, quote, said_at, notes). Nothing was written.', v_by
      using errcode = '42501' ;
  end if ;

  -- (5) everything else: agents (JARVIS included) write rows in their own name. The server cannot tell agents apart (all
  -- connect as postgres), so this stays detective: PE sampling and H17.
  return new ;
end
$fn$;
create function public.enforce_ddl_override_tokens_write()
 returns trigger
 language plpgsql
 security definer
 set search_path to ''
as $fn$
declare
  -- SB-874 M1 v2.1 (QA D14): ddl_override_tokens is the evidence every override rests on (ddl_guard's token check, the
  -- governance_audit insert guard's rule 3, the H15 holder-pin rule, pe-daily G3). Its rows are written only by
  -- public.ddl_arm_override (its token INSERT, statement md5 pinned here) and change only when public.ddl_guard counts
  -- a use (its UPDATE, md5 pinned here: used_count + 1 and last_used, nothing else). Never deleted or truncated.
  -- Editing either statement needs its md5 updated here in the same migration (fail closed).
  c_arm_md5   constant text := 'a5c14fd77d89d85919d403ad0b99e72a' ;
  c_guard_md5 constant text := '7677e9b12bed079d8346f87f726f421f' ;
  v_ctx text ;
  v_cut integer ;
begin
  if tg_level = 'STATEMENT' or tg_op = 'DELETE' then
    raise exception 'SB-874 D14: ddl_override_tokens is append-only evidence; % is refused. Nothing was changed.', tg_op using errcode = '42501' ;
  end if ;
  get diagnostics v_ctx = pg_context ;
  v_ctx := substr(v_ctx, position(E'\n' in v_ctx) + 1) ;
  if tg_op = 'INSERT' then
    v_cut := position(E'"\nPL/pgSQL function public.ddl_arm_override(uuid,text,timestamp with time zone) line ' in v_ctx) ;
    if left(v_ctx, 15) = 'SQL statement "' and v_cut > 16 and md5(substr(v_ctx, 16, v_cut - 16)) = c_arm_md5 then
      new.txid       := txid_current() ;
      new.armed_at   := now() ;
      new.used_count := 0 ;
      new.last_used  := null ;
      return new ;
    end if ;
    raise exception 'SB-874 D14: a ddl_override_tokens row is written only by public.ddl_arm_override. Nothing was written.' using errcode = '42501' ;
  end if ;
  v_cut := position(E'"\nPL/pgSQL function public.ddl_guard() line ' in v_ctx) ;
  if left(v_ctx, 15) = 'SQL statement "' and v_cut > 16 and md5(substr(v_ctx, 16, v_cut - 16)) = c_guard_md5
     and new.used_count = old.used_count + 1
     and (to_jsonb(new) - 'used_count' - 'last_used') = (to_jsonb(old) - 'used_count' - 'last_used') then
    return new ;
  end if ;
  raise exception 'SB-874 D14: a ddl_override_tokens row changes only when ddl_guard counts a use (used_count + 1, last_used). Nothing was changed.' using errcode = '42501' ;
end
$fn$;
-- v2.3 (PE 27fb7f90, SB-863 default-privilege gap): every new function is revoked from public, anon, authenticated and
-- service_role explicitly, then granted to exactly its callers, so its ACL is the same whatever the project's default
-- privileges are (TEST grants service_role on new public functions, production does not). The post-check expects that ACL.
revoke execute on function public.phb_dl1_quote_class(text) from public, anon, authenticated, service_role;
grant execute on function public.phb_dl1_quote_class(text) to service_role;
revoke execute on function public.phb_is_test_env() from public, anon, authenticated, service_role;
grant execute on function public.phb_is_test_env() to service_role;
revoke execute on function public.phb_effective_level(public.work_items) from public, anon, authenticated, service_role;
grant execute on function public.phb_effective_level(public.work_items) to service_role;
grant execute on function public.phb_effective_level(public.work_items) to authenticated;
revoke execute on function public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text) from public, anon, authenticated, service_role;
grant execute on function public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text) to service_role;
revoke execute on function public.audit_record_binding(uuid,text,text,text,text,numeric) from public, anon, authenticated, service_role;
grant execute on function public.audit_record_binding(uuid,text,text,text,text,numeric) to service_role;
revoke execute on function public.phb_set_jarvis_delegation(boolean,text) from public, anon, authenticated, service_role;
grant execute on function public.phb_set_jarvis_delegation(boolean,text) to service_role;
grant execute on function public.phb_set_jarvis_delegation(boolean,text) to authenticated;
revoke execute on function public.enforce_authority_tables_jason_only() from public, anon, authenticated, service_role;
revoke execute on function public.enforce_authority_floor() from public, anon, authenticated, service_role;
revoke execute on function public.enforce_governance_audit_insert() from public, anon, authenticated, service_role;
revoke execute on function public.enforce_ddl_override_tokens_write() from public, anon, authenticated, service_role;

-- 3b QA D1 (v2): the three audit trigger functions whose pinned INSERTs the insert guard trusts refuse to run for any
--   relation but public.work_items (a temp table or view with the same columns could otherwise mint rows in Jason's
--   name). Their INSERT text is unchanged, so the guard's writer-statement md5s are unchanged. Edited in place by exact
--   anchors from the byte-exact live bodies (each found once), md5 asserted before and after.
do $edit_audit_approval_decision$
declare
  v_def text;
  v_old text[] := array[
    $o0$  v_by    text ;
begin
$o0$];
  v_new text[] := array[
    $n0$  v_by    text ;
begin
  -- SB-874 M1 v2 (QA D1): a row trigger of public.work_items only. Fired from any other relation (a temp table with the
  -- same columns, a view) its pinned INSERT below would write a governance_audit row the insert guard trusts as this
  -- writer's. The INSERT text is unchanged, so the guard's statement md5 for it is unchanged.
  if tg_relid is distinct from 'public.work_items'::regclass or tg_level <> 'ROW' or tg_when <> 'AFTER' or tg_op not in ('UPDATE') then
    raise exception 'SB-874 D1: audit_approval_decision() runs only as an AFTER row trigger of public.work_items (fired by % on %.%). Nothing was written.', tg_name, tg_table_schema, tg_table_name using errcode = '42501' ;
  end if ;
$n0$];
  v_props text;
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_decision()'::regprocedure) is distinct from 'ce022c336ac73a8903f93c32a8e4ec92' then
    raise exception 'SB-874 M1: audit_approval_decision is not ce022c33 before the edit';
  end if;
  v_props := (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_decision()'::regprocedure);
  v_def := pg_catalog.pg_get_functiondef('public.audit_approval_decision()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M1: audit_approval_decision edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_decision()'::regprocedure) is distinct from '2729a2831df352032a1c53461d609810' then
    raise exception 'SB-874 M1: audit_approval_decision md5 after the edit is not 2729a283';
  end if;
  if (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_decision()'::regprocedure) is distinct from v_props then
    raise exception 'SB-874 M1: audit_approval_decision properties changed by the edit';
  end if;
end
$edit_audit_approval_decision$;

do $edit_audit_authority_governance$
declare
  v_def text;
  v_old text[] := array[
    $o0$ SET search_path TO 'public'
$o0$,
    $o1$BEGIN
  -- SB-563: every cancellation and reopen is audited$o1$,
    $o2$THEN
    INSERT INTO governance_audit ($o2$,
    $o3$ELSE 'auto' END ;
  INSERT INTO governance_audit ($o3$];
  v_new text[] := array[
    $n0$ SET search_path TO ''
$n0$,
    $n1$BEGIN
  -- SB-874 M1 v2 (QA D1): a row trigger of public.work_items only. Fired from any other relation (a temp table with the
  -- same columns, a view) its pinned INSERT below would write a governance_audit row the insert guard trusts as this
  -- writer's. (Its two INSERTs are schema-qualified since v2.2; the guard pins their new statement md5s.)
  IF TG_RELID IS DISTINCT FROM 'public.work_items'::regclass OR TG_LEVEL <> 'ROW' OR TG_WHEN <> 'AFTER' OR TG_OP NOT IN ('INSERT', 'UPDATE') THEN
    RAISE EXCEPTION 'SB-874 D1: audit_authority_governance() runs only as an AFTER row trigger of public.work_items (fired by % on %.%). Nothing was written.', TG_NAME, TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE = '42501' ;
  END IF ;
  -- SB-874 M1 v2.2 (QA D13): search_path '' (plpgsql then always names this function public.audit_authority_governance()
  -- in a frame, so no copy elsewhere can match the insert guard's frame), governance_audit schema-qualified below.
  -- SB-563: every cancellation and reopen is audited$n1$,
    $n2$THEN
    INSERT INTO public.governance_audit ($n2$,
    $n3$ELSE 'auto' END ;
  INSERT INTO public.governance_audit ($n3$];
  v_props text;
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure) is distinct from 'b416b0392e5339a59b5ed19ca25507d5' then
    raise exception 'SB-874 M1: audit_authority_governance is not b416b039 before the edit';
  end if;
  v_props := (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure);
  v_def := pg_catalog.pg_get_functiondef('public.audit_authority_governance()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M1: audit_authority_governance edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure) is distinct from '1f61ea7d0310e35e2dc4bf769ebc5ac1' then
    raise exception 'SB-874 M1: audit_authority_governance md5 after the edit is not 1f61ea7d';
  end if;
  if (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure)
     is distinct from pg_catalog.split_part(v_props, '|', 1) || '|' || pg_catalog.split_part(v_props, '|', 2) || '|' || pg_catalog.split_part(v_props, '|', 4) || '|' || pg_catalog.split_part(v_props, '|', 5)
     or (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure) is distinct from $cfg${"search_path=\"\""}$cfg$ then
    raise exception 'SB-874 M1: audit_authority_governance properties after the edit are not the expected ones (search_path empty, all else unchanged)';
  end if;
end
$edit_audit_authority_governance$;

do $edit_audit_approval_reversal$
declare
  v_def text;
  v_old text[] := array[
    $o0$ SET search_path TO 'public'
$o0$,
    $o1$BEGIN
  IF NOT (OLD.approval_status IN ('approved','rejected')$o1$];
  v_new text[] := array[
    $n0$ SET search_path TO ''
$n0$,
    $n1$BEGIN
  -- SB-874 M1 v2 (QA D1): a row trigger of public.work_items only. Fired from any other relation (a temp table with the
  -- same columns, a view) its pinned INSERT below would write a governance_audit row the insert guard trusts as this
  -- writer's. The INSERT text is unchanged, so the guard's statement md5 for it is unchanged.
  IF TG_RELID IS DISTINCT FROM 'public.work_items'::regclass OR TG_LEVEL <> 'ROW' OR TG_WHEN <> 'AFTER' OR TG_OP NOT IN ('UPDATE') THEN
    RAISE EXCEPTION 'SB-874 D1: audit_approval_reversal() runs only as an AFTER row trigger of public.work_items (fired by % on %.%). Nothing was written.', TG_NAME, TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE = '42501' ;
  END IF ;
  -- SB-874 M1 v2.2 (QA D13): search_path '' (always printed public.audit_approval_reversal() in a frame); its INSERT was
  -- already schema-qualified, so its statement md5 is unchanged.
  IF NOT (OLD.approval_status IN ('approved','rejected')$n1$];
  v_props text;
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_reversal()'::regprocedure) is distinct from 'b056e2c98c33774a8e14822331fa94e0' then
    raise exception 'SB-874 M1: audit_approval_reversal is not b056e2c9 before the edit';
  end if;
  v_props := (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_reversal()'::regprocedure);
  v_def := pg_catalog.pg_get_functiondef('public.audit_approval_reversal()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M1: audit_approval_reversal edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_reversal()'::regprocedure) is distinct from '40893ec27153a52f470d7545f790cd28' then
    raise exception 'SB-874 M1: audit_approval_reversal md5 after the edit is not 40893ec2';
  end if;
  if (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_reversal()'::regprocedure)
     is distinct from pg_catalog.split_part(v_props, '|', 1) || '|' || pg_catalog.split_part(v_props, '|', 2) || '|' || pg_catalog.split_part(v_props, '|', 4) || '|' || pg_catalog.split_part(v_props, '|', 5)
     or (select p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_reversal()'::regprocedure) is distinct from $cfg${"search_path=\"\""}$cfg$ then
    raise exception 'SB-874 M1: audit_approval_reversal properties after the edit are not the expected ones (search_path empty, all else unchanged)';
  end if;
end
$edit_audit_approval_reversal$;


-- 4 triggers (protected tables: each CREATE TRIGGER uses the override)
create trigger enforce_authority_tables_jason_only before insert or update or delete on public.authority_levels
  for each row execute function public.enforce_authority_tables_jason_only();
create trigger enforce_authority_tables_jason_only_truncate before truncate on public.authority_levels
  for each statement execute function public.enforce_authority_tables_jason_only();
create trigger enforce_authority_tables_jason_only before insert or update or delete on public.authority_action_map
  for each row execute function public.enforce_authority_tables_jason_only();
create trigger enforce_authority_tables_jason_only_truncate before truncate on public.authority_action_map
  for each statement execute function public.enforce_authority_tables_jason_only();
create trigger enforce_ab_authority_floor before insert or update on public.work_items
  for each row execute function public.enforce_authority_floor();
create trigger enforce_governance_audit_insert before insert on public.governance_audit
  for each row execute function public.enforce_governance_audit_insert();
-- v2.1 (QA D14): ddl_override_tokens: rows only from ddl_arm_override, changes only from ddl_guard, never deleted
create trigger enforce_ddl_override_tokens_write before insert or update or delete on public.ddl_override_tokens
  for each row execute function public.enforce_ddl_override_tokens_write();
create trigger enforce_ddl_override_tokens_write_truncate before truncate on public.ddl_override_tokens
  for each statement execute function public.enforce_ddl_override_tokens_write();

-- 5 attribution correction, only when this transaction was armed with the DL-1 text (TEST): the arm row above was
--   written by ddl_arm_override 9f7d34fd as 'Jason Paulsen' before step 1 replaced it. JARVIS's own name, no reserved prefix.
insert into public.governance_audit (user_id, work_item_id, authority_level, action_category, decided_by, decision, notes)
select a.user_id, a.work_item_id, a.authority_level, a.action_category, 'JARVIS — Master Orchestrator', 'approved',
       'ATTRIBUTION CORRECTION (SB-874 M1, written by the migration): governance_audit ' || a.id::text
       || ' (SB-778 DDL override armed, token ' || t.id::text || ') was written by ddl_arm_override 9f7d34fd as ''Jason Paulsen''. '
       || 'Its quote is the DL-1 text (md5 f5dc18f5), so it is JARVIS''s decision under DL-1 point 1 (governance_audit 4d4ad087), not Jason''s words. '
       || 'From this migration on, ddl_arm_override 0bc14df5 labels such arms JARVIS itself.'
  from public.ddl_override_tokens t
  join public.governance_audit a on a.work_item_id = t.work_item_id and a.created_at = t.armed_at
                                 and a.notes like 'SB-778 DDL override armed | token ' || t.id::text || ' |%'
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override')
   and t.txid = pg_catalog.txid_current()
   and pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b';

-- 6 H15 re-pin in the same transaction (SB-877 R1): ddl_arm_override -> 0bc14df5, the six new M1 functions and
--   phb_set_jarvis_delegation pinned, and the M1 triggers pinned. pe_ is protected (GR-1), so this uses the override.
do $holder_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$      ('public.ddl_arm_override(uuid,text,timestamp with time zone)', '9f7d34fdde0a30ab47870bd8e9d2386b')
    -- SB-876 GR-1: the pin holder itself.$o0$,
    $o1$                                        and pg_catalog.to_regclass('_env.marker') is not null)))$o1$,
    $o2$    select g.tbl, g.tgname, g.fn, t.tgenabled::text as enabled, tp.proname::text as live_fn
    from (values
      ('public.test_cases', 'trg_uat_guard', 'enforce_uat_guard'),
      ('public.work_items', 'trg_done_gate_l4', 'enforce_l4_acceptance_gate'),
      ('public.work_items', 'enforce_human_approval', 'enforce_human_approval')) as g (tbl, tgname, fn)$o2$,
    $o3$           else 'tgenabled ' || g.enabled || ', pinned O' end$o3$,
    $o4$
    from h15_tg g where g.enabled is distinct from 'O' or g.live_fn is distinct from g.fn
$o4$,
    $o5$      and not exists (select 1 from h15_tg g where g.enabled is distinct from 'O' or g.live_fn is distinct from g.fn)$o5$];
  v_new text[] := array[
    $n0$      ('public.ddl_arm_override(uuid,text,timestamp with time zone)', '0bc14df5a8c4cf965c542edd916f65ed'),
      -- SB-874 M1 (sb874_p0_hardening): the governance_audit insert guard, the authority-table and floor guards, the
      -- effective-level function, the two server writers, the DL-1 quote class and TEST environment helpers (QA D3, D7),
      -- the three audit trigger functions the insert guard trusts (QA D1, D4) and the kill-switch setter.
      ('public.enforce_governance_audit_insert()', 'bb1bdf5eafc63028fbe315c8ae714032'),
      ('public.enforce_authority_tables_jason_only()', 'c054adf7f49cdb5f70e60e8acac864b3'),
      ('public.enforce_authority_floor()', 'c4b0dd161bb869cb127b2425820022c2'),
      ('public.phb_effective_level(public.work_items)', 'cea85857bf6dd6b1b33826cdb79897d7'),
      ('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)', '65077e6fa0f7e22f83edafab53a11144'),
      ('public.audit_record_binding(uuid,text,text,text,text,numeric)', '222c844bcee9b59b2793c32d371351b0'),
      ('public.phb_dl1_quote_class(text)', '13a4628e079995c309cda873c8ca2f76'),
      ('public.phb_is_test_env()', '6f7f6c1a9b34e6720b0e162f04faaa85'),
      ('public.enforce_ddl_override_tokens_write()', '651353fc62142266faba7172032b3359'),
      ('public.audit_approval_decision()', '2729a2831df352032a1c53461d609810'),
      ('public.audit_authority_governance()', '1f61ea7d0310e35e2dc4bf769ebc5ac1'),
      ('public.audit_approval_reversal()', '40893ec27153a52f470d7545f790cd28'),
      ('public.governance_audit_append_only()', '6501dba4d12c1e19b9d5d9ac70086456'),
      ('public.phb_set_jarvis_delegation(boolean,text)', 'b3fa6b3e4c4550abbaef6732aaf2bf85')
    -- SB-876 GR-1: the pin holder itself.$n0$,
    $n1$                                        and public.phb_is_test_env()))   -- SB-874 M1 (QA D7): marker AND TEST's system identifier
                                  -- SB-874 M1 v2.1 (QA D14): the token counts only with its own arm row (one writer, ddl_arm_override)
                                  and exists (select 1 from governance_audit aa
                                               where aa.notes like 'SB-778 DDL override armed | token ' || t.id::text || ' |%'
                                                 and aa.created_at = t.armed_at and aa.work_item_id is not distinct from t.work_item_id))$n1$,
    $n2$    select g.tbl, g.tgname, g.fn, g.pin_state, t.tgenabled::text as enabled, tp.proname::text as live_fn
    from (values
      ('public.test_cases', 'trg_uat_guard', 'enforce_uat_guard', 'O'),
      ('public.work_items', 'trg_done_gate_l4', 'enforce_l4_acceptance_gate', 'O'),
      ('public.work_items', 'enforce_human_approval', 'enforce_human_approval', 'O'),
      -- SB-874 M1 (sb874_p0_hardening): the M1 guards, and the three audit triggers whose INSERTs the insert guard
      -- trusts (QA D4). The 4th value is the pinned tgenabled: 'O' here; 'A' (ENABLE ALWAYS) only if Jason takes the
      -- D2-A option (sb874_d2a_triggers_always), which re-pins it in its own migration.
      ('public.governance_audit', 'enforce_governance_audit_insert', 'enforce_governance_audit_insert', 'O'),
      ('public.authority_levels', 'enforce_authority_tables_jason_only', 'enforce_authority_tables_jason_only', 'O'),
      ('public.authority_levels', 'enforce_authority_tables_jason_only_truncate', 'enforce_authority_tables_jason_only', 'O'),
      ('public.authority_action_map', 'enforce_authority_tables_jason_only', 'enforce_authority_tables_jason_only', 'O'),
      ('public.authority_action_map', 'enforce_authority_tables_jason_only_truncate', 'enforce_authority_tables_jason_only', 'O'),
      ('public.work_items', 'enforce_ab_authority_floor', 'enforce_authority_floor', 'O'),
      ('public.work_items', 'audit_approval_decision', 'audit_approval_decision', 'O'),
      ('public.work_items', 'trg_audit_authority_governance', 'audit_authority_governance', 'O'),
      ('public.work_items', 'audit_approval_reversal', 'audit_approval_reversal', 'O'),
      ('public.ddl_override_tokens', 'enforce_ddl_override_tokens_write', 'enforce_ddl_override_tokens_write', 'O'),
      ('public.ddl_override_tokens', 'enforce_ddl_override_tokens_write_truncate', 'enforce_ddl_override_tokens_write', 'O'),
      ('public.governance_audit', 'trg_governance_audit_append_only', 'governance_audit_append_only', 'O'),
      ('public.governance_audit', 'trg_governance_audit_no_truncate', 'governance_audit_append_only', 'O')) as g (tbl, tgname, fn, pin_state)$n2$,
    $n3$           else 'tgenabled ' || g.enabled || ', pinned ' || g.pin_state end$n3$,
    $n4$
    from h15_tg g where g.enabled is distinct from g.pin_state or g.live_fn is distinct from g.fn
$n4$,
    $n5$      and not exists (select 1 from h15_tg g where g.enabled is distinct from g.pin_state or g.live_fn is distinct from g.fn)$n5$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)
     is distinct from 'c8cde5665b38507db8bce0e526a3e412' then
    raise exception 'SB-874 M1: holder is not c8cde566 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M1: holder edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)
     is distinct from 'da61b11a5dce3dbda95bc51db98ff706' then
    raise exception 'SB-874 M1: holder md5 after the edit is not da61b11a';
  end if;
end
$holder_edit$;

-- 7 the holder pin row (append-only governance_audit; names the override token armed in this transaction; the new
--   governance_audit insert guard checks the label against the token's basis at write time, H15 checks it at read time)
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 4, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 da61b11a5dce3dbda95bc51db98ff706 | SB-874 M1 migration sb874_p0_hardening: '
       || 'ddl_arm_override 9f7d34fd -> 0bc14df5, H15 pins 24 functions and 16 triggers, pe_governance_drift_checks c8cde566 -> da61b11a | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b'
               then 'DL-1 standing instruction point 1, TEST build (governance_audit 4d4ad087)'
               else 'Jason''s apply words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override')
   and t.txid = pg_catalog.txid_current();

-- P1 post-checks; any failure rolls the whole migration back. Negative proofs run in rolled-back subtransactions.
do $post$
declare
  v_bad    text;
  v_tok    text := pg_catalog.current_setting('supabrain.ddl_override');
  v_wi     uuid;
  v_quote  text;
  v_said   timestamptz;
  v_dl1    boolean;
  v_fail   text[] := '{}';
  v_state  text;
  v_msg    text;
  v_res    text;
  v_ts     timestamptz;
  v_viol   integer;
  v_pass   integer;
  v_c      uuid;
  v_n      integer;
  v_proof  text;
  v_errs   text[] := '{}';
  v_done   boolean := false;
begin
  select t.work_item_id, t.quote, t.said_at into v_wi, v_quote, v_said from public.ddl_override_tokens t where t.id::text = v_tok;
  v_dl1 := pg_catalog.md5(v_quote) = 'f5dc18f5f1e55dc85dd50448e802385b';
  -- QA D7: the environment helper agrees with the file's own gate (TEST file: DL-1 and TEST; production file: Jason's words)
  if public.phb_is_test_env() is distinct from v_dl1 then v_fail := v_fail || 'phb_is_test_env_disagrees_with_the_header'::text; end if;

  -- P0-2: forged rows are refused; a supplied created_at is overwritten
  begin
    insert into public.governance_audit (work_item_id, decided_by, decision, notes) values (v_wi, 'Jason Paulsen', 'approved', 'SB-874 M1 probe: forged Jason row');
    v_fail := v_fail || 'p0_2_jason_row_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-2:%$x$ then v_fail := v_fail || ('p0_2_jason_row:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    insert into public.governance_audit (work_item_id, decided_by, decision, notes) values (v_wi, 'Recorded for jason paulsen', 'approved', 'SB-874 M1 probe');
    v_fail := v_fail || 'p0_2_jason_variant_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-2:%$x$ then v_fail := v_fail || ('p0_2_jason_variant:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    insert into public.governance_audit (work_item_id, decided_by, decision, notes) values (v_wi, 'JARVIS — Master Orchestrator', 'approved', 'DL-1 BINDING (JARVIS decision) | scope TEST | forged');
    v_fail := v_fail || 'p0_2_binding_row_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-2:%$x$ then v_fail := v_fail || ('p0_2_binding_row:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    insert into public.governance_audit (work_item_id, decided_by, decision, notes) values (v_wi, 'JARVIS — Master Orchestrator', 'approved', 'JARVIS L3 decision | forged');
    v_fail := v_fail || 'p0_2_l3_row_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-2:%$x$ then v_fail := v_fail || ('p0_2_l3_row:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    insert into public.governance_audit (work_item_id, decided_by, decision, notes) values (v_wi, 'JARVIS — Master Orchestrator', 'approved', 'SB-778 DDL override armed | token forged | quote: x');
    v_fail := v_fail || 'p0_2_arm_row_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-2:%$x$ then v_fail := v_fail || ('p0_2_arm_row:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    insert into public.governance_audit (work_item_id, decided_by, decision, notes) values (v_wi, 'JARVIS — Master Orchestrator', 'approved', 'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 00000000000000000000000000000000 | forged | override token 00000000-0000-0000-0000-000000000000 |');
    v_fail := v_fail || 'p0_2_pin_row_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-2:%$x$ then v_fail := v_fail || ('p0_2_pin_row:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    if v_dl1 then perform public.audit_record_jason_decision(v_wi, 1, null, 'approved', v_quote, now(), 'probe'); else raise exception using errcode = '22023', message = 'skip'; end if;
    v_fail := v_fail || 'p0_2_jason_writer_dl1_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '22023' then v_fail := v_fail || ('p0_2_jason_writer_dl1:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    perform public.audit_record_jason_decision(v_wi, null, null, 'approved', 'SB-874 M1 probe words', now(), 'probe');
    select a.decided_by into v_res from public.governance_audit a where a.work_item_id = v_wi and a.notes like 'channel: attended chat | recorded_by: JARVIS%%quote: SB-874 M1 probe words';
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm <> 'sb874-probe-rollback' then v_fail := v_fail || ('jason_writer_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 80)); end if;
  end;
  if v_res is distinct from 'Jason Paulsen' then v_fail := v_fail || ('jason_writer_label:' || coalesce(v_res, 'null')); end if;
  v_res := null;

  begin
    insert into public.governance_audit (work_item_id, decided_by, decision, notes, created_at)
    values (v_wi, 'JARVIS — Master Orchestrator', 'notified', 'SB-874 M1 post-check probe (rolled back)', '2001-01-01T00:00:00Z')
    returning created_at into v_ts;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm <> 'sb874-probe-rollback' then v_fail := v_fail || ('created_at_probe:' || sqlstate); end if;
  end;
  if v_ts is distinct from pg_catalog.now() then v_fail := v_fail || 'created_at_not_overwritten'::text; end if;

  -- P0-3: authority tables refuse every agent write (row and truncate triggers)
  begin
    update public.authority_levels set description = description where level = 3;
    v_fail := v_fail || 'p0_3_levels_update_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-3:%$x$ then v_fail := v_fail || ('p0_3_levels_update:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    update public.authority_levels set jarvis_delegation_enabled = true where level = 3;
    v_fail := v_fail || 'p0_3_levels_switch_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-3:%$x$ then v_fail := v_fail || ('p0_3_levels_switch:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    insert into public.authority_action_map (action_category, default_level) values ('sb874_probe', 0);
    v_fail := v_fail || 'p0_3_map_insert_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-3:%$x$ then v_fail := v_fail || ('p0_3_map_insert:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    update public.authority_action_map set jarvis_delegable = true where action_category = 'agent_config_change';
    v_fail := v_fail || 'p0_3_map_update_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-3:%$x$ then v_fail := v_fail || ('p0_3_map_update:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    delete from public.authority_action_map where action_category = 'analysis';
    v_fail := v_fail || 'p0_3_map_delete_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-3:%$x$ then v_fail := v_fail || ('p0_3_map_delete:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    truncate public.authority_action_map cascade;
    v_fail := v_fail || 'p0_3_map_truncate_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-3:%$x$ then v_fail := v_fail || ('p0_3_map_truncate:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    truncate public.authority_levels cascade;
    v_fail := v_fail || 'p0_3_levels_truncate_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 P0-3:%$x$ then v_fail := v_fail || ('p0_3_levels_truncate:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    insert into public.ddl_override_tokens (work_item_id, quote, said_at, txid, app) values (v_wi, 'forged', now(), txid_current(), 'x');
    v_fail := v_fail || 'd14_token_insert_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 D14:%$x$ then v_fail := v_fail || ('d14_token_insert:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    update public.ddl_override_tokens set armed_at = now() - interval '1 day' where id::text = v_tok;
    v_fail := v_fail || 'd14_token_redate_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 D14:%$x$ then v_fail := v_fail || ('d14_token_redate:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    update public.ddl_override_tokens set used_count = used_count + 5 where id::text = v_tok;
    v_fail := v_fail || 'd14_token_update_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 D14:%$x$ then v_fail := v_fail || ('d14_token_update:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    delete from public.ddl_override_tokens where id::text = v_tok;
    v_fail := v_fail || 'd14_token_delete_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 D14:%$x$ then v_fail := v_fail || ('d14_token_delete:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    truncate public.ddl_override_tokens;
    v_fail := v_fail || 'd14_token_truncate_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like $x$SB-874 D14:%$x$ then v_fail := v_fail || ('d14_token_truncate:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;


  -- P0-4: lowering this work item's level is refused
  begin
    update public.work_items set authority_level = authority_level - 1 where id = v_wi and authority_level >= 1;
    v_fail := v_fail || 'p0_4_lowering_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like 'SB-874 P0-4:%' then v_fail := v_fail || ('p0_4_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;

  -- kill switch setter refuses an agent session
  begin
    perform public.phb_set_jarvis_delegation(true, 'SB-874 M1 post-check probe');
    v_fail := v_fail || 'kill_switch_set_by_agent'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' then v_fail := v_fail || ('kill_switch_probe:' || sqlstate); end if;
  end;

  -- ddl_arm_override label rule (same work item, rolled back): DL-1 without a binding refused; DL-1 with a TEST binding
  -- labelled JARVIS; Jason's words labelled Jason
  if v_dl1 then
    begin
      -- on a work item with no binding row in the last hour (a rehearsal may have bound v_wi itself)
      perform public.ddl_arm_override((select w.id from public.work_items w
                                        where not exists (select 1 from public.governance_audit a where a.work_item_id = w.id
                                                            and a.notes like 'DL-1 BINDING%' and a.created_at >= pg_catalog.now() - interval '1 hour')
                                        order by w.id limit 1), v_quote, v_said);
      v_fail := v_fail || 'dl1_arm_without_binding_allowed'::text;
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm = 'sb874-probe-rollback' then null;
      elsif sqlstate <> '42501' or sqlerrm not like 'SB-874: an override armed with the DL-1 text needs%' then v_fail := v_fail || ('dl1_no_binding_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
    end;
    begin
      perform public.audit_record_binding(v_wi, 'TEST', 'SB-874 M1 post-check probe', 'none (probe)', 'probe, rolled back', 0.9);
      perform public.ddl_arm_override(v_wi, v_quote, v_said);
      select a.decided_by into v_res from public.governance_audit a
       where a.work_item_id = v_wi and a.notes like 'SB-778 DDL override armed | token ' || pg_catalog.current_setting('supabrain.ddl_override') || ' |%';
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm <> 'sb874-probe-rollback' then v_fail := v_fail || ('dl1_binding_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 80)); end if;
    end;
    if v_res is distinct from 'JARVIS — Master Orchestrator' then v_fail := v_fail || ('dl1_arm_label:' || coalesce(v_res, 'null')); end if;
  else
    begin
      perform public.ddl_arm_override(v_wi, v_quote, v_said);
      select a.decided_by into v_res from public.governance_audit a
       where a.work_item_id = v_wi and a.notes like 'SB-778 DDL override armed | token ' || pg_catalog.current_setting('supabrain.ddl_override') || ' |%';
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm <> 'sb874-probe-rollback' then v_fail := v_fail || ('jason_arm_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 80)); end if;
    end;
    if v_res is distinct from 'Jason Paulsen' then v_fail := v_fail || ('jason_arm_label:' || coalesce(v_res, 'null')); end if;
  end if;
  -- QA D3: near-DL-1 quotes are refused (TEST, where the token holds the DL-1 text); class of the armed quote
  if v_dl1 then
    if public.phb_dl1_quote_class(v_quote) <> 'exact' then v_fail := v_fail || 'd3_class_not_exact'::text; end if;
    begin
      perform public.ddl_arm_override(v_wi, v_quote || E'\n', v_said);
      v_fail := v_fail || 'd3_trailing_newline_armed'::text;
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm = 'sb874-probe-rollback' then null;
      elsif sqlstate <> '22023' or sqlerrm not like 'SB-874: the quote is close to the DL-1 text%' then v_fail := v_fail || ('d3_trailing_newline:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
    end;
    begin
      perform public.ddl_arm_override(v_wi, pg_catalog.replace(v_quote, E'\n', E'\r\n'), v_said);
      v_fail := v_fail || 'd3_crlf_armed'::text;
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm = 'sb874-probe-rollback' then null;
      elsif sqlstate <> '22023' or sqlerrm not like 'SB-874: the quote is close to the DL-1 text%' then v_fail := v_fail || ('d3_crlf:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
    end;
    begin
      perform public.ddl_arm_override(v_wi, pg_catalog.upper(v_quote), v_said);
      v_fail := v_fail || 'd3_upper_case_armed'::text;
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm = 'sb874-probe-rollback' then null;
      elsif sqlstate <> '22023' or sqlerrm not like 'SB-874: the quote is close to the DL-1 text%' then v_fail := v_fail || ('d3_upper_case:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
    end;
    begin
      perform public.ddl_arm_override(v_wi, pg_catalog.regexp_replace(v_quote, '\s+', ' ', 'g'), v_said);
      v_fail := v_fail || 'd3_collapsed_spaces_armed'::text;
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm = 'sb874-probe-rollback' then null;
      elsif sqlstate <> '22023' or sqlerrm not like 'SB-874: the quote is close to the DL-1 text%' then v_fail := v_fail || ('d3_collapsed_spaces:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
    end;
    begin
      perform public.ddl_arm_override(v_wi, 'Jason said: ' || v_quote || ' Thanks.', v_said);
      v_fail := v_fail || 'd3_embedded_armed'::text;
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm = 'sb874-probe-rollback' then null;
      elsif sqlstate <> '22023' or sqlerrm not like 'SB-874: the quote is close to the DL-1 text%' then v_fail := v_fail || ('d3_embedded:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
    end;
    begin
      perform public.audit_record_jason_decision(v_wi, 1, null, 'approved', v_quote || ' ', pg_catalog.now(), 'SB-874 M1 post-check probe');
      v_fail := v_fail || 'd3_jason_writer_near_allowed'::text;
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm = 'sb874-probe-rollback' then null;
      elsif sqlstate <> '22023' then v_fail := v_fail || ('d3_jason_writer_near:' || sqlstate); end if;
    end;
  else
    if public.phb_dl1_quote_class(v_quote) <> 'other' then v_fail := v_fail || 'd3_jason_words_class_not_other'::text; end if;
  end if;

  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') <> v_tok then
    perform pg_catalog.set_config('supabrain.ddl_override', v_tok, true);
    v_fail := v_fail || 'override_setting_was_not_restored_by_subtransaction_rollback'::text;
  end if;

  -- QA D1: the temp-table writer-frame spoof is refused by each trusted audit trigger function (rolled back)
  begin
    v_n := (select count(*) from public.governance_audit);
    create temp table sb874_d1_probe (like public.work_items) on commit drop;
    create trigger sb874_d1_probe_trg after insert or update on sb874_d1_probe for each row execute function public.audit_approval_decision();
    insert into sb874_d1_probe select * from public.work_items where id = v_wi;
    update sb874_d1_probe set approval_status = 'approved', approved_by = 'Jason Paulsen', approved_at = pg_catalog.now(), status = 'todo';
    if (select count(*) from public.governance_audit) > v_n then v_fail := v_fail || 'd1_audit_approval_decision_wrote_a_row'::text; end if;
    v_fail := v_fail || 'd1_audit_approval_decision_spoof_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like 'SB-874 D1:%' then v_fail := v_fail || ('d1_audit_approval_decision_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    v_n := (select count(*) from public.governance_audit);
    create temp table sb874_d1_probe (like public.work_items) on commit drop;
    create trigger sb874_d1_probe_trg after insert or update on sb874_d1_probe for each row execute function public.audit_authority_governance();
    insert into sb874_d1_probe select * from public.work_items where id = v_wi;
    update sb874_d1_probe set approval_status = 'approved', approved_by = 'Jason Paulsen', approved_at = pg_catalog.now(), status = 'todo';
    if (select count(*) from public.governance_audit) > v_n then v_fail := v_fail || 'd1_audit_authority_governance_wrote_a_row'::text; end if;
    v_fail := v_fail || 'd1_audit_authority_governance_spoof_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like 'SB-874 D1:%' then v_fail := v_fail || ('d1_audit_authority_governance_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    v_n := (select count(*) from public.governance_audit);
    create temp table sb874_d1_probe (like public.work_items) on commit drop;
    create trigger sb874_d1_probe_trg after insert or update on sb874_d1_probe for each row execute function public.audit_approval_reversal();
    insert into sb874_d1_probe select * from public.work_items where id = v_wi;
    update sb874_d1_probe set approval_status = 'approved', approved_by = 'Jason Paulsen', approved_at = pg_catalog.now(), status = 'todo';
    if (select count(*) from public.governance_audit) > v_n then v_fail := v_fail || 'd1_audit_approval_reversal_wrote_a_row'::text; end if;
    v_fail := v_fail || 'd1_audit_approval_reversal_spoof_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like 'SB-874 D1:%' then v_fail := v_fail || ('d1_audit_approval_reversal_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;

  -- QA D6 positive proofs (rolled back): on a real open ticket, (a) JARVIS records Jason's chat approval
  -- (decide_work_item_chat frame), (b) an agent then moves the approved ticket (audit_authority_governance frame: the
  -- 'Jason Paulsen' trigger row production writes ~120 times in 21 days), (c) Jason's chat un-approve (audit_approval_reversal
  -- frame). Every row must be accepted by the insert guard and labelled 'Jason Paulsen'. Up to 10 candidates are tried;
  -- the first that clears every unrelated gate counts. None: the post-check fails with the reasons (fail closed).
  for v_c in
    select w.id from public.work_items w
     where not coalesce(w.archived, false) and w.status in ('backlog', 'todo', 'awaiting_jason')
       and coalesce(w.approval_status, 'not_required') in ('pending', 'not_required')
       and w.authority_level between 1 and 3 and w.action_category is not null and w.id <> v_wi
     order by w.authority_level desc, w.id
     limit 10
  loop
    v_proof := null;
    begin
      perform public.decide_work_item_chat(v_c, 'approve', 'SB-874 M1 post-check probe (rolled back)', pg_catalog.now(), null);
      if not exists (select 1 from public.governance_audit a where a.work_item_id = v_c and a.created_at = pg_catalog.now()
                       and a.decided_by = 'Jason Paulsen' and a.notes like 'channel: chat | recorded_by: JARVIS%') then
        v_proof := 'chat_row_missing';
      end if;
      update public.work_items set status = case when status = 'backlog' then 'todo' else 'backlog' end where id = v_c;
      if v_proof is null and not exists (select 1 from public.governance_audit a where a.work_item_id = v_c and a.created_at = pg_catalog.now()
                       and a.decided_by = 'Jason Paulsen' and a.notes like 'trigger: audit_authority_governance%') then
        v_proof := 'move_row_missing';
      end if;
      raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
    exception when others then
      if sqlerrm <> 'sb874-probe-rollback' then v_proof := 'ab:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 70); end if;
    end;
    if v_proof is null then
      begin
        perform public.decide_work_item_chat(v_c, 'approve', 'SB-874 M1 post-check probe (rolled back)', pg_catalog.now(), null);
        perform public.decide_work_item_chat(v_c, 'unapprove', 'SB-874 M1 post-check probe, undo (rolled back)', pg_catalog.now(), null);
        if not exists (select 1 from public.governance_audit a where a.work_item_id = v_c and a.created_at = pg_catalog.now()
                         and a.decided_by = 'Jason Paulsen' and a.notes like 'SB-275 approval reversal%') then
          v_proof := 'reversal_row_missing';
        end if;
        raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
      exception when others then
        if sqlerrm <> 'sb874-probe-rollback' then v_proof := 'c:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 70); end if;
      end;
    end if;
    if v_proof is null then v_done := true; exit; end if;
    v_errs := v_errs || (pg_catalog.left(v_c::text, 8) || ' ' || v_proof);
    if v_proof like '%SB-874 P0-2%' or v_proof like '%row_missing' then
      v_fail := v_fail || ('d6_writer_refused:' || pg_catalog.left(v_c::text, 8) || ' ' || v_proof);
    end if;
  end loop;
  if not v_done then
    v_fail := v_fail || ('d6_no_positive_proof(' || coalesce(nullif(pg_catalog.array_to_string(v_errs, '; '), ''), 'no candidate ticket') || ')');
  end if;


  select count(*) filter (where d.is_violation),
         count(*) filter (where d.subject = 'all' and not d.is_violation and d.detail like 'pass: 24 functions and 16 triggers match the pins%')
    into v_viol, v_pass
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15';

  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamp with time zone)')) is distinct from '0bc14df5a8c4cf965c542edd916f65ed' then 'ddl_arm_override_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'da61b11a5dce3dbda95bc51db98ff706' then 'holder_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from 'c9e68054069c19fe0faaa629237a49fe' then 'ddl_guard_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then 'phb_dl1_quote_class_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_is_test_env()')) is distinct from '6f7f6c1a9b34e6720b0e162f04faaa85' then 'phb_is_test_env_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)')) is distinct from 'cea85857bf6dd6b1b33826cdb79897d7' then 'phb_effective_level_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)')) is distinct from '65077e6fa0f7e22f83edafab53a11144' then 'audit_record_jason_decision_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '222c844bcee9b59b2793c32d371351b0' then 'audit_record_binding_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_jarvis_delegation(boolean,text)')) is distinct from 'b3fa6b3e4c4550abbaef6732aaf2bf85' then 'phb_set_jarvis_delegation_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_tables_jason_only()')) is distinct from 'c054adf7f49cdb5f70e60e8acac864b3' then 'enforce_authority_tables_jason_only_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_floor()')) is distinct from 'c4b0dd161bb869cb127b2425820022c2' then 'enforce_authority_floor_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')) is distinct from 'bb1bdf5eafc63028fbe315c8ae714032' then 'enforce_governance_audit_insert_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_ddl_override_tokens_write()')) is distinct from '651353fc62142266faba7172032b3359' then 'enforce_ddl_override_tokens_write_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')) is distinct from '2729a2831df352032a1c53461d609810' then 'audit_approval_decision_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')) is distinct from '1f61ea7d0310e35e2dc4bf769ebc5ac1' then 'audit_authority_governance_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_reversal()')) is distinct from '40893ec27153a52f470d7545f790cd28' then 'audit_approval_reversal_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_api_login()')) is distinct from '72207654ff944077e74b6d46706f4eaa' then 'approval_api_login_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_decision_target(text,text,integer,jsonb,text)')) is distinct from '0e88a4bd9e2b6f6950f5c8fe974b9825' then 'approval_decision_target_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_jason_session()')) is distinct from '64e3872fd4ce35661d869f36b8435575' then 'is_jason_session_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.oauth_client_id()')) is distinct from '24a72ec089eea1769a60aad8f592dbc0' then 'oauth_client_id_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)')) is distinct from 'c0d914dc6b64566305cb6a14df6787aa' then 'decide_work_item_chat (frame)_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)')) is distinct from '12740885e3400dfd0e9e4f96164c1419' then 'signoff_test_case_uat (frame)_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')) is distinct from 'def1f6ecc2f200d98587b53bc21b4eee' then 'enforce_human_approval_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.governance_audit_append_only()')) is distinct from '6501dba4d12c1e19b9d5d9ac70086456' then 'governance_audit_append_only_changed' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamp with time zone)'::regprocedure) is distinct from pg_catalog.current_setting('sb874.props_arm') then 'ddl_arm_override_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from pg_catalog.current_setting('sb874.props_holder') then 'holder_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from 'false|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres}' then 'phb_dl1_quote_class_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_is_test_env()')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres}' then 'phb_is_test_env_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres}' then 'phb_effective_level_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres}' then 'audit_record_jason_decision_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres}' then 'audit_record_binding_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_jarvis_delegation(boolean,text)')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres}' then 'phb_set_jarvis_delegation_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_tables_jason_only()')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres}' then 'enforce_authority_tables_jason_only_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_floor()')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres}' then 'enforce_authority_floor_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres}' then 'enforce_governance_audit_insert_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_ddl_override_tokens_write()')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres}' then 'enforce_ddl_override_tokens_write_props' end,
    case when (select pg_catalog.array_agg(c.relname::text || '.' || t.tgname::text || ':' || t.tgenabled::text order by c.relname, t.tgname)
                 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                where not t.tgisinternal and t.tgname in ('enforce_authority_tables_jason_only', 'enforce_authority_tables_jason_only_truncate', 'enforce_ab_authority_floor', 'enforce_governance_audit_insert', 'enforce_ddl_override_tokens_write', 'enforce_ddl_override_tokens_write_truncate'))
              is distinct from array['authority_action_map.enforce_authority_tables_jason_only:O', 'authority_action_map.enforce_authority_tables_jason_only_truncate:O',
                                     'authority_levels.enforce_authority_tables_jason_only:O', 'authority_levels.enforce_authority_tables_jason_only_truncate:O',
                                     'ddl_override_tokens.enforce_ddl_override_tokens_write:O', 'ddl_override_tokens.enforce_ddl_override_tokens_write_truncate:O',
                                     'governance_audit.enforce_governance_audit_insert:O', 'work_items.enforce_ab_authority_floor:O'] then 'm1_triggers' end,
    case when (select count(*) from public.authority_action_map m where m.action_category in ('banking_connection', 'credential_change', 'external_commitment', 'financial_transaction', 'public_communication', 'purchase', 'security_policy_change', 'third_party_integration') and m.default_level = 4) <> 8 then 'recut' end,
    case when (select pg_catalog.array_agg(m.action_category order by m.action_category) from public.authority_action_map m where m.jarvis_delegable)
              is distinct from array['ai_model_change', 'new_automation', 'production_deployment', 'schema_change_breaking', 'schema_change_minor', 'technical_approach_selection'] then 'delegable_set' end,
    case when (select l.jarvis_delegation_enabled from public.authority_levels l where l.level = 3) is distinct from false then 'kill_switch_not_off' end,
    case when (select count(*) from public.ddl_override_tokens t where t.id::text = v_tok) <> 1
              or (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok) < 33
              or (select t.last_used from public.ddl_override_tokens t where t.id::text = v_tok) not like '%pe_governance_drift_checks%'
         then 'override_use (expected at least 33, last on the holder)' end,
    case when pg_catalog.cardinality(v_fail) > 0 then 'negative_proofs(' || pg_catalog.array_to_string(v_fail, ' ') || ')' end,
    case when v_viol <> 0 or v_pass <> 1 then 'h15_not_green(' || v_viol || ' violations, ' || v_pass || ' pass rows)' end,
    case when coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') <> v_tok then 'override_setting_not_restored' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-874 M1 post-check failed: %', v_bad;
  end if;
  raise notice 'SB-874 M1 build record: ddl_arm_override %, pe_governance_drift_checks %, H15 pass 24 functions and 16 triggers, override used %, basis %',
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamp with time zone)'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure),
    (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok),
    case when v_dl1 then 'DL-1 (TEST)' else 'Jason''s words' end;
end
$post$;
;
