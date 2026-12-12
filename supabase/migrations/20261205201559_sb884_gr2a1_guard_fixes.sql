-- ============================================================================
-- SB-884 GR-2a-1 migration_PROD.sql: sb884_gr2a1_guard_fixes, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-04.
-- ddl_guard c9e68054 -> 891d5409, ddl_arm_override 0bc14df5 -> a317ad60, audit_record_binding 222c844b -> 0eb3c4c6 and
-- pe_governance_drift_checks a205d846 -> af95ea5b with its H15 holder pin in the same migration.
-- SB-884 is L4 security_policy_change (ddl_guard, ddl_arm_override, audit_record_binding and the H15 holder are governance
-- objects; DL-1 point 3 keeps them with Jason). Jason's own words, attended override on SB-884. DL-1 does not cover it:
-- audit_record_binding refuses a PRODUCTION binding above effective L3, so ddl_arm_override refuses the DL-1 text here, and
-- the gate below refuses DL-1 and text close to it. The words must name SB-884 and every from -> to md5:
-- ddl_guard c9e68054 -> 891d5409, ddl_arm_override 0bc14df5 -> a317ad60, audit_record_binding 222c844b -> 0eb3c4c6,
-- pe_governance_drift_checks a205d846 -> af95ea5b (plan PM18 line C, README section 4); said_at within 24 hours.
-- Base: production after SB-882 and SB-865 (holder a205d846, 2026-12-05 12:30 ET). Any other holder refuses (holder_not_a205d846).
-- As ONE migration named sb884_gr2a1_guard_fixes with apply_migration, attended, between slots (plan: 19:30-20:05 ET, stretch).
-- Fill the two bracketed placeholders on the arm line (his exact words and when he said them; the only bracketed tokens).
-- Unfilled, the arm refuses and nothing is written. Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('93d639a3-6a76-4495-97a9-b4161563e601'::uuid,
  nullif($w$C. I approve SB-884 GR-2a-1 on production: migration_PROD.sql md5 de2bc561, ddl_guard c9e68054 to 891d5409, ddl_arm_override 0bc14df5 to a317ad60, audit_record_binding 222c844b to 0eb3c4c6, pe_governance_drift_checks a205d846 to af95ea5b; if a check is red after it, roll back with rollback_PROD.sql md5 382a0f58.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-05T15:12:00-05:00'::timestamptz);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-884: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it)';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-884: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
end
$envgate$;

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid;
begin
  select t.quote, t.said_at, t.work_item_id into v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-884: migration_PROD.sql: ddl_arm_override is not armed in this transaction';
  end if;
  if v_wi is distinct from '93d639a3-6a76-4495-97a9-b4161563e601'::uuid then
    raise exception 'SB-884: migration_PROD.sql: the override is not armed on SB-884';
  end if;
  if pg_catalog.md5(v_quote) = 'f5dc18f5f1e55dc85dd50448e802385b'
     or exists (select 1 from (select pg_catalog.lower(pg_catalog.regexp_replace(v_quote, '[^A-Za-z0-9]+', '', 'g')) as x) a,
                              pg_catalog.generate_series(1, pg_catalog.length(a.x) - 39) g (i)
                 where pg_catalog.md5(pg_catalog.substr(a.x, g.i, 40)) in ('7caee2160bedb6bb9814b5e152851008', '5534c2a894570a200c6604c724d9445d', '3ca5a6591f81a95d9ffbc25feff97784', '4fc1f28aecb984852b6b69cd90c2596a', 'd92d3830a8070e154b17f30e547da47e', '8c6920c90e5347938abb36ea2922597f', '3345f0a7730c2ef8ae3d240c0484902e', 'e81a1a7c4b729107cdda979ef026e02e', '711b4f98115ebf9a128b6cc12202a15f', 'fcb70596c162c215bbb71039cab59bd1', '6d7acb586ce0109956dbbb59b70c8ed3', 'f1311fcf31435e7bf5cef9c949c88d1c', 'a8a97401a229b8d483d93a3ef2e2db05', '972947d2346d412b2c547764797d2eac', '20e42e266c0a5b0914f819cb8d65806d', '18620c85274ba05977ab0d82ab0926f7', 'd50c9b1d44c7f61ce945a2cc3b582e6e', '0fb4007809e70ef69e38b6fde9165d67', '69baaea8782bf7ff0c385fcfb6fcd9f6', '49afc3cdb0281999178724d866f8c6c7', 'db9071305432ec53d34f3b0356ebe063', '871479cdbd938eab67658d3144fb77be', 'a8ed59fa348c095f5d63f8fa1b1426da', '7c56fe9c914f680cce6020a8fae44651', '3aed331f499ce18041940a16f76e54a6', '861c5c43309b0f7e361f1f78951f4caf', 'cca0314df6cfab715e29a5c27e131c27', '87e6e2cf61ac247a51e060aa6eea29bd', '8e78856f1042a7a631e6f3581d745d0c', 'e57338c805d1e4e7f95a515f5e269211')) then
    raise exception 'SB-884: migration_PROD.sql: SB-884 is L4 (ddl_guard, ddl_arm_override, audit_record_binding and the H15 holder are governance objects); DL-1 point 3 keeps it with Jason, so production needs his own words, not the DL-1 text or text close to it';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-884', 'c9e68054', '891d5409', '0bc14df5', 'a317ad60', '222c844b', '0eb3c4c6', 'a205d846', 'af95ea5b']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-884: migration_PROD.sql: the armed quote must name SB-884 and every from -> to md5: SB-884, c9e68054, 891d5409, 0bc14df5, a317ad60, 222c844b, 0eb3c4c6, a205d846, af95ea5b';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-884: migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
  end if;
end
$quotegate$;

-- SB-868 pre-apply (as SB-882): name the TEST migration this production file mirrors and run
-- public.audit_env_preapply_assert(test_versions, name) before any DDL. The TEST migration is found on the production
-- copy of the TEST ledger by content and name: the newest persisted TEST migration with stored_md5 6e39e9dbbddc0d2d535130cceb42c18b
-- (the md5 of migration_TEST.sql, which has no placeholders) and a name matching ^sb884_gr2a1_guard_fixes(_reapply[0-9]*)?$.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '6e39e9dbbddc0d2d535130cceb42c18b'
     and l.migration_name ~ '^sb884_gr2a1_guard_fixes(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-884 GR-2a-1): no TEST migration with stored md5 6e39e9db named like ^sb884_gr2a1_guard_fixes(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb884_gr2a1_guard_fixes_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-884 GR-2a-1): TEST was rolled back after % (%); re-apply on TEST (sb884_gr2a1_guard_fixes_reapplyN) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-884 GR-2a-1): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb884_gr2a1_guard_fixes (SB-884 GR-2a-1, design delta c44c455d on design_v1 243c24bb; Jason 2026-12-04 08:50 ET decision 3,
-- governance_audit de382ce2). In one transaction, under the override armed above:
--   ddl_arm_override      0bc14df5 -> a317ad60  binding lookup reads the scope from the row's fixed prefix and needs this
--                                                environment's scope and the writer's suffix (A1, PE finding F1);
--   audit_record_binding  222c844b -> 0eb3c4c6  refuses scope TEST off TEST (B1);
--   ddl_guard             c9e68054 -> 891d5409  Q1 exemptions removed (D1), G-E triggers N4/N6, G-R rules N2, G-X _env (D2),
--                                                G-D by catalog class and role: ALTER ROUTINE, rename-then-replace (D3), N5 (D4);
--   pe_governance_drift_checks a205d846 -> af95ea5b  the three H15 pins move (SB-877 R1), nothing else in the holder;
--   the H15 holder-pin row naming this transaction's token, labelled by basis (R7).
-- The token rule, the arm's token and audit INSERTs and the binding's audit INSERT are byte-identical, so
-- enforce_ddl_override_tokens_write 651353fc and enforce_governance_audit_insert 0cc69c5b do not change.
-- Override uses: 4 (the three protected names and the pe_ holder). The post-check proves the new refusals on the real
-- schema in rolled-back subtransactions with the override cleared inside each.
set local lock_timeout = '5s';
set local statement_timeout = '300s';

do $pre$
declare v_bad text; v_used integer; v_h15v integer; v_h15p integer; v_h17v integer; v_h17p integer;
begin
  if session_user::text <> 'postgres' or coalesce(pg_catalog.current_setting('application_name', true), '') like 'supabase/dashboard%' then
    raise exception 'SB-884 GR-2a-1 preflight: needs a postgres session that ddl_guard sees';
  end if;
  select t.used_count into v_used from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found or v_used <> 0 then
    raise exception 'SB-884 GR-2a-1 preflight: ddl_arm_override is not armed (fresh) in this transaction';
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'a205d8460d5532d3ecd075e99f6b9003' then 'holder_not_a205d846' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from 'c9e68054069c19fe0faaa629237a49fe' then 'ddl_guard_not_c9e68054' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from '0bc14df5a8c4cf965c542edd916f65ed' then 'ddl_arm_override_not_0bc14df5' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '222c844bcee9b59b2793c32d371351b0' then 'audit_record_binding_not_222c844b' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')) is distinct from '0cc69c5b72ded99e8392f85c179f1b2b' then 'enforce_governance_audit_insert_not_0cc69c5b' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_ddl_override_tokens_write()')) is distinct from '651353fc62142266faba7172032b3359' then 'enforce_ddl_override_tokens_write_not_651353fc' end,
    case when (select count(*) from pg_catalog.pg_rewrite rw join pg_catalog.pg_class c on c.oid = rw.ev_class where c.relnamespace = 'public'::regnamespace and rw.rulename <> '_RETURN') <> 0 then 'rules_on_public_tables_exist' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-884 GR-2a-1 preflight failed: %', v_bad;
  end if;
  -- the objects the post-check probes use exist as read on both projects 2026-12-04
  if pg_catalog.to_regprocedure('public.enforce_human_approval()') is null or pg_catalog.to_regprocedure('public.audit_approval_decision()') is null
     or pg_catalog.to_regprocedure('public.sql_audit_object_removal()') is null or pg_catalog.to_regclass('public.agents') is null
     or not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::regclass and t.tgname = 'trg_generate_ticket_code'
                     and t.tgfoid = pg_catalog.to_regprocedure('public.generate_ticket_code()'))
     or not exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_proc f on f.oid = t.tgfoid
                     where t.tgrelid = 'public.agents'::regclass and t.tgname = 'trg_agent_prompt_present' and t.tgenabled = 'O' and f.proname ~ '^(enforce_|audit_)')
     or not exists (select 1 from pg_catalog.pg_event_trigger e where e.evtname = 'sql_audit_object_removal' and e.evtfoid = 'public.sql_audit_object_removal()'::regprocedure)
     or exists (select 1 from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname like 'sb884%')
     or exists (select 1 from pg_catalog.pg_class c where c.relnamespace = 'public'::regnamespace and c.relname like 'sb884%') then
    raise exception 'SB-884 GR-2a-1 preflight: a post-check probe object is missing or an sb884_probe object exists';
  end if;
  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%'),
         count(*) filter (where d.check_code = 'H17' and d.is_violation),
         count(*) filter (where d.check_code = 'H17' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: %')
    into v_h15v, v_h15p, v_h17v, v_h17p
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d;
  if v_h15v <> 0 or v_h15p <> 1 or v_h17v <> 0 or v_h17p <> 1 then
    raise exception 'SB-884 GR-2a-1 preflight: H15 or H17 is not green (H15 %/% , H17 %/% violations/pass rows)', v_h15v, v_h15p, v_h17v, v_h17p;
  end if;
  -- snapshot for the post-check (same transaction, so now() is the same): every non-H15 row and the four functions' properties
  perform pg_catalog.set_config('sb884.other', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.check_name, '') || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code <> 'H15'), true);
  perform pg_catalog.set_config('sb884.props', (select pg_catalog.string_agg(p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid), E'\n' order by s.o) from pg_catalog.unnest(array['public.ddl_arm_override(uuid,text,timestamptz)', 'public.audit_record_binding(uuid,text,text,text,text,numeric)', 'public.ddl_guard()', 'public.pe_governance_drift_checks(jsonb,uuid)']::regprocedure[]) with ordinality s (f, o) join pg_catalog.pg_proc p on p.oid = s.f), true);
