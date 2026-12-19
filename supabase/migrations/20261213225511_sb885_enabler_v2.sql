-- ============================================================================
-- SB-885 migration_PROD.sql: sb885_enabler_v2, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-13.
-- SB-885 (L4) rebased: enforce_human_approval fa8645f9 -> 797aee8f, enforce_governance_audit_insert 0cc69c5b -> 2b7cc70f, audit_approval_decision f5641c23 -> 86966095, audit_authority_governance 622b3255 -> 56df7012, phb_effective_level cea85857 -> 26904000, holder ade01479 -> c94e4291; new decide_work_item_pm 11e12ffc, phb_set_category_delegation 3dd73c6c, _batch 052816f4, phb_governance_text_change 11e44736, enforce_governance_surface_stamp b7da55e5 + trigger.
-- Design: SB-885 spec v1.2 (JARVIS comment 9bc3eac8, TEST QA GO 2026-12-09); TEST build sb885_enabler 20261210000814 + fix1 20261210000916; Architect decision pack SB-885 (12-12, rebase on the post-2c holder); Jason 2026-12-13 15:45 ET (words/jason-2026-12-13-1545-roll-now.txt 0dfe5d03). Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb885_enabler_v2 with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-885', true);

-- ARM (basis arm; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words on SB-885 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('9c71f630-5a3f-4298-a64c-84f428d76bf9'::uuid,
  nullif($w$I approve the SB-885 production apply of sprint_l3/SB-885 (md5sums.txt 8f8c3c99): migration_PROD.sql md5 bd3a14cf, after JARVIS mirrors TEST versions 20261213211944, 20261213215709 and 20261213220234 (sb885_enabler_v2_reapply, TEST stored a6b61074) to the production ledger, taking holder pe_governance_drift_checks ade01479 to c94e4291, enforce_human_approval fa8645f9 to 797aee8f, enforce_governance_audit_insert 0cc69c5b to 2b7cc70f, audit_approval_decision f5641c23 to 86966095, audit_authority_governance 622b3255 to 56df7012 and phb_effective_level cea85857 to 26904000, and adding decide_work_item_pm 11e12ffc (execute for service_role only), phb_set_category_delegation 3dd73c6c, phb_set_category_delegation_batch 052816f4 and phb_governance_text_change 11e44736 (execute for authenticated and service_role) and enforce_governance_surface_stamp b7da55e5 on the trigger enforce_ac_governance_surface_stamp; if TC-SB885-P1, P3 or P6 fails after the apply, or a PM L2 decision is recorded on a ticket above effective level 2, roll back with rollback_PROD.sql md5 358380b3, which restores the five functions and the holder, makes the new ones inert and leaves the trigger on the inert stamp; this line is good for 72 hours.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-13T17:47:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text; v_wins integer[]; v_hours integer;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-885: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from '9c71f630-5a3f-4298-a64c-84f428d76bf9'::uuid then
    raise exception 'SB-885: migration_PROD.sql: the override is not armed on SB-885. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-885: migration_PROD.sql: SB-885 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-885', 'ade01479', 'c94e4291', '11e12ffc']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-885: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-885', 'ade01479', 'c94e4291', '11e12ffc'], ', ') using errcode = '22023';
  end if;
  -- ===== SB-911 APPLY WINDOW (package template v2) =====
  -- The apply window the quote names (fill.py WINDOW_RX, the same three patterns byte for byte), else 24 h. Two different
  -- windows, or one outside 1..72 h, refuse (never clipped). Then a stop Jason recorded on SB-885 after said_at refuses.
  select pg_catalog.array_agg(distinct m.a[1]::integer order by m.a[1]::integer) into v_wins
    from pg_catalog.unnest(array[
           '(?<![a-z0-9])(?:good|valid) for ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9])window of ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9.])([0-9]{1,3})(?: |-)?(?:h|hr|hour) (?:apply )?window(?![a-z0-9])']) p (rx)
         cross join lateral pg_catalog.regexp_matches(pg_catalog.lower(v_quote), p.rx, 'g') m (a);
  if pg_catalog.cardinality(v_wins) > 1 then
    raise exception 'SB-885: migration_PROD.sql: the quote names more than one apply window (% h). Nothing was applied.', pg_catalog.array_to_string(v_wins, ' h, ') using errcode = '22023';
  end if;
  v_hours := coalesce(v_wins[1], 24);
  if v_hours < 1 or v_hours > 72 then
    raise exception 'SB-885: migration_PROD.sql: the quote names an apply window of % h; the most is 72 h (refused, not clipped). Nothing was applied.', v_hours using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - pg_catalog.make_interval(hours => v_hours) then
    raise exception 'SB-885: migration_PROD.sql: said_at % is not within the last % hours (the apply window) and at most 5 minutes ahead. Nothing was applied.', v_said, v_hours using errcode = '22023';
  end if;
  if exists (select 1 from public.governance_audit s
              where s.work_item_id = '9c71f630-5a3f-4298-a64c-84f428d76bf9'::uuid and s.decided_by = 'Jason Paulsen' and s.created_at > v_said
                and (s.decision in ('revoked', 'stop', 'stopped', 'un_approve', 'rejected', 'cancelled')
                     or s.notes ~* ('quote: *stop +' || 'SB-885' || '(?![0-9])'))) then
    raise exception 'SB-885: migration_PROD.sql: a stop by Jason on SB-885 is recorded after said_at %; the words no longer authorise an apply. Nothing was applied.', v_said using errcode = '42501';
  end if;
  -- ===== SB-911 END APPLY WINDOW =====
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = '9c71f630-5a3f-4298-a64c-84f428d76bf9'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-885: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-885: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-885: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-885: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = 'a6b610744b646d15d250866b1ec0fdb0'
     and l.migration_name ~ '^sb885_enabler_v2(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-885): no TEST migration with stored md5 a6b61074 named like ^sb885_enabler_v2(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb885_enabler_v2_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-885): TEST was rolled back after % (%); re-apply on TEST (sb885_enabler_v2_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-885): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb885_enabler_v2 (SB-885 L4, rebased on holder ade01479). One transaction. Each object goes from its base (production
-- today; TEST after the rollback rehearsal) to the QA-GO'd TEST target, or is already there (TEST today) and is left alone:
--   public.enforce_human_approval(): fa8645f9 -> 797aee8f (1 counted edits of its functiondef)
--   public.enforce_governance_audit_insert(): 0cc69c5b -> 2b7cc70f (2 counted edits of its functiondef)
--   public.audit_approval_decision(): f5641c23 -> 86966095 (4 counted edits of its functiondef)
--   public.audit_authority_governance(): 622b3255 -> 56df7012 (2 counted edits of its functiondef)
--   public.phb_effective_level(public.work_items): cea85857 -> 26904000 (2 counted edits of its functiondef)
--   public.pe_governance_drift_checks(jsonb,uuid): ade01479 -> c94e4291 (7 counted edits of its functiondef)
--   public.phb_governance_text_change(text,text): absent or inert -> 11e44736 (verbatim from TEST)
--   public.enforce_governance_surface_stamp(): absent or inert -> b7da55e5 (verbatim from TEST)
--   public.decide_work_item_pm(uuid,text,text,text,numeric): absent or inert -> 11e12ffc (verbatim from TEST)
--   public.phb_set_category_delegation(text,boolean,text): absent or inert -> 3dd73c6c (verbatim from TEST)
--   public.phb_set_category_delegation_batch(text[],boolean,text): absent or inert -> 052816f4 (verbatim from TEST)
--   trigger enforce_ac_governance_surface_stamp on work_items (ENABLE ALWAYS); execute grants as the TEST build.
-- Guarded (protected names and work_items): armed above. No DROP.
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-885 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0' then
    v_bad := v_bad || 'guard stack is not 3faabe36 / a317ad60'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.approval_decision_target(text,text,integer,jsonb,text)')) is distinct from '0e88a4bd9e2b6f6950f5c8fe974b9825'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_authority_tables_jason_only()')) is distinct from 'c054adf7f49cdb5f70e60e8acac864b3' then
    v_bad := v_bad || 'approval_decision_target / enforce_authority_tables_jason_only are not at the SB-885 bases 0e88a4bd / c054adf7'::text;
  end if;
  if pg_catalog.to_regclass('public.authority_action_map') is null
     or not exists (select 1 from pg_catalog.pg_attribute a where a.attrelid = 'public.authority_action_map'::regclass and a.attname = 'jarvis_delegable' and not a.attisdropped) then
    v_bad := v_bad || 'authority_action_map.jarvis_delegable is missing'::text;
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')), 'absent') <> all (array['fa8645f993920f29e3511753492975ad', '797aee8fd86e369d1e54270ae1f96f73']) then
    v_bad := v_bad || ('public.enforce_human_approval() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')), 'absent') || ', not one of fa8645f9, 797aee8f');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')), 'absent') <> all (array['0cc69c5b72ded99e8392f85c179f1b2b', '2b7cc70fe81b3588f7c7981112a7fa50']) then
    v_bad := v_bad || ('public.enforce_governance_audit_insert() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')), 'absent') || ', not one of 0cc69c5b, 2b7cc70f');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')), 'absent') <> all (array['f5641c232bdd659a3225da2fe6aad952', '86966095a37d93f6e0bd8399ab832f6b']) then
    v_bad := v_bad || ('public.audit_approval_decision() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')), 'absent') || ', not one of f5641c23, 86966095');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')), 'absent') <> all (array['622b32558a64a15ed1ae33e37dbe96d0', '56df70120640e01a63ca361ed5046cf7']) then
    v_bad := v_bad || ('public.audit_authority_governance() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')), 'absent') || ', not one of 622b3255, 56df7012');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)')), 'absent') <> all (array['cea85857bf6dd6b1b33826cdb79897d7', '26904000eb2d7249264fa8d1098631d2']) then
    v_bad := v_bad || ('public.phb_effective_level(public.work_items) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)')), 'absent') || ', not one of cea85857, 26904000');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') <> all (array['ade014798f275f389eb6d53204c71b1f', 'c94e429105502a2719266a6e37823acd']) then
    v_bad := v_bad || ('public.pe_governance_drift_checks(jsonb,uuid) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') || ', not one of ade01479, c94e4291');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_governance_text_change(text,text)')), 'absent') <> all (array['absent', '71be8772048079e692d67f9c6e43c973', '11e44736bcc27e2468335e71a377f30b']) then
    v_bad := v_bad || ('public.phb_governance_text_change(text,text) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_governance_text_change(text,text)')), 'absent') || ', not one of absent, 71be8772, 11e44736');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_surface_stamp()')), 'absent') <> all (array['absent', '2763927b3292a448fd1901ebf15a0ca3', 'b7da55e5b172947247757b65cc5488d8']) then
    v_bad := v_bad || ('public.enforce_governance_surface_stamp() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_surface_stamp()')), 'absent') || ', not one of absent, 2763927b, b7da55e5');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_pm(uuid,text,text,text,numeric)')), 'absent') <> all (array['absent', 'ae27c1ee4f6660248057c3a8c45085dd', '11e12ffca40fd417229b736fcaf480ee']) then
    v_bad := v_bad || ('public.decide_work_item_pm(uuid,text,text,text,numeric) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_pm(uuid,text,text,text,numeric)')), 'absent') || ', not one of absent, ae27c1ee, 11e12ffc');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation(text,boolean,text)')), 'absent') <> all (array['absent', '1ee6c6d65da830cc0ae4d174a8c1ff0a', '3dd73c6c659373eea412125b7fd8f330']) then
    v_bad := v_bad || ('public.phb_set_category_delegation(text,boolean,text) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation(text,boolean,text)')), 'absent') || ', not one of absent, 1ee6c6d6, 3dd73c6c');
  end if;
  if coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation_batch(text[],boolean,text)')), 'absent') <> all (array['absent', '5867c0f5006185ae83fc3738f51552b6', '052816f440923fdaf2acd5f266d6e1c2']) then
    v_bad := v_bad || ('public.phb_set_category_delegation_batch(text[],boolean,text) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation_batch(text[],boolean,text)')), 'absent') || ', not one of absent, 5867c0f5, 052816f4');
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0 or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) is null then
    v_bad := v_bad || ('H15 is not one pass row (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) || ' violations)');
  end if;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H17' and d.is_violation) <> 0 then
    v_bad := v_bad || ('H17 has ' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H17' and d.is_violation) || ' violations');
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-885 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sb885.hold_from', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), true);
  perform pg_catalog.set_config('sb885.other', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code not in ('H15') and not (d.check_code = 'G1' and d.subject = any (array['authenticated function phb_governance_text_change(p_title text, p_description text)', 'authenticated function phb_set_category_delegation(p_category text, p_enabled boolean, p_note text)', 'authenticated function phb_set_category_delegation_batch(p_categories text[], p_enabled boolean, p_note text)']))), true);
  perform pg_catalog.set_config('sb885.h15pass', (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), true);
