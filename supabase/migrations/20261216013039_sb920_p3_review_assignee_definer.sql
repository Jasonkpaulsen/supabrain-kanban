-- ============================================================================
-- SB-920 migration_PROD.sql: sb920_p3_review_assignee_definer, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-15.
-- SB-920 P3 review-assignee-definer: enforce_review_assignee() SECURITY DEFINER with search_path pg_catalog, public, pg_temp (body unchanged); REVOKE EXECUTE FROM PUBLIC, anon, authenticated; its 2 production security_grant_baseline rows deleted (TEST 0).
-- Design: Jason 2026-12-15 16:47 ET (words 82744545); SCOPE.md 9263a3f7 / DESIGN.md da2695b7 2d (X5); spec in P3/work/build_p3.py docstring. Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb920_p3_review_assignee_definer with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-920', true);

-- ARM (basis arm; template v2, SB-911: apply window of up to 72 h named in the quote, stop revokes): Jason's own words on SB-920 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('6113ed50-c6b3-4bce-b102-fa89cc39e6b5'::uuid,
  nullif($w$I approve SB-920 P3 review-assignee-definer on production from sprint_l3/security-followup/P3 (md5sums.txt 7ed1ebe7, MANIFEST.txt 768054a5): migration_PROD.sql dc079949, after JARVIS mirrors TEST versions 20261215224752, 20261215225010 and 20261215225157, makes enforce_review_assignee SECURITY DEFINER with search_path pg_catalog, public, pg_temp (73c8bb01 to b1a6c62c, body unchanged), revokes its PUBLIC, anon and authenticated EXECUTE (1c08b4a3 to 04379312) and deletes its 2 security_grant_baseline rows (anon and authenticated EXECUTE, first_seen 2026-09-20, source sb488_seed), so an editor's move to review routes to an eligible reviewer instead of failing SB-327; if it goes wrong, roll back with rollback_PROD.sql c21506c2, which restores SECURITY INVOKER, search_path public, that EXECUTE and the 2 sb488_seed rows, before any P2 or P1 rollback; this line is good for 72 hours.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-15T20:23:00-05:00'::timestamptz);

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
  if exists (select 1 from pg_catalog.unnest(array['SB-920', 'enforce_review_assignee', 'security_grant_baseline', 'sb488_seed']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-920: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-920', 'enforce_review_assignee', 'security_grant_baseline', 'sb488_seed'], ', ') using errcode = '22023';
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
     and l.stored_md5 = '8079c978f78702ad72a9fa9a1f066894'
     and l.migration_name ~ '^sb920_p3_review_assignee_definer(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-920): no TEST migration with stored md5 8079c978 named like ^sb920_p3_review_assignee_definer(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb920_p3_review_assignee_definer_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-920): TEST was rolled back after % (%); re-apply on TEST (sb920_p3_review_assignee_definer_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-920): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb920_p3_review_assignee_definer (SB-920 P3, Jason 2026-12-15 16:47 ET): enforce_review_assignee() runs as SECURITY DEFINER (owner postgres) with
-- search_path pg_catalog, public, pg_temp, so an editor's move to review resolves reviewers from agents / agent_projects with owner rights
-- (today it fails SB-327 under the editor's own-rows RLS). No body change (prosrc a5fb1e33). EXECUTE is revoked from PUBLIC, anon
-- and authenticated (a trigger fires without it), so the exposure audit gains no anon-executable DEFINER function, and its 2
-- production baseline rows are deleted in the same package (G1 unchanged).
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
  v_f   record;
  r     record;
  v_s   jsonb;
  v_p   jsonb;
begin
  if (select c.system_identifier from pg_catalog.pg_control_system() c) not in (7606130613603586966::bigint, 7706653922824905954::bigint) then
    v_bad := v_bad || ('system identifier ' || (select c.system_identifier from pg_catalog.pg_control_system() c) || ' is neither production nor TEST')::text;
  end if;
  for r in select * from (values
      ('public.ddl_guard()', 'src', '3faabe369fca665c18ffb9b4d0050273'),
      ('public.pe_governance_drift_checks(jsonb,uuid)', 'src', 'c94e429105502a2719266a6e37823acd'),
      ('public.audit_client_role_exposure(boolean)', 'def', 'db86574e0bfa156b661b2edbc972c42e'),
      ('public.member_role(uuid,uuid)', 'def', '060c1f53a174bd59e0bfc5c19e76cdba'),
      ('public.is_project_member(uuid,uuid)', 'def', 'ed4d8dcda5bad15a134a5869ba75d15d'),
      ('public.is_project_owner(uuid,uuid)', 'def', '1ff1931cc201ea09c09107398ea68def')) v (sig, kind, m) loop
    if (select case when r.kind = 'src' then pg_catalog.md5(p.prosrc) else pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) end
          from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(r.sig)) is distinct from r.m then
      v_bad := v_bad || (r.sig || ' ' || r.kind || ' is not ' || pg_catalog.left(r.m, 8));
    end if;
  end loop;
  for r in select * from (values ('members_update', '0b16f3f9c4ae41849402a5697e2a2341'), ('users_update_own', '86932c153e4195fe98f75d79a8cc1ce5'), ('oauth_client_update', '0c40b552a09909887bdde64ed92d8abd'), ('service_role_full', 'fe2e7aa3a94b94b876d7713f1517686d')) v (pol, m) loop
    if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
          from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = r.pol) is distinct from r.m then
      v_bad := v_bad || ('work_items policy ' || r.pol || ' is not ' || pg_catalog.left(r.m, 8));
    end if;
  end loop;
  if (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname)) from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) is distinct from '4656e68fcf0f06965a8cdab73fd4162f' or (select pg_catalog.count(*) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) <> 36 then
    v_bad := v_bad || 'work_items trigger set is not 36 / 4656e68f'::text;
  end if;
  for r in select * from (values
      ('public.enforce_review_assignee()', 'a5fb1e334472a558a3877c4213e1aa72', '73c8bb01394cd8fb73d7094d3d1983cb', false, 'search_path=public', 'PUBLIC=EXECUTE,anon=EXECUTE,authenticated=EXECUTE,postgres=EXECUTE,service_role=EXECUTE')) v (sig, src, def, secdef, cfg, acl) loop
    select pg_catalog.md5(p.prosrc) as src, pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def, p.prosecdef, p.proconfig,
           pg_catalog.pg_get_userbyid(p.proowner)::text as own, (select pg_catalog.string_agg(case when a.grantee = 0 then 'PUBLIC' else pg_catalog.pg_get_userbyid(a.grantee)::text end || '=' || a.privilege_type, ',' order by (case when a.grantee = 0 then 'PUBLIC' else pg_catalog.pg_get_userbyid(a.grantee)::text end || '=' || a.privilege_type) collate "C") from pg_catalog.aclexplode(coalesce(p.proacl, pg_catalog.acldefault('f', p.proowner))) a) as acl
      into v_f from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(r.sig);
    if not found or v_f.src is distinct from r.src or v_f.def is distinct from r.def or v_f.prosecdef is distinct from r.secdef
       or v_f.proconfig is distinct from array[r.cfg]::text[] or v_f.own is distinct from 'postgres' or (r.acl is not null and v_f.acl is distinct from r.acl) then
      v_bad := v_bad || (r.sig || ' is not the before state (' || coalesce(pg_catalog.left(v_f.src, 8), 'absent') || ' / ' || coalesce(pg_catalog.left(v_f.def, 8), '-') || ' / '
                         || coalesce(v_f.prosecdef::text, '-') || ' / ' || coalesce(pg_catalog.array_to_string(v_f.proconfig, ';'), '-') || ' / ' || coalesce(v_f.acl, '-')
                         || '; expected ' || pg_catalog.left(r.src, 8) || ' / ' || pg_catalog.left(r.def, 8) || ' / ' || r.secdef || ' / ' || r.cfg || ' / ' || coalesce(r.acl, 'unchanged') || ')');
    end if;
  end loop;
  for r in select * from (values ('trg_review_assignee', 'public.enforce_review_assignee()')) v (trg, sig) loop
    if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and t.tgname = r.trg
                    and t.tgfoid = pg_catalog.to_regprocedure(r.sig) and t.tgenabled = 'O') then
      v_bad := v_bad || ('trigger ' || r.trg || ' on work_items is not present and enabled for ' || r.sig);
    end if;
  end loop;
  v_s := pg_catalog.jsonb_build_object('trg', (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || '|' || t.tgenabled::text || '|' || pg_catalog.pg_get_triggerdef(t.oid), E'\n' order by t.tgname)) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal), 'g1o', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.subject || '|' || d.is_violation::text || '|' || d.severity || '|' || d.detail, E'\n' order by d.subject, d.detail), '')) from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject <> 'all' and d.subject !~ '^(anon|authenticated) function enforce_review_assignee\(\)$'), 'g1n', (select pg_catalog.count(*) from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject ~ '^(anon|authenticated) function enforce_review_assignee\(\)$'),
    'anon', (select coalesce(pg_catalog.jsonb_agg(x order by x), '[]'::jsonb) from pg_catalog.jsonb_array_elements_text(((public.audit_client_role_exposure(false) - 'checked_at') -> 'anon_executable_security_definer')) x), 'ngo', (select coalesce(pg_catalog.jsonb_agg(g order by g::text), '[]'::jsonb) from pg_catalog.jsonb_array_elements((public.audit_client_role_exposure(false) - 'checked_at') -> 'new_client_grants') g where not ((g ->> 'object') ~ '^function enforce_review_assignee\(\)$')), 'ngn', (select pg_catalog.count(*) from pg_catalog.jsonb_array_elements((public.audit_client_role_exposure(false) - 'checked_at') -> 'new_client_grants') g where (g ->> 'object') ~ '^function enforce_review_assignee\(\)$'), 'rls', (public.audit_client_role_exposure(false) - 'checked_at') -> 'rls_disabled_tables',
    'fc', (public.audit_client_role_exposure(false) - 'checked_at') -> 'finding_count', 'bo', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(t::text, '|' order by t::text), '')) from public.security_grant_baseline t where not ((t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_review_assignee()|anon|EXECUTE', 'function|enforce_review_assignee()|authenticated|EXECUTE']::text[]))), 'bn', (select pg_catalog.count(*) from public.security_grant_baseline), 'bours', (select pg_catalog.count(*) from public.security_grant_baseline t where (t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_review_assignee()|anon|EXECUTE', 'function|enforce_review_assignee()|authenticated|EXECUTE']::text[])),
    'bbad', (select pg_catalog.count(*) from public.security_grant_baseline t where (t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_review_assignee()|anon|EXECUTE', 'function|enforce_review_assignee()|authenticated|EXECUTE']::text[])
             and (t.first_seen is distinct from date '2026-09-20' or t.source is distinct from 'sb488_seed')), 'prod', ((select c.system_identifier from pg_catalog.pg_control_system() c) = 7606130613603586966::bigint));
  if (v_s ->> 'bours')::bigint <> (case when ((select c.system_identifier from pg_catalog.pg_control_system() c) = 7606130613603586966::bigint) then 2 else 0 end) or (v_s ->> 'bbad')::bigint <> 0 then
    v_bad := v_bad || ('security_grant_baseline holds ' || (v_s ->> 'bours') || ' of the 2 enforce_review_assignee rows (expected production 2, TEST 0), ' || (v_s ->> 'bbad') || ' not 2026-09-20 / sb488_seed');
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-920 P3 review-assignee-definer preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sf3.pre', v_s::text, true);
end
$preflight$;