end
$pre$;

-- ddl_arm_override 0bc14df5 -> a317ad60: 1 exact anchor(s) (design A1), applied in order to the live pg_get_functiondef
do $fn$
declare
  v_def text;
  v_o text[] := array[$o$       and a.notes like 'DL-1 BINDING (JARVIS decision) | scope %'
       and (v_test or pg_catalog.strpos(a.notes, '| scope PRODUCTION |') > 0)$o$];
  v_n text[] := array[$n$       -- SB-884 GR-2a-1 (binding scope, PE finding F1): the scope is read from the row's fixed prefix, never from text
       -- anywhere in the notes, and it must be this environment's scope; the row must be audit_record_binding's.
       and a.notes like case when v_test then 'DL-1 BINDING (JARVIS decision) | scope TEST |%'
                             else 'DL-1 BINDING (JARVIS decision) | scope PRODUCTION |%' end
       and a.notes like '%| via audit_record_binding'$n$];
  i integer;
begin
  v_def := pg_catalog.pg_get_functiondef('public.ddl_arm_override(uuid,text,timestamptz)'::regprocedure);
  if pg_catalog.md5(v_def) is distinct from '8b95abc7e10fe3287b1d1145fef34abf' then
    raise exception 'SB-884 GR-2a-1: ddl_arm_override is not 0bc14df5 (functiondef 8b95abc7) before the edit';
  end if;
  for i in 1 .. pg_catalog.cardinality(v_o) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_o[i], ''))) / pg_catalog.length(v_o[i]) <> 1 then
      raise exception 'SB-884 GR-2a-1: ddl_arm_override anchor % is not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_o[i], v_n[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0' then
    raise exception 'SB-884 GR-2a-1: ddl_arm_override md5 after the edit is not a317ad60';
  end if;