end
$preflight$;

CREATE OR REPLACE FUNCTION public.phb_governance_text_change(p_title text, p_description text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  -- SB-885 (G5, Jason 2026-12-04 decision 2 Q3: "narrow the governance-text rule to changes"). A ticket's text counts as a
  -- governance surface when (a) its title names a governance object (a title states what the ticket changes), or (b) its
  -- description puts a change verb up to 30 characters before a governance name in the same sentence, or a change noun
  -- up to 20 characters after one, or says it touches a gate or guard. Routine phrases such as "applied with
  -- ddl_arm_override" are removed first. Mentions alone (reads, returns, needs, is pinned in) do not count. Recall is
  -- backed by meta.guard_objects (the Architect), the sticky stamp meta.governance_surface_change
  -- (enforce_governance_surface_stamp) and 100% PE sampling of mention-only tickets.
  with c as (
    select
      'change[sd]?|changing|modif(y|ies|ied|ying)|edit(s|ed|ing)?|alter(s|ed|ing)?|replac(e|es|ed|ing)|rewrit(e|es|ing|ten)|rewrote|drop(s|ped|ping)?|disabl(e|es|ed|ing)|remov(e|es|ed|ing)|extend(s|ed|ing)?|re-?pin(s|ned|ning)?|patch(es|ed|ing)?|amend(s|ed|ing)?|fix(es|ed|ing)?|relax(es|ed|ing)?|narrow(s|ed|ing)?|updat(e|es|ed|ing)|bypass(es|ed|ing)?|loosen(s|ed|ing)?|widen(s|ed|ing)?|renam(e|es|ed|ing)|recreat(e|es|ed|ing)|redefin(e|es|ed|ing)|add(s|ed|ing)?|creat(e|es|ed|ing)|grant(s|ed|ing)?|revok(e|es|ed|ing)|exempt(s|ed|ing)?|touch(es|ed|ing)?|harden(s|ed|ing)?|weaken(s|ed|ing)?'::text as v,
      'ddl_guard|ddl_arm_override|ddl_override_tokens|pe_governance_drift_(checks|summary)|governance_pins|governance_principal|governance_audit|enforce_[a-z0-9_]+|audit_[a-z0-9_]+|phb_is_approved|phb_effective_level|phb_governance_text_change|phb_jarvis_[a-z_]+|phb_set_jarvis_delegation|phb_set_category_delegation[a-z_]*|phb_dl1_quote_class|phb_is_test_env|phb_core_versions|decide_work_item[a-z_]*|approval_decision_target|approval_api_login|is_jason_session|oauth_client_id|signoff_test_case_uat|authority_levels|authority_action_map|jarvis_delegation_enabled|jarvis_delegable|uat_[a-z_*]+|(l4|done|approval|qa|uat|acceptance)( done)? (gate|guard)s?'::text as p,
      'change[sd]?|replacement|rewrite|edit|patch|fix|amendment|re-?pin|extension|hardening|bypass'::text as n),
  t as (
    select coalesce(p_title, '') as ti,
           pg_catalog.regexp_replace(coalesce(p_description, ''),
             '\m(apply|applied|applies|run|runs|ran|arm|arms|armed|arming|built|executed|needs|need)\s+([a-z'']+\s+){0,3}(with|under|via|using)\s+(an?\s+|the\s+)?ddl_arm_override\M',
             ' ', 'gi') as de)
  select t.ti ~* ('\m(' || c.p || ')')
      or t.de ~* ('\m(' || c.v || ')\M[^.;:!?\n]{1,30}?\m(' || c.p || ')')
      or t.de ~* ('\m(' || c.p || ')[^.;:!?\n]{1,20}?\m(' || c.n || ')\M')
      or t.de ~* '\mtouch(es|ed|ing)?\s+(the\s+|a\s+|an\s+)?([a-z0-9_]+\s+){0,2}(gates?|guards?)\M'
      or (t.ti || ' ' || t.de) ~* ('\m(' || c.v || ')\M[^.;:!?\n]{0,80}\mjarvis\M[^.;:!?\n]{0,60}\m(system[ _]prompt|constraints)\M')
      or (t.ti || ' ' || t.de) ~* ('\mjarvis\M[^.;:!?\n]{0,60}\m(system[ _]prompt|constraints)\M[^.;:!?\n]{0,60}\m(' || c.v || ')\M')
  from t, c
$function$
;

CREATE OR REPLACE FUNCTION public.enforce_governance_surface_stamp()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_jason boolean ;
begin
  -- SB-885 (G5): once a ticket's text has described a governance change, meta.governance_surface_change stays true, so
  -- editing the text afterwards cannot lower its effective level (phb_effective_level reads the stamp). Only Jason's own
  -- login removes it. An edit that drops every governance name from the text is marked meta.governance_text_removed for
  -- PE sampling. Never raises: a writer that replaces meta wholesale gets the stamp put back.
  if tg_relid is distinct from 'public.work_items'::regclass or tg_level <> 'ROW' or tg_when <> 'BEFORE' then
    raise exception 'SB-885: enforce_governance_surface_stamp() runs only as a BEFORE row trigger of public.work_items' using errcode = '42501' ;
  end if ;
  if public.phb_governance_text_change(new.title, new.description) then
    if coalesce(new.meta ->> 'governance_surface_change', '') <> 'true' then
      new.meta := coalesce(new.meta, '{}'::jsonb) || jsonb_build_object('governance_surface_change', true,
                    'governance_surface_stamped_at', now()) ;
    end if ;
  end if ;
  if tg_op = 'UPDATE' then
    v_jason := public.is_jason_session() ;
    if coalesce(old.meta ->> 'governance_surface_change', '') = 'true'
       and coalesce(new.meta ->> 'governance_surface_change', '') <> 'true' and not v_jason then
      new.meta := coalesce(new.meta, '{}'::jsonb) || jsonb_build_object('governance_surface_change', true,
                    'governance_surface_stamped_at', coalesce(old.meta -> 'governance_surface_stamped_at', to_jsonb(now()))) ;
    end if ;
    if not v_jason
       and (coalesce(old.title, '') || ' ' || coalesce(old.description, '')) ~* '\m(ddl_guard|ddl_arm_override|pe_governance_drift_checks|governance_audit|enforce_[a-z0-9_]+|audit_[a-z0-9_]+|decide_work_item[a-z_]*|phb_effective_level|is_jason_session|authority_action_map|authority_levels)\M'
       and (coalesce(new.title, '') || ' ' || coalesce(new.description, '')) !~* '\m(ddl_guard|ddl_arm_override|pe_governance_drift_checks|governance_audit|enforce_[a-z0-9_]+|audit_[a-z0-9_]+|decide_work_item[a-z_]*|phb_effective_level|is_jason_session|authority_action_map|authority_levels)\M' then
      new.meta := coalesce(new.meta, '{}'::jsonb) || jsonb_build_object('governance_text_removed',
                    jsonb_build_object('at', now(), 'app', coalesce(current_setting('application_name', true), ''))) ;
    end if ;
  end if ;
  return new ;
end
$function$
;

CREATE OR REPLACE FUNCTION public.decide_work_item_pm(p_item_id uuid, p_pm_name text, p_decision text, p_rationale text, p_confidence numeric)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  c_human_only constant text[] := array['architecture_change','security_hardening_internal','agent_config_change','data_deletion','vendor_selection','governance_change'] ;
  v_pm        text := btrim(coalesce(p_pm_name, '')) ;
  v_dec       text := lower(btrim(coalesce(p_decision, ''))) ;
  v_rat       text := btrim(coalesce(p_rationale, '')) ;
  v_role      text := coalesce(auth.role(), '') ;
  v_app       text := coalesce(current_setting('application_name', true), '') ;
  w           public.work_items%rowtype ;
  r           public.work_items%rowtype ;
  v_eff       integer ;
  v_owner     text ;
  v_target    text ;
  v_new_appr  text ;
  v_audit_dec text ;
  v_token     text ;
  v_audit     uuid := gen_random_uuid() ;
  v_cap       integer ;
begin
  -- SB-885 (G3, Jason 2026-12-04 decision 2 Q2): the durable server path by which the owning project PM decides an L2
  -- ticket without Jason. It replaces the interim prompt-only PM L2 rule. Every agent connects as postgres, so the server
  -- cannot tell one agent from another: the controls are the eligibility rules below, the named owning PM, the audit row,
  -- the cap, the L2 write lock in enforce_human_approval (no other agent path writes an L2 decision), PE sampling and H17.
  -- Jason reverses any PM decision in his app.
  if v_role in ('authenticated','anon') or not (session_user::text = 'postgres' or v_role = 'service_role') then
    raise exception 'SB-885: decide_work_item_pm is only for the agents'' server-side connection' using errcode = '42501' ;
  end if ;
  if v_dec not in ('approve','reject','unapprove') then
    raise exception 'SB-885: decision must be approve, reject or unapprove (got %)', p_decision using errcode = '22023' ;
  end if ;
  if v_rat = '' then
    raise exception 'SB-885: a PM decision needs a rationale. Nothing was changed.' using errcode = '22023' ;
  end if ;
  if p_confidence is null or p_confidence < 0 or p_confidence > 1 then
    raise exception 'SB-885: confidence must be between 0 and 1 (got %)', p_confidence using errcode = '22023' ;
  end if ;
  if p_confidence < 0.7 then
    raise exception 'SB-885: confidence % is below 0.7, so Jason decides this one. Escalate it to awaiting_jason with a decision package. Nothing was changed.', p_confidence
      using errcode = '42501' ;
  end if ;
  if v_pm = '' or v_pm ~* '(jason|jarvis)' then
    raise exception 'SB-885: p_pm_name must name the owning project''s PM agent (got "%"). Nothing was changed.', p_pm_name using errcode = '42501' ;
  end if ;

  select * into w from public.work_items where id = p_item_id for update ;
  if not found then
    raise exception 'SB-885: work item % not found', p_item_id using errcode = 'P0002' ;
  end if ;
  if w.archived or w.status in ('done','cancelled') then
    raise exception 'SB-885: % is % and cannot take a decision', w.ticket_code, case when w.archived then 'archived' else w.status end using errcode = '22023' ;
  end if ;
  if w.status = 'awaiting_jason' then
    raise exception 'SB-885: % is in awaiting_jason; only Jason releases it. Nothing was changed.', coalesce(w.ticket_code, w.id::text) using errcode = '42501' ;
  end if ;
  v_eff := public.phb_effective_level(w) ;
  if w.authority_level is distinct from 2 or v_eff is null or v_eff > 2 then
    raise exception 'SB-885: % is at level % / effective level % (category %); a PM decides only tickets at level 2 and effective level 2 or below. It goes to JARVIS or Jason.',
      coalesce(w.ticket_code, w.id::text), coalesce(w.authority_level::text, 'null'), coalesce(v_eff::text, 'null'), coalesce(w.action_category, 'null') using errcode = '42501' ;
  end if ;
  if w.action_category = any (c_human_only) then
    raise exception 'SB-885: category % stays with Jason (his 2026-12-04 Q1 words). Nothing was changed.', w.action_category using errcode = '42501' ;
  end if ;
  -- the owning PM: the same selection the management sweep uses (SB-666 step 4)
  select a.name into v_owner
    from public.projects p
    join public.agent_projects ap on ap.project_id = p.id or ap.project_id = p.parent_project_id
    join public.agents a on a.id = ap.agent_id
   where p.id = w.project_id and a.user_id = w.user_id and a.status = 'active' and a.automation_enabled
     and a.meta ->> 'tier' = 'management'
   order by (ap.project_id = p.id) desc, (a.name ~ 'PM$' or a.name ilike '%Project Manager%') desc, (ap.role = 'owner') desc, a.name
   limit 1 ;
  if v_owner is null or v_owner <> v_pm then
    raise exception 'SB-885: % is not the owning PM of % (owning PM: %). Nothing was changed.', v_pm, coalesce(w.ticket_code, w.id::text), coalesce(v_owner, 'none') using errcode = '42501' ;
  end if ;
  if coalesce(w.approved_by, '') ~* 'jason'
     or exists (select 1 from public.governance_audit a
                 where a.work_item_id = w.id and a.decided_by ~* 'jason'
                   and a.decision in ('approved','rejected','un_approve','un_reject','revoked')) then
    raise exception 'SB-885: Jason decided % himself; a PM never decides or reverses it. Nothing was changed.', coalesce(w.ticket_code, w.id::text) using errcode = '42501' ;
  end if ;
  if v_dec = 'unapprove' and (coalesce(w.approved_by, '') <> v_pm or w.approval_status not in ('approved','rejected')) then
    raise exception 'SB-885: a PM un-approves only its own decision. Nothing was changed.' using errcode = '42501' ;
  end if ;
  if v_dec = 'reject' and w.status not in ('backlog','todo','on_hold','blocked','escalated') then
    raise exception 'SB-885: % is in %; an in-flight ticket is stopped by Jason. Nothing was changed.', coalesce(w.ticket_code, w.id::text), w.status using errcode = '42501' ;
  end if ;
  select count(*) into v_cap from public.governance_audit a
   where a.decided_by = v_pm and a.notes like 'PM L2 decision |%' and a.created_at > now() - interval '24 hours' ;
  if v_cap >= 10 then
    raise exception 'SB-885: % made % L2 decisions in the last 24 hours (cap 10). This one goes to Jason. Nothing was changed.', v_pm, v_cap using errcode = '42501' ;
  end if ;

  v_target := public.approval_decision_target(w.status, w.approval_status, w.authority_level, w.meta, v_dec) ;
  v_new_appr := case v_dec when 'approve' then 'approved' when 'reject' then 'rejected' else 'pending' end ;
  v_audit_dec := case v_dec when 'approve' then 'approved' when 'reject' then 'rejected' else 'un_approve' end ;

  v_token := gen_random_uuid()::text ;
  perform set_config('supabrain.approval_path', 'pm_l2', true) ;
  perform set_config('supabrain.approval_token', v_token, true) ;
  perform set_config('supabrain.approval_item', w.id::text, true) ;

  -- SB-885: enforce_governance_audit_insert pins the md5 of this INSERT's text, and enforce_human_approval pins the
  -- UPDATE below. Editing either statement needs its pin updated in the same migration (SB-877 R1).
  insert into public.governance_audit (id, user_id, work_item_id, from_status, to_status, authority_level, action_category,
                                       decided_by, decision, confidence, notes)
  values (v_audit, w.user_id, w.id, w.status, v_target, w.authority_level, w.action_category, v_pm, v_audit_dec, p_confidence,
          format('PM L2 decision | basis SB-885 | ticket %s | decision %s | effective level %s | category %s | pm %s | token %s | app %s | cap %s/10 | reverse: Jason rejects or revokes it in his app | rationale: %s',
                 coalesce(w.ticket_code, w.id::text), v_dec, v_eff, w.action_category, v_pm, v_token, v_app, v_cap + 1, v_rat)) ;

  update public.work_items
     set approval_status = v_new_appr,
         approved_by     = case when v_dec = 'unapprove' then null else v_pm end,
         approved_at     = case when v_dec = 'unapprove' then null else now() end,
         status          = v_target,
         hold_reason     = case when v_dec = 'reject' and v_target = 'on_hold'
                                then left('Rejected by ' || v_pm || ' (PM L2, SB-885): ' || v_rat, 500) else hold_reason end,
         meta = (coalesce(meta, '{}'::jsonb) - 'awaiting_from_status')
                || jsonb_build_object('approval_history',
                     coalesce(meta->'approval_history', '[]'::jsonb)
                     || jsonb_build_array(jsonb_build_object(
                          'actor', v_pm, 'from', w.approval_status, 'to', v_new_appr,
                          'at', now(), 'gesture', v_dec, 'channel', 'pm_l2', 'confidence', p_confidence,
                          'audit_id', v_audit, 'from_status', w.status, 'to_status', v_target)))
   where id = w.id ;

  perform set_config('supabrain.approval_path', '', true) ;
  perform set_config('supabrain.approval_token', '', true) ;
  perform set_config('supabrain.approval_item', '', true) ;

  select * into r from public.work_items where id = w.id ;
  return jsonb_build_object('ticket_code', r.ticket_code, 'decision', v_dec, 'channel', 'pm_l2', 'pm', v_pm,
                            'from_status', w.status, 'status', r.status, 'approval_status', r.approval_status,
                            'approved_by', r.approved_by, 'approved_at', r.approved_at, 'audit_id', v_audit,
                            'effective_level', v_eff, 'decisions_last_24h', v_cap + 1) ;
end
$function$
;

CREATE OR REPLACE FUNCTION public.phb_set_category_delegation(p_category text, p_enabled boolean, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_cat text := btrim(coalesce(p_category, '')) ;
  v_was boolean ;
  v_def integer ;
  v_id  uuid := gen_random_uuid() ;
begin
  -- SB-885 (G4): sets authority_action_map.jarvis_delegable for one category: whether JARVIS may decide tickets filed at
  -- L3 in it (decide_work_item_jarvis). Jason alone, from his own login (his app calls this RPC); every agent session is
  -- refused here and by enforce_authority_tables_jason_only. Categories at default level 4 and governance_change are never
  -- delegable. The audit row is read back by H17 (category delegation = Jason's last setter row for it).
  if not public.is_jason_session() then
    raise exception 'SB-885: only Jason changes which categories JARVIS may decide, in his app. Nothing was changed.' using errcode = '42501' ;
  end if ;
  if p_enabled is null then
    raise exception 'SB-885: p_enabled must be true or false' using errcode = '22023' ;
  end if ;
  select m.jarvis_delegable, m.default_level into v_was, v_def from public.authority_action_map m where m.action_category = v_cat for update ;
  if not found then
    raise exception 'SB-885: unknown category %', p_category using errcode = '22023' ;
  end if ;
  if p_enabled and (v_def >= 4 or v_cat = 'governance_change') then
    raise exception 'SB-885: category % is level 4 (or governance_change) and is never delegated to JARVIS. Nothing was changed.', v_cat using errcode = '42501' ;
  end if ;
  update public.authority_action_map set jarvis_delegable = p_enabled, updated_at = now() where action_category = v_cat ;
  insert into public.governance_audit (id, user_id, authority_level, action_category, decided_by, decision, notes)
  values (v_id, auth.uid(), 4, 'governance_change', 'Jason Paulsen', case when p_enabled then 'delegation_on' else 'delegation_off' end,
          format('SB-885 category delegation | category %s | jarvis_delegable %s (was %s) | by Jason in his app | note: %s',
                 v_cat, p_enabled, coalesce(v_was::text, 'null'),
                 coalesce(nullif(btrim(coalesce(p_note, '')), ''), '-'))) ;
  return jsonb_build_object('category', v_cat, 'jarvis_delegable', p_enabled, 'was', v_was, 'audit_id', v_id) ;
end
$function$
;

CREATE OR REPLACE FUNCTION public.phb_set_category_delegation_batch(p_categories text[], p_enabled boolean, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_cat text ;
  v_out jsonb := '[]'::jsonb ;
begin
  -- SB-885 (G4): the app's one-tap preset. Calls phb_set_category_delegation once per category, so every change has its
  -- own audit row and the same checks; any refusal rolls the whole batch back.
  if not public.is_jason_session() then
    raise exception 'SB-885: only Jason changes which categories JARVIS may decide, in his app. Nothing was changed.' using errcode = '42501' ;
  end if ;
  if p_categories is null or cardinality(p_categories) = 0 then
    raise exception 'SB-885: name at least one category' using errcode = '22023' ;
  end if ;
  foreach v_cat in array p_categories loop
    v_out := v_out || jsonb_build_array(public.phb_set_category_delegation(v_cat, p_enabled, p_note)) ;
  end loop ;
  return v_out ;
end
$function$
;

create or replace trigger enforce_ac_governance_surface_stamp
  before insert or update of title, description, meta on public.work_items
  for each row execute function public.enforce_governance_surface_stamp();
alter table public.work_items enable always trigger enforce_ac_governance_surface_stamp;

revoke all on function public.phb_governance_text_change(text, text) from public, anon ;
grant execute on function public.phb_governance_text_change(text, text) to authenticated, service_role ;
revoke all on function public.enforce_governance_surface_stamp() from public, anon, authenticated ;
revoke all on function public.decide_work_item_pm(uuid, text, text, text, numeric) from public, anon, authenticated ;
grant execute on function public.decide_work_item_pm(uuid, text, text, text, numeric) to service_role ;
revoke all on function public.phb_set_category_delegation(text, boolean, text) from public, anon ;
grant execute on function public.phb_set_category_delegation(text, boolean, text) to authenticated, service_role ;
revoke all on function public.phb_set_category_delegation_batch(text[], boolean, text) from public, anon ;
grant execute on function public.phb_set_category_delegation_batch(text[], boolean, text) to authenticated, service_role ;

do $sb885_e1$
declare
  v_d    text;
  v_from text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()'));
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$
  if coalesce(v_lvl, 0) < 3 then return new ; end if ;
  -- SB-802 (FU-S7): raising the level into L3/L4 on a row that keeps Jason as its approver is a Jason write. Otherwise an
$o01$];
  c_new text[] := array[
$n01$
  -- SB-885 (G3): the L2 write lock. An L2 approval decision made by an UPDATE comes only from Jason's own login, from
  -- his chat words through decide_work_item_chat (checked below), or from the owning project PM through the pinned
  -- UPDATE inside public.decide_work_item_pm with its own audit row (same token, written now). Inserts are not judged.
  if coalesce(v_lvl, 0) = 2 and tg_op = 'UPDATE' and (v_sets_jason or v_sets_jarvis or v_decides or v_reverses)
     and not public.is_jason_session() then
    if current_setting('supabrain.approval_path', true) = 'pm_l2'
       and current_setting('supabrain.approval_item', true) = new.id::text then
      v_token := nullif(current_setting('supabrain.approval_token', true), '') ;
      get diagnostics v_ctx = pg_context ;
      v_ctx := substr(v_ctx, position(E'\n' in v_ctx) + 1) ;
      if left(v_ctx, 15) = 'SQL statement "' then
        v_cut := position(E'"\nPL/pgSQL function public.decide_work_item_pm(uuid,text,text,text,numeric) line ' in v_ctx) ;
        v_from_rpc := v_cut > 16 and md5(substr(v_ctx, 16, v_cut - 16)) = '700dd79d168ee336b37b33e5da2df6ef' ;
      end if ;
      if v_from_rpc and v_token is not null
         and old.authority_level = 2 and new.authority_level = 2
         and not v_sets_jason and not v_sets_jarvis
         and exists (select 1 from public.governance_audit ga
                      where ga.work_item_id = new.id
                        and ga.created_at = now()
                        and ga.decided_by = coalesce(new.approved_by, old.approved_by)
                        and ga.notes like 'PM L2 decision |%'
                        and position('| token ' || v_token || ' |' in ga.notes) > 0) then
        return new ;
      end if ;
      raise exception 'SB-885: the pm_l2 markers were set, but this write is not decide_work_item_pm''s own UPDATE with its audit row. Nothing was changed.' using errcode = '42501' ;
    elsif not (coalesce(current_setting('supabrain.approval_path', true), '') = 'jarvis_chat'
               and current_setting('supabrain.approval_item', true) = new.id::text) then
      raise exception 'SB-885: an L2 approval decision is made by the owning project PM through decide_work_item_pm, by Jason in his app, or from his chat words through decide_work_item_chat. Nothing was changed.'
        using errcode = '42501',
              detail = format('ticket %s (L2): approved_by %s to %s, approval_status %s to %s',
                              coalesce(new.ticket_code, new.id::text), coalesce(old.approved_by, 'null'), coalesce(new.approved_by, 'null'),
                              old.approval_status, new.approval_status) ;
    end if ;
  elsif coalesce(v_lvl, 0) < 3 then
    return new ;
  end if ;
  -- SB-802 (FU-S7): raising the level into L3/L4 on a row that keeps Jason as its approver is a Jason write. Otherwise an
$n01$];
begin
  if v_from = '797aee8fd86e369d1e54270ae1f96f73' then
    raise notice 'SB-885: enforce_human_approval already at 797aee8f, unchanged';
    return;
  end if;
  if v_from is distinct from 'fa8645f993920f29e3511753492975ad' then
    raise exception 'SB-885: public.enforce_human_approval() is %, not fa8645f9 (start) or 797aee8f (target). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  v_d := pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.enforce_human_approval()'));
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_d) - pg_catalog.length(pg_catalog.replace(v_d, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> 1 then
      raise exception 'SB-885: edit % of enforce_human_approval matches % times, expected 1. Nothing was applied.', i, v_n;
    end if;
    v_d := pg_catalog.replace(v_d, c_old[i], c_new[i]);
  end loop;
  execute v_d;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')) is distinct from '797aee8fd86e369d1e54270ae1f96f73' then
    raise exception 'SB-885: rebuilt enforce_human_approval is %, expected 797aee8f. Nothing was applied.', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()'));
  end if;
end
$sb885_e1$;

do $sb885_e2$
declare
  v_d    text;
  v_from text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()'));
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$  -- marked RETURNING below (residual, design v3 section 4.2). Editing a pinned statement needs this list updated with it.
  c_sig constant text[] := array['public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', 'public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)', 'public.ddl_arm_override(uuid,text,timestamp with time zone)', 'public.audit_approval_decision()', 'public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)', 'public.audit_record_binding(uuid,text,text,text,text,numeric)', 'public.phb_set_jarvis_delegation(boolean,text)', 'public.audit_authority_governance()', 'public.audit_authority_governance()', 'public.audit_approval_reversal()', 'public.decide_work_item_jarvis(uuid,text,text,numeric)'] ;
  c_md5 constant text[] := array['93fb76200d175a4e4bb870fe29fe5e5e', '30c59d878cec5ae14330623dec23f684', 'babe007482ec6e53644e0c2fd40523c2', '07bc17ccdfa02a8119c0a723b64c583f', '906cfeee769a1a95f8f947d05ec761e5', 'e5a191b5fabdc5ecd5e0a70a1f90eea0', '486b737b72ca5fa3828641c34ee742f0', '97b6de13ff2cd504a8959c2415736193', '7cf0f78042c3e0e17ec552afa46553fe', '180e439afca980b1c6449db8b4ae9d51', 'fa92f6705783e89518810b133c352879'] ;
  c_who constant text[] := array['decide_work_item_chat', 'signoff_test_case_uat', 'ddl_arm_override', 'audit_approval_decision', 'audit_record_jason_decision', 'audit_record_binding', 'phb_set_jarvis_delegation', 'audit_authority_governance', 'audit_authority_governance', 'audit_approval_reversal', 'decide_work_item_jarvis'] ;
  v_by    text := coalesce(new.decided_by, '') ;
$o01$,
$o02$  end if ;
  -- (3) rows a migration writes under its own override: a row that names the ddl override token armed in this
$o02$];
  c_new text[] := array[
$n01$  -- marked RETURNING below (residual, design v3 section 4.2). Editing a pinned statement needs this list updated with it.
  c_sig constant text[] := array['public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', 'public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)', 'public.ddl_arm_override(uuid,text,timestamp with time zone)', 'public.audit_approval_decision()', 'public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)', 'public.audit_record_binding(uuid,text,text,text,text,numeric)', 'public.phb_set_jarvis_delegation(boolean,text)', 'public.audit_authority_governance()', 'public.audit_authority_governance()', 'public.audit_approval_reversal()', 'public.decide_work_item_jarvis(uuid,text,text,numeric)', 'public.decide_work_item_pm(uuid,text,text,text,numeric)', 'public.phb_set_category_delegation(text,boolean,text)'] ;
  c_md5 constant text[] := array['93fb76200d175a4e4bb870fe29fe5e5e', '30c59d878cec5ae14330623dec23f684', 'babe007482ec6e53644e0c2fd40523c2', '07bc17ccdfa02a8119c0a723b64c583f', '906cfeee769a1a95f8f947d05ec761e5', 'e5a191b5fabdc5ecd5e0a70a1f90eea0', '486b737b72ca5fa3828641c34ee742f0', '97b6de13ff2cd504a8959c2415736193', '7cf0f78042c3e0e17ec552afa46553fe', '180e439afca980b1c6449db8b4ae9d51', 'fa92f6705783e89518810b133c352879', '695f4ad6e3d8db889db284ba99939a66', '23d247cc5eda7cfa7a9f5bf70dbc1c82'] ;
  c_who constant text[] := array['decide_work_item_chat', 'signoff_test_case_uat', 'ddl_arm_override', 'audit_approval_decision', 'audit_record_jason_decision', 'audit_record_binding', 'phb_set_jarvis_delegation', 'audit_authority_governance', 'audit_authority_governance', 'audit_approval_reversal', 'decide_work_item_jarvis', 'decide_work_item_pm', 'phb_set_category_delegation'] ;
  v_by    text := coalesce(new.decided_by, '') ;
$n01$,
$n02$  end if ;
  -- SB-885: the PM L2 decision record and Jason's category delegation record each have exactly one writer
  if v_notes like 'PM L2 decision |%' and v_frame is distinct from 'decide_work_item_pm' then
    raise exception 'SB-885: a "PM L2 decision" row is written only by public.decide_work_item_pm. Nothing was written.' using errcode = '42501' ;
  end if ;
  if v_notes like 'SB-885 category delegation |%' and v_frame is distinct from 'phb_set_category_delegation' then
    raise exception 'SB-885: an "SB-885 category delegation" row is written only by public.phb_set_category_delegation (Jason''s login). Nothing was written.' using errcode = '42501' ;
  end if ;
  -- (3) rows a migration writes under its own override: a row that names the ddl override token armed in this
$n02$];
begin
  if v_from = '2b7cc70fe81b3588f7c7981112a7fa50' then
    raise notice 'SB-885: enforce_governance_audit_insert already at 2b7cc70f, unchanged';
    return;
  end if;
  if v_from is distinct from '0cc69c5b72ded99e8392f85c179f1b2b' then
    raise exception 'SB-885: public.enforce_governance_audit_insert() is %, not 0cc69c5b (start) or 2b7cc70f (target). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  v_d := pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()'));
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_d) - pg_catalog.length(pg_catalog.replace(v_d, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> 1 then
      raise exception 'SB-885: edit % of enforce_governance_audit_insert matches % times, expected 1. Nothing was applied.', i, v_n;
    end if;
    v_d := pg_catalog.replace(v_d, c_old[i], c_new[i]);
  end loop;
  execute v_d;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')) is distinct from '2b7cc70fe81b3588f7c7981112a7fa50' then
    raise exception 'SB-885: rebuilt enforce_governance_audit_insert is %, expected 2b7cc70f. Nothing was applied.', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()'));
  end if;
end
$sb885_e2$;

do $sb885_e3$
declare
  v_d    text;
  v_from text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()'));
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$  -- chat path and JARVIS L3 path (SB-874): decide_work_item_chat / decide_work_item_jarvis wrote the row
  if current_setting('supabrain.approval_path', true) in ('jarvis_chat', 'jarvis_l3')
     and current_setting('supabrain.approval_item', true) = new.id::text then
$o01$,
$o02$  v_jason := public.is_jason_session() ;
  v_by := case when v_jason then 'Jason Paulsen'
$o02$,
$o03$  v_by := case when v_jason then 'Jason Paulsen'
               when coalesce(new.approved_by, '') ilike 'jason%' then 'Jason Paulsen'
               else coalesce(nullif(btrim(new.approved_by), ''), nullif(btrim(new.assignee), ''), 'system') end ;
$o03$,
$o04$               else coalesce(nullif(btrim(new.approved_by), ''), nullif(btrim(new.assignee), ''), 'system') end ;

$o04$];
  c_new text[] := array[
$n01$  -- chat path and JARVIS L3 path (SB-874): decide_work_item_chat / decide_work_item_jarvis wrote the row
  -- PM L2 path (SB-885): decide_work_item_pm wrote the row
  if current_setting('supabrain.approval_path', true) in ('jarvis_chat', 'jarvis_l3', 'pm_l2')
     and current_setting('supabrain.approval_item', true) = new.id::text then
$n01$,
$n02$  v_jason := public.is_jason_session() ;
  -- SB-885 (G11): the row is labelled Jason only from his own login (is_jason_session), never from approved_by or
  -- assignee text; such text is kept, marked unverified.
  v_by := case when v_jason then 'Jason Paulsen'
$n02$,
$n03$  v_by := case when v_jason then 'Jason Paulsen'
               else coalesce(nullif(btrim(new.approved_by), ''), nullif(btrim(new.assignee), ''), 'system') end ;
$n03$,
$n04$               else coalesce(nullif(btrim(new.approved_by), ''), nullif(btrim(new.assignee), ''), 'system') end ;
  if not v_jason and v_by ~* 'jason' then
    v_by := left('unverified approver text: ' || v_by, 200) ;
  end if ;

$n04$];
begin
  if v_from = '86966095a37d93f6e0bd8399ab832f6b' then
    raise notice 'SB-885: audit_approval_decision already at 86966095, unchanged';
    return;
  end if;
  if v_from is distinct from 'f5641c232bdd659a3225da2fe6aad952' then
    raise exception 'SB-885: public.audit_approval_decision() is %, not f5641c23 (start) or 86966095 (target). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  v_d := pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.audit_approval_decision()'));
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_d) - pg_catalog.length(pg_catalog.replace(v_d, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> 1 then
      raise exception 'SB-885: edit % of audit_approval_decision matches % times, expected 1. Nothing was applied.', i, v_n;
    end if;
    v_d := pg_catalog.replace(v_d, c_old[i], c_new[i]);
  end loop;
  execute v_d;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')) is distinct from '86966095a37d93f6e0bd8399ab832f6b' then
    raise exception 'SB-885: rebuilt audit_approval_decision is %, expected 86966095. Nothing was applied.', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()'));
  end if;
end
$sb885_e3$;

do $sb885_e4$
declare
  v_d    text;
  v_from text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()'));
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$  -- SB-770: decide_work_item_chat writes its own governance_audit row (with the quote) for this item.
  -- SB-874: so does decide_work_item_jarvis.
  IF TG_OP = 'UPDATE'
$o01$,
$o02$  IF TG_OP = 'UPDATE'
     AND current_setting('supabrain.approval_path', true) IN ('jarvis_chat', 'jarvis_l3')
     AND current_setting('supabrain.approval_item', true) = NEW.id::text THEN
$o02$];
  c_new text[] := array[
$n01$  -- SB-770: decide_work_item_chat writes its own governance_audit row (with the quote) for this item.
  -- SB-874: so does decide_work_item_jarvis. SB-885: and decide_work_item_pm.
  IF TG_OP = 'UPDATE'
$n01$,
$n02$  IF TG_OP = 'UPDATE'
     AND current_setting('supabrain.approval_path', true) IN ('jarvis_chat', 'jarvis_l3', 'pm_l2')
     AND current_setting('supabrain.approval_item', true) = NEW.id::text THEN
$n02$];
begin
  if v_from = '56df70120640e01a63ca361ed5046cf7' then
    raise notice 'SB-885: audit_authority_governance already at 56df7012, unchanged';
    return;
  end if;
  if v_from is distinct from '622b32558a64a15ed1ae33e37dbe96d0' then
    raise exception 'SB-885: public.audit_authority_governance() is %, not 622b3255 (start) or 56df7012 (target). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  v_d := pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.audit_authority_governance()'));
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_d) - pg_catalog.length(pg_catalog.replace(v_d, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> 1 then
      raise exception 'SB-885: edit % of audit_authority_governance matches % times, expected 1. Nothing was applied.', i, v_n;
    end if;
    v_d := pg_catalog.replace(v_d, c_old[i], c_new[i]);
  end loop;
  execute v_d;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')) is distinct from '56df70120640e01a63ca361ed5046cf7' then
    raise exception 'SB-885: rebuilt audit_authority_governance is %, expected 56df7012. Nothing was applied.', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()'));
  end if;
end
$sb885_e4$;

do $sb885_e5$
declare
  v_d    text;
  v_from text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)'));
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$  -- default level (an unknown category counts as 4), 4 for any escalation reason on the ticket (meta.escalation_reasons,
  -- sticky: only Jason removes one) or meta.flagged_for_jason = true, and 4 for a governance surface (governance_change,
  -- meta.guard_objects named, or the title/description naming a governance object). Null level or null category: null
  -- (not eligible for any delegation until the PM classifies it).
  select case
$o01$,
$o02$                           and pg_catalog.jsonb_array_length(w.meta -> 'guard_objects') > 0)
                       or (coalesce(w.title, '') || ' ' || coalesce(w.description, '')) ~* '\m(ddl_guard|ddl_arm_override|ddl_override_tokens|pe_governance_drift_(checks|summary)|governance_pins|governance_principal|enforce_human_approval|enforce_authority_[a-z_]+|enforce_l4_acceptance_gate|enforce_uat_guard|enforce_governance_audit_insert|phb_is_approved|phb_effective_level|phb_jarvis_[a-z_]+|phb_set_jarvis_delegation|phb_dl1_quote_class|phb_is_test_env|audit_approval_(decision|reversal)|audit_authority_governance|decide_work_item[a-z_]*|approval_decision_target|approval_api_login|is_jason_session|oauth_client_id|signoff_test_case_uat|authority_levels|authority_action_map|audit_record_jason_decision|audit_record_binding|jarvis_delegation_enabled|jarvis_delegable)\M'
                       or (coalesce(w.title, '') || ' ' || coalesce(w.description, '')) ~* '\mjarvis\M[^.]{0,60}\m(system[ _]prompt|constraints)\M'
                  then 4 else 0 end)
