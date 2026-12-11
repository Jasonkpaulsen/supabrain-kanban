-- ============================================================================
-- migration_PROD.sql : sb876_gr1_guard_release v3 (SB-876, GR-1), PRODUCTION template. NOT APPLIED.
-- Apply only after migration_TEST.sql is applied on TEST with QA GO there (change-log rule 3), on Jason's apply words
-- naming this file's md5, ddl_guard c9e68054 and pe_governance_drift_checks c8cde566 (L4 governance_change,
-- attended override; DL-1 does not cover it and the gate below refuses the DL-1 text). As ONE migration named
-- sb876_gr1_guard_release with apply_migration, attended, between slots.
-- Fill the two bracketed placeholders on the arm line (his exact words and when he said them; the only bracketed tokens).
-- Unfilled, the arm refuses and nothing is written.
-- Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('148ebf38-afbf-41ad-a86e-7ab71b0abfa7'::uuid,
  nullif($w$I approve the SB-876 production apply with ddl_arm_override: migration_PROD.sql 7bddbc3e, ddl_guard 734a9984 to c9e68054 and pe_governance_drift_checks afef61ba to c8cde566.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-03T09:22:00-05:00'::timestamptz);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-876: migration_PROD.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

do $quotegate$
declare v_quote text; v_said timestamptz;
begin
  select t.quote, t.said_at into v_quote, v_said from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-876: migration_PROD.sql: ddl_arm_override is not armed in this transaction';
  end if;
  if pg_catalog.md5(v_quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then
    raise exception 'SB-876: migration_PROD.sql: GR-1 is L4 (governance objects); DL-1 point 3 keeps it with Jason, so production needs his own words, not the DL-1 text';
  end if;
  if pg_catalog.strpos(v_quote, 'c9e68054') = 0 or pg_catalog.strpos(v_quote, 'c8cde566') = 0 then
    raise exception 'SB-876: migration_PROD.sql: the armed quote must name ddl_guard c9e68054 and pe_governance_drift_checks c8cde566';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-876: migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
  end if;
end
$quotegate$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb876_gr1_guard_release v3 (SB-876, GR-1). Spec: SB-876/spec.md (System Architect, 2026-12-02 evening).
-- One ddl_guard replacement (fleet_ and pe_ protected; the identity functions approval_api_login, approval_decision_target,
-- governance_principal, is_jason_session and oauth_client_id protected by exact name; env_change_ledger and governance_pins
-- protected by name) and, in the same transaction, the H15 re-pin in pe_governance_drift_checks (ddl_guard pin moved to
-- the new body, holder pin added). The arm quote was checked by the file's own header (TEST: DL-1; production: Jason's words).
-- Method: each live definition is edited in place by exact anchors (each found once) and pinned by md5 (SB-862 A1-1).
set local lock_timeout = '5s';
set local statement_timeout = '180s';

-- P0 preflight: session, override, baseline md5s, event triggers, H15 green before the change
do $pre$
declare
  v_bad   text;
  v_used  integer;
  v_viol  integer;
  v_pass  integer;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-876 preflight: session_user is %, ddl_guard acts only for postgres sessions', session_user;
  end if;
  if coalesce(pg_catalog.current_setting('application_name', true), '') like 'supabase/dashboard%' then
    raise exception 'SB-876 preflight: application_name starts with supabase/dashboard, so ddl_guard would skip this session (SB-869)';
  end if;
  select t.used_count into v_used
    from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
     and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-876 preflight: ddl_arm_override is not armed in this transaction';
  end if;
  if v_used <> 0 then
    raise exception 'SB-876 preflight: the override token was already used (%) before this package', v_used;
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '734a998497223cab8ea4a1d4bc730eb1' then 'ddl_guard' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamp with time zone)')) is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b' then 'ddl_arm_override' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'afef61babafc89ff2aae58b8805e857e' then 'pe_governance_drift_checks' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_summary(jsonb,uuid)')) is distinct from '3e46d14b7786082345db06d074d7a790' then 'pe_governance_drift_summary' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.fleet_review_mode()')) is distinct from 'ae5c0b8e8dba9ce5f255a1f7ebbb7806' then 'fleet_review_mode' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_api_login()')) is distinct from '72207654ff944077e74b6d46706f4eaa' then 'approval_api_login' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_decision_target(text,text,integer,jsonb,text)')) is distinct from '0e88a4bd9e2b6f6950f5c8fe974b9825' then 'approval_decision_target' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_jason_session()')) is distinct from '64e3872fd4ce35661d869f36b8435575' then 'is_jason_session' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.oauth_client_id()')) is distinct from '24a72ec089eea1769a60aad8f592dbc0' then 'oauth_client_id' end,
    case when (select pg_catalog.array_agg(e.evtname::text || ':' || e.evtenabled::text order by e.evtname) from pg_catalog.pg_event_trigger e where e.evtfoid = 'public.ddl_guard()'::regprocedure)
              is distinct from array['ddl_guard_drop:O', 'ddl_guard_end:O', 'ddl_guard_start:O'] then 'ddl_guard_event_triggers' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-876 preflight failed (baseline moved; rebuild the package on the live state): %', v_bad;
  end if;
  select count(*) filter (where d.is_violation),
         count(*) filter (where d.subject = 'all' and not d.is_violation and d.detail like 'pass: 9 functions and 3 triggers match the pins%')
    into v_viol, v_pass
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15';
  if v_viol <> 0 or v_pass <> 1 then
    raise exception 'SB-876 preflight: H15 is not green before the change (% violations, % pass rows); fix that first', v_viol, v_pass;
  end if;
  perform pg_catalog.set_config('sb876.props_ddl_guard', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure), true);
  perform pg_catalog.set_config('sb876.props_holder', (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure), true);
  raise notice 'SB-876 preflight ok: env_change_ledger %, governance_pins %, earlier holder pin rows %',
    case when pg_catalog.to_regclass('public.env_change_ledger') is null then 'absent (protected by name once SB-868 creates it)' else 'present' end,
    case when pg_catalog.to_regclass('public.governance_pins') is null then 'absent (protected by name once SB-878 creates it)' else 'present' end,
    (select count(*) from public.governance_audit a where a.notes like 'H15 holder pin | %');
