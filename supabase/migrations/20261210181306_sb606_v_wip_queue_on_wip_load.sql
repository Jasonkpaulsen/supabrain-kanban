-- ============================================================================
-- SB-606 migration_PROD.sql: sb606_v_wip_queue_on_wip_load, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-10.
-- public.v_wip_queue 46d26236 -> 8f91817e: current_wip = wip_load(build), wip_limit = wip_capacity(build), as enforce_wip_limit. Package 2a272fde.
-- Design: Architect package comment b33d174a (2a272fde, 2026-11-18) on SB-606, rescope 2026-11-08; B15 words/jason-2026-12-10-1019-prompt4v2.txt line 28. Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb606_v_wip_queue_on_wip_load with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-606', true);

-- WORDS (basis words, as SB-889): Jason's own words recorded with public.audit_record_jason_decision on SB-606, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-606 production apply: migration_PROD.sql md5 632f08b7, v_wip_queue 46d26236 to 8f91817e so the queue counts WIP with wip_load and wip_capacity as enforce_wip_limit does; if it goes wrong, roll back with rollback_PROD.sql md5 454f6b44.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-10T12:17:00-05:00'::timestamptz;
  v_id    uuid;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-606: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-606', '46d26236', '8f91817e']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-606: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-606', '46d26236', '8f91817e'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said < pg_catalog.now() - interval '24 hours' or v_said > pg_catalog.now() + interval '5 minutes' then
    raise exception 'SB-606: migration_PROD.sql: said_at % must be within the last 24 hours and at most 5 minutes ahead. Nothing was applied.', v_said using errcode = '22023';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-606: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('65bd9b38-0d11-4502-a0f7-2724c543ce02'::uuid, 1, 'engineering_execution', 'approved', v_quote, v_said,
                                             'SB-606 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-606 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-606: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-606: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-606: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '8d4a520d98a5e3cfad2311588da2556b'
     and l.migration_name ~ '^sb606_v_wip_queue_on_wip_load(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-606): no TEST migration with stored md5 8d4a520d named like ^sb606_v_wip_queue_on_wip_load(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb606_v_wip_queue_on_wip_load_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-606): TEST was rolled back after % (%); re-apply on TEST (sb606_v_wip_queue_on_wip_load_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-606): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb606_v_wip_queue_on_wip_load (SB-606 item 2, rescoped 2026-11-08). public.v_wip_queue 46d26236 -> 8f91817e: current_wip and
-- wip_limit come from wip_load('build', ...) and wip_capacity('build', ...), the calls enforce_wip_limit makes, so the view and the
-- gate share one count. Package 2a272fde (Architect comment b33d174a) verbatim. Columns, types, security_invoker and grants unchanged.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
  v_sp  text;
begin
  v_sp := pg_catalog.current_setting('search_path');
  perform pg_catalog.set_config('search_path', '"$user", public, extensions', true);
  if session_user::text <> 'postgres' then
    raise exception 'SB-606 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_wip_queue'::regclass, true)) is distinct from '46d26236f87268ee37602a7b75d3c908' then
    v_bad := v_bad || ('public.v_wip_queue viewdef is ' || pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_wip_queue'::regclass, true)) || ', expected 46d26236f87268ee37602a7b75d3c908');
  end if;
  if pg_catalog.to_regprocedure('public.wip_load(text,text,uuid,uuid)') is null or pg_catalog.to_regprocedure('public.wip_capacity(text,uuid,text,uuid)') is null then
    v_bad := v_bad || 'wip_load(text,text,uuid,uuid) or wip_capacity(text,uuid,text,uuid) is missing'::text;
  end if;
  if (select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum) from pg_catalog.pg_attribute a where a.attrelid = 'public.v_wip_queue'::regclass and a.attnum > 0 and not a.attisdropped) is distinct from 'id:uuid,user_id:uuid,project_id:uuid,ticket_code:text,title:text,priority:text,assignee:text,blocked_at:timestamp with time zone,queue_age:interval,current_wip:integer,wip_limit:integer,slot_available:boolean' then
    v_bad := v_bad || 'public.v_wip_queue columns are not the 12 expected'::text;
  end if;
  if exists (select 1 from pg_catalog.pg_depend d join pg_catalog.pg_rewrite r on r.oid = d.objid
              where d.refobjid = 'public.v_wip_queue'::regclass and r.ev_class <> 'public.v_wip_queue'::regclass) then
    v_bad := v_bad || 'a view depends on public.v_wip_queue'::text;
  end if;
  perform pg_catalog.set_config('pkg606.acl_before', (select c.relacl::text || ' ' || coalesce(c.reloptions::text, 'null') from pg_catalog.pg_class c where c.oid = 'public.v_wip_queue'::regclass), true);
  perform pg_catalog.set_config('search_path', v_sp, true);
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-606 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$preflight$;