$o02$];
  c_new text[] := array[
$n01$  -- default level (an unknown category counts as 4), 4 for any escalation reason on the ticket (meta.escalation_reasons,
  -- sticky: only Jason removes one) or meta.flagged_for_jason = true, and 4 for a governance surface. Null level or null
  -- category: null (not eligible for any delegation until the PM classifies it).
  -- SB-885 (G5, Jason 2026-12-04 decision 2 Q3): a governance surface is governance_change, meta.guard_objects named by
  -- the Architect, the sticky stamp meta.governance_surface_change, or text that describes a CHANGE to a governance object
  -- (public.phb_governance_text_change). A mere mention no longer counts.
  select case
$n01$,
$n02$                           and pg_catalog.jsonb_array_length(w.meta -> 'guard_objects') > 0)
                       or coalesce(w.meta ->> 'governance_surface_change', '') = 'true'
                       or public.phb_governance_text_change(w.title, w.description)
                  then 4 else 0 end)
$n02$];
begin
  if v_from = '26904000eb2d7249264fa8d1098631d2' then
    raise notice 'SB-885: phb_effective_level already at 26904000, unchanged';
    return;
  end if;
  if v_from is distinct from 'cea85857bf6dd6b1b33826cdb79897d7' then
    raise exception 'SB-885: public.phb_effective_level(public.work_items) is %, not cea85857 (start) or 26904000 (target). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  v_d := pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)'));
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_d) - pg_catalog.length(pg_catalog.replace(v_d, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> 1 then
      raise exception 'SB-885: edit % of phb_effective_level matches % times, expected 1. Nothing was applied.', i, v_n;
    end if;
    v_d := pg_catalog.replace(v_d, c_old[i], c_new[i]);
  end loop;
  execute v_d;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)')) is distinct from '26904000eb2d7249264fa8d1098631d2' then
    raise exception 'SB-885: rebuilt phb_effective_level is %, expected 26904000. Nothing was applied.', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)'));
  end if;
