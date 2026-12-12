-- ============================================================================
-- SB-637 migration_PROD.sql: sb637_articles_approval_guard, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED.
-- Builder: Supabase Platform Engineer (cf702c67), 2026-12-08 (v1.1 rebuild, QA D1). Design: ../spec.md 9381c874 (v1.1) (section 9.2). L2 schema_change_minor, approved
-- (governance_audit ca4dc266). Nothing ddl_guard-protected: production runs on JARVIS's L2 DL-1 binding (fill <<BINDING_ID>> with fill.py;
-- the only placeholder); no override, no Jason sentence naming an md5.
-- Order: env gate (system identifier 7606130613603586966, guard stack) -> DL-1 binding gate (notes name 41a7dd18 and a7d924e1) ->
-- SB-868 pre-apply (TEST migration stored_md5 3e127e28) -> shared body -> post-apply: annotate_PROD.sql (v_kind apply).
-- As ONE migration named sb637_articles_approval_guard with apply_migration, attended (never cloud:), outside the standing windows.
-- From the SHARED BODY marker on, this file is migration_body.sql 41a7dd18 byte for byte (= migration_TEST.sql).
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-637', true);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-637: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-637: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '0eb3c4c608238aee5dfd3d438863d4e1'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-637: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / audit_record_binding 0eb3c4c6 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
  end if;
end
$envgate$;

-- DL-1 BINDING GATE (spec 9.2 step 2; SB-637 is L2 schema_change_minor and touches no ddl_guard-protected object, so no override is armed).
-- Fill <<BINDING_ID>> (fill.py) with the id of JARVIS's own governance_audit row written by public.audit_record_binding('6c1b3b44-1a4c-41cf-898d-4e7392fbb527',
-- 'PRODUCTION', ...) after QA TEST GO, within the hour before this apply, whose notes name 41a7dd18 (migration_body.sql, the shared body) and a7d924e1 (articles_approval_guard md5(prosrc)).
-- The notes should also name this file's unfilled md5 (README); the file cannot check its own md5 (self-referential, as SB-875/SB-848).
-- Unfilled or wrong, this gate refuses and nothing is applied.
do $bindgate$
declare
  c_binding constant text := '33fb57d8-eef6-48fd-ae5a-e1d2b3cbb76c';
  v_b record;
begin
  if c_binding like '%<<%' then
    raise exception 'SB-637: migration_PROD.sql unfilled: <<BINDING_ID>> must be JARVIS''s DL-1 BINDING row on SB-637 (scope PRODUCTION). Nothing was applied.';
  end if;
  select g.id, g.work_item_id, g.decided_by, g.decision, g.notes, g.created_at into v_b
    from public.governance_audit g where g.id::text = c_binding;
  if not found then
    raise exception 'SB-637: migration_PROD.sql: binding % not found in governance_audit. Nothing was applied.', c_binding;
  end if;
  if v_b.work_item_id is distinct from '6c1b3b44-1a4c-41cf-898d-4e7392fbb527'::uuid or v_b.decided_by is distinct from 'JARVIS — Master Orchestrator'
       or v_b.decision is distinct from 'approved'
       or v_b.notes not like 'DL-1 BINDING (JARVIS decision) | scope PRODUCTION |%' or v_b.notes not like '%| via audit_record_binding'
       or pg_catalog.strpos(v_b.notes, '41a7dd18') = 0
       or pg_catalog.strpos(v_b.notes, 'a7d924e1') = 0 then
    raise exception 'SB-637: migration_PROD.sql: binding % is not a JARVIS DL-1 BINDING row (scope PRODUCTION, via audit_record_binding) on SB-637 naming 41a7dd18, a7d924e1. Nothing was applied.', c_binding;
  end if;
  if v_b.created_at < pg_catalog.now() - interval '1 hour' or v_b.created_at > pg_catalog.now() then
    raise exception 'SB-637: migration_PROD.sql: binding % was written at %, not within the last hour. Nothing was applied.', c_binding, v_b.created_at;
  end if;
  raise notice 'SB-637: migration_PROD.sql: DL-1 binding %', c_binding;
end
$bindgate$;

