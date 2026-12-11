-- ============================================================================
-- SB-582 migration_PROD.sql: sb582_crm_import_conflicts_person_owner, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-06.
-- Composite index crm_import_conflicts_person_owner (person_id, user_id) for FK crm_import_conflicts_person_fk.
-- Plan: PE comment 1df74450 (2026-10-07). L2 schema_change_minor. No ddl_guard-protected object (CREATE INDEX on a
-- non-protected table is not gated), no H15 pin: no override. Nothing dropped.
-- Production under DL-1 point 1 at L2: JARVIS's PRODUCTION binding (fill <<BINDING_ID>>; the only placeholder). Today SB-582 is
-- approval_status not_required, which phb_is_approved treats as not approved at L2, so audit_record_binding refuses the binding
-- until it is approved (README). As ONE migration named sb582_crm_import_conflicts_person_owner with apply_migration, attended, between slots.
-- Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-582: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it)';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-582: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.audit_record_binding(uuid,text,text,text,text,numeric)')) is distinct from '0eb3c4c608238aee5dfd3d438863d4e1'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-582: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / audit_record_binding 0eb3c4c6 / phb_dl1_quote_class 13a4628e; rebuild on the live stack';
  end if;
end
$envgate$;
-- DL-1 BINDING GATE (DL-1 point 1; SB-582 is L2 and touches no ddl_guard-protected object, so no override is armed).
-- Fill <<BINDING_ID>> with the id of JARVIS's own governance_audit row written by public.audit_record_binding('24ecf346-97d3-4cff-a066-47e40500f9f0',
-- 'PRODUCTION', ...) after QA TEST GO and the R5 baseline match, within the hour before this apply, whose files name c29ee38a, crm_import_conflicts_person_owner.
-- audit_record_binding refuses PRODUCTION above effective L3 and for an unapproved ticket. Unfilled, this gate refuses.
do $bindgate$
declare
  c_binding constant text := '4b838c99-006d-430c-9e6d-5b2ad45faefd';
  v_b record;
begin
  if c_binding like '%<<%' then
    raise exception 'SB-582: migration_PROD.sql unfilled: <<BINDING_ID>> must be JARVIS''s DL-1 BINDING row on SB-582 (scope PRODUCTION). Nothing was applied.';
  end if;
  select g.id, g.work_item_id, g.decided_by, g.decision, g.notes, g.created_at into v_b
    from public.governance_audit g where g.id::text = c_binding;
  if not found then
    raise exception 'SB-582: migration_PROD.sql: binding % not found in governance_audit. Nothing was applied.', c_binding;
  end if;
  if v_b.work_item_id is distinct from '24ecf346-97d3-4cff-a066-47e40500f9f0'::uuid or v_b.decided_by is distinct from 'JARVIS — Master Orchestrator'
       or v_b.decision is distinct from 'approved'
       or v_b.notes not like 'DL-1 BINDING (JARVIS decision) | scope PRODUCTION |%' or v_b.notes not like '%| via audit_record_binding'
       or pg_catalog.strpos(v_b.notes, 'c29ee38a') = 0
       or pg_catalog.strpos(v_b.notes, 'crm_import_conflicts_person_owner') = 0 then
    raise exception 'SB-582: migration_PROD.sql: binding % is not a JARVIS DL-1 BINDING row (scope PRODUCTION, via audit_record_binding) on SB-582 naming c29ee38a, crm_import_conflicts_person_owner. Nothing was applied.', c_binding;
  end if;
  if v_b.created_at < pg_catalog.now() - interval '1 hour' or v_b.created_at > pg_catalog.now() then
    raise exception 'SB-582: migration_PROD.sql: binding % was written at %, not within the last hour. Nothing was applied.', c_binding, v_b.created_at;
  end if;
  raise notice 'SB-582: migration_PROD.sql: DL-1 binding %', c_binding;
end
$bindgate$;
-- SB-868 pre-apply (as SB-882 / SB-865): the newest persisted TEST migration with stored_md5 e6bf730ae5c3a3ae5985e31ef9dd64ef (the md5 of
-- migration_TEST.sql) named like ^sb582_crm_import_conflicts_person_owner(_reapply[0-9]*)?$, found on the production copy of the TEST ledger, not followed
-- by a newer TEST rollback; then public.audit_env_preapply_assert.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = 'e6bf730ae5c3a3ae5985e31ef9dd64ef'
     and l.migration_name ~ '^sb582_crm_import_conflicts_person_owner(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-582): no TEST migration with stored md5 e6bf730a named like ^sb582_crm_import_conflicts_person_owner(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb582_crm_import_conflicts_person_owner_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-582): TEST was rolled back after % (%); re-apply on TEST (sb582_crm_import_conflicts_person_owner_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-582): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;
-- ===== SB-582 SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb582_crm_import_conflicts_person_owner (SB-582, PE plan 2026-10-07, comment 1df74450; ticket description): one composite
-- index crm_import_conflicts_person_owner on (person_id, user_id) covering crm_import_conflicts_person_fk
-- (person_id, user_id) -> crm_people (id, user_id), with an assertion that the FK is covered. Nothing is dropped: the
-- single-column index crm_import_conflicts_person stays (removing it is a DROP; it needs Jason present).
set local lock_timeout = '5s';
set local statement_timeout = '60s';
do $pre$
begin
  if not exists (select 1 from pg_catalog.pg_constraint c
                  where c.conrelid = 'public.crm_import_conflicts'::regclass and c.contype = 'f' and c.conname = 'crm_import_conflicts_person_fk'
                    and pg_catalog.pg_get_constraintdef(c.oid) = 'FOREIGN KEY (person_id, user_id) REFERENCES crm_people(id, user_id) ON DELETE CASCADE') then
    raise exception 'SB-582 preflight: FK crm_import_conflicts_person_fk (person_id, user_id) -> crm_people (id, user_id) not found; aborting';
  end if;
end
$pre$;
create index if not exists crm_import_conflicts_person_owner on public.crm_import_conflicts (person_id, user_id);
do $post$
begin
  if pg_catalog.pg_get_indexdef(pg_catalog.to_regclass('public.crm_import_conflicts_person_owner')) is distinct from
     'CREATE INDEX crm_import_conflicts_person_owner ON public.crm_import_conflicts USING btree (person_id, user_id)' then
    raise exception 'SB-582 post-check: crm_import_conflicts_person_owner is not btree (person_id, user_id) on public.crm_import_conflicts';
  end if;
  if not exists (select 1 from pg_catalog.pg_constraint c join pg_catalog.pg_index i on i.indrelid = c.conrelid
                  where c.conrelid = 'public.crm_import_conflicts'::regclass and c.conname = 'crm_import_conflicts_person_fk'
                    and i.indisvalid and i.indpred is null
                    and pg_catalog.array_to_string((i.indkey::int2[])[0:pg_catalog.cardinality(c.conkey) - 1], ',') = pg_catalog.array_to_string(c.conkey, ',')) then
    raise exception 'SB-582 post-check: no valid index on crm_import_conflicts leads with the FK columns of crm_import_conflicts_person_fk';
  end if;
  if pg_catalog.to_regclass('public.crm_import_conflicts_person') is null then
    raise exception 'SB-582 post-check: crm_import_conflicts_person is missing (nothing may be dropped)';
  end if;
end
$post$;
-- ===== END SHARED BODY =====
;