end
$sb885_e5$;

do $sb885_e6$
declare
  v_d    text;
  v_from text := (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)'));
  v_n    integer;
  i      integer;
  c_old text[] := array[
$o01$      ('public.enforce_l4_acceptance_gate()', 'f2d062127d11ff2a929724cf115de76a'),
      ('public.enforce_human_approval()', 'fa8645f993920f29e3511753492975ad'),  -- SB-874 M2
      ('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', '790adf948a3570d649787898cf0cb88a'),  -- SB-874 M2
$o01$,
$o02$      -- the three audit trigger functions the insert guard trusts (QA D1, D4) and the kill-switch setter.
      ('public.enforce_governance_audit_insert()', '0cc69c5b72ded99e8392f85c179f1b2b'),  -- SB-874 M2
      ('public.enforce_authority_tables_jason_only()', 'c054adf7f49cdb5f70e60e8acac864b3'),
$o02$,
$o03$      ('public.enforce_authority_floor()', 'c4b0dd161bb869cb127b2425820022c2'),
      ('public.phb_effective_level(public.work_items)', 'cea85857bf6dd6b1b33826cdb79897d7'),
      ('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)', '65077e6fa0f7e22f83edafab53a11144'),
$o03$,
$o04$      ('public.enforce_ddl_override_tokens_write()', '651353fc62142266faba7172032b3359'),
      ('public.audit_approval_decision()', 'f5641c232bdd659a3225da2fe6aad952'),  -- SB-874 M2
      ('public.audit_authority_governance()', '622b32558a64a15ed1ae33e37dbe96d0'),  -- SB-874 M2
      ('public.audit_approval_reversal()', '40893ec27153a52f470d7545f790cd28'),
$o04$,
$o05$      ('public.phb_golive_eligible(uuid,timestamp with time zone)', '9ee297e8f5762f25a777134615761326'),
      ('public.project_heartbeats_guard()', '43aa724534800eb9745253b250bd76d3')
    -- SB-876 GR-1: the pin holder itself. A body cannot hold its own md5, so this pin is read from the newest
$o05$,
$o06$      -- SB-874 M2 (sb874_p1_jarvis_l3)
      ('public.work_items', 'trg_enforce_authority_governance', 'enforce_authority_governance', 'A')) as g (tbl, tgname, fn, pin_state)
    left join pg_trigger t on t.tgrelid = to_regclass(g.tbl) and t.tgname = g.tgname and not t.tgisinternal