end
$pre$;

-- 1 ddl_guard: fleet_, pe_ and the identity functions join the protected functions; env_change_ledger and governance_pins
--   join the protected tables
do $ddl_guard_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$|ddl_|external_connection_)';
$o0$,
    $o1$'security_grant_baseline','phb_ticket_requests'];
$o1$];
  v_new text[] := array[
    $n0$|ddl_|external_connection_|fleet_|pe_)|^(approval_api_login|approval_decision_target|governance_principal|is_jason_session|oauth_client_id)$';
  -- SB-876 GR-1 (Jason 2026-12-02, D3 and D5): fleet_ (J8, moved out of SB-867) and pe_ (pe_governance_drift_checks holds the H15 pins).
  -- SB-876 GR-1 v2 (SB-874 D5, Phase 0 P0-1, QA C4): the identity functions by exact name; governance_principal is also a protected table.
$n0$,
    $n1$'security_grant_baseline','phb_ticket_requests',
    'env_change_ledger','governance_pins'];
  -- SB-876 GR-1 (D4, SB-868 Q5): env_change_ledger; v2 (SB-874 D5, SB-878 Q1): governance_pins. Both are matched by name,
  -- so each rule applies from the moment SB-868 or SB-878 creates the table.
$n1$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
     is distinct from '734a998497223cab8ea4a1d4bc730eb1' then
    raise exception 'SB-876: ddl_guard is not 734a9984 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.ddl_guard()'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-876: ddl_guard edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
     is distinct from 'c9e68054069c19fe0faaa629237a49fe' then
    raise exception 'SB-876: ddl_guard md5 after the edit is not c9e68054';
  end if;
end
$ddl_guard_edit$;

-- 2 H15 re-pin in the same transaction: ddl_guard pin -> the new body, plus the holder's own pin (read from step 3's row).
--   This replacement already runs under the new guard (pe_ is protected now), so it uses the armed override.
do $holder_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$      ('public.ddl_guard()', '734a998497223cab8ea4a1d4bc730eb1'),
      ('public.ddl_arm_override(uuid,text,timestamp with time zone)', '9f7d34fdde0a30ab47870bd8e9d2386b')) as f (sig, pin)
