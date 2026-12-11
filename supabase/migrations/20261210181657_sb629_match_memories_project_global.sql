-- ============================================================================
-- SB-629 migration_PROD.sql: sb629_match_memories_project_global, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-10.
-- public.match_memories 5e2a72dd -> c0365e3d: p_project recall = the project's memories plus global ones (one anchor edit).
-- Design: Architect package comment 7b91d93d (ac569bec, 2026-11-19) on SB-629; B15 words/jason-2026-12-10-1019-prompt4v2.txt line 28. Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb629_match_memories_project_global with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-629', true);

-- WORDS (basis words, as SB-889): Jason's own words recorded with public.audit_record_jason_decision on SB-629, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$Yes to the SB-629 recall change, and I approve its production apply: migration_PROD.sql md5 6db6e1bb, match_memories 5e2a72dd to c0365e3d so project recall also returns global memories; if it goes wrong, roll back with rollback_PROD.sql md5 527daff6.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-10T12:17:00-05:00'::timestamptz;
  v_id    uuid;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-629: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-629', '5e2a72dd', 'c0365e3d']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-629: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-629', '5e2a72dd', 'c0365e3d'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said < pg_catalog.now() - interval '24 hours' or v_said > pg_catalog.now() + interval '5 minutes' then
    raise exception 'SB-629: migration_PROD.sql: said_at % must be within the last 24 hours and at most 5 minutes ahead. Nothing was applied.', v_said using errcode = '22023';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-629: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('03490505-988e-4a8f-8e0c-b1d088c8f680'::uuid, 1, 'engineering_execution', 'approved', v_quote, v_said,
                                             'SB-629 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-629 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-629: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-629: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-629: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '23701c289523c0367500ece9959db12b'
     and l.migration_name ~ '^sb629_match_memories_project_global(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-629): no TEST migration with stored md5 23701c28 named like ^sb629_match_memories_project_global(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb629_match_memories_project_global_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-629): TEST was rolled back after % (%); re-apply on TEST (sb629_match_memories_project_global_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-629): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb629_match_memories_project_global (SB-629). public.match_memories 5e2a72dd -> c0365e3d: recall for a project returns that
-- project's memories plus the global ones (m.scope = 'global'), as SB-581 did for p_agent. Callers that want only the project's rows
-- pass p_scope => '{project}'. Re-created from pg_get_functiondef with one anchor replaced (as SB-844 C1): LANGUAGE sql, STABLE,
-- SECURITY INVOKER, search_path '', owner and ACL unchanged.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
  v_sp  text;
begin
  v_sp := pg_catalog.current_setting('search_path');
  perform pg_catalog.set_config('search_path', '"$user", public, extensions', true);
  if session_user::text <> 'postgres' then
    raise exception 'SB-629 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)')) is distinct from 'c44d13aa38a948b58f2af45caa68e18e' or pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)'))) is distinct from '5e2a72dd9de0771111adce679fabfe17' then
    v_bad := v_bad || ('public.match_memories is ' || coalesce(pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)'))), 'absent') || ' (prosrc ' || coalesce((select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)')), 'absent') || '), expected 5e2a72dd9de0771111adce679fabfe17 (c44d13aa38a948b58f2af45caa68e18e)');
  end if;
  perform pg_catalog.set_config('pkg629.attr_before', (select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner), x.proacl::text) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)')), true);
  perform pg_catalog.set_config('search_path', v_sp, true);
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-629 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$preflight$;

do $fnedit$
declare
  c_find constant text := $f$    AND (p_project IS NULL OR m.project_id = p_project)
    -- SB-581:$f$;
  c_repl constant text := $r$    -- SB-629: recall for a project is that project's memories plus the global ones (as SB-581 did for p_agent).
    AND (p_project IS NULL OR m.project_id = p_project OR m.scope = 'global')
    -- SB-581:$r$;
  v_sp   text;
  v_def  text;
begin
  v_sp := pg_catalog.current_setting('search_path');
  perform pg_catalog.set_config('search_path', '"$user", public, extensions', true);
  v_def := pg_catalog.pg_get_functiondef('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, c_find, ''))) / pg_catalog.length(c_find) <> 1
     or pg_catalog.strpos(v_def, c_repl) <> 0 then
    raise exception 'SB-629: the match_memories anchor is not found exactly once (or the replacement is already there). Nothing was applied.';
  end if;
  execute pg_catalog.replace(v_def, c_find, c_repl);
  perform pg_catalog.set_config('search_path', v_sp, true);
end
$fnedit$;

do $postcheck$
declare
  v_bad text[] := '{}';
  v_sp  text;
begin
  v_sp := pg_catalog.current_setting('search_path');
  perform pg_catalog.set_config('search_path', '"$user", public, extensions', true);
  if (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)')) is distinct from 'dd050da325dced6a736142acf8b1910c' or pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)'))) is distinct from 'c0365e3df0df31565840e335940cfe8d' then
    v_bad := v_bad || ('public.match_memories is ' || coalesce(pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)'))), 'absent') || ' (prosrc ' || coalesce((select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)')), 'absent') || '), expected c0365e3df0df31565840e335940cfe8d (dd050da325dced6a736142acf8b1910c)');
  end if;
  if (select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner), x.proacl::text) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)')) is distinct from pg_catalog.current_setting('pkg629.attr_before', true) then
    v_bad := v_bad || ('attributes/owner/ACL ' || coalesce((select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner), x.proacl::text) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)')), 'null') || ' differ from before (' || pg_catalog.current_setting('pkg629.attr_before', true) || ')');
  end if;
  raise notice 'SB-629 build record: public.match_memories % (prosrc %), %', pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)'))), (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)')), (select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner), x.proacl::text) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.match_memories(extensions.vector,integer,uuid,uuid,text[],text[],text)'));
  perform pg_catalog.set_config('search_path', v_sp, true);
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-629 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-629 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-629';
  c_wi       constant uuid := '03490505-988e-4a8f-8e0c-b1d088c8f680';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl):.*public\.match_memories\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := '6db6e1bbfb089a10f74fe27d2c71920a';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-629/b15', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
