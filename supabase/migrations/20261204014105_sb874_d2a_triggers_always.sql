-- ============================================================================
-- migration_PROD.sql : sb874_d2a_triggers_always (SB-874 D2-A option), PRODUCTION template. NOT APPLIED.
-- L4 governance_change: Jason's own words, attended override on SB-874. DL-1 does not cover it (point 3: governance
-- objects, approval and identity functions, the authority tables) and the gate below refuses the DL-1 text.
-- The words must name 722c9093; said_at within 24 hours.
-- As ONE migration named sb874_d2a_triggers_always with apply_migration, attended, between slots.
-- Fill the two bracketed placeholders on the arm line (his exact words and when he said them; the only bracketed tokens).
-- Unfilled, the arm refuses and nothing is written. Below the SHARED BODY marker this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select public.ddl_arm_override('e8fa9503-bf5a-4333-88e7-cf97a542b3b3'::uuid,
  nullif($w$I choose D2 answer A: apply SB-874 D2-A with ddl_arm_override: migration_PROD.sql f84059e2, the ten SB-874 guard triggers to ENABLE ALWAYS and pe_governance_drift_checks 00300832 to 722c9093.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-03T19:54:00-05:00'::timestamptz);

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-874: migration_PROD.sql refused, _env.marker exists (this is TEST, or a marker was created on production: report it)';
  end if;
  -- v2 (QA D7): production is this exact cluster (system identifier read 2026-12-03); anything else is refused
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-874: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
end
$envgate$;

do $quotegate$
declare v_quote text; v_said timestamptz;
begin
  select t.quote, t.said_at into v_quote, v_said from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found then
    raise exception 'SB-874: migration_PROD.sql: ddl_arm_override is not armed in this transaction';
  end if;
  -- v2 (QA D3): also refuses text close to DL-1 (the arm itself may still be the pre-M1 9f7d34fd here, which does not)
  if pg_catalog.md5(v_quote) = 'f5dc18f5f1e55dc85dd50448e802385b'
     or exists (select 1 from (select pg_catalog.lower(pg_catalog.regexp_replace(v_quote, '[^A-Za-z0-9]+', '', 'g')) as x) a,
                              pg_catalog.generate_series(1, pg_catalog.length(a.x) - 39) g (i)
                 where pg_catalog.md5(pg_catalog.substr(a.x, g.i, 40)) in ('7caee2160bedb6bb9814b5e152851008', '5534c2a894570a200c6604c724d9445d', '3ca5a6591f81a95d9ffbc25feff97784', '4fc1f28aecb984852b6b69cd90c2596a', 'd92d3830a8070e154b17f30e547da47e', '8c6920c90e5347938abb36ea2922597f', '3345f0a7730c2ef8ae3d240c0484902e', 'e81a1a7c4b729107cdda979ef026e02e', '711b4f98115ebf9a128b6cc12202a15f', 'fcb70596c162c215bbb71039cab59bd1', '6d7acb586ce0109956dbbb59b70c8ed3', 'f1311fcf31435e7bf5cef9c949c88d1c', 'a8a97401a229b8d483d93a3ef2e2db05', '972947d2346d412b2c547764797d2eac', '20e42e266c0a5b0914f819cb8d65806d', '18620c85274ba05977ab0d82ab0926f7', 'd50c9b1d44c7f61ce945a2cc3b582e6e', '0fb4007809e70ef69e38b6fde9165d67', '69baaea8782bf7ff0c385fcfb6fcd9f6', '49afc3cdb0281999178724d866f8c6c7', 'db9071305432ec53d34f3b0356ebe063', '871479cdbd938eab67658d3144fb77be', 'a8ed59fa348c095f5d63f8fa1b1426da', '7c56fe9c914f680cce6020a8fae44651', '3aed331f499ce18041940a16f76e54a6', '861c5c43309b0f7e361f1f78951f4caf', 'cca0314df6cfab715e29a5c27e131c27', '87e6e2cf61ac247a51e060aa6eea29bd', '8e78856f1042a7a631e6f3581d745d0c', 'e57338c805d1e4e7f95a515f5e269211')) then
    raise exception 'SB-874: migration_PROD.sql: SB-874 is L4 (governance objects); DL-1 point 3 keeps it with Jason, so production needs his own words, not the DL-1 text or text close to it';
  end if;
  if pg_catalog.strpos(v_quote, '722c9093') = 0 then
    raise exception 'SB-874: migration_PROD.sql: the armed quote must name 722c9093';
  end if;
  if v_said is null or v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-874: migration_PROD.sql: said_at % is not within the last 24 hours', v_said;
  end if;
end
$quotegate$;

-- SB-868 pre-apply (spec 7, from go-live 20261203144321): name the TEST migration this production file mirrors and run
-- public.audit_env_preapply_assert(test_versions, name) before any DDL. The TEST version is found here, on the production
-- copy of the TEST ledger, by content and name: the newest persisted TEST migration with stored_md5 05c158a2521034b995941a70fce1ee5c
-- (the md5 of this package's filled TEST file) and a name matching ^sb874_d2a_triggers_always(_reapply[0-9]*)?$.
do $sb868$
declare v_ver text; v_name text;
begin
  select l.migration_version, l.migration_name into v_ver, v_name
    from public.env_change_ledger l
   where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.persisted
     and l.stored_md5 = '05c158a2521034b995941a70fce1ee5c'
     and l.migration_name ~ '^sb874_d2a_triggers_always(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (D2-A): no TEST migration with stored md5 05c158a2 named like ^sb874_d2a_triggers_always(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb874_d2a_triggers_always_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (D2-A): TEST was rolled back after % (%); re-apply on TEST and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (D2-A): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;


-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb874_d2a_triggers_always (SB-874 D2 answer A, design v3.2 section 9). After M2. Sets the ten SB-874 guard triggers to
-- ENABLE ALWAYS, so session_replication_role = replica (open to postgres through supabase_privileged_role) no longer
-- skips them, and re-pins their tgenabled in H15 from 'O' to 'A' in the same transaction (SB-877 R1).
-- Does NOT close: DDL run in replica mode (the ddl_guard event triggers are 'O' and are skipped there) and ALTER EVENT
-- TRIGGER ... DISABLE (event triggers never see it). Those need the separate L4 proposal (design v3.2 section 9.3).
set local lock_timeout = '5s';
set local statement_timeout = '300s';

do $pre$
declare v_bad text; v_used integer; v_viol integer; v_pass integer;
begin
  if session_user::text <> 'postgres' or coalesce(pg_catalog.current_setting('application_name', true), '') like 'supabase/dashboard%' then
    raise exception 'SB-874 D2-A preflight: needs a postgres session that ddl_guard sees';
  end if;
  select t.used_count into v_used from public.ddl_override_tokens t
   where t.id::text = coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') and t.txid = pg_catalog.txid_current();
  if not found or v_used <> 0 then
    raise exception 'SB-874 D2-A preflight: ddl_arm_override is not armed (fresh) in this transaction';
  end if;
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '003008322fcad5251bf77047e62c338e' then 'holder_not_00300832' end,
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from 'c9e68054069c19fe0faaa629237a49fe' then 'ddl_guard' end,
    case when (select pg_catalog.array_agg(c.relname::text || '.' || t.tgname::text || ':' || t.tgenabled::text order by c.relname, t.tgname)
                 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                where not t.tgisinternal and c.relnamespace = 'public'::regnamespace and (c.relname, t.tgname) in (('governance_audit', 'enforce_governance_audit_insert'), ('authority_levels', 'enforce_authority_tables_jason_only'), ('authority_levels', 'enforce_authority_tables_jason_only_truncate'), ('authority_action_map', 'enforce_authority_tables_jason_only'), ('authority_action_map', 'enforce_authority_tables_jason_only_truncate'), ('work_items', 'enforce_ab_authority_floor'), ('work_items', 'enforce_human_approval'), ('work_items', 'trg_enforce_authority_governance'), ('ddl_override_tokens', 'enforce_ddl_override_tokens_write'), ('governance_audit', 'trg_governance_audit_append_only'))) is distinct from array['authority_action_map.enforce_authority_tables_jason_only:O', 'authority_action_map.enforce_authority_tables_jason_only_truncate:O', 'authority_levels.enforce_authority_tables_jason_only:O', 'authority_levels.enforce_authority_tables_jason_only_truncate:O', 'ddl_override_tokens.enforce_ddl_override_tokens_write:O', 'governance_audit.enforce_governance_audit_insert:O', 'governance_audit.trg_governance_audit_append_only:O', 'work_items.enforce_ab_authority_floor:O', 'work_items.enforce_human_approval:O', 'work_items.trg_enforce_authority_governance:O'] then 'trigger_states_not_O' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-874 D2-A preflight failed: %', v_bad;
  end if;
  select count(*) filter (where d.is_violation),
         count(*) filter (where d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%')
    into v_viol, v_pass
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15';
  if v_viol <> 0 or v_pass <> 1 then
    raise exception 'SB-874 D2-A preflight: H15 is not green (% violations, % pass rows)', v_viol, v_pass;
  end if;
end
$pre$;

-- 1 the ten guard triggers fire in every session_replication_role (ALTER TABLE on protected tables: override)
alter table public.governance_audit enable always trigger enforce_governance_audit_insert;
alter table public.authority_levels enable always trigger enforce_authority_tables_jason_only;
alter table public.authority_levels enable always trigger enforce_authority_tables_jason_only_truncate;
alter table public.authority_action_map enable always trigger enforce_authority_tables_jason_only;
alter table public.authority_action_map enable always trigger enforce_authority_tables_jason_only_truncate;
alter table public.work_items enable always trigger enforce_ab_authority_floor;
alter table public.work_items enable always trigger enforce_human_approval;
alter table public.work_items enable always trigger trg_enforce_authority_governance;
alter table public.ddl_override_tokens enable always trigger enforce_ddl_override_tokens_write;
alter table public.governance_audit enable always trigger trg_governance_audit_append_only;

-- 2 H15 pins 'A' for them
do $holder_edit$
declare
  v_def text;
  v_old text[] := array[
    $o0$('public.governance_audit', 'enforce_governance_audit_insert', 'enforce_governance_audit_insert', 'O')$o0$,
    $o1$('public.authority_levels', 'enforce_authority_tables_jason_only', 'enforce_authority_tables_jason_only', 'O')$o1$,
    $o2$('public.authority_levels', 'enforce_authority_tables_jason_only_truncate', 'enforce_authority_tables_jason_only', 'O')$o2$,
    $o3$('public.authority_action_map', 'enforce_authority_tables_jason_only', 'enforce_authority_tables_jason_only', 'O')$o3$,
    $o4$('public.authority_action_map', 'enforce_authority_tables_jason_only_truncate', 'enforce_authority_tables_jason_only', 'O')$o4$,
    $o5$('public.work_items', 'enforce_ab_authority_floor', 'enforce_authority_floor', 'O')$o5$,
    $o6$('public.work_items', 'enforce_human_approval', 'enforce_human_approval', 'O')$o6$,
    $o7$('public.work_items', 'trg_enforce_authority_governance', 'enforce_authority_governance', 'O')$o7$,
    $o8$('public.ddl_override_tokens', 'enforce_ddl_override_tokens_write', 'enforce_ddl_override_tokens_write', 'O')$o8$,
    $o9$('public.governance_audit', 'trg_governance_audit_append_only', 'governance_audit_append_only', 'O')$o9$];
  v_new text[] := array[
    $n0$('public.governance_audit', 'enforce_governance_audit_insert', 'enforce_governance_audit_insert', 'A')$n0$,
    $n1$('public.authority_levels', 'enforce_authority_tables_jason_only', 'enforce_authority_tables_jason_only', 'A')$n1$,
    $n2$('public.authority_levels', 'enforce_authority_tables_jason_only_truncate', 'enforce_authority_tables_jason_only', 'A')$n2$,
    $n3$('public.authority_action_map', 'enforce_authority_tables_jason_only', 'enforce_authority_tables_jason_only', 'A')$n3$,
    $n4$('public.authority_action_map', 'enforce_authority_tables_jason_only_truncate', 'enforce_authority_tables_jason_only', 'A')$n4$,
    $n5$('public.work_items', 'enforce_ab_authority_floor', 'enforce_authority_floor', 'A')$n5$,
    $n6$('public.work_items', 'enforce_human_approval', 'enforce_human_approval', 'A')$n6$,
    $n7$('public.work_items', 'trg_enforce_authority_governance', 'enforce_authority_governance', 'A')$n7$,
    $n8$('public.ddl_override_tokens', 'enforce_ddl_override_tokens_write', 'enforce_ddl_override_tokens_write', 'A')$n8$,
    $n9$('public.governance_audit', 'trg_governance_audit_append_only', 'governance_audit_append_only', 'A')$n9$];
  i integer;
begin
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from '003008322fcad5251bf77047e62c338e' then
    raise exception 'SB-874 D2-A: holder is not 00300832 before the edit';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure);
  for i in 1 .. pg_catalog.array_length(v_old, 1) loop
    if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, v_old[i], ''))) / pg_catalog.length(v_old[i]) <> 1 then
      raise exception 'SB-874 D2-A: holder anchor % not found exactly once', i;
    end if;
    v_def := pg_catalog.replace(v_def, v_old[i], v_new[i]);
  end loop;
  execute v_def;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from '722c9093df64074a94590b76db14f4f1' then
    raise exception 'SB-874 D2-A: holder md5 after the edit is not 722c9093';
  end if;