$o0$];
  v_new text[] := array[
    $n0$      ('public.ddl_guard()', 'c9e68054069c19fe0faaa629237a49fe'),
      ('public.ddl_arm_override(uuid,text,timestamp with time zone)', '9f7d34fdde0a30ab47870bd8e9d2386b')
    -- SB-876 GR-1: the pin holder itself. A body cannot hold its own md5, so this pin is read from the newest
    -- governance_audit row 'H15 holder pin | ...' (append-only table). It counts only when: the row's decision is
    -- 'approved'; the ddl_override_tokens row it names was armed in the same transaction (armed_at = created_at) on the
    -- same work item and was used; no other pin row names that token; and decided_by matches the token's quote basis:
    -- 'Jason Paulsen' only with Jason's own words (quote md5 is not DL-1's), 'JARVIS — Master Orchestrator' only with the
    -- DL-1 text (md5 f5dc18f5) and only where _env.marker exists (TEST; DL-1 never covers a governance object on
    -- production). Otherwise the pin is 'none', which H15 reports as a violation (fail closed). Never refreshed from the
    -- live body.
    union all
    select 'public.pe_governance_drift_checks(jsonb,uuid)',
      coalesce((select hp.pin
                  from (select pg_catalog.substring(a.notes, '^H15 holder pin [|] public[.]pe_governance_drift_checks[(]jsonb,uuid[)] [|] md5 ([0-9a-f]{32}) [|]') as pin,
                               pg_catalog.substring(a.notes, '[|] override token ([0-9a-f-]{36}) [|]') as tok,
                               a.created_at, a.work_item_id, a.decided_by, a.decision
                          from governance_audit a
                         where a.notes like 'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 %'
                         order by a.created_at desc, a.id desc
                         limit 1) hp
                 where hp.decision = 'approved'
                   and exists (select 1 from ddl_override_tokens t
                                where t.id::text = hp.tok
                                  and t.armed_at = hp.created_at
                                  and t.work_item_id is not distinct from hp.work_item_id
                                  and t.used_count >= 1
                                  and ((hp.decided_by = 'Jason Paulsen'
                                        and pg_catalog.md5(t.quote) <> 'f5dc18f5f1e55dc85dd50448e802385b')
                                    or (hp.decided_by = 'JARVIS — Master Orchestrator'
                                        and pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b'
                                        and pg_catalog.to_regclass('_env.marker') is not null)))
                   and (select count(*) from governance_audit a2
                         where a2.notes like 'H15 holder pin | %'
                           and pg_catalog.strpos(a2.notes, '| override token ' || hp.tok || ' |') > 0) = 1), 'none')) as f (sig, pin)
$n0$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)
     is distinct from 'afef61babafc89ff2aae58b8805e857e' then
    raise exception 'SB-876: holder is not afef61ba before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-876: holder edit anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)
     is distinct from 'c8cde5665b38507db8bce0e526a3e412' then
    raise exception 'SB-876: holder md5 after the edit is not c8cde566';
  end if;
end
$holder_edit$;

-- 3 the holder pin row (append-only governance_audit; names the override token armed in this transaction, which H15 checks).
--   decided_by follows the quote basis: JARVIS for the DL-1 text (TEST), Jason only for his own words (production).
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 4, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 c8cde5665b38507db8bce0e526a3e412 | SB-876 GR-1 v3 migration sb876_gr1_guard_release: '
       || 'ddl_guard 734a9984 -> c9e68054, pe_governance_drift_checks afef61ba -> c8cde566 | override token ' || t.id::text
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
  v_bad     text;
  v_tok     text := pg_catalog.current_setting('supabrain.ddl_override');
  v_re      text := pg_catalog.substring((select p.prosrc from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure), 'c_protected_fn\s+constant\s+text\s*:=\s*''([^'']+)''');
  v_allowed text[] := '{}';
  v_viol    integer;
  v_pass    integer;