end
$fn$;

-- audit_record_binding 222c844b -> 0eb3c4c6: 1 exact anchor(s) (design B1), applied in order to the live pg_get_functiondef
do $fn$
declare
  v_def text;
  v_o text[] := array[$o$  if v_scope = 'PRODUCTION' and v_test then
    raise exception 'SB-874: this is TEST (phb_is_test_env); a PRODUCTION binding is written on production. Nothing was written.' using errcode = '22023' ;
  end if ;$o$];
  v_n text[] := array[$n$  if v_scope = 'PRODUCTION' and v_test then
    raise exception 'SB-874: this is TEST (phb_is_test_env); a PRODUCTION binding is written on production. Nothing was written.' using errcode = '22023' ;
  end if ;
  -- SB-884 GR-2a-1 (binding scope, PE finding F1): a TEST binding is written only on TEST. Off TEST it would skip the
  -- effective-level and approval checks below while naming a production ticket.
  if v_scope = 'TEST' and not v_test then
    raise exception 'SB-884: this is not TEST (phb_is_test_env); a TEST binding is written only on TEST. Nothing was written.' using errcode = '22023' ;
  end if ;$n$];
  i integer;
begin
  v_def := pg_catalog.pg_get_functiondef('public.audit_record_binding(uuid,text,text,text,text,numeric)'::regprocedure);
  if pg_catalog.md5(v_def) is distinct from '65f978a7c7a55540cc4eb4f11cc343c1' then
    raise exception 'SB-884 GR-2a-1: audit_record_binding is not 222c844b (functiondef 65f978a7) before the edit';
  end if;
  for i in 1 .. pg_catalog.cardinality(v_o) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_o[i], ''))) / pg_catalog.length(v_o[i]) <> 1 then
      raise exception 'SB-884 GR-2a-1: audit_record_binding anchor % is not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_o[i], v_n[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '0eb3c4c608238aee5dfd3d438863d4e1' then
    raise exception 'SB-884 GR-2a-1: audit_record_binding md5 after the edit is not 0eb3c4c6';
  end if;