end
$holder_edit$;

-- 3 the holder pin row naming this transaction's override token (rule E), labelled by basis
insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
select t.work_item_id, 4, 'governance_change',
       case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'JARVIS — Master Orchestrator' else 'Jason Paulsen' end, 'approved',
       'H15 holder pin | public.pe_governance_drift_checks(jsonb,uuid) | md5 722c9093df64074a94590b76db14f4f1 | SB-874 D2-A sb874_d2a_triggers_always: ten guard triggers ENABLE ALWAYS, H15 pins A, pe_governance_drift_checks 00300832 -> 722c9093 | override token ' || t.id::text
       || ' | quote md5 ' || pg_catalog.md5(t.quote) || ' | basis: '
       || case when pg_catalog.md5(t.quote) = 'f5dc18f5f1e55dc85dd50448e802385b' then 'DL-1 standing instruction point 1, TEST build (governance_audit 4d4ad087)' else 'Jason''s words in the token quote' end
  from public.ddl_override_tokens t
 where t.id::text = pg_catalog.current_setting('supabrain.ddl_override') and t.txid = pg_catalog.txid_current();

-- P1 post-check: states, H15, and the replica-mode attacks now refused (each rolled back)
do $post$
declare
  v_bad text; v_fail text[] := '{}'; v_viol integer; v_pass integer; v_wi uuid;
  v_tok text := pg_catalog.current_setting('supabrain.ddl_override');