$o06$,
$o07$    where k.live is distinct from k.rec
    ),
$o07$];
  c_new text[] := array[
$n01$      ('public.enforce_l4_acceptance_gate()', 'f2d062127d11ff2a929724cf115de76a'),
      ('public.enforce_human_approval()', '797aee8fd86e369d1e54270ae1f96f73'),  -- SB-874 M2
      ('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', '790adf948a3570d649787898cf0cb88a'),  -- SB-874 M2
$n01$,
$n02$      -- the three audit trigger functions the insert guard trusts (QA D1, D4) and the kill-switch setter.
      ('public.enforce_governance_audit_insert()', '2b7cc70fe81b3588f7c7981112a7fa50'),  -- SB-874 M2
      ('public.enforce_authority_tables_jason_only()', 'c054adf7f49cdb5f70e60e8acac864b3'),
$n02$,
$n03$      ('public.enforce_authority_floor()', 'c4b0dd161bb869cb127b2425820022c2'),
      ('public.phb_effective_level(public.work_items)', '26904000eb2d7249264fa8d1098631d2'),
      ('public.audit_record_jason_decision(uuid,integer,text,text,text,timestamp with time zone,text)', '65077e6fa0f7e22f83edafab53a11144'),
$n03$,
$n04$      ('public.enforce_ddl_override_tokens_write()', '651353fc62142266faba7172032b3359'),
      ('public.audit_approval_decision()', '86966095a37d93f6e0bd8399ab832f6b'),  -- SB-874 M2
      ('public.audit_authority_governance()', '56df70120640e01a63ca361ed5046cf7'),  -- SB-874 M2
      ('public.audit_approval_reversal()', '40893ec27153a52f470d7545f790cd28'),
$n04$,
$n05$      ('public.phb_golive_eligible(uuid,timestamp with time zone)', '9ee297e8f5762f25a777134615761326'),
      ('public.project_heartbeats_guard()', '43aa724534800eb9745253b250bd76d3'),
      -- SB-885 (enabler): the PM L2 path, the category delegation setters, the narrowed text rule and its stamp
      ('public.decide_work_item_pm(uuid,text,text,text,numeric)', '11e12ffca40fd417229b736fcaf480ee'),
      ('public.phb_set_category_delegation(text,boolean,text)', '3dd73c6c659373eea412125b7fd8f330'),
      ('public.phb_set_category_delegation_batch(text[],boolean,text)', '052816f440923fdaf2acd5f266d6e1c2'),
      ('public.phb_governance_text_change(text,text)', '11e44736bcc27e2468335e71a377f30b'),
      ('public.enforce_governance_surface_stamp()', 'b7da55e5b172947247757b65cc5488d8')
    -- SB-876 GR-1: the pin holder itself. A body cannot hold its own md5, so this pin is read from the newest
$n05$,
$n06$      -- SB-874 M2 (sb874_p1_jarvis_l3)
      ('public.work_items', 'trg_enforce_authority_governance', 'enforce_authority_governance', 'A'),
      -- SB-885: the governance-surface stamp (ENABLE ALWAYS)
      ('public.work_items', 'enforce_ac_governance_surface_stamp', 'enforce_governance_surface_stamp', 'A')) as g (tbl, tgname, fn, pin_state)
    left join pg_trigger t on t.tgrelid = to_regclass(g.tbl) and t.tgname = g.tgname and not t.tgisinternal
