-- ============================================================================
-- SB-844 migration_PROD.sql: sb844_c1_qa_gate_domains, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-09.
-- public.enforce_qa_gate() 46346b8a -> b36b9cef (prediction-markets out of engineering_domains) and reference_items 2b08c125 sections 1.1/8.2 (content 48099c41 -> 958b0937, production only).
-- Design: SB-844 batch C (ticket b03d90cd) and Jason prompt 2 item B5 (words/jason-2026-12-09-1626-prompt2.txt fba4e22f); no separate spec. Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb844_c1_qa_gate_domains with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-844', true);

-- ARM (basis arm): Jason's own words on SB-844 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('b03d90cd-cfe6-48e2-9e8f-0c973be85d82'::uuid,
  nullif($w$A2. I approve the SB-844 C1 production apply: migration_PROD.sql md5 9bd94301, enforce_qa_gate 46346b8a to b36b9cef and reference_items 2b08c125 content 48099c41 to 958b0937; if it goes wrong, roll back with rollback_PROD.sql md5 94f434fd.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-10T10:19:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-844: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from 'b03d90cd-cfe6-48e2-9e8f-0c973be85d82'::uuid then
    raise exception 'SB-844: migration_PROD.sql: the override is not armed on SB-844. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-844: migration_PROD.sql: SB-844 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-844', '46346b8a', 'b36b9cef']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-844: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-844', '46346b8a', 'b36b9cef'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-844: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = 'b03d90cd-cfe6-48e2-9e8f-0c973be85d82'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-844: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-844: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-844: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-844: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = 'f33f975edd9174841cf911506836eee5'
     and l.migration_name ~ '^sb844_c1_qa_gate_domains(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-844): no TEST migration with stored md5 f33f975e named like ^sb844_c1_qa_gate_domains(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb844_c1_qa_gate_domains_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-844): TEST was rolled back after % (%); re-apply on TEST (sb844_c1_qa_gate_domains_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-844): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb844_c1_qa_gate_domains (SB-844 C1, KEL cleanup batch C; prompt 2 item B5). public.enforce_qa_gate() 46346b8a -> b36b9cef:
-- engineering_domains loses 'prediction-markets' (KEL wound down; no project has that domain). Re-created from
-- pg_get_functiondef with one anchor replaced (as SB-872), so SECURITY INVOKER, search_path public, owner, ACL and the
-- trg_qa_gate binding are unchanged. reference_items 2b08c125 (JARVIS System Specification v1.0) sections 1.1 and 8.2
-- quote the list: both lines lose 'prediction-markets' (content 48099c41 -> 958b0937) and meta.revisions gains one SB-844
-- entry (the document's own convention, as SB-711). That row exists on production only; on TEST it is absent and the step
-- is skipped (refused anywhere else). Guarded (enforce_): armed above.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
  v_fn  oid := pg_catalog.to_regprocedure('public.enforce_qa_gate()');
  c_ref constant uuid := '2b08c125-7c95-4e3d-ad86-dfa1b57bacda';
  v_c   text;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-844 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = v_fn) is distinct from '46346b8abf60cea2ed3958c0e1438a3c' then
    v_bad := v_bad || ('public.enforce_qa_gate() is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = v_fn), 'absent') || ', expected 46346b8abf60cea2ed3958c0e1438a3c');
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2' then
    v_bad := v_bad || 'public.ddl_guard() is not 891d5409'::text;
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t
                  where t.tgname = 'trg_qa_gate' and t.tgrelid = 'public.work_items'::regclass
                    and t.tgfoid = v_fn and t.tgtype = 23 and t.tgenabled = 'O' and not t.tgisinternal) then
    v_bad := v_bad || 'trigger trg_qa_gate on public.work_items is not bound to enforce_qa_gate() with tgtype 23, enabled O'::text;
  end if;
  select r.content into v_c from public.reference_items r where r.id = c_ref;
  if not found then
    if not public.phb_is_test_env() then
      v_bad := v_bad || 'reference_items 2b08c125 is absent (it must exist off TEST)'::text;
    end if;
  elsif pg_catalog.md5(v_c) is distinct from '48099c4164343e65f2c4dca07b1d68ed' then
    v_bad := v_bad || ('reference_items 2b08c125 content is ' || pg_catalog.md5(v_c) || ', expected 48099c4164343e65f2c4dca07b1d68ed');
  end if;
  if not exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d
                  where d.check_code = 'H15' and d.subject = 'all' and not d.is_violation and d.detail like 'pass:%')
     or exists (select 1 from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15' and d.is_violation) then
    v_bad := v_bad || 'H15 is not pass'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-844 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('pkg844.acl_before', (select p.proacl::text from pg_catalog.pg_proc p where p.oid = v_fn), true);
  perform pg_catalog.set_config('pkg844.attr_before', (select pg_catalog.concat_ws('|', p.prosecdef, p.proconfig::text, p.provolatile, p.proleakproof, p.proparallel, pg_catalog.pg_get_userbyid(p.proowner)) from pg_catalog.pg_proc p where p.oid = v_fn), true);
end
$preflight$;

do $fnedit$
declare
  c_find constant text := $f$engineering_domains text[] := ARRAY['products', 'operations', 'prediction-markets'];$f$;
  c_repl constant text := $r$engineering_domains text[] := ARRAY['products', 'operations'];$r$;
  v_def  text := pg_catalog.pg_get_functiondef('public.enforce_qa_gate()'::regprocedure);
begin
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, c_find, ''))) / pg_catalog.length(c_find) <> 1
     or pg_catalog.strpos(v_def, c_repl) <> 0 then
    raise exception 'SB-844: the enforce_qa_gate() anchor is not found exactly once (or the replacement is already there). Nothing was applied.';
  end if;
  execute pg_catalog.replace(v_def, c_find, c_repl);