revoke execute on function public.enforce_review_assignee() from public, anon, authenticated;
alter function public.enforce_review_assignee() security definer set search_path = pg_catalog, public, pg_temp;

-- the 2 production rows of the revoked EXECUTE (TEST has none); named statement, see the package README
delete from public.security_grant_baseline
 where object_type = 'function' and object_name = 'enforce_review_assignee()'
   and grantee in ('anon', 'authenticated') and privilege = 'EXECUTE'
   and first_seen = date '2026-09-20' and source = 'sb488_seed';

do $postcheck$
declare
  v_bad text[] := '{}';
  v_f   record;
  r     record;
  v_s   jsonb;
  v_p   jsonb;
begin
  for r in select * from (values
      ('public.ddl_guard()', 'src', '3faabe369fca665c18ffb9b4d0050273'),
      ('public.pe_governance_drift_checks(jsonb,uuid)', 'src', 'c94e429105502a2719266a6e37823acd'),
      ('public.audit_client_role_exposure(boolean)', 'def', 'db86574e0bfa156b661b2edbc972c42e'),
      ('public.member_role(uuid,uuid)', 'def', '060c1f53a174bd59e0bfc5c19e76cdba'),
      ('public.is_project_member(uuid,uuid)', 'def', 'ed4d8dcda5bad15a134a5869ba75d15d'),
      ('public.is_project_owner(uuid,uuid)', 'def', '1ff1931cc201ea09c09107398ea68def')) v (sig, kind, m) loop
    if (select case when r.kind = 'src' then pg_catalog.md5(p.prosrc) else pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) end
          from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(r.sig)) is distinct from r.m then
      v_bad := v_bad || (r.sig || ' ' || r.kind || ' is not ' || pg_catalog.left(r.m, 8));
    end if;
  end loop;
  for r in select * from (values ('members_update', '0b16f3f9c4ae41849402a5697e2a2341'), ('users_update_own', '86932c153e4195fe98f75d79a8cc1ce5'), ('oauth_client_update', '0c40b552a09909887bdde64ed92d8abd'), ('service_role_full', 'fe2e7aa3a94b94b876d7713f1517686d')) v (pol, m) loop
    if (select pg_catalog.md5(coalesce(pg_catalog.pg_get_expr(pol.polqual, pol.polrelid), '') || '|' || coalesce(pg_catalog.pg_get_expr(pol.polwithcheck, pol.polrelid), ''))
          from pg_catalog.pg_policy pol where pol.polrelid = 'public.work_items'::pg_catalog.regclass and pol.polname = r.pol) is distinct from r.m then
      v_bad := v_bad || ('work_items policy ' || r.pol || ' is not ' || pg_catalog.left(r.m, 8));
    end if;
  end loop;
  if (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || ':' || pg_catalog.md5(p.prosrc), ',' order by t.tgname)) from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) is distinct from '4656e68fcf0f06965a8cdab73fd4162f' or (select pg_catalog.count(*) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal) <> 36 then
    v_bad := v_bad || 'work_items trigger set is not 36 / 4656e68f'::text;
  end if;
  for r in select * from (values
      ('public.enforce_review_assignee()', 'a5fb1e334472a558a3877c4213e1aa72', 'b1a6c62c02bdbd5a18182f6c56ff393a', true, 'search_path=pg_catalog, public, pg_temp', 'postgres=EXECUTE,service_role=EXECUTE')) v (sig, src, def, secdef, cfg, acl) loop
    select pg_catalog.md5(p.prosrc) as src, pg_catalog.md5(pg_catalog.pg_get_functiondef(p.oid)) as def, p.prosecdef, p.proconfig,
           pg_catalog.pg_get_userbyid(p.proowner)::text as own, (select pg_catalog.string_agg(case when a.grantee = 0 then 'PUBLIC' else pg_catalog.pg_get_userbyid(a.grantee)::text end || '=' || a.privilege_type, ',' order by (case when a.grantee = 0 then 'PUBLIC' else pg_catalog.pg_get_userbyid(a.grantee)::text end || '=' || a.privilege_type) collate "C") from pg_catalog.aclexplode(coalesce(p.proacl, pg_catalog.acldefault('f', p.proowner))) a) as acl
      into v_f from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(r.sig);
    if not found or v_f.src is distinct from r.src or v_f.def is distinct from r.def or v_f.prosecdef is distinct from r.secdef
       or v_f.proconfig is distinct from array[r.cfg]::text[] or v_f.own is distinct from 'postgres' or (r.acl is not null and v_f.acl is distinct from r.acl) then
      v_bad := v_bad || (r.sig || ' is not the after state (' || coalesce(pg_catalog.left(v_f.src, 8), 'absent') || ' / ' || coalesce(pg_catalog.left(v_f.def, 8), '-') || ' / '
                         || coalesce(v_f.prosecdef::text, '-') || ' / ' || coalesce(pg_catalog.array_to_string(v_f.proconfig, ';'), '-') || ' / ' || coalesce(v_f.acl, '-')
                         || '; expected ' || pg_catalog.left(r.src, 8) || ' / ' || pg_catalog.left(r.def, 8) || ' / ' || r.secdef || ' / ' || r.cfg || ' / ' || coalesce(r.acl, 'unchanged') || ')');
    end if;
  end loop;
  for r in select * from (values ('trg_review_assignee', 'public.enforce_review_assignee()')) v (trg, sig) loop
    if not exists (select 1 from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and t.tgname = r.trg
                    and t.tgfoid = pg_catalog.to_regprocedure(r.sig) and t.tgenabled = 'O') then
      v_bad := v_bad || ('trigger ' || r.trg || ' on work_items is not present and enabled for ' || r.sig);
    end if;
  end loop;
  v_s := pg_catalog.jsonb_build_object('trg', (select pg_catalog.md5(pg_catalog.string_agg(t.tgname || '|' || t.tgenabled::text || '|' || pg_catalog.pg_get_triggerdef(t.oid), E'\n' order by t.tgname)) from pg_catalog.pg_trigger t where t.tgrelid = 'public.work_items'::pg_catalog.regclass and not t.tgisinternal), 'g1o', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.subject || '|' || d.is_violation::text || '|' || d.severity || '|' || d.detail, E'\n' order by d.subject, d.detail), '')) from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject <> 'all' and d.subject !~ '^(anon|authenticated) function enforce_review_assignee\(\)$'), 'g1n', (select pg_catalog.count(*) from public.pe_governance_drift_checks() d where d.check_code = 'G1' and d.subject ~ '^(anon|authenticated) function enforce_review_assignee\(\)$'),
    'anon', (select coalesce(pg_catalog.jsonb_agg(x order by x), '[]'::jsonb) from pg_catalog.jsonb_array_elements_text(((public.audit_client_role_exposure(false) - 'checked_at') -> 'anon_executable_security_definer')) x), 'ngo', (select coalesce(pg_catalog.jsonb_agg(g order by g::text), '[]'::jsonb) from pg_catalog.jsonb_array_elements((public.audit_client_role_exposure(false) - 'checked_at') -> 'new_client_grants') g where not ((g ->> 'object') ~ '^function enforce_review_assignee\(\)$')), 'ngn', (select pg_catalog.count(*) from pg_catalog.jsonb_array_elements((public.audit_client_role_exposure(false) - 'checked_at') -> 'new_client_grants') g where (g ->> 'object') ~ '^function enforce_review_assignee\(\)$'), 'rls', (public.audit_client_role_exposure(false) - 'checked_at') -> 'rls_disabled_tables',
    'fc', (public.audit_client_role_exposure(false) - 'checked_at') -> 'finding_count', 'bo', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(t::text, '|' order by t::text), '')) from public.security_grant_baseline t where not ((t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_review_assignee()|anon|EXECUTE', 'function|enforce_review_assignee()|authenticated|EXECUTE']::text[]))), 'bn', (select pg_catalog.count(*) from public.security_grant_baseline), 'bours', (select pg_catalog.count(*) from public.security_grant_baseline t where (t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_review_assignee()|anon|EXECUTE', 'function|enforce_review_assignee()|authenticated|EXECUTE']::text[])),
    'bbad', (select pg_catalog.count(*) from public.security_grant_baseline t where (t.object_type || '|' || t.object_name || '|' || t.grantee || '|' || t.privilege) = any (array['function|enforce_review_assignee()|anon|EXECUTE', 'function|enforce_review_assignee()|authenticated|EXECUTE']::text[])
             and (t.first_seen is distinct from date '2026-09-20' or t.source is distinct from 'sb488_seed')), 'prod', ((select c.system_identifier from pg_catalog.pg_control_system() c) = 7606130613603586966::bigint));
  v_p := pg_catalog.current_setting('sf3.pre')::jsonb;
  if v_s -> 'trg' is distinct from v_p -> 'trg' then
    v_bad := v_bad || 'a work_items trigger definition or enabled state changed'::text;
  end if;
  if (v_s ->> 'bours')::bigint <> 0 or v_s -> 'bo' is distinct from v_p -> 'bo' or (v_s ->> 'bn')::bigint <> (v_p ->> 'bn')::bigint - (case when ((select c.system_identifier from pg_catalog.pg_control_system() c) = 7606130613603586966::bigint) then 2 else 0 end) then
    v_bad := v_bad || ('security_grant_baseline: enforce_review_assignee rows ' || (v_s ->> 'bours') || ', count ' || (v_s ->> 'bn') || ' (pre ' || (v_p ->> 'bn') || '), other rows changed: ' || (v_s -> 'bo' is distinct from v_p -> 'bo'));
  end if;
  if v_s -> 'g1o' is distinct from v_p -> 'g1o' then
    v_bad := v_bad || 'G1 rows other than enforce_review_assignee changed'::text;
  end if;
  if (v_s ->> 'g1n')::bigint <> 0 or (v_s ->> 'ngn')::bigint <> 0 then
    v_bad := v_bad || ('G1 or the exposure audit still reports enforce_review_assignee (' || (v_s ->> 'g1n') || ' / ' || (v_s ->> 'ngn') || ')');
  end if;
  if v_s -> 'anon' is distinct from v_p -> 'anon' then
    v_bad := v_bad || ('exposure audit anon-executable DEFINER set changed: ' || (v_s -> 'anon')::text);
  end if;
  if v_s -> 'ngo' is distinct from v_p -> 'ngo' or v_s -> 'rls' is distinct from v_p -> 'rls' then
    v_bad := v_bad || 'exposure audit new_client_grants (other than enforce_review_assignee) or rls_disabled_tables changed'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-920 P3 review-assignee-definer post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-920 P3 review-assignee-definer record: enforce_review_assignee SECURITY DEFINER, search_path pg_catalog, public, pg_temp, EXECUTE postgres/service_role only, its baseline rows deleted; exposure findings % (pre %), anon DEFINER %, G1 rows % (pre %)',
    v_s ->> 'fc', v_p ->> 'fc', (v_s -> 'anon')::text, v_s ->> 'g1n', v_p ->> 'g1n';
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
  c_objre    constant text := '^(function_attr:public\.enforce_review_assignee\(\)|acl:function:public\.enforce_review_assignee\(\))$';
  c_objempty constant boolean := false;
  c_unfilled constant text := 'dc07994900c329d2e7486b0082595513';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/security-followup/P3', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