$n06$,
$n07$    where k.live is distinct from k.rec
    -- SB-885: PM L2 decisions stay at L2 and under each PM's cap, and every category's delegation equals Jason's last setter row
    union all
    select 'PM L2 decision ' || a.id::text, 'recorded at authority level ' || coalesce(a.authority_level::text, 'null') || ' (must be 2)'
    from governance_audit a
    where a.notes like 'PM L2 decision |%' and a.created_at > now() - interval '14 days' and a.authority_level is distinct from 2
    union all
    select 'PM cap ' || x.who, x.n || ' PM L2 decisions in the last 24 hours (cap 10)'
    from (select a.decided_by as who, count(*) as n from governance_audit a
           where a.notes like 'PM L2 decision |%' and a.created_at > now() - interval '24 hours' group by a.decided_by) x
    where x.n > 10
    union all
    select 'L2 approval ' || coalesce(w.ticket_code, w.id::text), 'approved_by ' || w.approved_by || ' at L2 without a matching decide_work_item_pm audit row'
    from work_items w
    where w.user_id = p_user_id and not coalesce(w.archived, false) and w.status not in ('done', 'cancelled')
      and w.authority_level = 2 and w.approval_status in ('approved', 'rejected') and w.approved_at > now() - interval '14 days'
      and w.approved_by is not null and w.approved_by !~* '^(jason|jarvis)'
      and not exists (select 1 from governance_audit a where a.work_item_id = w.id and a.decided_by = w.approved_by
                        and a.notes like 'PM L2 decision |%' and a.created_at >= w.approved_at - interval '1 minute')
    union all
    select 'category delegation ' || cm.action_category, 'authority_action_map jarvis_delegable is ' || cm.jarvis_delegable::text
      || ' but Jason''s last phb_set_category_delegation row says ' || cr.rec::text
    from authority_action_map cm
    join lateral (select a.decision = 'delegation_on' as rec from governance_audit a
                   where a.notes like 'SB-885 category delegation |%' and a.decided_by = 'Jason Paulsen'
                     and split_part(a.notes, ' | ', 2) = 'category ' || cm.action_category
                     and a.decision in ('delegation_on', 'delegation_off')
                   order by a.created_at desc, a.id desc limit 1) cr on true
    where cm.jarvis_delegable is distinct from cr.rec
    ),