end
$fnedit$;

do $refedit$
declare
  c_ref        constant uuid := '2b08c125-7c95-4e3d-ad86-dfa1b57bacda';
  c_ref_before constant text := '48099c4164343e65f2c4dca07b1d68ed';
  c_a1 constant text := $a1$**The engineering/non-engineering split is load-bearing.** `enforce_qa_gate` scopes itself to `('products','operations','prediction-markets')`.$a1$;
  c_b1 constant text := $b1$**The engineering/non-engineering split is load-bearing.** `enforce_qa_gate` scopes itself to `('products','operations')`.$b1$;
  c_a2 constant text := $a2$1. Project domain not in `('products','operations','prediction-markets')` → `exempt`$a2$;
  c_b2 constant text := $b2$1. Project domain not in `('products','operations')` → `exempt`$b2$;
  v_c  text;
  v_n  integer;
begin
  select r.content into v_c from public.reference_items r where r.id = c_ref for update;
  if not found then
    if public.phb_is_test_env() then
      raise notice 'SB-844: reference_items 2b08c125 is absent on TEST; the document step is skipped here (production only)';
      return;
    end if;
    raise exception 'SB-844: reference_items 2b08c125 is absent. Nothing was applied.';
  end if;
  if pg_catalog.md5(v_c) is distinct from c_ref_before
     or (pg_catalog.length(v_c) - pg_catalog.length(pg_catalog.replace(v_c, c_a1, ''))) / pg_catalog.length(c_a1) <> 1
     or (pg_catalog.length(v_c) - pg_catalog.length(pg_catalog.replace(v_c, c_a2, ''))) / pg_catalog.length(c_a2) <> 1
     or pg_catalog.strpos(v_c, c_b1) <> 0 or pg_catalog.strpos(v_c, c_b2) <> 0 then
    raise exception 'SB-844: reference_items 2b08c125 is not % with each of the two lines once. Nothing was applied.', c_ref_before;
  end if;
  update public.reference_items r
     set content = pg_catalog.replace(pg_catalog.replace(r.content, c_a1, c_b1), c_a2, c_b2),
         meta = pg_catalog.jsonb_set(coalesce(r.meta, '{}'::jsonb), '{revisions}',
           coalesce(r.meta -> 'revisions', '[]'::jsonb) || pg_catalog.jsonb_build_array(pg_catalog.jsonb_build_object(
             'at', pg_catalog.now(), 'ticket', 'SB-844',
             'change', 'SB-844 C1: prediction-markets removed from the QA-gate engineering domains (sections 1.1 and 8.2), with enforce_qa_gate 46346b8a -> b36b9cef',
             'md5_before', c_ref_before, 'replaced_text', pg_catalog.jsonb_build_array(c_a1, c_a2))))
   where r.id = c_ref;
  get diagnostics v_n = row_count;
  if v_n <> 1 then
    raise exception 'SB-844: reference_items update touched % rows. Nothing was applied.', v_n;
  end if;