CREATE OR REPLACE VIEW public.v_wip_queue WITH (security_invoker = true) AS
 SELECT w.id,
    w.user_id,
    w.project_id,
    w.ticket_code,
    w.title,
    w.priority,
    w.assignee,
    b.blocked_at,
    now() - b.blocked_at AS queue_age,
    c.current_wip,
    l.wip_limit,
    c.current_wip < l.wip_limit AS slot_available
   FROM public.work_items w
     CROSS JOIN LATERAL ( SELECT
                CASE
                    WHEN pg_input_is_valid(w.meta ->> 'wip_blocked_at'::text, 'timestamptz'::text) THEN (w.meta ->> 'wip_blocked_at'::text)::timestamp with time zone
                    ELSE NULL::timestamp with time zone
                END AS blocked_at) b
     -- SB-606 item 2: same count and limit as enforce_wip_limit (wip_load / wip_capacity, build lane).
     CROSS JOIN LATERAL ( SELECT public.wip_load('build'::text, w.assignee, w.user_id, w.id) AS current_wip) c
     CROSS JOIN LATERAL ( SELECT public.wip_capacity('build'::text, w.assigned_agent_id, w.assignee, w.user_id) AS wip_limit) l
  WHERE w.status = 'on_hold'::text AND w.held_by_gate = 'enforce_wip_limit'::text AND w.archived IS NOT TRUE ;

do $postcheck$
declare
  v_bad text[] := '{}';
  v_sp  text;
begin
  v_sp := pg_catalog.current_setting('search_path');
  perform pg_catalog.set_config('search_path', '"$user", public, extensions', true);
  if pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_wip_queue'::regclass, true)) is distinct from '8f91817e77e28d65f7831cd36217bf23' then
    v_bad := v_bad || ('public.v_wip_queue viewdef is ' || pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_wip_queue'::regclass, true)) || ', expected 8f91817e77e28d65f7831cd36217bf23');
  end if;
  if (select pg_catalog.string_agg(a.attname || ':' || pg_catalog.format_type(a.atttypid, a.atttypmod), ',' order by a.attnum) from pg_catalog.pg_attribute a where a.attrelid = 'public.v_wip_queue'::regclass and a.attnum > 0 and not a.attisdropped) is distinct from 'id:uuid,user_id:uuid,project_id:uuid,ticket_code:text,title:text,priority:text,assignee:text,blocked_at:timestamp with time zone,queue_age:interval,current_wip:integer,wip_limit:integer,slot_available:boolean' then
    v_bad := v_bad || 'public.v_wip_queue columns or types changed'::text;
  end if;
  if (select c.relacl::text || ' ' || coalesce(c.reloptions::text, 'null') from pg_catalog.pg_class c where c.oid = 'public.v_wip_queue'::regclass) is distinct from pg_catalog.current_setting('pkg606.acl_before', true) then
    v_bad := v_bad || ('public.v_wip_queue ACL/reloptions ' || (select c.relacl::text || ' ' || coalesce(c.reloptions::text, 'null') from pg_catalog.pg_class c where c.oid = 'public.v_wip_queue'::regclass) || ' differ from before (' || pg_catalog.current_setting('pkg606.acl_before', true) || ')');
  end if;
  raise notice 'SB-606 build record: public.v_wip_queue viewdef %, %', pg_catalog.md5(pg_catalog.pg_get_viewdef('public.v_wip_queue'::regclass, true)), (select c.relacl::text || ' ' || coalesce(c.reloptions::text, 'null') from pg_catalog.pg_class c where c.oid = 'public.v_wip_queue'::regclass);
  perform pg_catalog.set_config('search_path', v_sp, true);
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-606 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-606 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-606';
  c_wi       constant uuid := '65bd9b38-0d11-4502-a0f7-2724c543ce02';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(relation|view|column|acl):.*public\.v_wip_queue';
  c_objempty constant boolean := false;
  c_unfilled constant text := '632f08b7766d8a71e510a4377d81bd34';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-606/b15', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