$n07$];
begin
  if v_from = 'c94e429105502a2719266a6e37823acd' then
    raise notice 'SB-885: pe_governance_drift_checks already at c94e4291, unchanged';
    return;
  end if;
  if v_from is distinct from 'ade014798f275f389eb6d53204c71b1f' then
    raise exception 'SB-885: public.pe_governance_drift_checks(jsonb,uuid) is %, not ade01479 (start) or c94e4291 (target). Nothing was applied.', coalesce(v_from, 'absent');
  end if;
  v_d := pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)'));
  for i in 1 .. pg_catalog.array_length(c_old, 1) loop
    v_n := (pg_catalog.length(v_d) - pg_catalog.length(pg_catalog.replace(v_d, c_old[i], ''))) / pg_catalog.length(c_old[i]);
    if v_n <> 1 then
      raise exception 'SB-885: edit % of pe_governance_drift_checks matches % times, expected 1. Nothing was applied.', i, v_n;
    end if;
    v_d := pg_catalog.replace(v_d, c_old[i], c_new[i]);
  end loop;
  execute v_d;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'c94e429105502a2719266a6e37823acd' then
    raise exception 'SB-885: rebuilt pe_governance_drift_checks is %, expected c94e4291. Nothing was applied.', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)'));
  end if;
end
$sb885_e6$;