-- SB-868 pre-apply (as SB-889 / SB-848): the newest persisted TEST migration on the production copy of the TEST ledger with
-- stored_md5 3e127e286d004eb49207888af8c64080 (migration_TEST.sql) named like ^sb637_articles_approval_guard(_reapply[0-9]*)?$, not followed by a newer
-- TEST ^sb637_articles_approval_guard_rollback; then public.audit_env_preapply_assert before any DDL.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '3e127e286d004eb49207888af8c64080'
     and l.migration_name ~ '^sb637_articles_approval_guard(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-637): no TEST migration with stored md5 3e127e28 named like ^sb637_articles_approval_guard(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb637_articles_approval_guard_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-637): TEST was rolled back after % (%); re-apply on TEST (sb637_articles_approval_guard_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-637): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SB-637 SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb637_articles_approval_guard (SB-637, L2 schema_change_minor; Jason 2026-12-08 09:54 ET "Proceed as recommended begin
-- execution", words/jason-2026-12-08-0954.txt 11b16f4b, governance_audit ca4dc266; design: System Architect review 23b9cb31,
-- SPEC v1.1 sprint_l3/SB-637-641/spec.md; v1.1 = QA D1 fix, agent moves limited by from-state). Adds the Article Studio
-- editorial gate on public.articles:
--   public.articles_approval_guard()  trigger function, SECURITY INVOKER, search_path ''
--   articles_approval_guard           BEFORE INSERT OR UPDATE ON public.articles FOR EACH ROW
-- No row of public.articles is written. No DROP. Neither name matches ddl_guard's c_protected_fn, and the trigger name has
-- no enforce_/audit_/trg_ prefix, so ddl_guard does not protect them (spec section 5): no override is armed.
-- Re-appliable over itself and over its own rollback (the pass-through body).
set local lock_timeout = '5s';
set local statement_timeout = '120s';

do $pre$
declare
  v_fn   oid := pg_catalog.to_regprocedure('public.articles_approval_guard()');
  v_md5  text;
  v_src  text;
  v_re   text;
  v_tg   record;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-637 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if pg_catalog.to_regclass('public.articles') is null then
    raise exception 'SB-637 preflight: public.articles not found';
  end if;
  if (select pg_catalog.md5(pg_catalog.string_agg(c.column_name || ':' || c.data_type || coalesce(c.column_default, '') || c.is_nullable, ','
                                                  order by c.ordinal_position))
        from information_schema.columns c where c.table_schema = 'public' and c.table_name = 'articles')
     is distinct from '8a5661e91080cf727ef503a09308795b' then
    raise exception 'SB-637 preflight: public.articles columns differ from the designed shape (8a5661e9); stop and re-check the spec';
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.articles_touch()'))
     is distinct from '68e731c70251e4a67c0d8f58012972a5' then
    raise exception 'SB-637 preflight: public.articles_touch() is not 68e731c7';
  end if;
  if exists (select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'articles_approval_guard' and p.oid is distinct from v_fn) then
    raise exception 'SB-637 preflight: another public.articles_approval_guard overload exists';
  end if;
  select pg_catalog.md5(p.prosrc) into v_md5 from pg_catalog.pg_proc p where p.oid = v_fn;
  if not (v_fn is null or v_md5 in ('a7d924e19eedc962078e34d6826c081b', 'b90dc5edff1f8abc47ab5aea40ee86dd', '0789751a8ab68085eee3d153aeee21cd')) then
    raise exception 'SB-637 preflight: public.articles_approval_guard() exists with md5 % (expected absent, a7d924e1 on a re-apply, the SPEC v1 gate b90dc5ed (TEST), or the rollback pass-through 0789751a)', v_md5;
  end if;
  for v_tg in select t.tgname, t.tgfoid from pg_catalog.pg_trigger t
               where t.tgrelid = 'public.articles'::regclass and not t.tgisinternal and t.tgname = 'articles_approval_guard' loop
    if v_tg.tgfoid is distinct from v_fn then
      raise exception 'SB-637 preflight: trigger articles_approval_guard exists on public.articles with another function';
    end if;
  end loop;
  -- ddl_guard: the names this migration creates must stay outside its protected-function pattern (spec section 5)
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()');
  v_re := pg_catalog.substring(v_src, 'c_protected_fn\s+constant\s+text\s*:=\s*''([^'']+)''');
  if v_re is null or 'articles_approval_guard' ~ v_re or 'articles_approval_guard' ~ '^(enforce_|audit_|trg_)' then
    raise exception 'SB-637 preflight: ddl_guard protected-function pattern not found or now covers articles_approval_guard (found %); the package assumes no override, stop', coalesce(v_re, 'none');
  end if;
  perform pg_catalog.set_config('sb637.rows_before',
    (select coalesce(pg_catalog.md5(pg_catalog.string_agg(pg_catalog.md5(a::text), '' order by a.id)), 'empty') from public.articles a), true);
end
$pre$;

create or replace function public.articles_approval_guard()
 returns trigger
 language plpgsql
 security invoker
 set search_path = ''