end
$refedit$;

do $postcheck$
declare
  v_bad text[] := '{}';
  v_fn  oid := pg_catalog.to_regprocedure('public.enforce_qa_gate()');
  c_ref constant uuid := '2b08c125-7c95-4e3d-ad86-dfa1b57bacda';
  v_ref_exists boolean := exists (select 1 from public.reference_items r where r.id = c_ref);
  fx    record;
begin
  select pg_catalog.md5(x.prosrc) as m, x.proacl::text as acl,
         pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner)) as attr
    into fx from pg_catalog.pg_proc x where x.oid = v_fn;
  if fx.m is distinct from 'b36b9cefede5bc9b97a6b741dd11fb08' then v_bad := v_bad || ('enforce_qa_gate md5(prosrc) ' || coalesce(fx.m, 'absent') || ', expected b36b9cefede5bc9b97a6b741dd11fb08'); end if;
  if fx.attr is distinct from pg_catalog.current_setting('pkg844.attr_before', true) then
    v_bad := v_bad || ('attributes ' || coalesce(fx.attr, 'null') || ' are not the attributes before (' || coalesce(pg_catalog.current_setting('pkg844.attr_before', true), 'null') || ')');
  end if;
  if fx.acl is distinct from pg_catalog.current_setting('pkg844.acl_before', true) then
    v_bad := v_bad || ('proacl ' || coalesce(fx.acl, 'null') || ' is not the ACL before (' || coalesce(pg_catalog.current_setting('pkg844.acl_before', true), 'null') || ')');
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2' then
    v_bad := v_bad || 'public.ddl_guard() changed'::text;
  end if;
  if not exists (select 1 from pg_catalog.pg_trigger t
                  where t.tgname = 'trg_qa_gate' and t.tgrelid = 'public.work_items'::regclass
                    and t.tgfoid = v_fn and t.tgtype = 23 and t.tgenabled = 'O' and not t.tgisinternal) then
    v_bad := v_bad || 'trigger trg_qa_gate on public.work_items is not bound to enforce_qa_gate() with tgtype 23, enabled O'::text;
  end if;
  if v_ref_exists then
    if (select pg_catalog.md5(r.content) from public.reference_items r where r.id = c_ref) is distinct from '958b09376fbc19c2cceb15b07d448ae8' then
      v_bad := v_bad || ('reference_items 2b08c125 content is ' || (select pg_catalog.md5(r.content) from public.reference_items r where r.id = c_ref) || ', expected 958b09376fbc19c2cceb15b07d448ae8');
    end if;
  elsif not public.phb_is_test_env() then
    v_bad := v_bad || 'reference_items 2b08c125 is absent'::text;
  end if;
  if v_ref_exists and (select pg_catalog.count(*) from public.reference_items r, pg_catalog.jsonb_array_elements(coalesce(r.meta -> 'revisions', '[]'::jsonb)) x (e)
              where r.id = c_ref and x.e ->> 'ticket' = 'SB-844') <> 1 then
    v_bad := v_bad || 'reference_items 2b08c125 meta.revisions does not hold exactly one SB-844 entry'::text;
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
    raise exception 'SB-844 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-844 build record: public.enforce_qa_gate() %, reference_items 2b08c125 %', fx.m,
    coalesce((select pg_catalog.md5(r.content) from public.reference_items r where r.id = c_ref), 'absent (TEST)');
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-844 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-844';
  c_wi       constant uuid := 'b03d90cd-cfe6-48e2-9e8f-0c973be85d82';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl|trigger):.*(enforce_qa_gate|trg_qa_gate)';
  c_objempty constant boolean := false;
  c_unfilled constant text := '9bd943011431d6984024bb4c39df0dfb';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-844/C1', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
