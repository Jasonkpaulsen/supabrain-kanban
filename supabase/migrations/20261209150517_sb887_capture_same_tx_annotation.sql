-- ============================================================================
-- SB-887 migration_PROD.sql: sb887_capture_same_tx_annotation, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-09.
-- Same-transaction ledger annotation: public.audit_env_migration_capture() 57dfc6c5 -> 955949e6 (SB-887, L2 process_change, approved by Jason; governance_audit c0100eaa).
-- Design: sprint_l3/SB-887-888/spec.md c09f842b (System Architect). Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb887_capture_same_tx_annotation with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-887', true);

-- ARM (basis arm): Jason's own words on SB-887 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('f9cd11d4-5845-4bc6-81f1-b5c204aa62cf'::uuid,
  nullif($w$1. I approve the SB-887 production apply: migration_PROD.sql md5 6be9e6ba, audit_env_migration_capture 57dfc6c5 to 955949e6, and the pe-daily task prompt 43fb2a00 to 465dd949 with its schedule unchanged; if a capture or annotation goes wrong, roll back with rollback_PROD.sql md5 da2bb13d.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-09T10:02:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-887: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from 'f9cd11d4-5845-4bc6-81f1-b5c204aa62cf'::uuid then
    raise exception 'SB-887: migration_PROD.sql: the override is not armed on SB-887. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-887: migration_PROD.sql: SB-887 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-887', '57dfc6c5', '955949e6']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-887: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-887', '57dfc6c5', '955949e6'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-887: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = 'f9cd11d4-5845-4bc6-81f1-b5c204aa62cf'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-887: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-887: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-887: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-887: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = 'a5470fd6eba04208d00b0aff4f91e8f5'
     and l.migration_name ~ '^sb887_capture_same_tx_annotation(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-887): no TEST migration with stored md5 a5470fd6 named like ^sb887_capture_same_tx_annotation(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb887_capture_same_tx_annotation_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-887): TEST was rolled back after % (%); re-apply on TEST (sb887_capture_same_tx_annotation_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-887): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb887_capture_same_tx_annotation (SB-887, spec c09f842b, design capture_edits.sql 7b1cbac6 C1-C4). public.audit_env_migration_capture()
-- 57dfc6c5 -> 955949e6: after the capture row it writes the annotation that the applying file's F2 block put in the
-- transaction-local setting sb887.annotation, in the same transaction, and clears the setting (used once). A bad or failed
-- annotation is a WARNING: the capture row stays and the migration is never blocked (SB-868 rule). Trigger binding,
-- SECURITY DEFINER, search_path '', owner and ACL unchanged. Guarded (^audit_): armed above.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
  r     record;
  v_fn  oid := pg_catalog.to_regprocedure('public.audit_env_migration_capture()');
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-887 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = v_fn) is distinct from '57dfc6c51392b531734dcdbe2fc67cbd' then
    v_bad := v_bad || ('public.audit_env_migration_capture() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = v_fn), 'absent') || ', expected 57dfc6c51392b531734dcdbe2fc67cbd');
  end if;
  for r in select b.sig, b.m, (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(b.sig)) as live
             from (values
      ('public.audit_env_change_append(jsonb)', '685895ea17686785055d43c6fcd2c187'),
      ('public.audit_env_ledger_checks(integer)', '2a8be244021f0efa9ce9623823f17571'),
      ('public.ddl_guard()', '891d5409e2ef81776d2dc134a75072d2')
                  ) b (sig, m) loop
    if r.live is distinct from r.m then
      v_bad := v_bad || (r.sig || ' is ' || coalesce(r.live, 'absent') || ', expected ' || r.m);
    end if;
  end loop;
  if not exists (select 1 from pg_catalog.pg_trigger t
                  where t.tgname = 'audit_env_migration_capture' and t.tgrelid = 'supabase_migrations.schema_migrations'::regclass
                    and t.tgfoid = v_fn and t.tgtype = 5 and t.tgenabled = 'O' and not t.tgisinternal) then
    v_bad := v_bad || 'trigger audit_env_migration_capture on supabase_migrations.schema_migrations is not bound to the function with tgtype 5, enabled O'::text;
  end if;
  if not exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d
                  where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass:%')
     or exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) then
    v_bad := v_bad || 'H15 is not pass'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-887 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('pkg887.acl_before', (select p.proacl::text from pg_catalog.pg_proc p where p.oid = v_fn), true);