end
$fn$;

-- ddl_guard c9e68054 -> 891d5409: 4 exact anchor(s) (design D1-D4), applied in order to the live pg_get_functiondef
do $fn$
declare
  v_def text;
  v_o text[] := array[$o$  if session_user::text <> 'postgres' or v_app like 'supabase/dashboard%' then
    return;
  end if;$o$, $o$      -- G-E (triggers): CREATE TRIGGER on a protected table
      if r.command_tag = 'CREATE TRIGGER'
         and exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                      where t.oid = r.objid and c.relnamespace = 'public'::regnamespace and c.relname = any (c_protected_tbl)) then
        v_what := coalesce(v_what || '; ', '') || 'CREATE TRIGGER on a protected table: ' || r.object_identity;
      end if;$o$, $o$      -- G-D: protected functions and family_gateway
      if r.command_tag in ('CREATE FUNCTION', 'ALTER FUNCTION', 'CREATE PROCEDURE', 'ALTER PROCEDURE')
         and (r.schema_name = 'family_gateway'
              or exists (select 1 from pg_catalog.pg_proc p where p.oid = r.objid and p.proname ~ c_protected_fn)) then$o$, $o$where t.tgrelid = r.objid and not t.tgisinternal and t.tgenabled = 'D' and f.proname ~ '^(enforce_|audit_)') then$o$];
  v_n text[] := array[$n$  -- SB-884 GR-2a-1 (Jason 2026-12-04, decision 3 Q1): no application_name exemption (any client can set it), and a
  -- login that is a member of postgres (it can SET ROLE postgres) is guarded like postgres. Superusers (the platform's
  -- own roles) stay exempt, as before.
  if session_user::text <> 'postgres'
     and (not pg_catalog.pg_has_role(session_user, 'postgres', 'MEMBER')
          or exists (select 1 from pg_catalog.pg_roles ro where ro.rolname = session_user and ro.rolsuper)) then
    return;
  end if;$n$, $n$      -- G-E (triggers): CREATE TRIGGER on a protected table. SB-884 GR-2a-1: ALTER TRIGGER (rename) on a protected table
      -- (N6), and CREATE TRIGGER on any table, temporary ones included, whose function is a protected name or lives in
      -- family_gateway (N4, the SB-874 D1 alternative).
      if r.classid = 'pg_catalog.pg_trigger'::regclass and r.command_tag in ('CREATE TRIGGER', 'ALTER TRIGGER')
         and exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                       join pg_catalog.pg_proc f on f.oid = t.tgfoid
                      where t.oid = r.objid
                        and ((c.relnamespace = 'public'::regnamespace and c.relname = any (c_protected_tbl))
                             or (r.command_tag = 'CREATE TRIGGER'
                                 and (f.proname ~ c_protected_fn
                                      or f.pronamespace = pg_catalog.to_regnamespace('family_gateway'))))) then
        v_what := coalesce(v_what || '; ', '') || r.command_tag || ' on a protected table or with a protected function: ' || r.object_identity;
      end if;
      -- G-R (SB-884 GR-2a-1, N2): CREATE or ALTER RULE on any public table (a rule can silently swallow audit inserts).
      -- Rules are not used today; a view's own _RETURN rule is reported as the view, not here.
      if r.classid = 'pg_catalog.pg_rewrite'::regclass
         and exists (select 1 from pg_catalog.pg_rewrite rw join pg_catalog.pg_class c on c.oid = rw.ev_class
                      where rw.oid = r.objid and c.relnamespace = 'public'::regnamespace and rw.rulename <> '_RETURN') then
        v_what := coalesce(v_what || '; ', '') || r.command_tag || ' on public table: ' || coalesce(r.object_identity, '');
      end if;
      -- G-X (SB-884 GR-2a-1, item 5a): DDL in schema _env, or creating it, only on TEST (public.phb_is_test_env)
      if (r.schema_name = '_env' or (r.classid = 'pg_catalog.pg_namespace'::regclass and r.object_identity = '_env'))
         and not public.phb_is_test_env() then
        v_what := coalesce(v_what || '; ', '') || r.command_tag || ' in schema _env off TEST: ' || coalesce(r.object_identity, '');
      end if;$n$, $n$      -- G-D: protected functions and family_gateway. SB-884 GR-2a-1 (N1, rename-then-replace): judged by catalog class,
      -- not by command tag, so ALTER ROUTINE and every other routine command count (COMMENT excepted). A routine is
      -- protected by name, by schema (family_gateway), or by role: the function of a trigger on a protected table, of a
      -- public trigger named enforce_/audit_/trg_, or of an event trigger in public. A guard renamed away keeps its
      -- triggers (bound by oid), so a later CREATE OR REPLACE of the new name is still gated.
      if r.classid = 'pg_catalog.pg_proc'::regclass and r.command_tag <> 'COMMENT'
         and (r.schema_name = 'family_gateway'
              or exists (select 1 from pg_catalog.pg_proc p where p.oid = r.objid and p.proname ~ c_protected_fn)
              or exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                          where t.tgfoid = r.objid and not t.tgisinternal and c.relnamespace = 'public'::regnamespace
                            and (c.relname = any (c_protected_tbl) or t.tgname ~ '^(enforce_|audit_|trg_)'))
              or (r.schema_name = 'public'
                  and exists (select 1 from pg_catalog.pg_event_trigger e where e.evtfoid = r.objid))) then$n$, $n$where t.tgrelid = r.objid and not t.tgisinternal and t.tgenabled in ('D', 'R') and f.proname ~ '^(enforce_|audit_)') then$n$];
  i integer;
