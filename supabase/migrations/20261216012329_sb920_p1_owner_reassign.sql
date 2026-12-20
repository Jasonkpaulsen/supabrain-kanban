-- ============================================================================
-- SB-920 migration_PROD.sql: sb920_p1_owner_reassign, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-15.
-- SB-920 P1 owner-reassign: RESTRICTIVE UPDATE policy members_update_owner_reassign on work_items + SECURITY DEFINER helper enforce_owner_reassign (J1-J3); EXECUTE to authenticated, service_role; +1 security_grant_baseline row.
-- Design: Jason 2026-12-15 16:47 ET (words 82744545); SCOPE.md 9263a3f7 / DESIGN.md da2695b7 2a; JARVIS J1-J3 (17:00 ET words 3dccc74a); spec in P1/work/build_p1.py docstring. Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb920_p1_owner_reassign with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-920', true);

-- ARM (basis arm; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words on SB-920 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('6113ed50-c6b3-4bce-b102-fa89cc39e6b5'::uuid,
  nullif($w$I approve SB-920 P1 owner-reassign on production from sprint_l3/security-followup/P1 (md5sums.txt 7b14c3c0, MANIFEST.txt cd24f1f9): migration_PROD.sql a653d621, after JARVIS mirrors TEST versions of record 20261215222555 (rollback rehearsal) and 20261215222914 (reapply, the version F1 binds to), adds the RESTRICTIVE UPDATE policy members_update_owner_reassign on work_items (997182e9) and the SECURITY DEFINER helper enforce_owner_reassign (definition 5389a20b, EXECUTE for authenticated and service_role only, 184291d9), and inserts its 1 security_grant_baseline row (authenticated EXECUTE, source security_followup_p1, 4f3b0889), so only a ticket's project owner can change its user_id, and only to the owner or a member of the project, or move it to another project, while editors keep every other edit; if it goes wrong, roll back with rollback_PROD.sql e9c84a82, which makes the policy inert (USING true, WITH CHECK true), revokes the helper's EXECUTE from authenticated and service_role and deletes that one security_followup_p1 security_grant_baseline row, with no DROP; this line is good for 72 hours.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-15T20:17:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text; v_wins integer[]; v_hours integer;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-920: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from '6113ed50-c6b3-4bce-b102-fa89cc39e6b5'::uuid then
    raise exception 'SB-920: migration_PROD.sql: the override is not armed on SB-920. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-920: migration_PROD.sql: SB-920 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-920', 'members_update_owner_reassign', 'enforce_owner_reassign', 'security_grant_baseline', 'security_followup_p1']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-920: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-920', 'members_update_owner_reassign', 'enforce_owner_reassign', 'security_grant_baseline', 'security_followup_p1'], ', ') using errcode = '22023';
  end if;
  -- ===== SB-911 APPLY WINDOW (package template v2) =====
  -- The apply window the quote names (fill.py WINDOW_RX, the same three patterns byte for byte), else 24 h. Two different
  -- windows, or one outside 1..72 h, refuse (never clipped). Then a stop Jason recorded on SB-920 after said_at refuses.
  select pg_catalog.array_agg(distinct m.a[1]::integer order by m.a[1]::integer) into v_wins
    from pg_catalog.unnest(array[
           '(?<![a-z0-9])(?:good|valid) for ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9])window of ([0-9]{1,3}) ?(?:h|hrs?|hours?)(?![a-z0-9])',
           '(?<![a-z0-9.])([0-9]{1,3})(?: |-)?(?:h|hr|hour) (?:apply )?window(?![a-z0-9])']) p (rx)
         cross join lateral pg_catalog.regexp_matches(pg_catalog.lower(v_quote), p.rx, 'g') m (a);
  if pg_catalog.cardinality(v_wins) > 1 then
    raise exception 'SB-920: migration_PROD.sql: the quote names more than one apply window (% h). Nothing was applied.', pg_catalog.array_to_string(v_wins, ' h, ') using errcode = '22023';
  end if;
  v_hours := coalesce(v_wins[1], 24);
  if v_hours < 1 or v_hours > 72 then
    raise exception 'SB-920: migration_PROD.sql: the quote names an apply window of % h; the most is 72 h (refused, not clipped). Nothing was applied.', v_hours using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - pg_catalog.make_interval(hours => v_hours) then
    raise exception 'SB-920: migration_PROD.sql: said_at % is not within the last % hours (the apply window) and at most 5 minutes ahead. Nothing was applied.', v_said, v_hours using errcode = '22023';
  end if;
  if exists (select 1 from public.governance_audit s
              where s.work_item_id = '6113ed50-c6b3-4bce-b102-fa89cc39e6b5'::uuid and s.decided_by = 'Jason Paulsen' and s.created_at > v_said
                and (s.decision in ('revoked', 'stop', 'stopped', 'un_approve', 'rejected', 'cancelled')
                     or s.notes ~* ('quote: *stop +' || 'SB-920' || '(?![0-9])'))) then
    raise exception 'SB-920: migration_PROD.sql: a stop by Jason on SB-920 is recorded after said_at %; the words no longer authorise an apply. Nothing was applied.', v_said using errcode = '42501';
  end if;
  -- ===== SB-911 END APPLY WINDOW =====
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = '6113ed50-c6b3-4bce-b102-fa89cc39e6b5'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-920: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-920: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-920: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-920: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '47b95dd11e90d8e515eda77d30f81f9e'
     and l.migration_name ~ '^sb920_p1_owner_reassign(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-920): no TEST migration with stored md5 47b95dd1 named like ^sb920_p1_owner_reassign(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb920_p1_owner_reassign_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-920): TEST was rolled back after % (%); re-apply on TEST (sb920_p1_owner_reassign_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-920): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb920_p1_owner_reassign (SB-920 P1, Jason 2026-12-15 16:47 ET; JARVIS J1-J3 17:00 ET): only the project owner can reassign work_items.user_id
-- or move a ticket to another project. A WITH CHECK cannot see the old row and permissive checks are OR-ed (users_update_own
-- would still let an editor take a ticket), so this is a RESTRICTIVE UPDATE policy calling a SECURITY DEFINER helper that reads
-- the stored row (DESIGN 2a.1). Binds authenticated only (incl. OAuth clients); service_role and postgres bypass RLS.
-- The apply accepts the absent state (first apply) or the inert state left by this package's rollback (reapply).
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad     text[] := '{}';
  v_pol     record;
  v_fn      record;
  v_has_pol boolean;
  v_has_fn  boolean;
  v_acl     text;
  v_nfn     bigint;
  v_fn_ok   boolean;
  v_pol_shape boolean;
  v_state   text;
  v_row     bigint;
  v_row_src bigint;
begin
  if (select c.system_identifier from pg_catalog.pg_control_system() c) not in (7606130613603586966::bigint, 7706653922824905954::bigint) then
    v_bad := v_bad || ('system identifier ' || (select c.system_identifier from pg_catalog.pg_control_system() c) || ' is neither production nor TEST')::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273' then
    v_bad := v_bad || 'ddl_guard is not 3faabe36'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'c94e429105502a2719266a6e37823acd' then
    v_bad := v_bad || 'pe_governance_drift_checks (G1 holder) is not c94e4291'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname)) from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) is distinct from '4656e68fcf0f06965a8cdab73fd4162f' or (select pg_catalog.count(*) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) <> 36 then
    v_bad := v_bad || ('work_items trigger set is not 36 / 4656e68f (' || (select pg_catalog.count(*) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) || ' / ' || coalesce(pg_catalog.left((select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname)) from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal), 8), 'none') || ')');
  end if;
  if (select pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_client_role_exposure(boolean)')) is distinct from 'db86574e0bfa156b661b2edbc972c42e' then
    v_bad := v_bad || 'public.audit_client_role_exposure(boolean) definition is not db86574e'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.member_role(uuid,uuid)')) is distinct from '060c1f53a174bd59e0bfc5c19e76cdba' then
    v_bad := v_bad || 'public.member_role(uuid,uuid) definition is not 060c1f53'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_project_member(uuid,uuid)')) is distinct from 'ed4d8dcda5bad15a134a5869ba75d15d' then
    v_bad := v_bad || 'public.is_project_member(uuid,uuid) definition is not ed4d8dcd'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_project_owner(uuid,uuid)')) is distinct from '1ff1931cc201ea09c09107398ea68def' then
    v_bad := v_bad || 'public.is_project_owner(uuid,uuid) definition is not 1ff1931c'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
        from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'members_update') is distinct from '0b16f3f9c4ae41849402a5697e2a2341' then
    v_bad := v_bad || 'work_items policy members_update is not 0b16f3f9'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
        from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'users_update_own') is distinct from '86932c153e4195fe98f75d79a8cc1ce5' then
    v_bad := v_bad || 'work_items policy users_update_own is not 86932c15'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
        from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'oauth_client_update') is distinct from '0c40b552a09909887bdde64ed92d8abd' then
    v_bad := v_bad || 'work_items policy oauth_client_update is not 0c40b552'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
        from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'service_role_full') is distinct from 'fe2e7aa3a94b94b876d7713f1517686d' then
    v_bad := v_bad || 'work_items policy service_role_full is not fe2e7aa3'::text;
  end if;
  -- state of the P1 objects: absent | inert | applied | other
  select pol.polpermissive, pol.polcmd::text as cmd,
         (select pg_catalog.array_agg(r.rolname::text order by r.rolname) from pg_catalog.pg_roles r where r.oid = any (pol.polroles)) as roles,
         pg_catalog.pg_get_expr(pol.polqual, pol.polrelid) as q, pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid) as c
    into v_pol from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'members_update_owner_reassign';
  v_has_pol := found;
  select p.prosecdef, p.provolatile::text as vol, p.proconfig, pg_catalog.pg_get_userbyid(p.proowner)::text as own,
         pg_catalog.md5(p.prosrc) as src, pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def
    into v_fn from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_owner_reassign(uuid,uuid,uuid)');
  v_has_fn := found;
  v_acl := (select pg_catalog.string_agg(case when a.grantee = 0 then 'PUBLIC' else pg_catalog.pg_get_userbyid(a.grantee)::text end || '=' || a.privilege_type, ',' order by (case when a.grantee = 0 then 'PUBLIC' else pg_catalog.pg_get_userbyid(a.grantee)::text end || '=' || a.privilege_type) collate "C") from pg_catalog.pg_proc p0, pg_catalog.aclexplode(coalesce(p0.proacl, pg_catalog.acldefault('f', p0.proowner))) a where p0.oid = pg_catalog.to_regprocedure('public.enforce_owner_reassign(uuid,uuid,uuid)'));
  v_nfn := (select pg_catalog.count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::pg_catalog.regnamespace and p.proname = 'enforce_owner_reassign');
  v_fn_ok := v_has_fn and v_fn.prosecdef and v_fn.vol = 'v' and v_fn.proconfig = array['search_path=""']::text[] and v_fn.own = 'postgres'
             and v_fn.src = '5de93ab23b704a07313ebd107aa5620b' and v_fn.def = '5389a20bacfbdaebbaeae486baf8b81f' and v_nfn = 1;
  v_pol_shape := v_has_pol and not v_pol.polpermissive and v_pol.cmd = 'w' and v_pol.roles = array['authenticated']::text[] and v_pol.q = 'true';
  v_state := case
    when not v_has_pol and not v_has_fn and v_nfn = 0 then 'absent'
    when v_pol_shape and v_pol.c = 'true' and v_fn_ok and v_acl = 'postgres=EXECUTE' then 'inert'
    when v_pol_shape and v_pol.c ~ '^(public\.)?enforce_owner_reassign\(id, user_id, project_id\)$' and v_fn_ok and v_acl = 'authenticated=EXECUTE,postgres=EXECUTE,service_role=EXECUTE' then 'applied'
    else 'other (policy ' || coalesce(v_has_pol::text, '?') || ' ' || coalesce(v_pol.polpermissive::text, '-') || '/' || coalesce(v_pol.cmd, '-') || '/'
         || coalesce(pg_catalog.array_to_string(v_pol.roles, ','), '-') || '/' || coalesce(v_pol.q, '-') || '/' || coalesce(v_pol.c, '-')
         || '; function ' || v_nfn || ' ' || coalesce(v_fn.def, '-') || ' ' || coalesce(v_fn.src, '-') || ' acl ' || coalesce(v_acl, '-') || ')'
  end;
  v_row := (select pg_catalog.count(*) from public.security_grant_baseline t where (t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_owner_reassign(p_id uuid, p_new_user_id uuid, p_new_project_id uuid)|authenticated|EXECUTE']::text[]));
  v_row_src := (select pg_catalog.count(*) from public.security_grant_baseline t where t.object_type = 'function' and t.object_name = 'enforce_owner_reassign(p_id uuid, p_new_user_id uuid, p_new_project_id uuid)'
                  and t.grantee = 'authenticated' and t.privilege = 'EXECUTE' and t.source = 'security_followup_p1');
  if not (v_state = 'absent' or v_state = 'inert') then
    v_bad := v_bad || ('P1 objects are not in the absent/inert state: ' || v_state);
  end if;
  if v_row <> 0 then
    v_bad := v_bad || ('security_grant_baseline already holds the P1 row (' || v_row || ')');
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-920 P1 owner-reassign preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sf1.state_pre', v_state, true);
  perform pg_catalog.set_config('sf1.npol_pre', (select pg_catalog.count(*) from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass)::text, true);
  perform pg_catalog.set_config('sf1.pol_other_pre', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(pol.polname || '|' || pol.polpermissive::text || '|' || pol.polcmd::text || '|' || pol.polroles::text || '|' || coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''), E'\n' order by pol.polname), '')) from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname <> 'members_update_owner_reassign'), true);
  perform pg_catalog.set_config('sf1.trg_pre', (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || '|' || t.tgenabled::text || '|' || pg_catalog.pg_get_triggerdef(t.oid), E'\n' order by t.tgname)) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal), true);
  perform pg_catalog.set_config('sf1.g1_other_pre', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.subject || '|' || d.is_violation::text || '|' || d.severity || '|' || d.detail, E'\n' order by d.subject, d.detail), '')) from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject <> 'all' and d.subject !~ '^(anon|authenticated) function enforce_owner_reassign\('), true);
  perform pg_catalog.set_config('sf1.exp_pre', (public.audit_client_role_exposure(false) - 'checked_at')::text, true);
  perform pg_catalog.set_config('sf1.base_other_pre', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(t::text, '|' order by t::text), '')) from public.security_grant_baseline t where not ((t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_owner_reassign(p_id uuid, p_new_user_id uuid, p_new_project_id uuid)|authenticated|EXECUTE']::text[]))), true);
  perform pg_catalog.set_config('sf1.base_n_pre', (select pg_catalog.count(*) from public.security_grant_baseline)::text, true);
end
$preflight$;

create or replace function public.enforce_owner_reassign(p_id uuid, p_new_user_id uuid, p_new_project_id uuid)
 returns boolean
 language sql
 volatile
 security definer
 set search_path = ''
as $fn$
  select coalesce((
    select case
             when w.user_id is not distinct from p_new_user_id
              and w.project_id is not distinct from p_new_project_id then true
             when not coalesce(pr.user_id = (select auth.uid())
                               or public.is_project_owner(w.project_id, (select auth.uid())), false) then false
             when w.user_id is distinct from p_new_user_id then
               coalesce(exists (select 1 from public.projects np
                                 where np.id = p_new_project_id and np.user_id = p_new_user_id)
                        or public.is_project_member(p_new_project_id, p_new_user_id), false)
             else true
           end
      from public.work_items w
      left join public.projects pr on pr.id = w.project_id
     where w.id = p_id
       and (w.user_id = (select auth.uid())
            or pr.user_id = (select auth.uid())
            or public.is_project_member(w.project_id, (select auth.uid())))
  ), false)
$fn$;

revoke all on function public.enforce_owner_reassign(uuid, uuid, uuid) from public, anon;
grant execute on function public.enforce_owner_reassign(uuid, uuid, uuid) to authenticated, service_role;

do $policy$
begin
  if exists (select 1 from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'members_update_owner_reassign') then
    -- reapply after the inert rollback: the policy is already RESTRICTIVE / UPDATE / authenticated (asserted by the preflight)
    alter policy members_update_owner_reassign on public.work_items using (true) with check (public.enforce_owner_reassign(id, user_id, project_id));
  else
    create policy members_update_owner_reassign on public.work_items as restrictive for update to authenticated
      using (true) with check (public.enforce_owner_reassign(id, user_id, project_id));
  end if;
end
$policy$;

-- SB-918 rule, applied in spirit: the grant above lands in the baseline in the same package (G1 and the exposure audit unchanged).
insert into public.security_grant_baseline (object_type, object_name, grantee, privilege, first_seen, source)
values ('function', 'enforce_owner_reassign(p_id uuid, p_new_user_id uuid, p_new_project_id uuid)', 'authenticated', 'EXECUTE', current_date, 'security_followup_p1');

do $postcheck$
declare
  v_bad     text[] := '{}';
  v_pol     record;
  v_fn      record;
  v_has_pol boolean;
  v_has_fn  boolean;
  v_acl     text;
  v_nfn     bigint;
  v_fn_ok   boolean;
  v_pol_shape boolean;
  v_state   text;
  v_row     bigint;
  v_row_src bigint;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273' then
    v_bad := v_bad || 'ddl_guard is not 3faabe36'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from 'c94e429105502a2719266a6e37823acd' then
    v_bad := v_bad || 'pe_governance_drift_checks (G1 holder) is not c94e4291'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname)) from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) is distinct from '4656e68fcf0f06965a8cdab73fd4162f' or (select pg_catalog.count(*) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) <> 36 then
    v_bad := v_bad || ('work_items trigger set is not 36 / 4656e68f (' || (select pg_catalog.count(*) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) || ' / ' || coalesce(pg_catalog.left((select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname)) from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal), 8), 'none') || ')');
  end if;
  if (select pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_client_role_exposure(boolean)')) is distinct from 'db86574e0bfa156b661b2edbc972c42e' then
    v_bad := v_bad || 'public.audit_client_role_exposure(boolean) definition is not db86574e'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.member_role(uuid,uuid)')) is distinct from '060c1f53a174bd59e0bfc5c19e76cdba' then
    v_bad := v_bad || 'public.member_role(uuid,uuid) definition is not 060c1f53'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_project_member(uuid,uuid)')) is distinct from 'ed4d8dcda5bad15a134a5869ba75d15d' then
    v_bad := v_bad || 'public.is_project_member(uuid,uuid) definition is not ed4d8dcd'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.is_project_owner(uuid,uuid)')) is distinct from '1ff1931cc201ea09c09107398ea68def' then
    v_bad := v_bad || 'public.is_project_owner(uuid,uuid) definition is not 1ff1931c'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
        from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'members_update') is distinct from '0b16f3f9c4ae41849402a5697e2a2341' then
    v_bad := v_bad || 'work_items policy members_update is not 0b16f3f9'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
        from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'users_update_own') is distinct from '86932c153e4195fe98f75d79a8cc1ce5' then
    v_bad := v_bad || 'work_items policy users_update_own is not 86932c15'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
        from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'oauth_client_update') is distinct from '0c40b552a09909887bdde64ed92d8abd' then
    v_bad := v_bad || 'work_items policy oauth_client_update is not 0c40b552'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
        from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'service_role_full') is distinct from 'fe2e7aa3a94b94b876d7713f1517686d' then
    v_bad := v_bad || 'work_items policy service_role_full is not fe2e7aa3'::text;
  end if;
  -- state of the P1 objects: absent | inert | applied | other
  select pol.polpermissive, pol.polcmd::text as cmd,
         (select pg_catalog.array_agg(r.rolname::text order by r.rolname) from pg_catalog.pg_roles r where r.oid = any (pol.polroles)) as roles,
         pg_catalog.pg_get_expr(pol.polqual, pol.polrelid) as q, pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid) as c
    into v_pol from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = 'members_update_owner_reassign';
  v_has_pol := found;
  select p.prosecdef, p.provolatile::text as vol, p.proconfig, pg_catalog.pg_get_userbyid(p.proowner)::text as own,
         pg_catalog.md5(p.prosrc) as src, pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def
    into v_fn from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.enforce_owner_reassign(uuid,uuid,uuid)');
  v_has_fn := found;
  v_acl := (select pg_catalog.string_agg(case when a.grantee = 0 then 'PUBLIC' else pg_catalog.pg_get_userbyid(a.grantee)::text end || '=' || a.privilege_type, ',' order by (case when a.grantee = 0 then 'PUBLIC' else pg_catalog.pg_get_userbyid(a.grantee)::text end || '=' || a.privilege_type) collate "C") from pg_catalog.pg_proc p0, pg_catalog.aclexplode(coalesce(p0.proacl, pg_catalog.acldefault('f', p0.proowner))) a where p0.oid = pg_catalog.to_regprocedure('public.enforce_owner_reassign(uuid,uuid,uuid)'));
  v_nfn := (select pg_catalog.count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::pg_catalog.regnamespace and p.proname = 'enforce_owner_reassign');
  v_fn_ok := v_has_fn and v_fn.prosecdef and v_fn.vol = 'v' and v_fn.proconfig = array['search_path=""']::text[] and v_fn.own = 'postgres'
             and v_fn.src = '5de93ab23b704a07313ebd107aa5620b' and v_fn.def = '5389a20bacfbdaebbaeae486baf8b81f' and v_nfn = 1;
  v_pol_shape := v_has_pol and not v_pol.polpermissive and v_pol.cmd = 'w' and v_pol.roles = array['authenticated']::text[] and v_pol.q = 'true';
  v_state := case
    when not v_has_pol and not v_has_fn and v_nfn = 0 then 'absent'
    when v_pol_shape and v_pol.c = 'true' and v_fn_ok and v_acl = 'postgres=EXECUTE' then 'inert'
    when v_pol_shape and v_pol.c ~ '^(public\.)?enforce_owner_reassign\(id, user_id, project_id\)$' and v_fn_ok and v_acl = 'authenticated=EXECUTE,postgres=EXECUTE,service_role=EXECUTE' then 'applied'
    else 'other (policy ' || coalesce(v_has_pol::text, '?') || ' ' || coalesce(v_pol.polpermissive::text, '-') || '/' || coalesce(v_pol.cmd, '-') || '/'
         || coalesce(pg_catalog.array_to_string(v_pol.roles, ','), '-') || '/' || coalesce(v_pol.q, '-') || '/' || coalesce(v_pol.c, '-')
         || '; function ' || v_nfn || ' ' || coalesce(v_fn.def, '-') || ' ' || coalesce(v_fn.src, '-') || ' acl ' || coalesce(v_acl, '-') || ')'
  end;
  v_row := (select pg_catalog.count(*) from public.security_grant_baseline t where (t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_owner_reassign(p_id uuid, p_new_user_id uuid, p_new_project_id uuid)|authenticated|EXECUTE']::text[]));
  v_row_src := (select pg_catalog.count(*) from public.security_grant_baseline t where t.object_type = 'function' and t.object_name = 'enforce_owner_reassign(p_id uuid, p_new_user_id uuid, p_new_project_id uuid)'
                  and t.grantee = 'authenticated' and t.privilege = 'EXECUTE' and t.source = 'security_followup_p1');
  if v_state is distinct from 'applied' then
    v_bad := v_bad || ('P1 objects are not applied: ' || v_state);
  end if;
  if pg_catalog.has_function_privilege('anon', pg_catalog.to_regprocedure('public.enforce_owner_reassign(uuid,uuid,uuid)'), 'EXECUTE') then
    v_bad := v_bad || 'anon can EXECUTE enforce_owner_reassign'::text;
  end if;
  if (select pg_catalog.count(*) from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass) <> pg_catalog.current_setting('sf1.npol_pre')::bigint + (case when pg_catalog.current_setting('sf1.state_pre') = 'absent' then 1 else 0 end) then
    v_bad := v_bad || 'work_items policy count is not as expected'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(pol.polname || '|' || pol.polpermissive::text || '|' || pol.polcmd::text || '|' || pol.polroles::text || '|' || coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''), E'\n' order by pol.polname), '')) from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname <> 'members_update_owner_reassign') is distinct from pg_catalog.current_setting('sf1.pol_other_pre') then
    v_bad := v_bad || 'another work_items policy changed'::text;
  end if;
  if (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || '|' || t.tgenabled::text || '|' || pg_catalog.pg_get_triggerdef(t.oid), E'\n' order by t.tgname)) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) is distinct from pg_catalog.current_setting('sf1.trg_pre') then
    v_bad := v_bad || 'a work_items trigger definition or enabled state changed'::text;
  end if;
  if v_row <> 1 or v_row_src <> 1 then
    v_bad := v_bad || ('security_grant_baseline P1 row count is ' || v_row || ', expected 1');
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(t::text, '|' order by t::text), '')) from public.security_grant_baseline t where not ((t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_owner_reassign(p_id uuid, p_new_user_id uuid, p_new_project_id uuid)|authenticated|EXECUTE']::text[]))) is distinct from pg_catalog.current_setting('sf1.base_other_pre') then
    v_bad := v_bad || 'security_grant_baseline rows other than the P1 row changed'::text;
  end if;
  if (select pg_catalog.count(*) from public.security_grant_baseline) <> pg_catalog.current_setting('sf1.base_n_pre')::bigint + (1) then
    v_bad := v_bad || ('security_grant_baseline row count is ' || (select pg_catalog.count(*) from public.security_grant_baseline) || ', expected pre (1)');
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.subject || '|' || d.is_violation::text || '|' || d.severity || '|' || d.detail, E'\n' order by d.subject, d.detail), '')) from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject <> 'all' and d.subject !~ '^(anon|authenticated) function enforce_owner_reassign\(') is distinct from pg_catalog.current_setting('sf1.g1_other_pre') then
    v_bad := v_bad || 'G1 rows other than enforce_owner_reassign changed'::text;
  end if;
  if (select pg_catalog.count(*) from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject ~ '^(anon|authenticated) function enforce_owner_reassign\(') <> 0 then
    v_bad := v_bad || ('G1 reports enforce_owner_reassign (' || (select pg_catalog.count(*) from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject ~ '^(anon|authenticated) function enforce_owner_reassign\(') || ' rows)');
  end if;
  if (public.audit_client_role_exposure(false) - 'checked_at') is distinct from pg_catalog.current_setting('sf1.exp_pre')::jsonb then
    v_bad := v_bad || ('audit_client_role_exposure changed: ' || pg_catalog.left((public.audit_client_role_exposure(false) - 'checked_at')::text, 300));
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-920 P1 owner-reassign post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-920 P1 owner-reassign record: restrictive policy members_update_owner_reassign + helper enforce_owner_reassign (J1-J3), 1 baseline row; state %, helper definition %, acl %, exposure findings %', v_state, pg_catalog.left(v_fn.def, 8), v_acl,
    (public.audit_client_role_exposure(false) - 'checked_at') ->> 'finding_count';
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-920 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-920';
  c_wi       constant uuid := '6113ed50-c6b3-4bce-b102-fa89cc39e6b5';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(policy:public\.work_items\.members_update_owner_reassign|(function|function_attr|acl:function):public\.enforce_owner_reassign\(p_id uuid, p_new_user_id uuid, p_new_project_id uuid\))$';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'a653d621add2046af89d2cbf0531bbd0';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/security-followup/P1', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