end
$preflight$;

create or replace function public.audit_env_migration_capture()
 returns trigger
 language plpgsql
 security definer
 set search_path to ''
as $function$
declare
  v_env      text;
  v_pre      jsonb;
  v_class    text;
  v_cp       uuid;
  v_expected jsonb;
  v_mism     integer;
  v_post     text;
  v_mirrors  text[] := '{}';
  v_cap      uuid;
  v_ann      jsonb;
  v_txt      text;
  v_bad      text;
begin
  begin
    v_env := public.audit_env_current();
    v_pre := nullif(coalesce(pg_catalog.current_setting('sb868.preapply', true), ''), '')::jsonb;
    if v_env = 'test' then
      v_class := 'pending';
    elsif v_pre is null then
      v_class := 'drift';
    elsif v_pre->>'code' = 'BOOTSTRAP' then
      v_class := 'pending';
    elsif v_pre->>'code' = 'PROD_ONLY' then
      v_class := 'intentional_prod_only';
    else
      v_cp := (v_pre->>'counterpart_id')::uuid;
      select coalesce(pg_catalog.array_agg(x), '{}') into v_mirrors from pg_catalog.jsonb_array_elements_text(v_pre->'test_versions') x;
      select coalesce(pg_catalog.jsonb_agg(ob), '[]'::jsonb) into v_expected
        from public.env_change_ledger l cross join lateral pg_catalog.jsonb_array_elements(l.objects) ob
       where l.environment = 'test' and l.change_kind = 'migration' and l.migration_version = any (v_mirrors);
      if pg_catalog.jsonb_array_length(v_expected) = 0 then
        v_class := 'pending';
        v_post := 'no expected objects recorded on the TEST rows';
      else
        select pg_catalog.count(*) into v_mism from public.audit_env_parity_compare(v_expected, 'subset') c where c.is_violation;
        v_class := case when v_mism = 0 then 'matched' else 'drift' end;
        v_post := case when v_mism = 0 then 'post-apply: ' || pg_catalog.jsonb_array_length(v_expected) || ' expected objects match'
                       else 'post-apply: ' || v_mism || ' expected objects differ' end;
      end if;
    end if;
    perform pg_catalog.set_config('sb868.capture', 'on', true);
    v_cap := public.audit_env_change_append(pg_catalog.jsonb_build_object(
      'source', 'auto_migration', 'change_kind', 'migration', 'actor', 'auto', 'occurred_at', pg_catalog.now(),
      'migration_version', new.version, 'migration_name', new.name,
      'stored_md5', pg_catalog.md5(coalesce(pg_catalog.array_to_string(new.statements, E'\n'), '')),
      'override_tokens', (select coalesce(pg_catalog.jsonb_agg(t.id::text order by t.armed_at), '[]'::jsonb)
                            from public.ddl_override_tokens t where t.txid = pg_catalog.txid_current()),
      'persisted', true, 'parity_class', v_class, 'counterpart_id', v_cp, 'mirrors_versions', pg_catalog.to_jsonb(v_mirrors),
      'summary', 'auto: migration ' || coalesce(new.name, new.version) || ' applied on ' || v_env,
      'meta', pg_catalog.jsonb_strip_nulls(pg_catalog.jsonb_build_object(
                'statements', pg_catalog.cardinality(new.statements), 'created_by', new.created_by,
                'preapply', case when v_env = 'prod' then coalesce(v_pre->>'code', 'missing') end, 'postapply', v_post))));
    perform pg_catalog.set_config('sb868.capture', '', true);
    -- SB-887: same-transaction annotation. The applying file puts it in the transaction-local setting sb887.annotation
    -- (package template block F2). It is written here, after the capture row it annotates, and cleared so it is used
    -- once. A bad or failed annotation never blocks the migration: it is a WARNING, and pe-daily (P8) flags the
    -- unannotated capture after 24 hours.
    v_txt := nullif(coalesce(pg_catalog.current_setting('sb887.annotation', true), ''), '');
    if v_txt is not null then
      perform pg_catalog.set_config('sb887.annotation', '', true);
      begin
        v_ann := v_txt::jsonb;
        if pg_catalog.jsonb_typeof(v_ann) is distinct from 'object' then
          raise exception 'sb887.annotation is not a JSON object';
        end if;
        select pg_catalog.string_agg(k, ', ' order by k) into v_bad from pg_catalog.jsonb_object_keys(v_ann) k
         where k <> all (array['ticket_code', 'file_md5', 'jason_quote', 'governance_audit_id', 'actor', 'actor_agent_id',
                               'objects', 'evidence', 'meta']);
        if v_bad is not null then
          raise exception 'unknown sb887.annotation key(s): %', v_bad;
        end if;
        if coalesce(v_ann->>'ticket_code', '') !~ '^[A-Z][A-Z0-9]*-[0-9]+$' then
          raise exception 'ticket_code % is not a ticket code', v_ann->>'ticket_code';
        end if;
        if v_ann->>'file_md5' is not null and v_ann->>'file_md5' !~ '^[0-9a-f]{32}$' then
          raise exception 'file_md5 % is not an md5', v_ann->>'file_md5';
        end if;
        if v_env = 'prod' and (v_ann->>'file_md5' is null
             or (coalesce(pg_catalog.btrim(v_ann->>'jason_quote'), '') = '' and v_ann->>'governance_audit_id' is null)) then
          raise exception 'a production annotation needs file_md5 and Jason''s quote or the governance_audit id';
        end if;
        if v_ann ? 'meta' and pg_catalog.jsonb_typeof(v_ann->'meta') is distinct from 'object' then
          raise exception 'meta must be a JSON object';
        end if;
        perform public.audit_env_change_append(pg_catalog.jsonb_build_object(
          'environment', v_env, 'source', 'agent', 'change_kind', 'migration',
          'actor', coalesce(v_ann->>'actor', 'package'), 'actor_agent_id', v_ann->>'actor_agent_id',
          'ticket_code', v_ann->>'ticket_code', 'jason_quote', v_ann->>'jason_quote',
          'governance_audit_id', v_ann->>'governance_audit_id',
          'migration_version', new.version, 'migration_name', new.name,
          'file_md5', coalesce(v_ann->>'file_md5',
                               case when v_env = 'test' then pg_catalog.md5(coalesce(pg_catalog.array_to_string(new.statements, E'\n'), '')) end),
          'stored_md5', pg_catalog.md5(coalesce(pg_catalog.array_to_string(new.statements, E'\n'), '')),
          'persisted', true, 'parity_class', v_class, 'counterpart_id', v_cp, 'mirrors_versions', pg_catalog.to_jsonb(v_mirrors),
          'annotates_id', v_cap, 'objects', coalesce(v_ann->'objects', '[]'::jsonb),
          'summary', 'SB-887 same-transaction annotation: ' || (v_ann->>'ticket_code') || ' ' || coalesce(new.name, new.version) || ' on ' || v_env,
          'evidence', v_ann->>'evidence',
          'meta', coalesce(v_ann->'meta', '{}'::jsonb) || pg_catalog.jsonb_build_object(
                    'filled_md5', pg_catalog.md5(coalesce(pg_catalog.array_to_string(new.statements, E'\n'), '')),
                    'annotation_form', 'same-transaction (SB-887)', 'capture_id', v_cap)));
      exception when others then
        raise warning 'SB-887: same-transaction annotation for migration % (%) not written: % (%)', new.version, new.name, sqlerrm, sqlstate;
      end;
    end if;
  exception when others then
    perform pg_catalog.set_config('sb868.capture', '', true);
    perform pg_catalog.set_config('sb887.annotation', '', true);
    raise warning 'SB-868: ledger capture failed for migration % (%): % (%)', new.version, new.name, sqlerrm, sqlstate;
  end;
  return null;