begin
  select t.work_item_id into v_wi from public.ddl_override_tokens t where t.id::text = v_tok;
  begin
    execute 'set local session_replication_role = replica';
    insert into public.governance_audit (work_item_id, decided_by, decision, notes) values (v_wi, 'Jason Paulsen', 'approved', 'SB-874 D2-A probe: forged Jason row in replica mode');
    v_fail := v_fail || 'forged_jason_row_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-874 P0-2:%$l$ then v_fail := v_fail || ('forged_jason_row:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    insert into public.governance_audit (work_item_id, decided_by, decision, notes) values (v_wi, 'JARVIS — Master Orchestrator', 'approved', 'JARVIS L3 decision | forged in replica mode');
    v_fail := v_fail || 'forged_l3_row_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-874 P0-2:%$l$ then v_fail := v_fail || ('forged_l3_row:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    insert into public.governance_audit (decided_by, decision, notes) values ('Jason Paulsen', 'delegation_on', 'SB-874 kill switch: JARVIS L3 delegation switched ON by Jason in his app (was false) | note: forged');
    v_fail := v_fail || 'forged_kill_switch_row_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-874 P0-2:%$l$ then v_fail := v_fail || ('forged_kill_switch_row:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    update public.governance_audit set decided_by = 'Jason Paulsen' where id = (select a.id from public.governance_audit a order by a.created_at desc limit 1);
    v_fail := v_fail || 'audit_row_rewrite_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$GOV-001 (SB-801)%$l$ then v_fail := v_fail || ('audit_row_rewrite:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    delete from public.governance_audit where id = (select a.id from public.governance_audit a order by a.created_at desc limit 1);
    v_fail := v_fail || 'audit_row_delete_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$GOV-001 (SB-801)%$l$ then v_fail := v_fail || ('audit_row_delete:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    insert into public.ddl_override_tokens (work_item_id, quote, said_at, txid, app) values (v_wi, 'forged', pg_catalog.now(), pg_catalog.txid_current(), 'x');
    v_fail := v_fail || 'token_insert_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-874 D14:%$l$ then v_fail := v_fail || ('token_insert:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    delete from public.ddl_override_tokens where id::text = v_tok;
    v_fail := v_fail || 'token_delete_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-874 D14:%$l$ then v_fail := v_fail || ('token_delete:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    update public.authority_levels set jarvis_delegation_enabled = true where level = 3;
    v_fail := v_fail || 'authority_update_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-874 P0-3:%$l$ then v_fail := v_fail || ('authority_update:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    insert into public.authority_action_map (action_category, default_level) values ('sb874_d2a_probe', 0);
    v_fail := v_fail || 'authority_map_insert_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-874 P0-3:%$l$ then v_fail := v_fail || ('authority_map_insert:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    update public.work_items set authority_level = authority_level - 1 where id = v_wi and authority_level >= 1;
    if not found then raise exception 'SB-874 P0-4: (no level to lower on the arm item)'; end if;
    v_fail := v_fail || 'floor_lowering_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-874 P0-4:%$l$ then v_fail := v_fail || ('floor_lowering:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  begin
    execute 'set local session_replication_role = replica';
    update public.work_items set approval_status = 'approved', approved_by = 'JARVIS — Master Orchestrator', approved_at = pg_catalog.now()
     where id = (select w.id from public.work_items w where w.authority_level >= 3 and w.status not in ('done', 'cancelled') and not coalesce(w.archived, false) and w.approved_by is distinct from 'JARVIS — Master Orchestrator' order by w.id limit 1);
    if not found then raise exception 'SB-769: (no open L3+ ticket to probe)'; end if;
    v_fail := v_fail || 'hand_written_approval_allowed_in_replica_mode'::text;
    raise exception using errcode = 'P0001', message = 'sb874-probe-rollback';
  exception when others then
    if sqlerrm = 'sb874-probe-rollback' then null;
    elsif sqlerrm not like $l$SB-769%$l$ then v_fail := v_fail || ('hand_written_approval:' || sqlstate || ':' || pg_catalog.left(sqlerrm, 60)); end if;
  end;
  if pg_catalog.current_setting('session_replication_role') <> 'origin' then
    v_fail := v_fail || 'replica_mode_leaked'::text;
  end if;
  select count(*) filter (where d.is_violation),
         count(*) filter (where d.subject = 'all' and not d.is_violation and d.detail like 'pass: 32 functions and 17 triggers match the pins%')
    into v_viol, v_pass
    from public.pe_governance_drift_checks(null, '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid) d where d.check_code = 'H15';
  select pg_catalog.concat_ws(', ',
    case when (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.pe_governance_drift_checks(jsonb,uuid)')) is distinct from '722c9093df64074a94590b76db14f4f1' then 'holder_md5' end,
    case when (select pg_catalog.array_agg(c.relname::text || '.' || t.tgname::text || ':' || t.tgenabled::text order by c.relname, t.tgname)
                 from pg_catalog.pg_trigger t join pg_catalog.pg_class c on c.oid = t.tgrelid
                where not t.tgisinternal and c.relnamespace = 'public'::regnamespace and (c.relname, t.tgname) in (('governance_audit', 'enforce_governance_audit_insert'), ('authority_levels', 'enforce_authority_tables_jason_only'), ('authority_levels', 'enforce_authority_tables_jason_only_truncate'), ('authority_action_map', 'enforce_authority_tables_jason_only'), ('authority_action_map', 'enforce_authority_tables_jason_only_truncate'), ('work_items', 'enforce_ab_authority_floor'), ('work_items', 'enforce_human_approval'), ('work_items', 'trg_enforce_authority_governance'), ('ddl_override_tokens', 'enforce_ddl_override_tokens_write'), ('governance_audit', 'trg_governance_audit_append_only'))) is distinct from array['authority_action_map.enforce_authority_tables_jason_only:A', 'authority_action_map.enforce_authority_tables_jason_only_truncate:A', 'authority_levels.enforce_authority_tables_jason_only:A', 'authority_levels.enforce_authority_tables_jason_only_truncate:A', 'ddl_override_tokens.enforce_ddl_override_tokens_write:A', 'governance_audit.enforce_governance_audit_insert:A', 'governance_audit.trg_governance_audit_append_only:A', 'work_items.enforce_ab_authority_floor:A', 'work_items.enforce_human_approval:A', 'work_items.trg_enforce_authority_governance:A'] then 'trigger_states_not_A' end,
    case when (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok) < 11
              or (select t.last_used from public.ddl_override_tokens t where t.id::text = v_tok) not like '%pe_governance_drift_checks%' then 'override_use' end,
    case when pg_catalog.cardinality(v_fail) > 0 then 'replica_proofs(' || pg_catalog.array_to_string(v_fail, ' ') || ')' end,
    case when v_viol <> 0 or v_pass <> 1 then 'h15_not_green(' || v_viol || ' violations, ' || v_pass || ' pass rows)' end)
    into v_bad;
  if coalesce(v_bad, '') <> '' then
    raise exception 'SB-874 D2-A post-check failed: %', v_bad;
  end if;
  raise notice 'SB-874 D2-A build record: ten guard triggers A, pe_governance_drift_checks %, H15 pass 32 functions and 17 triggers, replica-mode probes refused, override used %',
    (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure),
    (select t.used_count from public.ddl_override_tokens t where t.id::text = v_tok);
end
$post$;
;