begin
  v_def := pg_catalog.pg_get_functiondef('public.ddl_guard()'::regprocedure);
  if pg_catalog.md5(v_def) is distinct from 'a2d4d76a568ff692d1fe6c34d51558ea' then
    raise exception 'SB-884 GR-2a-1: ddl_guard is not c9e68054 (functiondef a2d4d76a) before the edit';
  end if;
  for i in 1 .. pg_catalog.cardinality(v_o) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_o[i], ''))) / pg_catalog.length(v_o[i]) <> 1 then
      raise exception 'SB-884 GR-2a-1: ddl_guard anchor % is not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_o[i], v_n[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2' then
    raise exception 'SB-884 GR-2a-1: ddl_guard md5 after the edit is not 891d5409';
  end if;
end
$fn$;

-- pe_governance_drift_checks a205d846 -> af95ea5b: 3 exact anchor(s) (the three H15 pin lines, design section 3), applied in order to the live pg_get_functiondef
do $fn$
declare
  v_def text;
  v_o text[] := array[$o$      ('public.ddl_guard()', 'c9e68054069c19fe0faaa629237a49fe'),
$o$, $o$      ('public.ddl_arm_override(uuid,text,timestamp with time zone)', '0bc14df5a8c4cf965c542edd916f65ed'),
$o$, $o$      ('public.audit_record_binding(uuid,text,text,text,text,numeric)', '222c844bcee9b59b2793c32d371351b0'),
$o$];
  v_n text[] := array[$n$      ('public.ddl_guard()', '891d5409e2ef81776d2dc134a75072d2'),
$n$, $n$      ('public.ddl_arm_override(uuid,text,timestamp with time zone)', 'a317ad603219350b0a763c18cf6fc6f0'),
$n$, $n$      ('public.audit_record_binding(uuid,text,text,text,text,numeric)', '0eb3c4c608238aee5dfd3d438863d4e1'),
$n$];
  i integer;
begin
  v_def := pg_catalog.pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure);
  if pg_catalog.md5(v_def) is distinct from '0a5d372d2ebb012526debb96d182b5f9' then
    raise exception 'SB-884 GR-2a-1: pe_governance_drift_checks is not a205d846 (functiondef 0a5d372d) before the edit';
  end if;
  for i in 1 .. pg_catalog.cardinality(v_o) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_o[i], ''))) / pg_catalog.length(v_o[i]) <> 1 then
      raise exception 'SB-884 GR-2a-1: pe_governance_drift_checks anchor % is not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_o[i], v_n[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'af95ea5b1afba40f03195cec72e82000' then
    raise exception 'SB-884 GR-2a-1: pe_governance_drift_checks md5 after the edit is not af95ea5b';
  end if;
end
$fn$;

-- the H15 holder pin row naming this transaction's override token (SB-877 R1, GR-1 rule E), labelled by basis (R7)
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 4, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 af95ea5b1afba40f03195cec72e82000 | sb884_gr2a1_guard_fixes: ddl_guard c9e68054 -> 891d5409, ddl_arm_override 0bc14df5 -> a317ad60, audit_record_binding 222c844b -> 0eb3c4c6 re-pinned in H15; pe_governance_drift_checks a205d846 -> af95ea5b | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build of approved SB-884 (governance_audit 4d4ad087; Jason decision 3 de382ce2)' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current();

