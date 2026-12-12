-- ============================================================================
-- migration_PROD.sql : sb874_p1_jarvis_l3 (SB-874 M2, JARVIS decides L3), PRODUCTION template. NOT APPLIED.
-- L4 governance_change: Jason's own words, attended override on SB-874. DL-1 does not cover it (point 3: governance
-- objects, approval and identity functions, the authority tables) and the gate below refuses the DL-1 text.
-- The words must name 00300832 and fa8645f9 and 8c0477dc; said_at within 24 hours.
-- As ONE migration named sb874_p1_jarvis_l3 with apply_migration, attended, between slots.
-- Fill the two bracketed placeholders on the arm line (his exact words and when he said them; the only bracketed tokens).
-- Unfilled, the arm refuses and nothing is written. Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('e8fa9503-bf5a-4333-88e7-cf97a542b3b3'::uuid,
  nullif($w$I approve the SB-874 M2 production apply with ddl_arm_override: migration_PROD.sql 52072445, pe_governance_drift_checks da61b11a to 00300832, enforce_human_approval def1f6ec to fa8645f9 and the new decide_work_item_jarvis 8c0477dc; delegation stays off until I switch it on.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-03T19:54:00-05:00'::timestamptz);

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
  if pg_catalog.strpos(v_quote, '00300832') = 0 or pg_catalog.strpos(v_quote, 'fa8645f9') = 0 or pg_catalog.strpos(v_quote, '8c0477dc') = 0 then
    raise exception 'SB-874: migration_PROD.sql: the armed quote must name 00300832 and fa8645f9 and 8c0477dc';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-874: migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamp with time zone)'))
       is distinct from '0bc14df5a8c4cf965c542edd916f65ed' then
    raise exception 'SB-874 M2: M1 (sb874_p0_hardening) is not in place here (ddl_arm_override must be 0bc14df5). Apply M1 first, in the same sitting.';
  end if;
end
$quotegate$;

-- SB-868 pre-apply (spec 7, from go-live 20261203144321): name the TEST migration this production file mirrors and run
-- public.audit_env_preapply_assert(test_versions, name) before any DDL. The TEST version is found here, on the production
-- copy of the TEST ledger, by content and name: the newest persisted TEST migration with stored_md5 2a4b3ad91a1ad6e04a8db99511b77f5d
-- (the md5 of this package's filled TEST file) and a name matching ^sb874_p1_jarvis_l3(_reapply[0-9]*)?$.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '2a4b3ad91a1ad6e04a8db99511b77f5d'
     and l.migration_name ~ '^sb874_p1_jarvis_l3(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (M2): no TEST migration with stored md5 2a4b3ad9 named like ^sb874_p1_jarvis_l3(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb874_p1_jarvis_l3_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (M2): TEST was rolled back after % (%); re-apply on TEST and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (M2): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;


-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb874_p1_jarvis_l3 (SB-874 M2: JARVIS decides L3, audited, capped, cooling-off, kill switch). Design: SB-874/design_v3.2.md.
-- Built on M1's post-state (sb874_p0_hardening: ddl_arm_override 0bc14df5, holder da61b11a, H15 pass 24 functions and
-- 16 triggers). Ships with the kill switch OFF: nothing changes for JARVIS until Jason switches it on in his app.
-- Method: new functions by full text pinned by md5; existing functions edited in place by exact anchors (each found once)
-- and pinned by md5 before and after (SB-862 A1-1); H15 re-pinned in the same migration (SB-877 R1) with a new holder pin
-- row naming this transaction's override token (GR-1 rule E).
set local lock_timeout = '5s';
set local statement_timeout = '300s';

do $pre$
declare
  v_bad   text;
  v_used  integer;
  v_viol  integer;
  v_pass  integer;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-874 M2 preflight: session_user is %, ddl_guard acts only for postgres sessions', session_user;
  end if;
  if coalesce(pg_catalog.current_setting('application_name', true), '') like 'supabase/dashboard%' then
    raise exception 'SB-874 M2 preflight: application_name starts with supabase/dashboard, so ddl_guard would skip this session (SB-869)';
  end if;
  select t.used_count into v_used
    from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
     and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-874 M2 preflight: ddl_arm_override is not armed in this transaction';
  end if;
  if v_used <> 0 then
    raise exception 'SB-874 M2 preflight: the override token was already used (%) before this package', v_used;
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from 'c9e68054069c19fe0faaa629237a49fe' then 'ddl_guard' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'da61b11a5dce3dbda95bc51db98ff706' then 'holder_not_M1_da61b11a' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamp with time zone)')) is distinct from '0bc14df5a8c4cf965c542edd916f65ed' then 'ddl_arm_override_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_api_login()')) is distinct from '72207654ff944077e74b6d46706f4eaa' then 'approval_api_login' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_decision_target(text,text,integer,jsonb,text)')) is distinct from '0e88a4bd9e2b6f6950f5c8fe974b9825' then 'approval_decision_target' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_jason_session()')) is distinct from '64e3872fd4ce35661d869f36b8435575' then 'is_jason_session' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.oauth_client_id()')) is distinct from '24a72ec089eea1769a60aad8f592dbc0' then 'oauth_client_id' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)')) is distinct from '12740885e3400dfd0e9e4f96164c1419' then 'signoff_test_case_uat' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_reversal()')) is distinct from '40893ec27153a52f470d7545f790cd28' then 'audit_approval_reversal (M1 v2)' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_is_approved(public.work_items)')) is distinct from 'd46c0ab42202730eb8cd7bb8006ff65f' then 'phb_is_approved' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')) is distinct from 'def1f6ecc2f200d98587b53bc21b4eee' then 'enforce_human_approval' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_governance()')) is distinct from 'c4501d736f50c71871a161eceaf6cfe5' then 'enforce_authority_governance' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item(uuid,text,text)')) is distinct from '73e8ca37435ba824e3b15312320c15b1' then 'decide_work_item' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)')) is distinct from 'c0d914dc6b64566305cb6a14df6787aa' then 'decide_work_item_chat' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')) is distinct from '2729a2831df352032a1c53461d609810' then 'audit_approval_decision' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')) is distinct from '1f61ea7d0310e35e2dc4bf769ebc5ac1' then 'audit_authority_governance' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)')) is distinct from 'cea85857bf6dd6b1b33826cdb79897d7' then 'phb_effective_level_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then 'phb_dl1_quote_class_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_is_test_env()')) is distinct from '6f7f6c1a9b34e6720b0e162f04faaa85' then 'phb_is_test_env_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)')) is distinct from '65077e6fa0f7e22f83edafab53a11144' then 'audit_record_jason_decision_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '222c844bcee9b59b2793c32d371351b0' then 'audit_record_binding_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_jarvis_delegation(boolean,text)')) is distinct from 'b3fa6b3e4c4550abbaef6732aaf2bf85' then 'phb_set_jarvis_delegation_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_tables_jason_only()')) is distinct from 'c054adf7f49cdb5f70e60e8acac864b3' then 'enforce_authority_tables_jason_only_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_floor()')) is distinct from 'c4b0dd161bb869cb127b2425820022c2' then 'enforce_authority_floor_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_ddl_override_tokens_write()')) is distinct from '651353fc62142266faba7172032b3359' then 'enforce_ddl_override_tokens_write_not_M1' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')) is distinct from 'bb1bdf5eafc63028fbe315c8ae714032' then 'enforce_governance_audit_insert_not_M1' end,
    case when pg_catalog.to_regprocedure('public.phb_jarvis_approval_ok(public.work_items,boolean)') is not null then 'phb_jarvis_approval_ok_exists' end,
    case when pg_catalog.to_regprocedure('public.decide_work_item_jarvis(uuid,text,text,numeric)') is not null then 'decide_work_item_jarvis_exists' end,
    case when pg_catalog.to_regprocedure('public.pe_jarvis_l3_decisions(timestamp with time zone)') is not null then 'pe_jarvis_l3_decisions_exists' end,
    case when (select pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_phb_ticket_verdicts'::regclass))) is distinct from '72965e44d56c6b263a7d362e7b4d7cb2' then 'v_phb_ticket_verdicts_moved' end,
    case when (select c.reloptions::text from pg_catalog.pg_class c where c.oid = 'public.v_phb_ticket_verdicts'::regclass) is distinct from '{security_invoker=true}' then 'v_phb_ticket_verdicts_options' end,
    case when (select l.jarvis_delegation_enabled from public.authority_levels l where l.level = 3) is distinct from false then 'kill_switch_not_off' end,
    case when exists (select 1 from public.governance_audit a where a.notes like 'JARVIS L3 decision |%') then 'jarvis_l3_rows_exist' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-874 M2 preflight failed (M1 not applied here or baseline moved; apply M1 first or rebuild): %', v_bad;
  end if;
  select count(*) filter (where d.is_violation),
         count(*) filter (where d.subject = 'all' and not d.is_violation and d.detail like 'pass: 24 functions and 16 triggers match the pins%')
    into v_viol, v_pass
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15';
  if v_viol <> 0 or v_pass <> 1 then
    raise exception 'SB-874 M2 preflight: H15 is not green on the M1 state (% violations, % pass rows)', v_viol, v_pass;
  end if;
  perform pg_catalog.set_config('sb874.m2_props_ehp', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.enforce_human_approval()'::regprocedure), true);
  perform pg_catalog.set_config('sb874.m2_props_eag', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.enforce_authority_governance()'::regprocedure), true);
  perform pg_catalog.set_config('sb874.m2_props_dwi', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item(uuid,text,text)'::regprocedure), true);
  perform pg_catalog.set_config('sb874.m2_props_chat', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)'::regprocedure), true);
  perform pg_catalog.set_config('sb874.m2_props_aad', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_decision()'::regprocedure), true);
  perform pg_catalog.set_config('sb874.m2_props_aag', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure), true);
  perform pg_catalog.set_config('sb874.m2_props_phb', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.phb_is_approved(public.work_items)'::regprocedure), true);
  perform pg_catalog.set_config('sb874.m2_props_guard', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.enforce_governance_audit_insert()'::regprocedure), true);
  perform pg_catalog.set_config('sb874.m2_props_holder', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure), true);
  raise notice 'SB-874 M2 preflight ok: M1 state, H15 pass 24 functions and 16 triggers, kill switch off';
end
$pre$;

-- 1 new functions: phb_jarvis_approval_ok (the audit-row check), decide_work_item_jarvis (the one JARVIS path),
--   pe_jarvis_l3_decisions (digest and PE reader)
create function public.phb_jarvis_approval_ok(w public.work_items, p_in_effect boolean)
 returns boolean
 language sql
 stable security definer
 set search_path to ''
as $fn$
  -- SB-874 (design v3 3.4): a JARVIS decision on an L3 ticket counts only when the AUDIT ROW says so (never meta): the
  -- newest approval-type row for the ticket is a decide_work_item_jarvis row with the same decision whose created_at
  -- equals approved_at, nothing approval-type came after it, the ticket is still at effective level 3 and its category
  -- still delegable. p_in_effect adds: an approval, past its cooling-off time, and the kill switch on (or the ticket
  -- already in progress/review/done when it was switched off).
  select coalesce(
    w.authority_level = 3
    and w.approved_by = 'JARVIS — Master Orchestrator'
    and w.approved_at is not null
    and w.approval_status in ('approved', 'rejected')
    and public.phb_effective_level(w) = 3
    and exists (select 1 from public.authority_action_map m where m.action_category = w.action_category and m.jarvis_delegable)
    and exists (
      select 1
        from public.governance_audit n
       where n.work_item_id = w.id
         and n.decided_by = 'JARVIS — Master Orchestrator'
         and n.notes like 'JARVIS L3 decision |%'
         and n.decision = w.approval_status
         and n.created_at = w.approved_at
         and not exists (select 1 from public.governance_audit r
                          where r.work_item_id = w.id
                            and r.decision in ('approved', 'rejected', 'un_approve', 'un_reject', 'revoked')
                            and r.created_at >= n.created_at
                            and r.id <> n.id)
         and (not p_in_effect
              or (w.approval_status = 'approved'
                  and (case when substring(n.notes from '[|] cooling_off_until ([^ |]+) [|]') = 'none' then true
                            else substring(n.notes from '[|] cooling_off_until ([^ |]+) [|]')::timestamptz <= now() end)
                  and (coalesce((select l.jarvis_delegation_enabled from public.authority_levels l where l.level = 3), false)
                       or w.status in ('in_progress', 'review', 'done'))))),
    false)
$fn$;
create function public.decide_work_item_jarvis(p_item_id uuid, p_decision text, p_rationale text, p_confidence numeric)
 returns jsonb
 language plpgsql
 security definer
 set search_path to ''
as $fn$
declare
  c_jarvis    constant text := 'JARVIS — Master Orchestrator' ;
  v_dec       text := lower(btrim(coalesce(p_decision, ''))) ;
  v_rat       text := btrim(coalesce(p_rationale, '')) ;
  v_role      text := coalesce(auth.role(), '') ;
  v_app       text := coalesce(current_setting('application_name', true), '') ;
  w           public.work_items%rowtype ;
  r           public.work_items%rowtype ;
  v_eff       integer ;
  v_target    text ;
  v_new_appr  text ;
  v_audit_dec text ;
  v_token     text ;
  v_audit     uuid := gen_random_uuid() ;
  v_cap       integer ;
  v_cool      timestamptz ;
  v_t         timestamptz ;
  v_d         date ;
begin
  -- SB-874 (D1 A): the one path by which JARVIS decides an L3 ticket. Every agent reaches the database as postgres, so
  -- the server cannot tell JARVIS from another agent calling this: the controls are the eligibility rules below, the
  -- audit row, the cap, cooling-off, the kill switch, PE sampling and H17 (detective).
  if v_role in ('authenticated','anon') or not (session_user::text = 'postgres' or v_role = 'service_role') then
    raise exception 'SB-874: decide_work_item_jarvis is only for the JARVIS server-side connection' using errcode = '42501' ;
  end if ;
  if v_dec not in ('approve','reject','unapprove') then
    raise exception 'SB-874: decision must be approve, reject or unapprove (got %)', p_decision using errcode = '22023' ;
  end if ;
  if v_rat = '' then
    raise exception 'SB-874: a JARVIS decision needs a rationale. Nothing was changed.' using errcode = '22023' ;
  end if ;
  if p_confidence is null or p_confidence < 0 or p_confidence > 1 then
    raise exception 'SB-874: confidence must be between 0 and 1 (got %)', p_confidence using errcode = '22023' ;
  end if ;
  if p_confidence < 0.7 then
    raise exception 'SB-874: confidence % is below 0.7, so Jason decides this one. Escalate it to awaiting_jason with a decision package. Nothing was changed.', p_confidence
      using errcode = '42501' ;
  end if ;
  if not coalesce((select l.jarvis_delegation_enabled from public.authority_levels l where l.level = 3), false) then
    raise exception 'SB-874: JARVIS L3 delegation is switched off (kill switch). Only Jason switches it on, in his app. Nothing was changed.' using errcode = '42501' ;
  end if ;

  select * into w from public.work_items where id = p_item_id for update ;
  if not found then
    raise exception 'SB-874: work item % not found', p_item_id using errcode = 'P0002' ;
  end if ;
  if w.archived or w.status in ('done','cancelled') then
    raise exception 'SB-874: % is % and cannot take a decision', w.ticket_code, case when w.archived then 'archived' else w.status end using errcode = '22023' ;
  end if ;
  v_eff := public.phb_effective_level(w) ;
  if v_eff is distinct from 3 or w.authority_level is distinct from 3 then
    raise exception 'SB-874: % is at level % / effective level % (category %); JARVIS decides only tickets at level 3 and effective level 3. It goes to Jason.',
      coalesce(w.ticket_code, w.id::text), coalesce(w.authority_level::text, 'null'), coalesce(v_eff::text, 'null'), coalesce(w.action_category, 'null') using errcode = '42501' ;
  end if ;
  if not exists (select 1 from public.authority_action_map m where m.action_category = w.action_category and m.jarvis_delegable) then
    raise exception 'SB-874: category % is not delegated to JARVIS (D2). It goes to Jason.', w.action_category using errcode = '42501' ;
  end if ;
  if coalesce(w.approved_by, '') ~* 'jason'
     or exists (select 1 from public.governance_audit a
                 where a.work_item_id = w.id and a.decided_by ~* 'jason'
                   and a.decision in ('approved','rejected','un_approve','un_reject','revoked')) then
    raise exception 'SB-874: Jason decided % himself; JARVIS never decides or reverses it. Nothing was changed.', coalesce(w.ticket_code, w.id::text) using errcode = '42501' ;
  end if ;
  if v_dec = 'unapprove' and (coalesce(w.approved_by, '') <> c_jarvis or w.approval_status not in ('approved','rejected')) then
    raise exception 'SB-874: JARVIS un-approves only its own decision. Nothing was changed.' using errcode = '42501' ;
  end if ;
  if v_dec = 'reject' and w.status not in ('backlog','todo','awaiting_jason','on_hold','blocked','escalated') then
    raise exception 'SB-874: % is in %; an in-flight ticket is stopped by Jason (Reject or revoke in his app). Nothing was changed.', coalesce(w.ticket_code, w.id::text), w.status using errcode = '42501' ;
  end if ;
  select count(*) into v_cap from public.governance_audit a
   where a.decided_by = c_jarvis and a.notes like 'JARVIS L3 decision |%' and a.created_at > now() - interval '24 hours' ;
  if v_cap >= 10 then
    raise exception 'SB-874 (D4): JARVIS made % L3 decisions in the last 24 hours (cap 10). This one goes to Jason (U4). Nothing was changed.', v_cap using errcode = '42501' ;
  end if ;

  v_target := public.approval_decision_target(w.status, w.approval_status, w.authority_level, w.meta, v_dec) ;
  v_new_appr := case v_dec when 'approve' then 'approved' when 'reject' then 'rejected' else 'pending' end ;
  v_audit_dec := case v_dec when 'approve' then 'approved' when 'reject' then 'rejected' else 'un_approve' end ;
  -- D3 cooling-off: hard-to-reverse categories take effect at the first 09:30 New York time at least 2 hours away
  -- (after the daily digest), unless Jason reverses first
  if v_dec = 'approve' and w.action_category in ('production_deployment','schema_change_breaking','ai_model_change','new_automation') then
    v_t := now() + interval '2 hours' ;
    v_d := (v_t at time zone 'America/New_York')::date ;
    v_cool := (v_d + time '09:30') at time zone 'America/New_York' ;
    if v_cool < v_t then
      v_cool := ((v_d + 1) + time '09:30') at time zone 'America/New_York' ;
    end if ;
  end if ;

  v_token := gen_random_uuid()::text ;
  perform set_config('supabrain.approval_path', 'jarvis_l3', true) ;
  perform set_config('supabrain.approval_token', v_token, true) ;
  perform set_config('supabrain.approval_item', w.id::text, true) ;

  insert into public.governance_audit (id, user_id, work_item_id, from_status, to_status, authority_level, action_category,
                                       decided_by, decision, confidence, notes)
  values (v_audit, w.user_id, w.id, w.status, v_target, w.authority_level, w.action_category, c_jarvis, v_audit_dec, p_confidence,
          format('JARVIS L3 decision | basis SB-874 | ticket %s | decision %s | effective level 3 | category %s | cooling_off_until %s | token %s | app %s | cap %s/10 | reverse: Jason rejects or revokes it in his app, or says "revoke %s" in chat | rationale: %s',
                 coalesce(w.ticket_code, w.id::text), v_dec, w.action_category,
                 coalesce(to_char(v_cool at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'), 'none'), v_token, v_app, v_cap + 1,
                 coalesce(w.ticket_code, w.id::text), v_rat)) ;

  -- SB-874: enforce_human_approval recognises this exact UPDATE statement (md5 of its text) run from this function.
  -- Editing the statement text below needs the md5 in enforce_human_approval updated with it.
  update public.work_items
     set approval_status = v_new_appr,
         approved_by     = case when v_dec = 'unapprove' then null else c_jarvis end,
         approved_at     = case when v_dec = 'unapprove' then null else now() end,
         status          = v_target,
         hold_reason     = case when v_dec = 'reject' and v_target = 'on_hold'
                                then left('Rejected by JARVIS (L3, SB-874): ' || v_rat, 500) else hold_reason end,
         meta = (coalesce(meta, '{}'::jsonb) - 'awaiting_from_status')
                || jsonb_build_object('approval_history',
                     coalesce(meta->'approval_history', '[]'::jsonb)
                     || jsonb_build_array(jsonb_build_object(
                          'actor', c_jarvis, 'from', w.approval_status, 'to', v_new_appr,
                          'at', now(), 'gesture', v_dec, 'channel', 'jarvis_l3', 'confidence', p_confidence,
                          'cooling_off_until', v_cool, 'audit_id', v_audit,
                          'from_status', w.status, 'to_status', v_target)))
   where id = w.id ;

  perform set_config('supabrain.approval_path', '', true) ;
  perform set_config('supabrain.approval_token', '', true) ;
  perform set_config('supabrain.approval_item', '', true) ;

  select * into r from public.work_items where id = w.id ;
  return jsonb_build_object('ticket_code', r.ticket_code, 'decision', v_dec, 'channel', 'jarvis_l3',
                            'from_status', w.status, 'status', r.status, 'approval_status', r.approval_status,
                            'approved_by', r.approved_by, 'approved_at', r.approved_at, 'audit_id', v_audit,
                            'cooling_off_until', v_cool, 'decisions_last_24h', v_cap + 1) ;
end
$fn$;
create function public.pe_jarvis_l3_decisions(p_since timestamp with time zone default (now() - interval '24 hours'))
 returns table(audit_id uuid, decided_at timestamp with time zone, ticket_code text, work_item_id uuid, decision text,
               action_category text, confidence numeric, cooling_off_until text, in_effect boolean, rationale text, reverse_action text)
 language sql
 stable
 set search_path to ''
as $fn$
  -- SB-874 (design v3 3.7): every JARVIS L3 decision since p_since, for the digest's "Decided for you" section and the PE.
  select a.id, a.created_at, w.ticket_code, a.work_item_id, a.decision, a.action_category, a.confidence,
         substring(a.notes from '[|] cooling_off_until ([^ |]+) [|]'),
         case when w.id is null then false else public.phb_jarvis_approval_ok(w, true) end,
         substring(a.notes from '[|] rationale: (.*)$'),
         case when a.decision = 'approved' then 'Jason: Reject (or revoke) ' || coalesce(w.ticket_code, a.work_item_id::text) || ' in the app, or "revoke ' || coalesce(w.ticket_code, a.work_item_id::text) || '" in chat'
              when a.decision = 'rejected' then 'Jason: Approve ' || coalesce(w.ticket_code, a.work_item_id::text) || ' in the app if he wants it'
              else 'none needed' end
    from public.governance_audit a
    left join public.work_items w on w.id = a.work_item_id
   where a.decided_by = 'JARVIS — Master Orchestrator'
     and a.notes like 'JARVIS L3 decision |%'
     and a.created_at >= p_since
   order by a.created_at
$fn$;
-- v2.3 (PE 27fb7f90, SB-863 default-privilege gap): every new function is revoked from public, anon, authenticated and
-- service_role explicitly, then granted to exactly its callers, so its ACL is the same whatever the project's default
-- privileges are (TEST grants service_role on new public functions, production does not). The post-check expects that ACL.
revoke execute on function public.phb_jarvis_approval_ok(public.work_items,boolean) from public, anon, authenticated, service_role;
grant execute on function public.phb_jarvis_approval_ok(public.work_items,boolean) to service_role;
grant execute on function public.phb_jarvis_approval_ok(public.work_items,boolean) to authenticated;
revoke execute on function public.decide_work_item_jarvis(uuid,text,text,numeric) from public, anon, authenticated, service_role;
grant execute on function public.decide_work_item_jarvis(uuid,text,text,numeric) to service_role;
revoke execute on function public.pe_jarvis_l3_decisions(timestamp with time zone) from public, anon, authenticated, service_role;
grant execute on function public.pe_jarvis_l3_decisions(timestamp with time zone) to service_role;

-- 2 phb_is_approved: L3 approved by Jason as today, or by JARVIS when phb_jarvis_approval_ok(w, true). L4 unchanged.
CREATE OR REPLACE FUNCTION public.phb_is_approved(w work_items)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select case
           when w.authority_level is null or w.authority_level not between 0 and 4 then false
           when w.authority_level <= 1 then coalesce(w.approval_status in ('approved', 'not_required'), false)
           when w.authority_level = 2 then coalesce(w.approval_status = 'approved', false)
           -- SB-874: an L3 ticket JARVIS approved counts only while phb_jarvis_approval_ok(w, true) holds (audit row,
           -- effective level 3, delegable category, cooling-off over, kill switch on). L4 is unchanged: Jason only.
           when w.approved_by = 'JARVIS — Master Orchestrator'
             then coalesce(w.authority_level = 3 and w.approval_status = 'approved' and public.phb_jarvis_approval_ok(w, true), false)
           else coalesce(w.approval_status = 'approved' and w.approved_by = 'Jason Paulsen' and w.approved_at is not null, false)
         end
$function$;

-- 3 existing functions edited in place by exact anchors and pinned by md5
do $edit_enforce_human_approval$
declare
  v_def text;
  v_old text[] := array[
    $o0$  v_sets_jason boolean ;
$o0$,
    $o1$    v_sets_jason := coalesce(new.approved_by, '') ilike 'jason%' ;
$o1$,
    $o2$    v_sets_jason := coalesce(new.approved_by, '') ilike 'jason%' and new.approved_by is distinct from old.approved_by ;
$o2$,
    $o3$  if not (v_sets_jason or v_decides or v_reverses) then return new ; end if ;$o3$,
    $o4$  if tg_op = 'UPDATE'
     and current_setting('supabrain.approval_path', true) = 'jarvis_chat'$o4$,
    $o5$  raise exception 'SB-769: only Jason may approve L3/L4. Use the Kanban board, or have JARVIS record his chat approval with decide_work_item_chat and his exact quote.'$o5$];
  v_new text[] := array[
    $n0$  v_sets_jason boolean ;
  v_sets_jarvis boolean ;
$n0$,
    $n1$    v_sets_jason := coalesce(new.approved_by, '') ilike 'jason%' ;
    v_sets_jarvis := coalesce(new.approved_by, '') ilike 'jarvis%' ;
$n1$,
    $n2$    v_sets_jason := coalesce(new.approved_by, '') ilike 'jason%' and new.approved_by is distinct from old.approved_by ;
    v_sets_jarvis := coalesce(new.approved_by, '') ilike 'jarvis%' and new.approved_by is distinct from old.approved_by ;
$n2$,
    $n3$  -- SB-874: a JARVIS name in approved_by at L3/L4 is judged like an approval (AC3: no hand-written JARVIS approvals)
  if not (v_sets_jason or v_sets_jarvis or v_decides or v_reverses) then return new ; end if ;$n3$,
    $n4$  -- SB-874 (D1 A): JARVIS at level 3 / effective L3, only from the pinned UPDATE inside public.decide_work_item_jarvis,
  -- with its own audit row (same token, written now) on record. The markers alone prove nothing.
  if tg_op = 'UPDATE'
     and current_setting('supabrain.approval_path', true) = 'jarvis_l3'
     and current_setting('supabrain.approval_item', true) = new.id::text then
    v_token := nullif(current_setting('supabrain.approval_token', true), '') ;
    get diagnostics v_ctx = pg_context ;
    v_ctx := substr(v_ctx, position(E'\n' in v_ctx) + 1) ;
    if left(v_ctx, 15) = 'SQL statement "' then
      v_cut := position(E'"\nPL/pgSQL function public.decide_work_item_jarvis(uuid,text,text,numeric) line ' in v_ctx) ;
      v_from_rpc := v_cut > 16 and md5(substr(v_ctx, 16, v_cut - 16)) = '5f1c0d07f04c9876222c754a4bdfdb18' ;
    end if ;
    if v_from_rpc and v_token is not null
       and coalesce(old.authority_level, 0) = 3 and coalesce(new.authority_level, 0) = 3
       and (new.approved_by is null or new.approved_by = 'JARVIS — Master Orchestrator')
       and exists (select 1 from public.governance_audit ga
                    where ga.work_item_id = new.id
                      and ga.created_at = now()
                      and ga.decided_by = 'JARVIS — Master Orchestrator'
                      and ga.notes like 'JARVIS L3 decision |%'
                      and position('| token ' || v_token || ' |' in ga.notes) > 0) then
      return new ;
    end if ;
    v_from_rpc := false ;
  end if ;

  if tg_op = 'UPDATE'
     and current_setting('supabrain.approval_path', true) = 'jarvis_chat'$n4$,
    $n5$  raise exception 'SB-769: only Jason may approve L3/L4 (and JARVIS only at L3 through decide_work_item_jarvis, SB-874). Use the Kanban board, or have JARVIS record his chat approval with decide_work_item_chat and his exact quote.'$n5$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_human_approval()'::regprocedure) is distinct from 'def1f6ecc2f200d98587b53bc21b4eee' then
    raise exception 'SB-874 M2: enforce_human_approval is not def1f6ec before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.enforce_human_approval()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M2: enforce_human_approval edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_human_approval()'::regprocedure) is distinct from 'fa8645f993920f29e3511753492975ad' then
    raise exception 'SB-874 M2: enforce_human_approval md5 after the edit is not fa8645f9';
  end if;
end
$edit_enforce_human_approval$;

do $edit_enforce_authority_governance$
declare
  v_def text;
  v_old text[] := array[
    $o0$  jason_decided boolean;
BEGIN$o0$,
    $o1$  jason_decided := COALESCE(NEW.approved_by, '') ILIKE 'jason%';
$o1$,
    $o2$     AND NOT (jason_decided AND NEW.approval_status IN ('approved','rejected')) THEN
    RAISE EXCEPTION 'GOV-001: ticket % may only exit awaiting_jason via Jason (approval_status approved/rejected + approved_by=Jason)', NEW.ticket_code;$o2$,
    $o3$  IF lvl >= 3 AND NEW.approved_by IS NOT NULL AND NOT jason_decided THEN
    RAISE EXCEPTION 'GOV-001: ticket % is L% — approved_by must be Jason, got "%"', NEW.ticket_code, lvl, NEW.approved_by;$o3$,
    $o4$     AND NOT (NEW.approval_status = 'approved' AND jason_decided) THEN
    RAISE EXCEPTION 'GOV-001: ticket % is L% approval-required — cannot enter % without approval_status=approved by Jason', NEW.ticket_code, lvl, NEW.status;$o4$];
  v_new text[] := array[
    $n0$  jason_decided boolean;
  jarvis_recorded boolean := false;
  jarvis_effective boolean := false;
BEGIN$n0$,
    $n1$  jason_decided := COALESCE(NEW.approved_by, '') ILIKE 'jason%';
  -- SB-874: JARVIS at level 3 / effective L3 through decide_work_item_jarvis; its audit row (not meta) is the evidence
  IF NEW.approved_by = 'JARVIS — Master Orchestrator' AND lvl = 3 THEN
    jarvis_recorded := public.phb_jarvis_approval_ok(NEW, false);
    jarvis_effective := jarvis_recorded AND public.phb_jarvis_approval_ok(NEW, true);
  END IF;
$n1$,
    $n2$     AND NOT ((jason_decided OR jarvis_recorded) AND NEW.approval_status IN ('approved','rejected')) THEN
    RAISE EXCEPTION 'GOV-001: ticket % may only exit awaiting_jason via Jason (approval_status approved/rejected + approved_by=Jason), or via JARVIS at L3 through decide_work_item_jarvis (SB-874)', NEW.ticket_code;$n2$,
    $n3$  IF lvl >= 3 AND NEW.approved_by IS NOT NULL AND NOT jason_decided AND NOT jarvis_recorded THEN
    RAISE EXCEPTION 'GOV-001: ticket % is L% — approved_by must be Jason, or JARVIS at level 3 and effective level 3 with its decide_work_item_jarvis audit row (SB-874; a change that lifts a JARVIS-approved ticket to effective L4 must move it to awaiting_jason in the same update), got "%"', NEW.ticket_code, lvl, NEW.approved_by;$n3$,
    $n4$     AND NOT (NEW.approval_status = 'approved' AND (jason_decided OR jarvis_effective)) THEN
    RAISE EXCEPTION 'GOV-001: ticket % is L% approval-required — cannot enter % without approval_status=approved by Jason (or a JARVIS L3 approval in effect: cooling-off over, kill switch on; SB-874)', NEW.ticket_code, lvl, NEW.status;$n4$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_authority_governance()'::regprocedure) is distinct from 'c4501d736f50c71871a161eceaf6cfe5' then
    raise exception 'SB-874 M2: enforce_authority_governance is not c4501d73 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.enforce_authority_governance()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M2: enforce_authority_governance edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_authority_governance()'::regprocedure) is distinct from '435b21acc30384b257b391967c3482a6' then
    raise exception 'SB-874 M2: enforce_authority_governance md5 after the edit is not 435b21ac';
  end if;
end
$edit_enforce_authority_governance$;

do $edit_decide_work_item$
declare
  v_def text;
  v_old text[] := array[
    $o0$  if v_dec not in ('approve','reject','unapprove') then
    raise exception 'SB-770: decision must be approve, reject or unapprove (got %)', p_decision using errcode = '22023' ;
  end if ;
  if v_dec = 'reject' and v_note is null then$o0$,
    $o1$  v_target := public.approval_decision_target(w.status, w.approval_status, w.authority_level, w.meta, v_dec) ;

  if v_dec in ('approve','reject') then$o1$];
  v_new text[] := array[
    $n0$  if v_dec not in ('approve','reject','unapprove','revoke') then
    raise exception 'SB-770: decision must be approve, reject, unapprove or revoke (got %)', p_decision using errcode = '22023' ;
  end if ;
  if v_dec in ('reject','revoke') and v_note is null then$n0$,
    $n1$  -- SB-874 (design v3 3.6): Jason's reversal of a JARVIS approval always wins and is one step. 'revoke', or 'reject' on
  -- a ticket JARVIS approved, works in any open status: Jason's rejection goes on record and the ticket goes on hold
  -- (held_by_gate jarvis_revoked), so JARVIS can never decide it again.
  if v_dec = 'revoke' and not (w.approved_by = 'JARVIS — Master Orchestrator' and w.approval_status = 'approved') then
    raise exception 'SB-874: revoke applies only to a ticket JARVIS approved (% is %, approved_by %)', w.ticket_code, w.approval_status, coalesce(w.approved_by, 'null') using errcode = '22023' ;
  end if ;
  if v_dec in ('reject','revoke') and w.approved_by = 'JARVIS — Master Orchestrator' and w.approval_status = 'approved' then
    update public.work_items
       set approval_status = 'rejected',
           approved_by     = 'Jason Paulsen',
           approved_at     = now(),
           status          = 'on_hold',
           held_by_gate    = 'jarvis_revoked',
           hold_reason     = left('Revoked by Jason (JARVIS L3 approval reversed): ' || v_note, 500),
           meta = (coalesce(meta, '{}'::jsonb) - 'awaiting_from_status')
                  || jsonb_build_object('approval_history',
                       coalesce(meta->'approval_history', '[]'::jsonb)
                       || jsonb_build_array(jsonb_build_object(
                            'actor', 'Jason Paulsen', 'from', w.approval_status, 'to', 'rejected',
                            'at', now(), 'gesture', 'revoke', 'channel', 'kanban',
                            'from_status', w.status, 'to_status', 'on_hold', 'note', v_note)))
     where id = w.id
     returning * into r ;
    insert into public.work_item_comments (work_item_id, user_id, body)
    values (w.id, w.user_id, '[Jason Paulsen] Revoked JARVIS''s L3 approval on the Kanban board: ' || v_note) ;
    return jsonb_build_object('ticket_code', r.ticket_code, 'decision', 'revoke', 'channel', 'kanban',
                              'from_status', w.status, 'status', r.status,
                              'approval_status', r.approval_status, 'approved_by', r.approved_by,
                              'approved_at', r.approved_at, 'hold_reason', r.hold_reason) ;
  end if ;

  v_target := public.approval_decision_target(w.status, w.approval_status, w.authority_level, w.meta, v_dec) ;

  if v_dec in ('approve','reject') then$n1$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item(uuid,text,text)'::regprocedure) is distinct from '73e8ca37435ba824e3b15312320c15b1' then
    raise exception 'SB-874 M2: decide_work_item is not 73e8ca37 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.decide_work_item(uuid,text,text)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M2: decide_work_item edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item(uuid,text,text)'::regprocedure) is distinct from '7bf282acd64affe9553bf5d2ee366505' then
    raise exception 'SB-874 M2: decide_work_item md5 after the edit is not 7bf282ac';
  end if;
end
$edit_decide_work_item$;

do $edit_decide_work_item_chat$
declare
  v_def text;
  v_old text[] := array[
    $o0$  v_audit    uuid ;
$o0$,
    $o1$  if v_dec not in ('approve','reject','unapprove') then
    raise exception 'SB-770: decision must be approve, reject or unapprove (got %)', p_decision using errcode = '22023' ;
  end if ;
  v_note :=$o1$,
    $o2$  v_target := public.approval_decision_target(w.status, w.approval_status, w.authority_level, w.meta, v_dec) ;
  v_new_appr := case v_dec when 'approve' then 'approved' when 'reject' then 'rejected' else 'pending' end ;
  v_audit_dec := case v_dec when 'approve' then 'approved' when 'reject' then 'rejected'
                            else case w.approval_status when 'approved' then 'un_approve' else 'un_reject' end end ;
$o2$,
    $o3$  insert into public.governance_audit (user_id, work_item_id, from_status, to_status, authority_level, action_category,
                                       decided_by, decision, confidence, notes)
  values (w.user_id, w.id, w.status,$o3$,
    $o4$                 coalesce(w.ticket_code, w.id::text), p_said_at, v_token, v_dec, v_quote))
  returning id into v_audit ;
$o4$,
    $o5$   where id = w.id ;

  if v_dec = 'unapprove' then
$o5$];
  v_new text[] := array[
    $n0$  v_audit    uuid := gen_random_uuid() ;
  v_revoke   boolean := false ;
$n0$,
    $n1$  if v_dec not in ('approve','reject','unapprove','revoke') then
    raise exception 'SB-770: decision must be approve, reject, unapprove or revoke (got %)', p_decision using errcode = '22023' ;
  end if ;
  v_note :=$n1$,
    $n2$  -- SB-874 (design v3 3.6): 'revoke', or 'reject' on a ticket JARVIS approved, works in any open status: the pinned
  -- UPDATE below records Jason's rejection and puts the ticket on hold; held_by_gate is set by a separate UPDATE after it.
  if v_dec = 'revoke' and not (w.approved_by = 'JARVIS — Master Orchestrator' and w.approval_status = 'approved') then
    raise exception 'SB-874: revoke applies only to a ticket JARVIS approved (% is %, approved_by %)', w.ticket_code, w.approval_status, coalesce(w.approved_by, 'null') using errcode = '22023' ;
  end if ;
  v_revoke := v_dec in ('reject','revoke') and w.approved_by = 'JARVIS — Master Orchestrator' and w.approval_status = 'approved' ;
  if v_revoke then
    v_target := 'on_hold' ;
  else
    v_target := public.approval_decision_target(w.status, w.approval_status, w.authority_level, w.meta, v_dec) ;
  end if ;
  v_new_appr := case when v_revoke then 'rejected' else case v_dec when 'approve' then 'approved' when 'reject' then 'rejected' else 'pending' end end ;
  v_audit_dec := case when v_revoke then 'revoked' else case v_dec when 'approve' then 'approved' when 'reject' then 'rejected'
                            else case w.approval_status when 'approved' then 'un_approve' else 'un_reject' end end end ;
$n2$,
    $n3$  -- SB-874: no RETURNING (the id is generated above), so the governance_audit insert guard's frame pin cannot be
  -- matched by a hand-written copy with a quoted alias appended.
  insert into public.governance_audit (id, user_id, work_item_id, from_status, to_status, authority_level, action_category,
                                       decided_by, decision, confidence, notes)
  values (v_audit, w.user_id, w.id, w.status,$n3$,
    $n4$                 coalesce(w.ticket_code, w.id::text), p_said_at, v_token, v_dec, v_quote)) ;

  if v_revoke then
    v_dec := 'reject' ;
  end if ;
$n4$,
    $n5$   where id = w.id ;

  if v_revoke then
    update public.work_items set held_by_gate = 'jarvis_revoked' where id = w.id ;
  end if ;
  if v_dec = 'unapprove' then
$n5$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)'::regprocedure) is distinct from 'c0d914dc6b64566305cb6a14df6787aa' then
    raise exception 'SB-874 M2: decide_work_item_chat is not c0d914dc before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M2: decide_work_item_chat edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)'::regprocedure) is distinct from '790adf948a3570d649787898cf0cb88a' then
    raise exception 'SB-874 M2: decide_work_item_chat md5 after the edit is not 790adf94';
  end if;
end
$edit_decide_work_item_chat$;

do $edit_audit_approval_decision$
declare
  v_def text;
  v_old text[] := array[
    $o0$  -- chat path: decide_work_item_chat wrote the row with the quote
  if current_setting('supabrain.approval_path', true) = 'jarvis_chat'
$o0$];
  v_new text[] := array[
    $n0$  -- chat path and JARVIS L3 path (SB-874): decide_work_item_chat / decide_work_item_jarvis wrote the row
  if current_setting('supabrain.approval_path', true) in ('jarvis_chat', 'jarvis_l3')
$n0$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_decision()'::regprocedure) is distinct from '2729a2831df352032a1c53461d609810' then
    raise exception 'SB-874 M2: audit_approval_decision is not 2729a283 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.audit_approval_decision()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M2: audit_approval_decision edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_decision()'::regprocedure) is distinct from 'f5641c232bdd659a3225da2fe6aad952' then
    raise exception 'SB-874 M2: audit_approval_decision md5 after the edit is not f5641c23';
  end if;
end
$edit_audit_approval_decision$;

do $edit_audit_authority_governance$
declare
  v_def text;
  v_old text[] := array[
    $o0$  -- SB-770: decide_work_item_chat writes its own governance_audit row (with the quote) for this item.
  IF TG_OP = 'UPDATE'
     AND current_setting('supabrain.approval_path', true) = 'jarvis_chat'
$o0$];
  v_new text[] := array[
    $n0$  -- SB-770: decide_work_item_chat writes its own governance_audit row (with the quote) for this item.
  -- SB-874: so does decide_work_item_jarvis.
  IF TG_OP = 'UPDATE'
     AND current_setting('supabrain.approval_path', true) IN ('jarvis_chat', 'jarvis_l3')
$n0$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure) is distinct from '1f61ea7d0310e35e2dc4bf769ebc5ac1' then
    raise exception 'SB-874 M2: audit_authority_governance is not 1f61ea7d before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.audit_authority_governance()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M2: audit_authority_governance edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure) is distinct from '622b32558a64a15ed1ae33e37dbe96d0' then
    raise exception 'SB-874 M2: audit_authority_governance md5 after the edit is not 622b3255';
  end if;
end
$edit_audit_authority_governance$;


-- 4 governance_audit insert guard: decide_work_item_jarvis joins the writer frames (reserved prefix 'JARVIS L3 decision');
--   decide_work_item_chat's audit INSERT no longer ends in RETURNING, so its frame is re-pinned (closes the M1 residual).
create or replace function public.enforce_governance_audit_insert()
 returns trigger
 language plpgsql
 security definer
 set search_path to ''
as $fn$
declare
  -- Writer frames (SB-770 fix1 pattern): the frame right under this trigger must be one of these functions running the
  -- statement whose text md5 is pinned here. Pinned statements end where a quoted alias cannot follow, except the two
  -- marked RETURNING below (residual, design v3 section 4.2). Editing a pinned statement needs this list updated with it.
  c_sig constant text[] := array['public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', 'public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)', 'public.ddl_arm_override(uuid,text,timestamp with time zone)', 'public.audit_approval_decision()', 'public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)', 'public.audit_record_binding(uuid,text,text,text,text,numeric)', 'public.phb_set_jarvis_delegation(boolean,text)', 'public.audit_authority_governance()', 'public.audit_authority_governance()', 'public.audit_approval_reversal()', 'public.decide_work_item_jarvis(uuid,text,text,numeric)'] ;
  c_md5 constant text[] := array['93fb76200d175a4e4bb870fe29fe5e5e', '30c59d878cec5ae14330623dec23f684', 'babe007482ec6e53644e0c2fd40523c2', '07bc17ccdfa02a8119c0a723b64c583f', '906cfeee769a1a95f8f947d05ec761e5', 'e5a191b5fabdc5ecd5e0a70a1f90eea0', '486b737b72ca5fa3828641c34ee742f0', '97b6de13ff2cd504a8959c2415736193', '7cf0f78042c3e0e17ec552afa46553fe', '180e439afca980b1c6449db8b4ae9d51', 'fa92f6705783e89518810b133c352879'] ;
  c_who constant text[] := array['decide_work_item_chat', 'signoff_test_case_uat', 'ddl_arm_override', 'audit_approval_decision', 'audit_record_jason_decision', 'audit_record_binding', 'phb_set_jarvis_delegation', 'audit_authority_governance', 'audit_authority_governance', 'audit_approval_reversal', 'decide_work_item_jarvis'] ;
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

-- 5 v_phb_ticket_verdicts: SKIP_NOT_JASON_APPROVED reads phb_is_approved (the view's own "approved" column) instead of the
--   literal approved_by, so a JARVIS L3 approval in effect is eligible in L3 lanes. The verdict keeps its name.
do $view_edit$
declare v_def text; v_opts text;
begin
  v_def := pg_catalog.pg_get_viewdef('public.v_phb_ticket_verdicts'::regclass);
  if pg_catalog.md5(v_def) is distinct from '72965e44d56c6b263a7d362e7b4d7cb2' then
    raise exception 'SB-874 M2: v_phb_ticket_verdicts is not 72965e44 before the edit';
  end if;
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, $vo$WHEN ((f.al >= 3) AND ((f.appr_by IS DISTINCT FROM 'Jason Paulsen'::text) OR (f.appr_at IS NULL))) THEN 'SKIP_NOT_JASON_APPROVED'::text$vo$, ''))) / pg_catalog.length($vo$WHEN ((f.al >= 3) AND ((f.appr_by IS DISTINCT FROM 'Jason Paulsen'::text) OR (f.appr_at IS NULL))) THEN 'SKIP_NOT_JASON_APPROVED'::text$vo$) <> 1 then
    raise exception 'SB-874 M2: v_phb_ticket_verdicts anchor not found exactly once';
  end if;
  v_def := pg_catalog.replace(v_def, $vo$WHEN ((f.al >= 3) AND ((f.appr_by IS DISTINCT FROM 'Jason Paulsen'::text) OR (f.appr_at IS NULL))) THEN 'SKIP_NOT_JASON_APPROVED'::text$vo$, $vn$WHEN ((f.al >= 3) AND (NOT f.approved)) THEN 'SKIP_NOT_JASON_APPROVED'::text$vn$);
  execute 'create or replace view public.v_phb_ticket_verdicts with (security_invoker = true) as ' || v_def;
  if pg_catalog.strpos(pg_catalog.pg_get_viewdef('public.v_phb_ticket_verdicts'::regclass), $vn$WHEN ((f.al >= 3) AND (NOT f.approved)) THEN 'SKIP_NOT_JASON_APPROVED'::text$vn$) = 0
     or pg_catalog.strpos(pg_catalog.pg_get_viewdef('public.v_phb_ticket_verdicts'::regclass), $vo$WHEN ((f.al >= 3) AND ((f.appr_by IS DISTINCT FROM 'Jason Paulsen'::text) OR (f.appr_at IS NULL))) THEN 'SKIP_NOT_JASON_APPROVED'::text$vo$) > 0
     or (select c.reloptions::text from pg_catalog.pg_class c where c.oid = 'public.v_phb_ticket_verdicts'::regclass) is distinct from '{security_invoker=true}' then
    raise exception 'SB-874 M2: v_phb_ticket_verdicts edit did not take';
  end if;
end
$view_edit$;

-- 6 H15 re-pin in the same transaction (SB-877 R1) and H17
do $holder_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$      ('public.audit_approval_decision()', '2729a2831df352032a1c53461d609810'),$o0$,
    $o1$      ('public.audit_authority_governance()', '1f61ea7d0310e35e2dc4bf769ebc5ac1'),$o1$,
    $o2$      ('public.enforce_human_approval()', 'def1f6ecc2f200d98587b53bc21b4eee'),$o2$,
    $o3$      ('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', 'c0d914dc6b64566305cb6a14df6787aa'),$o3$,
    $o4$      ('public.enforce_governance_audit_insert()', 'bb1bdf5eafc63028fbe315c8ae714032'),$o4$,
    $o5$      ('public.phb_set_jarvis_delegation(boolean,text)', 'b3fa6b3e4c4550abbaef6732aaf2bf85')
    -- SB-876 GR-1: the pin holder itself.$o5$,
    $o6$      ('public.governance_audit', 'trg_governance_audit_no_truncate', 'governance_audit_append_only', 'O')) as g (tbl, tgname, fn, pin_state)$o6$,
    $o7$  -- G1 (SB-513): live anon/authenticated grants$o7$,
    $o8$    -- G1 (SB-513)
$o8$];
  v_new text[] := array[
    $n0$      ('public.audit_approval_decision()', 'f5641c232bdd659a3225da2fe6aad952'),  -- SB-874 M2$n0$,
    $n1$      ('public.audit_authority_governance()', '622b32558a64a15ed1ae33e37dbe96d0'),  -- SB-874 M2$n1$,
    $n2$      ('public.enforce_human_approval()', 'fa8645f993920f29e3511753492975ad'),  -- SB-874 M2$n2$,
    $n3$      ('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', '790adf948a3570d649787898cf0cb88a'),  -- SB-874 M2$n3$,
    $n4$      ('public.enforce_governance_audit_insert()', '0cc69c5b72ded99e8392f85c179f1b2b'),  -- SB-874 M2$n4$,
    $n5$      ('public.phb_set_jarvis_delegation(boolean,text)', 'b3fa6b3e4c4550abbaef6732aaf2bf85'),
      -- SB-874 M2 (sb874_p1_jarvis_l3): the JARVIS path, its audit-row check and reader, and the approval functions
      ('public.decide_work_item_jarvis(uuid,text,text,numeric)', '8c0477dc77d31c7e5db98734f9787725'),
      ('public.phb_jarvis_approval_ok(public.work_items,boolean)', '4f7dcc1c9551815199ce3a60a046c1de'),
      ('public.pe_jarvis_l3_decisions(timestamp with time zone)', 'e75d949aa1689ab5b1bef512e9501475'),
      ('public.phb_is_approved(public.work_items)', '8a36467894539fdf050f48b6b31a74d0'),
      ('public.enforce_authority_governance()', '435b21acc30384b257b391967c3482a6'),
      ('public.decide_work_item(uuid,text,text)', '7bf282acd64affe9553bf5d2ee366505'),
      ('public.approval_decision_target(text,text,integer,jsonb,text)', '0e88a4bd9e2b6f6950f5c8fe974b9825'),
      ('public.oauth_client_id()', '24a72ec089eea1769a60aad8f592dbc0')
    -- SB-876 GR-1: the pin holder itself.$n5$,
    $n6$      ('public.governance_audit', 'trg_governance_audit_no_truncate', 'governance_audit_append_only', 'O'),
      -- SB-874 M2 (sb874_p1_jarvis_l3)
      ('public.work_items', 'trg_enforce_authority_governance', 'enforce_authority_governance', 'O')) as g (tbl, tgname, fn, pin_state)$n6$,
    $n7$  -- H17 (SB-874): JARVIS L3 decisions stay on the path, under the cap, at L3, and out of work until cooling-off ends
  h17 as (
    select coalesce(w.ticket_code, w.id::text) as subj,
      'approved_by ' || w.approved_by || ' at L' || coalesce(w.authority_level::text, 'null') || ' without a matching decide_work_item_jarvis audit row, or no longer at effective L3 in a delegable category' as why
    from work_items w
    where w.user_id = p_user_id and not coalesce(w.archived, false) and w.status not in ('done', 'cancelled')
      and w.approved_by ilike 'jarvis%' and coalesce(w.authority_level, 0) >= 3
      and not public.phb_jarvis_approval_ok(w, false)
    union all
    select coalesce(w.ticket_code, w.id::text), 'in ' || w.status || ' while its JARVIS approval is still cooling off'
    from work_items w
    where w.user_id = p_user_id and w.approved_by = 'JARVIS — Master Orchestrator' and w.status in ('in_progress', 'review', 'done')
      and public.phb_jarvis_approval_ok(w, false) and not public.phb_jarvis_approval_ok(w, true)
    union all
    select 'JARVIS L3 decision ' || a.id::text, 'recorded at authority level ' || coalesce(a.authority_level::text, 'null') || ' (must be 3)'
    from governance_audit a
    where a.notes like 'JARVIS L3 decision |%' and a.created_at > now() - interval '14 days' and a.authority_level is distinct from 3
    union all
    select 'cap', x.n || ' JARVIS L3 decisions in the last 24 hours (cap 10)'
    from (select count(*) as n from governance_audit a where a.notes like 'JARVIS L3 decision |%' and a.created_at > now() - interval '24 hours') x
    where x.n > 10
    union all
    -- QA D12 (v2): the kill switch equals Jason's last phb_set_jarvis_delegation row (off when he never set it). A flip
    -- that bypassed the setter (replica mode, D2) shows here.
    select 'kill switch', 'authority_levels L3 jarvis_delegation_enabled is ' || coalesce(k.live::text, 'null')
      || ' but Jason''s last phb_set_jarvis_delegation row says ' || k.rec::text
    from (select (select l.jarvis_delegation_enabled from authority_levels l where l.level = 3) as live,
                 coalesce((select a.decision = 'delegation_on' from governance_audit a
                            where a.notes like 'SB-874 kill switch: %' and a.decided_by = 'Jason Paulsen'
                              and a.decision in ('delegation_on', 'delegation_off')
                            order by a.created_at desc, a.id desc limit 1), false) as rec) k
    where k.live is distinct from k.rec
    ),
  -- G1 (SB-513): live anon/authenticated grants$n7$,
    $n8$    -- H17 (SB-874)
    union all
    select 'H17', 'JARVIS L3 decisions: on the path, capped, at L3, cooling-off respected', h.subj, true, 'high', h.why from h17 h
    union all
    select 'H17', 'JARVIS L3 decisions: on the path, capped, at L3, cooling-off respected', 'all', false, 'info',
      'pass: ' || (select count(*) from governance_audit a where a.notes like 'JARVIS L3 decision |%' and a.created_at > now() - interval '24 hours')
        || ' JARVIS L3 decisions in the last 24 hours (cap 10); every live JARVIS approval matches its audit row; kill switch matches Jason''s last setting'
    where not exists (select 1 from h17)
    -- G1 (SB-513)