as $fn$
-- SB-637 (L2 schema_change_minor; Jason 2026-12-08 09:54 ET, governance_audit ca4dc266): the Article Studio editorial gate.
-- Spec: sprint_l3/SB-637-641/spec.md. BEFORE INSERT OR UPDATE ON public.articles FOR EACH ROW.
-- Owner: the row owner's own authenticated session (current_user authenticated, auth.uid() = user_id before and after,
-- no OAuth client). Every other writer (postgres, service_role, any other role) is an agent.
-- 1. approved_by and approved_at are written here only. Moving an article to scheduled (Jason's Approve & schedule) stamps
--    them from the JWT email and now(); published and trashed keep them; draft, in_review, needs_revision and approved clear
--    them. An agent that changes them is refused; values sent by the owner's client are replaced by the server's.
-- 2. Only the owner moves an article to approved, scheduled or published, or changes scheduled_for. Agents insert drafts and
--    move articles to in_review or needs_revision only, and only from draft, approved, needs_revision, in_review or
--    scheduled: an agent never moves a published or trashed article (SPEC v1.1, QA D1). scheduled requires text and a
--    time, from in_review or approved; published requires scheduled.
-- 3. Text: a change on a scheduled article returns it to in_review (approval and time cleared, one history entry); the text
--    of a published article cannot change; a text change cannot ride on the write that schedules or publishes.
-- 4. An update that changes none of status, body_md, approved_by, approved_at, scheduled_for passes untouched, so rows
--    written before this trigger (published history rows included) stay as they are.
declare
  v_uid   uuid := auth.uid();
  v_owner boolean;
  v_body  boolean;
  v_email text;
begin
  v_owner := current_user::text = 'authenticated'
             and v_uid is not null
             and v_uid = new.user_id
             and (tg_op = 'INSERT' or v_uid = old.user_id)
             and public.oauth_client_id() is null;

  if tg_op = 'INSERT' then
    if new.approved_by is not null or new.approved_at is not null or new.scheduled_for is not null then
      raise exception 'SB-637: a new article cannot carry approved_by, approved_at or scheduled_for; Approve & schedule in Article Studio sets them'
        using errcode = '42501';
    end if;
    if new.status in ('approved', 'scheduled', 'published') then
      raise exception 'SB-637: a new article cannot start as %; it starts as a draft and goes through review', new.status
        using errcode = '42501';
    end if;
    if not v_owner and new.status <> 'draft' then
      raise exception 'SB-637: an agent may insert drafts only (status %)', new.status
        using errcode = '42501';
    end if;
    return new;
  end if;

  v_body := new.body_md is distinct from old.body_md;

  if new.status = old.status and not v_body
     and new.approved_by is not distinct from old.approved_by
     and new.approved_at is not distinct from old.approved_at
     and new.scheduled_for is not distinct from old.scheduled_for then
    return new;
  end if;

  if not v_owner then
    if new.approved_by is distinct from old.approved_by or new.approved_at is distinct from old.approved_at
       or new.scheduled_for is distinct from old.scheduled_for then
      raise exception 'SB-637: only Jason''s own session in Article Studio may change approved_by, approved_at or scheduled_for'
        using errcode = '42501';
    end if;
  else
    new.approved_by := old.approved_by;
    new.approved_at := old.approved_at;
  end if;

  if v_body and old.status = 'published' then
    raise exception 'SB-637: the text of a published article cannot change'
      using errcode = '42501';
  end if;
  if v_body and new.status <> old.status and new.status in ('scheduled', 'published') then
    raise exception 'SB-637: a text change cannot be approved in the same write; save the text, then Approve & schedule'
      using errcode = '42501';
  end if;
  if v_body and old.status = 'scheduled' and new.status = 'scheduled' then
    new.status := 'in_review';
    new.feedback_history := coalesce(new.feedback_history, '[]'::jsonb)
      || pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
           'at', pg_catalog.now(), 'action', 'returned to review',
           'note', 'Text changed after approval: approval and publish time cleared (SB-637)', 'by', 'server'));
  end if;

  if new.status <> old.status then
    if not v_owner and new.status not in ('in_review', 'needs_revision') then
      raise exception 'SB-637: only Jason''s own session in Article Studio may move an article to %; agents move articles to in_review or needs_revision only', new.status
        using errcode = '42501';
    end if;
    if not v_owner and old.status not in ('draft', 'approved', 'needs_revision', 'in_review', 'scheduled') then
      raise exception 'SB-637: an agent cannot move a % article to %; agents move articles only from draft, approved, needs_revision, in_review or scheduled (published and trashed articles are Jason''s)', old.status, new.status
        using errcode = '42501';
    end if;
    if new.status = 'scheduled' then
      if old.status not in ('in_review', 'approved') then
        raise exception 'SB-637: Approve & schedule works on an article in review (this one is %)', old.status
          using errcode = '42501';
      end if;
      if new.body_md is null or new.body_md !~ '\S' then
        raise exception 'SB-637: an article without text cannot be approved'
          using errcode = '42501';
      end if;
      v_email := nullif(pg_catalog.btrim(coalesce(nullif(pg_catalog.current_setting('request.jwt.claims', true), ''), '{}')::jsonb ->> 'email'), '');
      new.approved_by := coalesce(v_email, v_uid::text);
      new.approved_at := pg_catalog.now();
    elsif new.status = 'published' then
      if old.status <> 'scheduled' then
        raise exception 'SB-637: only a scheduled (approved) article can be marked published (this one is %)', old.status
          using errcode = '42501';
      end if;
    elsif new.status <> 'trashed' then
      new.approved_by := null;
      new.approved_at := null;
      new.scheduled_for := null;
    end if;
  elsif new.scheduled_for is distinct from old.scheduled_for and new.scheduled_for is not null and new.status <> 'scheduled' then
    raise exception 'SB-637: scheduled_for is set only by Approve & schedule (this article is %)', new.status
      using errcode = '42501';
  end if;

  if new.status = 'scheduled' and new.scheduled_for is null then
    raise exception 'SB-637: a scheduled article needs a publish time (scheduled_for)'
      using errcode = '42501';
  end if;
  return new;