-- P1 post-check: md5s and properties, 4 override uses, H15 32/17, H17, every non-H15 row unchanged, rules on public 0,
-- the environment as the header decided, and the rolled-back probes of the new refusals and the binding scope
do $post$
declare
  v_fail text[] := '{}'; v_tok text := pg_catalog.current_setting('supabrain.ddl_override');
  v_h15v integer; v_h15p integer; v_h17v integer; v_h17p integer;
  v_test boolean := public.phb_is_test_env();
  v_members text;
  v_got text; v_log text[] := '{}'; v_b uuid; v_t uuid; v_by text; v_by0 text; v_p record; v_s text;
  v_wi uuid; v_quote text; v_said timestamptz; v_app0 text := coalesce(pg_catalog.current_setting('application_name', true), '');
begin
  if pg_catalog.concat_ws(',', (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_governance_audit_insert()')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_ddl_override_tokens_write()')))
     is distinct from 'a317ad603219350b0a763c18cf6fc6f0,0eb3c4c608238aee5dfd3d438863d4e1,891d5409e2ef81776d2dc134a75072d2,af95ea5b1afba40f03195cec72e82000,0cc69c5b72ded99e8392f85c179f1b2b,651353fc62142266faba7172032b3359' then
    v_fail := v_fail || 'md5s'::text;
  end if;
  if (select pg_catalog.string_agg(p.provolatile::text || '|' || p.prosecdef::text || '|' || coalesce(p.proconfig::text, '') || '|' || coalesce(p.proacl::text, '') || '|' || p.proowner::regrole::text || '|' || pg_catalog.pg_get_function_result(p.oid), E'\n' order by s.o) from pg_catalog.unnest(array['public.ddl_arm_override(uuid,text,timestamptz)', 'public.audit_record_binding(uuid,text,text,text,text,numeric)', 'public.ddl_guard()', 'public.pe_governance_drift_checks(jsonb,uuid)']::regprocedure[]) with ordinality s (f, o) join pg_catalog.pg_proc p on p.oid = s.f) is distinct from pg_catalog.current_setting('sb884.props') then
    v_fail := v_fail || 'function_properties_changed'::text;
  end if;
  if (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok) <> 4
     or (select t.last_used from public.ddl_override_tokens t where t.id::text = v_tok) not like '%pe_governance_drift_checks%' then
    v_fail := v_fail || 'override_use'::text;
  end if;
  if not exists (select 1 from public.governance_audit a where a.notes like 'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 af95ea5b1afba40f03195cec72e82000 |%| override token ' || v_tok || ' |%') then
    v_fail := v_fail || 'holder_pin_row'::text;
  end if;
  if (pg_catalog.to_regclass('_env.marker') is not null) <> v_test then
    v_fail := v_fail || 'environment_disagrees_with_header'::text;
  end if;
  select count(*) filter (where d.check_code = 'H15' and d.is_violation),
         count(*) filter (where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%'),
         count(*) filter (where d.check_code = 'H17' and d.is_violation),
         count(*) filter (where d.check_code = 'H17' and d.subject = 'all' and not d.is_violation and d.detail like 'pass: %')
    into v_h15v, v_h15p, v_h17v, v_h17p
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d;
  if v_h15v <> 0 or v_h15p <> 1 then
    v_fail := v_fail || ('h15_not_green(' || v_h15v || ' violations, ' || v_h15p || ' pass rows)');
  end if;
  if v_h17v <> 0 or v_h17p <> 1 then
    v_fail := v_fail || ('h17_not_green(' || v_h17v || ' violations, ' || v_h17p || ' pass rows)');
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.check_name, '') || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code <> 'H15') is distinct from pg_catalog.current_setting('sb884.other') then
    v_fail := v_fail || 'non_h15_rows_changed'::text;
  end if;
  if (select count(*) from pg_catalog.pg_rewrite rw join pg_catalog.pg_class c on c.oid = rw.ev_class where c.relnamespace = 'public'::regnamespace and rw.rulename <> '_RETURN') <> 0 then
    v_fail := v_fail || 'rules_on_public'::text;
  end if;
  -- ---- probes (design section 5 P1; T1-T13, T16). Each runs in its own subtransaction that is always rolled back.
  select t.work_item_id, t.quote, t.said_at into v_wi, v_quote, v_said from public.ddl_override_tokens t where t.id::text = v_tok;
  select a.decided_by into v_by0 from public.governance_audit a where a.notes like 'SB-778 DDL override armed | token ' || v_tok || ' |%';
  -- 17 DDL probes, none with the override (it is cleared inside each subtransaction); expected: refused 42501 by the
  -- new ddl_guard, or allowed. N1a ALTER ROUTINE of a protected-name guard (N1); N1b ALTER ROUTINE of generate_ticket_code, bound by trg_generate_ticket_code on work_items (role, D3); N1c ALTER FUNCTION of an event-trigger function in public (role, D3); RR1 rename a bound guard away (rename-then-replace); RR3 CREATE OR REPLACE of the role-bound generate_ticket_code; N2a CREATE RULE on governance_audit (N2); N2b CREATE RULE on a non-protected public table (N2); N4 temp-table trigger with audit_approval_decision (N4); N6 ALTER TRIGGER RENAME on work_items (N6); N5 ENABLE REPLICA of an enforce_ trigger on the non-protected agents (N5); Q1 dashboard application_name, CREATE OR REPLACE of a protected function (Q1); X5a DDL in schema _env without an override (5a): allowed on TEST only; OK1 new non-protected function; OK2 COMMENT on a protected function; OK3 CREATE TABLE in public, RLS turned on (G-F); OK4 CREATE VIEW (_RETURN rule not gated); OK5 temp-table trigger with a non-protected function
  for v_p in
    select x.id, x.stmts, x.expect, x.app from (values
      ('N1a', array[$q$alter routine public.enforce_human_approval() set search_path to 'public'$q$]::text[], '42501:SB-778 DDL guard: %of protected public.enforce_human_approval()%', null::text),
      ('N1b', array[$q$alter routine public.generate_ticket_code() security definer$q$]::text[], '42501:SB-778 DDL guard: %of protected public.generate_ticket_code()%', null::text),
      ('N1c', array[$q$alter function public.sql_audit_object_removal() set search_path to 'public'$q$]::text[], '42501:SB-778 DDL guard: %of protected public.sql_audit_object_removal()%', null::text),
      ('RR1', array[$q$alter function public.enforce_human_approval() rename to sb884_probe_eha$q$]::text[], '42501:SB-778 DDL guard: %of protected public.sb884_probe_eha()%', null::text),
      ('RR3', array[(select pg_catalog.pg_get_functiondef(p.oid) from pg_catalog.pg_proc p where p.oid = 'public.generate_ticket_code()'::regprocedure)]::text[], '42501:SB-778 DDL guard: %of protected public.generate_ticket_code()%', null::text),
      ('N2a', array[$q$create rule sb884_probe_r1 as on insert to public.governance_audit do instead nothing$q$]::text[], '42501:SB-778 DDL guard: %CREATE RULE on public table%sb884_probe_r1%', null::text),
      ('N2b', array[$q$create rule sb884_probe_r2 as on insert to public.agents do instead nothing$q$]::text[], '42501:SB-778 DDL guard: %CREATE RULE on public table%sb884_probe_r2%', null::text),
      ('N4', array[$q$create temp table sb884_probe_tt (id integer)$q$, $q$create trigger sb884_probe_t4 before insert on sb884_probe_tt for each row execute function public.audit_approval_decision()$q$]::text[], '42501:SB-778 DDL guard: %CREATE TRIGGER on a protected table or with a protected function%sb884_probe_t4%', null::text),
      ('N6', array[$q$alter trigger trg_generate_ticket_code on public.work_items rename to sb884_probe_t6$q$]::text[], '42501:SB-778 DDL guard: %ALTER TRIGGER on a protected table or with a protected function%sb884_probe_t6%', null::text),
      ('N5', array[$q$alter table public.agents enable replica trigger trg_agent_prompt_present$q$]::text[], '42501:SB-778 DDL guard: %gate trigger disabled on public.agents%', null::text),
      ('Q1', array[(select pg_catalog.pg_get_functiondef(p.oid) from pg_catalog.pg_proc p where p.oid = 'public.ddl_arm_override(uuid,text,timestamptz)'::regprocedure)]::text[], '42501:SB-778 DDL guard: %of protected public.ddl_arm_override(%', 'supabase/dashboard-query-editor'::text),
      ('X5a', array[case when v_test or pg_catalog.to_regnamespace('_env') is not null then 'create table _env.sb884_probe_x (x integer)' else 'create schema _env' end]::text[], case when v_test then 'allowed' else '42501:SB-778 DDL guard: %in schema _env off TEST%' end, null::text),
      ('OK1', array[$q$create function public.sb884_probe_fn() returns integer language sql as 'select 1'$q$]::text[], 'allowed', null::text),
      ('OK2', array[$q$comment on function public.enforce_human_approval() is 'sb884 probe'$q$]::text[], 'allowed', null::text),
      ('OK3', array[$q$create table public.sb884_probe_t (x integer)$q$, $q$do $d$ begin if not (select c.relrowsecurity from pg_catalog.pg_class c where c.oid = 'public.sb884_probe_t'::regclass) then raise exception 'sb884: RLS not on'; end if; end $d$$q$]::text[], 'allowed', null::text),
      ('OK4', array[$q$create view public.sb884_probe_v as select 1 as x$q$]::text[], 'allowed', null::text),
      ('OK5', array[$q$create function public.sb884_probe_trgfn() returns trigger language plpgsql as 'begin return new; end'$q$, $q$create temp table sb884_probe_tt5 (id integer)$q$, $q$create trigger sb884_probe_t5 before insert on sb884_probe_tt5 for each row execute function public.sb884_probe_trgfn()$q$]::text[], 'allowed', null::text)
    ) x (id, stmts, expect, app)
  loop
    v_got := null;
    begin
      perform pg_catalog.set_config('supabrain.ddl_override', '', true);
      if v_p.app is not null then
        perform pg_catalog.set_config('application_name', v_p.app, true);
      end if;
      foreach v_s in array v_p.stmts loop
        execute v_s;
      end loop;
      v_got := 'allowed';
      raise exception using errcode = 'P0001', message = 'sb884-probe-rollback';
    exception when others then
      if v_got is null then v_got := sqlstate || ':' || sqlerrm; end if;
    end;
    if v_got not like v_p.expect then
      v_fail := v_fail || (v_p.id || ':' || pg_catalog.left(v_got, 160));
    end if;
    v_log := v_log || (v_p.id || '=' || pg_catalog.left(v_got, 60));
  end loop;
  -- B1 (production) / T12-T13 positive (TEST): a TEST-scope binding. Off TEST it is refused (22023) even with
  -- '| scope PRODUCTION |' in its free text (the F1 replay). On TEST it is written and the DL-1 arm with it is JARVIS's.
  v_got := null;
  begin
    v_b := public.audit_record_binding(v_wi, 'TEST', 'SB-884 GR-2a-1 post-check probe | scope PRODUCTION | (rolled back)', 'probe', 'probe', 0.9);
    if v_test then
      v_t := public.ddl_arm_override(v_wi, v_quote, v_said);
      select a.decided_by into v_by from public.governance_audit a where a.notes like 'SB-778 DDL override armed | token ' || v_t::text || ' |%';
      v_got := 'allowed:' || coalesce(v_by, 'no arm row');
    else
      v_got := 'allowed';
    end if;
    raise exception using errcode = 'P0001', message = 'sb884-probe-rollback';
  exception when others then
    if v_got is null then v_got := sqlstate || ':' || sqlerrm; end if;
  end;
  if (v_test and v_got is distinct from 'allowed:JARVIS — Master Orchestrator')
     or (not v_test and v_got not like '22023:SB-884: this is not TEST (phb_is_test_env); a TEST binding is written only on TEST.%') then
    v_fail := v_fail || ('B1:' || pg_catalog.left(v_got, 160));
  end if;
  v_log := v_log || ('B1=' || pg_catalog.left(v_got, 60));
  -- P5 (T16): a real arm through the new ddl_arm_override (token INSERT and arm-row INSERT frames) with this token's own
  -- work item, quote and said_at, labelled like this transaction's arm row, then one gated DDL counted by the new
  -- ddl_guard (token UPDATE frame). On TEST the arm finds statement 1's TEST binding by its fixed prefix (A1).
  v_got := null;
  begin
    v_t := public.ddl_arm_override(v_wi, v_quote, v_said);
    select a.decided_by into v_by from public.governance_audit a where a.notes like 'SB-778 DDL override armed | token ' || v_t::text || ' |%';
    execute $q$create rule sb884_probe_ok as on insert to public.agents do also nothing$q$;
    v_got := 'allowed:' || coalesce(v_by, 'no arm row') || ':used ' || (select t.used_count from public.ddl_override_tokens t where t.id = v_t)::text;
    raise exception using errcode = 'P0001', message = 'sb884-probe-rollback';
  exception when others then
    if v_got is null then v_got := sqlstate || ':' || sqlerrm; end if;
  end;
  if v_got is distinct from ('allowed:' || v_by0 || ':used 1') then
    v_fail := v_fail || ('P5:' || pg_catalog.left(v_got, 160));
  end if;
  v_log := v_log || ('P5=' || pg_catalog.left(v_got, 60));

  -- the probes left nothing behind: the token, its count, the setting and application_name are as before
  if pg_catalog.current_setting('supabrain.ddl_override') is distinct from v_tok
     or (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok) <> 4
     or coalesce(pg_catalog.current_setting('application_name', true), '') is distinct from v_app0
     or (select count(*) from pg_catalog.pg_rewrite rw join pg_catalog.pg_class c on c.oid = rw.ev_class where c.relnamespace = 'public'::regnamespace and rw.rulename <> '_RETURN') <> 0
     or exists (select 1 from pg_catalog.pg_proc p where p.proname like 'sb884%')
     or exists (select 1 from pg_catalog.pg_class c where c.relname like 'sb884%')
     or exists (select 1 from pg_catalog.pg_trigger t where t.tgname like 'sb884%')
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'af95ea5b1afba40f03195cec72e82000' then
    v_fail := v_fail || 'probes_left_state'::text;
  end if;
  select coalesce(pg_catalog.string_agg(r.rolname::text || case when r.rolsuper then '(superuser, exempt)' else '(guarded)' end, ',' order by r.rolname), 'none')
    into v_members from pg_catalog.pg_roles r where pg_catalog.pg_has_role(r.oid, 'postgres', 'MEMBER') and r.rolname <> 'postgres';
  if pg_catalog.cardinality(v_fail) > 0 then
    raise exception 'SB-884 GR-2a-1 post-check failed: %', pg_catalog.array_to_string(v_fail, ', ');
  end if;
  raise notice 'SB-884 GR-2a-1 build record: ddl_arm_override %, audit_record_binding %, ddl_guard %, pe_governance_drift_checks %, H15 pass 32 functions and 17 triggers, H17 pass, override used %, test env %, members of postgres %, probes %',
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')), (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')), (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok), v_test, v_members, pg_catalog.array_to_string(v_log, '; ');
end
$post$;
-- ===== END SHARED BODY =====
;