$n8$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)
     is distinct from 'da61b11a5dce3dbda95bc51db98ff706' then
    raise exception 'SB-874 M2: holder is not da61b11a before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 M2: holder edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)
     is distinct from '003008322fcad5251bf77047e62c338e' then
    raise exception 'SB-874 M2: holder md5 after the edit is not 00300832';
  end if;
end
$holder_edit$;

-- 7 the holder pin row (label by the token's basis; checked by the insert guard at write time and by H15 at read time)
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 4, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 003008322fcad5251bf77047e62c338e | SB-874 M2 migration sb874_p1_jarvis_l3: '
       || 'H15 pins 32 functions and 17 triggers, H17 added, pe_governance_drift_checks da61b11a -> 00300832 | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b'
               then 'DL-1 standing instruction point 1, TEST build (governance_audit 4d4ad087)'
               else 'Jason''s apply words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override')
   and t.txid = pg_catalog.txid_current();

-- P1 post-checks; any failure rolls the whole migration back
do $post$
declare
  v_bad   text;
  v_tok   text := pg_catalog.current_setting('supabrain.ddl_override');
  v_wi    uuid;
  v_fail  text[] := '{}';
  v_viol  integer;
  v_pass  integer;
  v_h17   integer;
begin
  select t.work_item_id into v_wi from public.ddl_override_tokens t where t.id::text = v_tok;
  -- the kill switch is off, so the JARVIS path refuses; a forged JARVIS L3 audit row is refused
  begin
    perform public.decide_work_item_jarvis(v_wi, 'approve', 'SB-874 M2 post-check probe', 0.9);
    v_fail := v_fail || 'jarvis_path_open_with_kill_switch_off'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' or sqlerrm not like 'SB-874: JARVIS L3 delegation is switched off%' then v_fail := v_fail || ('kill_switch_probe:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    insert into public.governance_audit (work_item_id, decided_by, decision, notes)
    values (v_wi, 'JARVIS — Master Orchestrator', 'approved', 'JARVIS L3 decision | forged by the M2 post-check');
    v_fail := v_fail || 'forged_l3_row_allowed'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlstate <> '42501' then v_fail := v_fail || ('forged_l3_probe:' || sqlstate); end if;
  end;
  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') <> v_tok then
    perform pg_catalog.set_config('supabrain.ddl_override', v_tok, true);
    v_fail := v_fail || 'override_setting_was_not_restored_by_subtransaction_rollback'::text;
  end if;

  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%'),
         count(*) filter (where d.check_code = 'H17' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: %')
    into v_viol, v_pass, v_h17
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code in ('H15', 'H17');

  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '003008322fcad5251bf77047e62c338e' then 'holder_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_is_approved(public.work_items)')) is distinct from '8a36467894539fdf050f48b6b31a74d0' then 'phb_is_approved_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')) is distinct from '0cc69c5b72ded99e8392f85c179f1b2b' then 'guard_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamp with time zone)')) is distinct from '0bc14df5a8c4cf965c542edd916f65ed' then 'ddl_arm_override_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_jarvis_approval_ok(public.work_items,boolean)')) is distinct from '4f7dcc1c9551815199ce3a60a046c1de' then 'phb_jarvis_approval_ok_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_jarvis(uuid,text,text,numeric)')) is distinct from '8c0477dc77d31c7e5db98734f9787725' then 'decide_work_item_jarvis_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_jarvis_l3_decisions(timestamp with time zone)')) is distinct from 'e75d949aa1689ab5b1bef512e9501475' then 'pe_jarvis_l3_decisions_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')) is distinct from 'fa8645f993920f29e3511753492975ad' then 'enforce_human_approval_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_governance()')) is distinct from '435b21acc30384b257b391967c3482a6' then 'enforce_authority_governance_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item(uuid,text,text)')) is distinct from '7bf282acd64affe9553bf5d2ee366505' then 'decide_work_item_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)')) is distinct from '790adf948a3570d649787898cf0cb88a' then 'decide_work_item_chat_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')) is distinct from 'f5641c232bdd659a3225da2fe6aad952' then 'audit_approval_decision_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')) is distinct from '622b32558a64a15ed1ae33e37dbe96d0' then 'audit_authority_governance_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_api_login()')) is distinct from '72207654ff944077e74b6d46706f4eaa' then 'approval_api_login_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_decision_target(text,text,integer,jsonb,text)')) is distinct from '0e88a4bd9e2b6f6950f5c8fe974b9825' then 'approval_decision_target_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_jason_session()')) is distinct from '64e3872fd4ce35661d869f36b8435575' then 'is_jason_session_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.oauth_client_id()')) is distinct from '24a72ec089eea1769a60aad8f592dbc0' then 'oauth_client_id_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)')) is distinct from '12740885e3400dfd0e9e4f96164c1419' then 'signoff_test_case_uat_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_reversal()')) is distinct from '40893ec27153a52f470d7545f790cd28' then 'audit_approval_reversal (M1 v2)_changed' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.enforce_human_approval()'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_ehp') then 'ehp_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.enforce_authority_governance()'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_eag') then 'eag_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item(uuid,text,text)'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_dwi') then 'dwi_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_chat') then 'chat_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_approval_decision()'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_aad') then 'aad_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.audit_authority_governance()'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_aag') then 'aag_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.phb_is_approved(public.work_items)'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_phb') then 'phb_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.enforce_governance_audit_insert()'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_guard') then 'guard_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from pg_catalog.current_setting('sb874.m2_props_holder') then 'holder_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_jarvis_approval_ok(public.work_items,boolean)')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres,authenticated=X/postgres}' then 'phb_jarvis_approval_ok_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_jarvis(uuid,text,text,numeric)')) is distinct from 'true|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres}' then 'decide_work_item_jarvis_props' end,
    case when (select p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_jarvis_l3_decisions(timestamp with time zone)')) is distinct from 'false|{"search_path=\"\""}|{postgres=X/postgres,service_role=X/postgres}' then 'pe_jarvis_l3_decisions_props' end,
    case when (select l.jarvis_delegation_enabled from public.authority_levels l where l.level = 3) is distinct from false then 'kill_switch_not_off' end,
    case when (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok) < 16
              or (select t.last_used from public.ddl_override_tokens t where t.id::text = v_tok) not like '%pe_governance_drift_checks%'
         then 'override_use (expected at least 16, last on the holder)' end,
    case when pg_catalog.cardinality(v_fail) > 0 then 'negative_proofs(' || pg_catalog.array_to_string(v_fail, ' ') || ')' end,
    case when v_viol <> 0 or v_pass <> 1 then 'h15_not_green(' || v_viol || ' violations, ' || v_pass || ' pass rows)' end,
    case when v_h17 <> 1 then 'h17_not_green' end,
    case when coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') <> v_tok then 'override_setting_not_restored' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-874 M2 post-check failed: %', v_bad;
  end if;
  raise notice 'SB-874 M2 build record: pe_governance_drift_checks %, enforce_human_approval %, decide_work_item_jarvis %, H15 pass 32 functions and 17 triggers, H17 pass, kill switch off, override used %',
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.enforce_human_approval()'::regprocedure),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.decide_work_item_jarvis(uuid,text,text,numeric)'::regprocedure),
    (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok);
end
$post$;
;