begin
  -- negative proofs inside rolled-back subtransactions: without the override, replacing a fleet_, a pe_ or an identity
  -- function is refused (42501). Any replacement that is NOT refused is collected and fails the migration.
  begin
    perform pg_catalog.set_config('supabrain.ddl_override', '', true);
    execute pg_catalog.pg_get_functiondef('public.fleet_review_mode()'::regprocedure);
    v_allowed := pg_catalog.array_append(v_allowed, 'public.fleet_review_mode()');
  exception when insufficient_privilege then
    null;
  end;
  perform pg_catalog.set_config('supabrain.ddl_override', v_tok, true);
  begin
    perform pg_catalog.set_config('supabrain.ddl_override', '', true);
    execute pg_catalog.pg_get_functiondef('public.pe_governance_drift_summary(jsonb,uuid)'::regprocedure);
    v_allowed := pg_catalog.array_append(v_allowed, 'public.pe_governance_drift_summary(jsonb,uuid)');
  exception when insufficient_privilege then
    null;
  end;
  perform pg_catalog.set_config('supabrain.ddl_override', v_tok, true);
  begin
    perform pg_catalog.set_config('supabrain.ddl_override', '', true);
    execute pg_catalog.pg_get_functiondef('public.approval_api_login()'::regprocedure);
    v_allowed := pg_catalog.array_append(v_allowed, 'public.approval_api_login()');
  exception when insufficient_privilege then
    null;
  end;
  perform pg_catalog.set_config('supabrain.ddl_override', v_tok, true);
  begin
    perform pg_catalog.set_config('supabrain.ddl_override', '', true);
    execute pg_catalog.pg_get_functiondef('public.approval_decision_target(text,text,integer,jsonb,text)'::regprocedure);
    v_allowed := pg_catalog.array_append(v_allowed, 'public.approval_decision_target(text,text,integer,jsonb,text)');
  exception when insufficient_privilege then
    null;
  end;
  perform pg_catalog.set_config('supabrain.ddl_override', v_tok, true);
  begin
    perform pg_catalog.set_config('supabrain.ddl_override', '', true);
    execute pg_catalog.pg_get_functiondef('public.is_jason_session()'::regprocedure);
    v_allowed := pg_catalog.array_append(v_allowed, 'public.is_jason_session()');
  exception when insufficient_privilege then
    null;
  end;
  perform pg_catalog.set_config('supabrain.ddl_override', v_tok, true);
  begin
    perform pg_catalog.set_config('supabrain.ddl_override', '', true);
    execute pg_catalog.pg_get_functiondef('public.oauth_client_id()'::regprocedure);
    v_allowed := pg_catalog.array_append(v_allowed, 'public.oauth_client_id()');
  exception when insufficient_privilege then
    null;
  end;
  perform pg_catalog.set_config('supabrain.ddl_override', v_tok, true);
  select count(*) filter (where d.is_violation),
         count(*) filter (where d.subject = 'all' and not d.is_violation and d.detail like 'pass: 10 functions and 3 triggers match the pins%')
    into v_viol, v_pass
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15';
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from 'c9e68054069c19fe0faaa629237a49fe' then 'ddl_guard_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'c8cde5665b38507db8bce0e526a3e412' then 'holder_md5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamp with time zone)')) is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b' then 'ddl_arm_override_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_summary(jsonb,uuid)')) is distinct from '3e46d14b7786082345db06d074d7a790' then 'summary_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.fleet_review_mode()')) is distinct from 'ae5c0b8e8dba9ce5f255a1f7ebbb7806' then 'fleet_review_mode_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_api_login()')) is distinct from '72207654ff944077e74b6d46706f4eaa' then 'approval_api_login_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_decision_target(text,text,integer,jsonb,text)')) is distinct from '0e88a4bd9e2b6f6950f5c8fe974b9825' then 'approval_decision_target_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_jason_session()')) is distinct from '64e3872fd4ce35661d869f36b8435575' then 'is_jason_session_changed' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.oauth_client_id()')) is distinct from '24a72ec089eea1769a60aad8f592dbc0' then 'oauth_client_id_changed' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure) is distinct from pg_catalog.current_setting('sb876.props_ddl_guard') then 'ddl_guard_props' end,
    case when (select p.prosecdef::text || '|' || p.provolatile::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from pg_catalog.current_setting('sb876.props_holder') then 'holder_props' end,
    case when (select pg_catalog.array_agg(e.evtname::text || ':' || e.evtenabled::text order by e.evtname) from pg_catalog.pg_event_trigger e where e.evtfoid = 'public.ddl_guard()'::regprocedure)
              is distinct from array['ddl_guard_drop:O', 'ddl_guard_end:O', 'ddl_guard_start:O'] then 'ddl_guard_event_triggers' end,
    case when v_re is null or 'fleet_f3_issue' !~ v_re or 'pe_governance_drift_checks' !~ v_re or 'phb_begin' !~ v_re or 'audit_env_change_append' !~ v_re or 'ddl_guard' !~ v_re or 'decide_work_item_jarvis' !~ v_re or 'approval_api_login' !~ v_re or 'approval_decision_target' !~ v_re or 'governance_principal' !~ v_re or 'is_jason_session' !~ v_re or 'oauth_client_id' !~ v_re
              or 'fleetwood' ~ v_re or 'peer_review' ~ v_re or 'is_jason_session_v2' ~ v_re or 'oauth_client_default_deny' ~ v_re or 'my_approval_api_login' ~ v_re or 'approval_api_login2' ~ v_re or 'governance_principal_view' ~ v_re then 'protected_fn_regex' end,
    case when pg_catalog.strpos((select p.prosrc from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure),
                                $t$'phb_ticket_requests',
    'env_change_ledger','governance_pins'];$t$) = 0 then 'protected_tbl_list' end,
    case when (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok) <> 2
              or (select t.last_used from public.ddl_override_tokens t where t.id::text = v_tok) not like '%pe_governance_drift_checks%'
         then 'override_use (expected 2: ddl_guard, then the holder under the new pe_ rule)' end,
    case when pg_catalog.cardinality(v_allowed) > 0 then 'not_protected(' || pg_catalog.array_to_string(v_allowed, ' ') || ')' end,
    case when v_viol <> 0 or v_pass <> 1 then 'h15_not_green(' || v_viol || ' violations, ' || v_pass || ' pass rows)' end,
    case when coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') <> v_tok then 'override_setting_not_restored' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-876 post-check failed: %', v_bad;
  end if;
  raise notice 'SB-876 build record: ddl_guard %, pe_governance_drift_checks %, H15 pass 10 functions and 3 triggers, fleet_, pe_ and identity functions refused without override',
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')),
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)'));
end
$post$;
;