end
$fn$;

revoke all on function public.articles_approval_guard() from public, anon, authenticated, service_role;
comment on function public.articles_approval_guard() is
  'SB-637 Article Studio editorial gate (L2, Jason 2026-12-08, governance_audit ca4dc266). Trigger articles_approval_guard on public.articles. Spec sprint_l3/SB-637-641/spec.md v1.1.';

create or replace trigger articles_approval_guard
  before insert or update on public.articles
  for each row execute function public.articles_approval_guard();

do $post$
declare
  v_fn oid := pg_catalog.to_regprocedure('public.articles_approval_guard()');
  v_p  record;
  v_t  record;
  v_rows text;
begin
  select pg_catalog.md5(p.prosrc) as m, p.prosecdef, p.proconfig, p.proacl::text as acl into v_p
    from pg_catalog.pg_proc p where p.oid = v_fn;
  if v_p.m is distinct from 'a7d924e19eedc962078e34d6826c081b' or v_p.prosecdef or v_p.proconfig is distinct from array['search_path=""'] then
    raise exception 'SB-637 post-check: articles_approval_guard is md5 % secdef % config % (expected a7d924e1, invoker, search_path "")', v_p.m, v_p.prosecdef, v_p.proconfig;
  end if;
  if exists (select 1 from pg_catalog.aclexplode((select p.proacl from pg_catalog.pg_proc p where p.oid = v_fn)) x
              where x.privilege_type = 'EXECUTE' and (x.grantee = 0 or x.grantee::regrole::text in ('anon', 'authenticated', 'service_role'))) then
    raise exception 'SB-637 post-check: articles_approval_guard is executable by public, anon, authenticated or service_role (acl %)', v_p.acl;
  end if;
  select t.tgfoid, t.tgtype, t.tgenabled into v_t
    from pg_catalog.pg_trigger t where t.tgrelid = 'public.articles'::regclass and t.tgname = 'articles_approval_guard' and not t.tgisinternal;
  if v_t.tgfoid is distinct from v_fn or v_t.tgtype is distinct from 23::smallint or v_t.tgenabled is distinct from 'O' then
    raise exception 'SB-637 post-check: trigger articles_approval_guard is not BEFORE INSERT OR UPDATE FOR EACH ROW, enabled, on articles_approval_guard() (tgtype %, enabled %)', v_t.tgtype, v_t.tgenabled;
  end if;
  select coalesce(pg_catalog.md5(pg_catalog.string_agg(pg_catalog.md5(a::text), '' order by a.id)), 'empty') into v_rows from public.articles a;
  if v_rows is distinct from pg_catalog.current_setting('sb637.rows_before', true) then
    raise exception 'SB-637 post-check: public.articles rows changed during the migration';
  end if;
  raise notice 'SB-637 ok: articles_approval_guard a7d924e1, trigger BEFORE INSERT OR UPDATE, rows untouched (%)', v_rows;
end
$post$;
-- ===== END SB-637 SHARED BODY =====
;