end
$function$;

do $postcheck$
declare
  v_bad text[] := '{}';
  r     record;
  v_fn  oid := pg_catalog.to_regprocedure('public.audit_env_migration_capture()');
  fx    record;
begin
  select x.prosecdef, x.proconfig, x.proacl::text as acl, pg_catalog.pg_get_userbyid(x.proowner) as owner, pg_catalog.md5(x.prosrc) as m
    into fx from pg_catalog.pg_proc x where x.oid = v_fn;
  if fx.m is distinct from '955949e65f37353fec51d7e6a7663a18' then v_bad := v_bad || ('md5(prosrc) ' || coalesce(fx.m, 'absent') || ', expected 955949e65f37353fec51d7e6a7663a18'); end if;
  if not fx.prosecdef then v_bad := v_bad || 'not SECURITY DEFINER'::text; end if;
  if fx.proconfig is distinct from array['search_path=""'] then v_bad := v_bad || ('proconfig ' || coalesce(fx.proconfig::text, 'null')); end if;
  if fx.acl is distinct from pg_catalog.current_setting('pkg887.acl_before', true) then
    v_bad := v_bad || ('proacl ' || coalesce(fx.acl, 'null') || ' is not the ACL before (' || coalesce(pg_catalog.current_setting('pkg887.acl_before', true), 'null') || ')');
  end if;
  if fx.owner <> 'postgres' then v_bad := v_bad || ('owner ' || fx.owner); end if;
  for r in select b.sig, b.m, (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure(b.sig)) as live
             from (values
      ('public.audit_env_change_append(jsonb)', '685895ea17686785055d43c6fcd2c187'),
      ('public.audit_env_ledger_checks(integer)', '2a8be244021f0efa9ce9623823f17571'),
      ('public.ddl_guard()', '891d5409e2ef81776d2dc134a75072d2')
                  ) b (sig, m) loop
    if r.live is distinct from r.m then
      v_bad := v_bad || (r.sig || ' changed to ' || coalesce(r.live, 'absent') || ', expected ' || r.m);
    end if;
  end loop;
  if not exists (select 1 from pg_catalog.pg_trigger t
                  where t.tgname = 'audit_env_migration_capture' and t.tgrelid = 'supabase_migrations.schema_migrations'::regclass
                    and t.tgfoid = v_fn and t.tgtype = 5 and t.tgenabled = 'O' and not t.tgisinternal) then
    v_bad := v_bad || 'trigger audit_env_migration_capture on supabase_migrations.schema_migrations is not bound to the function with tgtype 5, enabled O'::text;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count >= 1) then
    v_bad := v_bad || 'the armed override was not used by this DDL'::text;
  end if;
  if not exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d
                  where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass:%')
     or exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) then
    v_bad := v_bad || 'H15 is not pass'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-887 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-887 build record: public.audit_env_migration_capture() %', fx.m;
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-887 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-887';
  c_wi       constant uuid := 'f9cd11d4-5845-4bc6-81f1-b5c204aa62cf';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl|trigger):.*audit_env_migration_capture';
  c_objempty constant boolean := false;
  c_unfilled constant text := '6be9e6bae0e4ba7008d26f275e8c951c';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-887-888/build/SB-887', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