-- the H15 holder pin row naming this transaction's override token (SB-877 R1), only when the holder changed in this transaction
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 4, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 ' || (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)'))
       || ' | sb885_enabler_v2: SB-885 pins (5 re-pins, 5 new functions, 1 trigger, H17 PM and category rows) (holder ' || pg_catalog.left(pg_catalog.current_setting('sb885.hold_from'), 8) || ' -> '
       || pg_catalog.left((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 8) || ') | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build of SB-885 (Jason 2026-12-04 decision 2 TEST build, 411a16fa; Jason 2026-12-13 15:45 ET)' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current()
   and pg_catalog.current_setting('sb885.hold_from') is distinct from (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)'));

do $postcheck$
declare
  v_bad text[] := '{}';
  v_exp text;
  v_changed boolean := pg_catalog.current_setting('sb885.hold_from') is distinct from (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)'));
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')) is distinct from '797aee8fd86e369d1e54270ae1f96f73' then v_bad := v_bad || ('public.enforce_human_approval() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_human_approval()')), 'absent') || ', not 797aee8f'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')) is distinct from '2b7cc70fe81b3588f7c7981112a7fa50' then v_bad := v_bad || ('public.enforce_governance_audit_insert() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')), 'absent') || ', not 2b7cc70f'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')) is distinct from '86966095a37d93f6e0bd8399ab832f6b' then v_bad := v_bad || ('public.audit_approval_decision() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_approval_decision()')), 'absent') || ', not 86966095'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')) is distinct from '56df70120640e01a63ca361ed5046cf7' then v_bad := v_bad || ('public.audit_authority_governance() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_authority_governance()')), 'absent') || ', not 56df7012'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)')) is distinct from '26904000eb2d7249264fa8d1098631d2' then v_bad := v_bad || ('public.phb_effective_level(public.work_items) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_effective_level(public.work_items)')), 'absent') || ', not 26904000'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'c94e429105502a2719266a6e37823acd' then v_bad := v_bad || ('public.pe_governance_drift_checks(jsonb,uuid) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 'absent') || ', not c94e4291'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_governance_text_change(text,text)')) is distinct from '11e44736bcc27e2468335e71a377f30b' then v_bad := v_bad || ('public.phb_governance_text_change(text,text) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_governance_text_change(text,text)')), 'absent') || ', not 11e44736'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_surface_stamp()')) is distinct from 'b7da55e5b172947247757b65cc5488d8' then v_bad := v_bad || ('public.enforce_governance_surface_stamp() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_surface_stamp()')), 'absent') || ', not b7da55e5'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_pm(uuid,text,text,text,numeric)')) is distinct from '11e12ffca40fd417229b736fcaf480ee' then v_bad := v_bad || ('public.decide_work_item_pm(uuid,text,text,text,numeric) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_pm(uuid,text,text,text,numeric)')), 'absent') || ', not 11e12ffc'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation(text,boolean,text)')) is distinct from '3dd73c6c659373eea412125b7fd8f330' then v_bad := v_bad || ('public.phb_set_category_delegation(text,boolean,text) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation(text,boolean,text)')), 'absent') || ', not 3dd73c6c'); end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation_batch(text[],boolean,text)')) is distinct from '052816f440923fdaf2acd5f266d6e1c2' then v_bad := v_bad || ('public.phb_set_category_delegation_batch(text[],boolean,text) is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation_batch(text[],boolean,text)')), 'absent') || ', not 052816f4'); end if;
  if (select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_governance_text_change(text,text)')) is distinct from '{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}' then v_bad := v_bad || ('ACL of public.phb_governance_text_change(text,text) is ' || coalesce((select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_governance_text_change(text,text)')), 'absent')); end if;
  if (select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_surface_stamp()')) is distinct from '{postgres=X/postgres}' then v_bad := v_bad || ('ACL of public.enforce_governance_surface_stamp() is ' || coalesce((select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_surface_stamp()')), 'absent')); end if;
  if (select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_pm(uuid,text,text,text,numeric)')) is distinct from '{postgres=X/postgres,service_role=X/postgres}' then v_bad := v_bad || ('ACL of public.decide_work_item_pm(uuid,text,text,text,numeric) is ' || coalesce((select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.decide_work_item_pm(uuid,text,text,text,numeric)')), 'absent')); end if;
  if (select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation(text,boolean,text)')) is distinct from '{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}' then v_bad := v_bad || ('ACL of public.phb_set_category_delegation(text,boolean,text) is ' || coalesce((select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation(text,boolean,text)')), 'absent')); end if;
  if (select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation_batch(text[],boolean,text)')) is distinct from '{postgres=X/postgres,authenticated=X/postgres,service_role=X/postgres}' then v_bad := v_bad || ('ACL of public.phb_set_category_delegation_batch(text[],boolean,text) is ' || coalesce((select coalesce(p.proacl::text, '<default>') from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_category_delegation_batch(text[],boolean,text)')), 'absent')); end if;
  if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::regclass and t.tgname = 'enforce_ac_governance_surface_stamp'
                   and t.tgenabled = 'A' and t.tgfoid = 'public.enforce_governance_surface_stamp()'::regprocedure) then
    v_bad := v_bad || 'trigger enforce_ac_governance_surface_stamp is not ENABLE ALWAYS on enforce_governance_surface_stamp'::text;
  end if;
  -- H15: one pass row; when the holder changed, + 5 functions and + 1 trigger(s) against the starting count
  v_exp := case when v_changed then
             pg_catalog.regexp_replace(pg_catalog.current_setting('sb885.h15pass'), '^pass: ([0-9]+) functions and ([0-9]+) triggers',
               'pass: ' || ((pg_catalog.substring(pg_catalog.current_setting('sb885.h15pass'), '^pass: ([0-9]+) functions'))::integer + 5)
               || ' functions and ' || ((pg_catalog.substring(pg_catalog.current_setting('sb885.h15pass'), 'and ([0-9]+) triggers'))::integer + 1) || ' triggers')
           else pg_catalog.current_setting('sb885.h15pass') end;
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) <> 0 or (select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation) is distinct from v_exp then
    v_bad := v_bad || ('H15 is not the expected pass row ' || v_exp || ' (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) || ' violations; ' || coalesce((select pg_catalog.string_agg(d.detail, ' / ') from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation), 'no pass row') || ')');
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code not in ('H15') and not (d.check_code = 'G1' and d.subject = any (array['authenticated function phb_governance_text_change(p_title text, p_description text)', 'authenticated function phb_set_category_delegation(p_category text, p_enabled boolean, p_note text)', 'authenticated function phb_set_category_delegation_batch(p_categories text[], p_enabled boolean, p_note text)']))) is distinct from pg_catalog.current_setting('sb885.other') then
    v_bad := v_bad || 'drift rows other than H15 and the 3 SB-885 G1 EXECUTE-privilege rows changed'::text;
  end if;
  -- the 3 G1 rows: exactly one per subject, each 'added EXECUTE since the baseline' (explained or not, never anything else)
  if (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'G1' and d.subject = any (array['authenticated function phb_governance_text_change(p_title text, p_description text)', 'authenticated function phb_set_category_delegation(p_category text, p_enabled boolean, p_note text)', 'authenticated function phb_set_category_delegation_batch(p_categories text[], p_enabled boolean, p_note text)'])) <> 3 or (select count(distinct d.subject) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'G1' and d.subject = any (array['authenticated function phb_governance_text_change(p_title text, p_description text)', 'authenticated function phb_set_category_delegation(p_category text, p_enabled boolean, p_note text)', 'authenticated function phb_set_category_delegation_batch(p_categories text[], p_enabled boolean, p_note text)']) and pg_catalog.starts_with(d.detail, 'added EXECUTE since the baseline (')) <> 3 then
    v_bad := v_bad || ('the 3 SB-885 G1 EXECUTE-privilege rows are not exactly 3 added-EXECUTE rows (' || (select count(*) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'G1' and d.subject = any (array['authenticated function phb_governance_text_change(p_title text, p_description text)', 'authenticated function phb_set_category_delegation(p_category text, p_enabled boolean, p_note text)', 'authenticated function phb_set_category_delegation_batch(p_categories text[], p_enabled boolean, p_note text)'])) || ' rows, ' || (select count(distinct d.subject) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'G1' and d.subject = any (array['authenticated function phb_governance_text_change(p_title text, p_description text)', 'authenticated function phb_set_category_delegation(p_category text, p_enabled boolean, p_note text)', 'authenticated function phb_set_category_delegation_batch(p_categories text[], p_enabled boolean, p_note text)']) and pg_catalog.starts_with(d.detail, 'added EXECUTE since the baseline (')) || ' added)');
  end if;
  if v_changed and not exists (select 1 from public.governance_audit a where a.notes like 'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 '
                   || (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) || ' |%| override token ' || pg_catalog.current_setting('supabrain.ddl_override') || ' |%') then
    v_bad := v_bad || 'holder pin row'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-885 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-885 post-check: all objects at their expected md5s; holder % -> %', pg_catalog.left(pg_catalog.current_setting('sb885.hold_from'), 8),
    pg_catalog.left((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), 8);
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-885 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-885';
  c_wi       constant uuid := '9c71f630-5a3f-4298-a64c-84f428d76bf9';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl:function):public\.(enforce_human_approval|enforce_governance_audit_insert|audit_approval_decision|audit_authority_governance|phb_effective_level|pe_governance_drift_checks|decide_work_item_pm|phb_set_category_delegation|phb_set_category_delegation_batch|phb_governance_text_change|enforce_governance_surface_stamp)\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'bd3a14cf657f2b12e38d5d7acb6742d2';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-885', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
