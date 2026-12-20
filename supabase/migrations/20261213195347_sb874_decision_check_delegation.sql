-- ============================================================================
-- SB-874 migration_PROD.sql: sb874_decision_check_delegation, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-13.
-- SB-874 kill-switch fix: governance_audit_decision_check 9ab4fbe7 -> 7b3c508c (the 11 values plus 'delegation_on', 'delegation_off' written by phb_set_jarvis_delegation b3fa6b3e).
-- Design: Jason 2026-12-13 14:04 ET (words/jason-2026-12-13-1404-sb874-fix.txt 18f93e30); SB-874 approved at L4 by Jason (production governance_audit on e8fa9503, latest a741af6b). Built from process/package-template (SB-887). Basis arm.
-- Order: authority (arm) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb874_decision_check_delegation with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-874', true);

-- ARM (basis arm): Jason's own words on SB-874 through public.ddl_arm_override, in this transaction. Fill the two
-- bracketed placeholders with fill.py (his exact words, verbatim from a words file, and when he said them). Unfilled,
-- the arm refuses and nothing is written.
select public.ddl_arm_override('e8fa9503-bf5a-4333-88e7-cf97a542b3b3'::uuid,
  nullif($w$approve the SB-874 production apply of sprint_l3/SB-874-constraint (md5sums.txt a82f54a8): after the TEST versions 20261213191039, 20261213191232 and 20261213191334 are mirrored to production, apply migration_PROD.sql md5 349101ce (TEST stored 69c3f1e3) as one attended migration sb874_decision_check_delegation, which drops and re-adds governance_audit_decision_check in one ALTER TABLE, 9ab4fbe7 to 7b3c508c, so delegation_on and delegation_off are allowed and the 11 existing values are kept; if the post-check fails, roll back with rollback_PROD.sql md5 d7e2540d, restoring 9ab4fbe7, which is possible only before the first delegation_on or delegation_off row exists (it refuses after, and deletes nothing).$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-13T14:44:00-05:00'::timestamptz);

do $quotegate$
declare v_quote text; v_said timestamptz; v_wi uuid; v_tok uuid; v_by text;
begin
  select t.id, t.quote, t.said_at, t.work_item_id into v_tok, v_quote, v_said, v_wi from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if v_tok is null then
    raise exception 'SB-874: migration_PROD.sql: ddl_arm_override is not armed in this transaction. Nothing was applied.' using errcode = '42501';
  end if;
  if v_wi is distinct from 'e8fa9503-bf5a-4333-88e7-cf97a542b3b3'::uuid then
    raise exception 'SB-874: migration_PROD.sql: the override is not armed on SB-874. Nothing was applied.' using errcode = '42501';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-874: migration_PROD.sql: SB-874 changes a ddl_guard-protected object; production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-874', 'delegation_on']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-874: migration_PROD.sql: the armed quote must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-874', 'delegation_on'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-874: migration_PROD.sql: said_at % is not within the last 24 hours (and at most 5 minutes ahead). Nothing was applied.', v_said using errcode = '22023';
  end if;
  select a.decided_by into v_by from public.governance_audit a
   where a.work_item_id = 'e8fa9503-bf5a-4333-88e7-cf97a542b3b3'::uuid and a.notes like 'SB-778 DDL override armed | token ' || v_tok::text || ' |%';
  if v_by is distinct from 'Jason Paulsen' then
    raise exception 'SB-874: migration_PROD.sql: the arm row is not recorded as Jason''s own words (%). Nothing was applied.', coalesce(v_by, 'none') using errcode = '42501';
  end if;
end
$quotegate$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-874: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-874: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-874: migration_PROD.sql refused, the production guard stack is not ddl_guard 3faabe36 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '69c3f1e307cbf250f4401e77bcbe5ad4'
     and l.migration_name ~ '^sb874_decision_check_delegation(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-874): no TEST migration with stored md5 69c3f1e3 named like ^sb874_decision_check_delegation(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb874_decision_check_delegation_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-874): TEST was rolled back after % (%); re-apply on TEST (sb874_decision_check_delegation_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-874): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb874_decision_check_delegation (SB-874; Jason 2026-12-13 14:04 ET, words 18f93e30). One transaction:
-- governance_audit_decision_check 9ab4fbe7 (11 values) -> 7b3c508c (the same 11 values plus 'delegation_on' and
-- 'delegation_off', which public.phb_set_jarvis_delegation b3fa6b3e writes). One ALTER TABLE: the named DROP CONSTRAINT of
-- governance_audit_decision_check and its ADD CONSTRAINT under the same name; no other object, no row, no function.
-- governance_audit is ddl_guard protected: armed above. Existing rows are validated by the ADD (the list only grows).
set local lock_timeout = '5s';
do $preflight$
declare
  v_bad text[] := '{}';
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-874 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '')
                    and t.txid = pg_catalog.txid_current() and t.used_count = 0) then
    v_bad := v_bad || 'no fresh override armed in this transaction'::text;
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '3faabe369fca665c18ffb9b4d0050273' or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0' then
    v_bad := v_bad || 'guard stack is not 3faabe36 / a317ad60'::text;
  end if;
  if (select count(*) from pg_catalog.pg_constraint c where c.conrelid = 'public.governance_audit'::pg_catalog.regclass and c.contype = 'c') <> 1 then
    v_bad := v_bad || ('governance_audit has ' || (select count(*) from pg_catalog.pg_constraint c where c.conrelid = 'public.governance_audit'::pg_catalog.regclass and c.contype = 'c') || ' check constraints, expected 1');
  end if;
  if pg_catalog.md5((select pg_catalog.pg_get_constraintdef(c.oid) from pg_catalog.pg_constraint c where c.conrelid = 'public.governance_audit'::pg_catalog.regclass and c.conname = 'governance_audit_decision_check' and c.contype = 'c' and c.convalidated)) is distinct from '9ab4fbe78b35b8274e5ac7e30870ffbc' then
    v_bad := v_bad || ('governance_audit_decision_check is ' || coalesce(pg_catalog.md5((select pg_catalog.pg_get_constraintdef(c.oid) from pg_catalog.pg_constraint c where c.conrelid = 'public.governance_audit'::pg_catalog.regclass and c.conname = 'governance_audit_decision_check' and c.contype = 'c' and c.convalidated)), 'absent or not validated') || ', not 9ab4fbe7 (11 values)');
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_jarvis_delegation(boolean,text)')) is distinct from 'b3fa6b3e4c4550abbaef6732aaf2bf85' then
    v_bad := v_bad || ('phb_set_jarvis_delegation is ' || coalesce((select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_set_jarvis_delegation(boolean,text)')), 'absent') || ', not b3fa6b3e');
  end if;
  if (select count(*) from public.governance_audit a where a.decision in ('delegation_on', 'delegation_off')) <> 0 then
    v_bad := v_bad || ('governance_audit already holds ' || (select count(*) from public.governance_audit a where a.decision in ('delegation_on', 'delegation_off')) || ' delegation_on/off rows');
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-874 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sb874c.drift', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d), true);
  perform pg_catalog.set_config('sb874c.fprest', (select pg_catalog.md5(coalesce(pg_catalog.string_agg(o.category || ':' || o.object_key || '=' || o.fp, E'\n' order by o.category, o.object_key), '')) from public.audit_env_fp_objects() o where o.object_key ~ '(^|[.:])governance_audit([.(]|$)' and o.object_key <> 'public.governance_audit.governance_audit_decision_check'), true);
end
$preflight$;

alter table public.governance_audit
  drop constraint governance_audit_decision_check,
  add constraint governance_audit_decision_check check (decision = any (array['approved', 'rejected', 'auto', 'deferred', 'escalated', 'notified', 'un_approve', 'un_reject', 'cancelled', 'reopened', 'uat_signoff', 'delegation_on', 'delegation_off']));

do $postcheck$
declare
  v_bad text[] := '{}';
begin
  if pg_catalog.md5((select pg_catalog.pg_get_constraintdef(c.oid) from pg_catalog.pg_constraint c where c.conrelid = 'public.governance_audit'::pg_catalog.regclass and c.conname = 'governance_audit_decision_check' and c.contype = 'c' and c.convalidated)) is distinct from '7b3c508c7022ac50241c818a40eaca2b' then
    v_bad := v_bad || ('governance_audit_decision_check is ' || coalesce(pg_catalog.md5((select pg_catalog.pg_get_constraintdef(c.oid) from pg_catalog.pg_constraint c where c.conrelid = 'public.governance_audit'::pg_catalog.regclass and c.conname = 'governance_audit_decision_check' and c.contype = 'c' and c.convalidated)), 'absent or not validated') || ', not 7b3c508c (13 values)');
  end if;
  if (select count(*) from pg_catalog.pg_constraint c where c.conrelid = 'public.governance_audit'::pg_catalog.regclass and c.contype = 'c') <> 1 then
    v_bad := v_bad || 'governance_audit check constraint count is not 1'::text;
  end if;
  if pg_catalog.replace((select pg_catalog.pg_get_constraintdef(c.oid) from pg_catalog.pg_constraint c where c.conrelid = 'public.governance_audit'::pg_catalog.regclass and c.conname = 'governance_audit_decision_check' and c.contype = 'c' and c.convalidated), $add$, 'delegation_on'::text, 'delegation_off'::text$add$, '') is distinct from $old$CHECK ((decision = ANY (ARRAY['approved'::text, 'rejected'::text, 'auto'::text, 'deferred'::text, 'escalated'::text, 'notified'::text, 'un_approve'::text, 'un_reject'::text, 'cancelled'::text, 'reopened'::text, 'uat_signoff'::text])))$old$ then
    v_bad := v_bad || 'the new check minus delegation_on/delegation_off is not the starting check byte for byte'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(o.category || ':' || o.object_key || '=' || o.fp, E'\n' order by o.category, o.object_key), '')) from public.audit_env_fp_objects() o where o.object_key ~ '(^|[.:])governance_audit([.(]|$)' and o.object_key <> 'public.governance_audit.governance_audit_decision_check') is distinct from pg_catalog.current_setting('sb874c.fprest') then
    v_bad := v_bad || 'another fingerprinted object of governance_audit changed'::text;
  end if;
  if (select pg_catalog.md5(coalesce(pg_catalog.string_agg(d.check_code || '|' || coalesce(d.subject, '') || '|' || d.is_violation::text || '|' || coalesce(d.severity, '') || '|' || coalesce(d.detail, ''), E'\n' order by d.check_code, d.subject, d.detail), '')) from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d) is distinct from pg_catalog.current_setting('sb874c.drift') then
    v_bad := v_bad || 'pe_governance_drift_checks rows changed'::text;
  end if;
  if not exists (select 1 from public.ddl_override_tokens t
                  where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current() and t.used_count >= 1) then
    v_bad := v_bad || 'the armed override was not used'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-874 migration post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-874 migration record: governance_audit_decision_check -> 7b3c508c (13 values)';
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis arm: arm = the quote of the override armed in this transaction on SB-874 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-874';
  c_wi       constant uuid := 'e8fa9503-bf5a-4333-88e7-cf97a542b3b3';
  c_basis    constant text := 'arm';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^constraint:public\.governance_audit\.governance_audit_decision_check$';
  c_objempty constant boolean := false;
  c_unfilled constant text := '349101ce7bceb77ee17a95be5cf653a3';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-874-constraint', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
