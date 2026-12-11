-- ============================================================================
-- SB-568 migration_PROD.sql: sb568_paged_crm_export, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-10.
-- Paged CRM export: new crm_export_manifest (a4e6c415) and crm_export_page (d9e115b6); crm_export 49435fc3 -> 0486f01f (bounded at 1,000 people / 5,000 interactions). Package aa275743 less its two GRANTs.
-- Design: Architect package comment 80d61b1b (aa275743, 2026-11-24) on SB-568; B15 words/jason-2026-12-10-1019-prompt4v2.txt line 28. Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb568_paged_crm_export with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-568', true);

-- WORDS (basis words, as SB-889): Jason's own words recorded with public.audit_record_jason_decision on SB-568, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-568 production apply: migration_PROD.sql md5 380513b7, crm_export 49435fc3 to 0486f01f (refuses above 1,000 people or 5,000 interactions) plus new crm_export_manifest a4e6c415 and crm_export_page d9e115b6, which stay postgres-only until a GRANT is approved; if it goes wrong, roll back with rollback_PROD.sql md5 3fb8e0cd.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-10T12:17:00-05:00'::timestamptz;
  v_id    uuid;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-568: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-568', '49435fc3', '0486f01f']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-568: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-568', '49435fc3', '0486f01f'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said < pg_catalog.now() - interval '24 hours' or v_said > pg_catalog.now() + interval '5 minutes' then
    raise exception 'SB-568: migration_PROD.sql: said_at % must be within the last 24 hours and at most 5 minutes ahead. Nothing was applied.', v_said using errcode = '22023';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-568: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('4d30abbe-44d0-443a-82e1-e689b672ce2b'::uuid, 1, 'engineering_execution', 'approved', v_quote, v_said,
                                             'SB-568 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-568 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-568: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-568: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-568: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = '1b4cd331565e5131c7be09592f89b042'
     and l.migration_name ~ '^sb568_paged_crm_export(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-568): no TEST migration with stored md5 1b4cd331 named like ^sb568_paged_crm_export(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb568_paged_crm_export_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-568): TEST was rolled back after % (%); re-apply on TEST (sb568_paged_crm_export_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-568): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb568_paged_crm_export (SB-568, ADR-CRM-005 section 4). Package aa275743 (Architect comment 80d61b1b, 2026-11-24),
-- statements verbatim except W1 (create -> create or replace for the two new functions) and W2 (the two GRANT EXECUTE
-- lines are not in this file: the template forbids GRANT). New: crm_export_manifest (audited, prosrc a4e6c415) and
-- crm_export_page (STABLE, bounded, prosrc d9e115b6); crm_export 49435fc3 -> refuses (54000) above 1,000 people or
-- 5,000 interactions (prosrc ce41e5d2). No ddl_guard-protected object.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
  v_sp  text;
begin
  v_sp := pg_catalog.current_setting('search_path');
  perform pg_catalog.set_config('search_path', '"$user", public, extensions', true);
  if session_user::text <> 'postgres' then
    raise exception 'SB-568 preflight: needs a postgres session (session_user %)', session_user;
  end if;
  if (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)')) is distinct from 'e552c4a337c3c2868cfa873aa3048e45'
     or pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)'))) is distinct from '49435fc38511a3bfe99a4d4eb94dfe3a' then
    v_bad := v_bad || ('crm_export is ' || coalesce(pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)'))), 'absent') || ', expected 49435fc38511a3bfe99a4d4eb94dfe3a');
  end if;
  if pg_catalog.to_regprocedure('public.crm_export_manifest(text,boolean,boolean)') is not null and (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_manifest(text,boolean,boolean)')) is distinct from 'a4e6c41510e63f0848ecb8a76d91a62c' then
    v_bad := v_bad || 'crm_export_manifest exists with another body (only a4e6c415 is accepted, from a rolled-back apply)'::text;
  end if;
  if pg_catalog.to_regprocedure('public.crm_export_page(text,uuid,integer,boolean,boolean)') is not null and (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_page(text,uuid,integer,boolean,boolean)')) is distinct from 'd9e115b6fd866de377592a806bf788be' then
    v_bad := v_bad || 'crm_export_page exists with another body (only d9e115b6 is accepted, from a rolled-back apply)'::text;
  end if;
  perform pg_catalog.set_config('pkg568.acl_before', (select x.proacl::text from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)')), true);
  perform pg_catalog.set_config('pkg568.attr_before', (select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner)) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)')), true);
  perform pg_catalog.set_config('search_path', v_sp, true);
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-568 preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$preflight$;

create or replace function public.crm_export_manifest(p_reason text, p_include_restricted boolean default false, p_include_archived boolean default false)
 returns jsonb
 language plpgsql
 set search_path to ''
as $fn$
declare
  v_uid  uuid := auth.uid() ;
  r      boolean := coalesce(p_include_restricted, false) ;
  a      boolean := coalesce(p_include_archived, false) ;
  v_people int; v_cp int; v_adr int; v_dt int; v_f int; v_org int; v_aff int; v_rel int;
  v_itx int; v_prt int; v_act int; v_grp int; v_tag int;
  v_rf int; v_ri int; v_ra int; v_arch int;
begin
  if v_uid is null then
    raise exception 'CRM export needs a signed-in owner' using errcode = '42501';
  end if;
  if p_reason is null or p_reason !~ '^[a-z0-9_]{3,64}$' then
    raise exception 'CRM export needs a reason code (snake_case, 3-64 chars)' using errcode = '22023';
  end if;

  select count(*) into v_people from public.crm_people p where p.user_id = v_uid and (a or not p.archived) ;
  select count(*) into v_arch from public.crm_people p where p.user_id = v_uid and p.archived and not a;
  select count(*) into v_cp from public.crm_contact_points c
    join public.crm_people p on p.id = c.person_id and p.user_id = v_uid and (a or not p.archived)
   where c.user_id = v_uid and (a or not c.archived) ;
  select count(*) into v_adr from public.crm_addresses d
    join public.crm_people p on p.id = d.person_id and p.user_id = v_uid and (a or not p.archived)
   where d.user_id = v_uid and (a or not d.archived) ;
  select count(*) into v_dt from public.crm_important_dates d
    join public.crm_people p on p.id = d.person_id and p.user_id = v_uid and (a or not p.archived)
   where d.user_id = v_uid and (a or not d.archived) ;
  select count(*) into v_f from public.crm_facts f
    join public.crm_people p on p.id = f.person_id and p.user_id = v_uid and (a or not p.archived)
   where f.user_id = v_uid and (a or not f.archived) and (r or f.sensitivity in ('normal','private')) ;
  select count(*) into v_org from public.crm_organizations o where o.user_id = v_uid and (a or not o.archived) ;
  select count(*) into v_aff from public.crm_affiliations x
    join public.crm_people p on p.id = x.person_id and p.user_id = v_uid and (a or not p.archived)
    join public.crm_organizations o on o.id = x.organization_id and o.user_id = v_uid and (a or not o.archived)
   where x.user_id = v_uid and (a or not x.archived) ;
  select count(*) into v_rel from public.crm_person_relationships x
    join public.crm_people p1 on p1.id = x.person_id and p1.user_id = v_uid and (a or not p1.archived)
    join public.crm_people p2 on p2.id = x.related_person_id and p2.user_id = v_uid and (a or not p2.archived)
    join public.crm_relationship_types t on t.id = x.relationship_type_id
   where x.user_id = v_uid and (a or not x.archived) ;
  select count(*) into v_itx from public.crm_interactions i
   where i.user_id = v_uid and (a or not i.archived) and (r or i.sensitivity in ('normal','private')) ;
  select count(*) into v_prt from public.crm_interaction_participants ip
    join public.crm_interactions i on i.id = ip.interaction_id and i.user_id = v_uid and (a or not i.archived)
         and (r or i.sensitivity in ('normal','private'))
   where ip.user_id = v_uid and (a or not ip.archived)
     and (ip.person_id is null or exists (select 1 from public.crm_people p where p.id = ip.person_id and p.user_id = v_uid and (a or not p.archived)))
     and (ip.organization_id is null or exists (select 1 from public.crm_organizations o where o.id = ip.organization_id and o.user_id = v_uid and (a or not o.archived))) ;
  select count(*) into v_act from public.crm_actions x
   where x.user_id = v_uid and (a or not x.archived) and (r or x.sensitivity in ('normal','private'))
     and (x.person_id is null or exists (select 1 from public.crm_people p where p.id = x.person_id and p.user_id = v_uid and (a or not p.archived)))
     and (x.organization_id is null or exists (select 1 from public.crm_organizations o where o.id = x.organization_id and o.user_id = v_uid and (a or not o.archived)))
     and (x.interaction_id is null or exists (select 1 from public.crm_interactions i where i.id = x.interaction_id and i.user_id = v_uid and (a or not i.archived) and (r or i.sensitivity in ('normal','private')))) ;
  select count(*) into v_grp from public.crm_groups g where g.user_id = v_uid and (a or not g.archived) ;
  select count(*) into v_tag from public.crm_tags t where t.user_id = v_uid and (a or not t.archived) ;

  select count(*) into v_rf from public.crm_facts f
    join public.crm_people p on p.id = f.person_id and p.user_id = v_uid and (a or not p.archived)
   where f.user_id = v_uid and (a or not f.archived) and f.sensitivity in ('sensitive','highly_sensitive') ;
  select count(*) into v_ri from public.crm_interactions i
   where i.user_id = v_uid and (a or not i.archived) and i.sensitivity in ('sensitive','highly_sensitive') ;
  select count(*) into v_ra from public.crm_actions x
   where x.user_id = v_uid and (a or not x.archived) and x.sensitivity in ('sensitive','highly_sensitive') ;

  -- Audit before data, exactly as crm_export does.
  perform public.crm_audit('export', 'crm_people', null, v_people, 'succeeded', p_reason, null, v_uid) ;
  if r and v_rf + v_ri + v_ra > 0 then
    perform public.crm_audit('restricted_read', 'crm_people', null, v_rf + v_ri + v_ra, 'succeeded', p_reason, null, v_uid) ;
  end if;

  return jsonb_build_object(
    'format', 'crm.export.v1',
    'mode', 'paged',
    'exported_at', now(),
    'include_restricted', r,
    'include_archived', a,
    'max_page_size', 500,
    'sections', jsonb_build_array('people','organizations','affiliations','relationships','interactions','actions','groups','tags'),
    'counts', jsonb_build_object(
       'people', v_people, 'contact_points', v_cp, 'addresses', v_adr, 'important_dates', v_dt,
       'facts', v_f, 'organizations', v_org, 'affiliations', v_aff, 'relationships', v_rel,
       'interactions', v_itx, 'participants', v_prt, 'actions', v_act, 'groups', v_grp, 'tags', v_tag),
    'omitted', jsonb_build_object(
       'restricted_facts',        case when r then 0 else v_rf end,
       'restricted_interactions', case when r then 0 else v_ri end,
       'restricted_actions',      case when r then 0 else v_ra end,
       'archived_people',         v_arch)) ;
end $fn$;

create or replace function public.crm_export_page(p_section text, p_after_id uuid default null, p_page_size integer default 500, p_include_restricted boolean default false, p_include_archived boolean default false)
 returns jsonb
 language plpgsql
 stable
 set search_path to ''
as $fn$
declare
  v_uid uuid := auth.uid() ;
  r     boolean := coalesce(p_include_restricted, false) ;
  a     boolean := coalesce(p_include_archived, false) ;
  v_n   integer := coalesce(p_page_size, 500) ;
  v_items jsonb;
  v_cnt   integer;
  v_last  uuid;
begin
  if v_uid is null then
    raise exception 'CRM export needs a signed-in owner' using errcode = '42501';
  end if;
  if v_n < 1 or v_n > 500 then
    raise exception 'page_size must be between 1 and 500 (got %)', v_n using errcode = '22023';
  end if;

  if p_section = 'people' then
    with pg as (
      select p.* from public.crm_people p
       where p.user_id = v_uid and (a or not p.archived) and (p_after_id is null or p.id > p_after_id)
       order by p.id limit v_n
    )
    select coalesce(jsonb_agg((to_jsonb(p) - 'user_id' - 'name_normalized') || jsonb_build_object(
             'contact_points', coalesce((select jsonb_agg(to_jsonb(c) - 'user_id' - 'value_normalized' order by c.kind, c.created_at, c.id)
                                           from public.crm_contact_points c
                                          where c.person_id = p.id and c.user_id = v_uid and (a or not c.archived)), '[]'::jsonb),
             'addresses', coalesce((select jsonb_agg(to_jsonb(d) - 'user_id' order by d.created_at, d.id)
                                      from public.crm_addresses d
                                     where d.person_id = p.id and d.user_id = v_uid and (a or not d.archived)), '[]'::jsonb),
             'important_dates', coalesce((select jsonb_agg(to_jsonb(d) - 'user_id' order by d.month, d.day, d.id)
                                            from public.crm_important_dates d
                                           where d.person_id = p.id and d.user_id = v_uid and (a or not d.archived)), '[]'::jsonb),
             'facts', coalesce((select jsonb_agg(to_jsonb(f) - 'user_id' - 'search_tsv' order by f.created_at, f.id)
                                  from public.crm_facts f
                                 where f.person_id = p.id and f.user_id = v_uid and (a or not f.archived)
                                   and (r or f.sensitivity in ('normal','private'))), '[]'::jsonb),
             'tags', coalesce((select jsonb_agg(jsonb_build_object('tag_id', t.id, 'name', t.name) order by t.name, t.id)
                                 from public.crm_entity_tags e
                                 join public.crm_tags t on t.id = e.tag_id and t.user_id = v_uid
                                where e.person_id = p.id and e.user_id = v_uid and (a or (not e.archived and not t.archived))), '[]'::jsonb),
             'groups', coalesce((select jsonb_agg(jsonb_build_object('group_id', g.id, 'name', g.name, 'role', m.role) order by g.name, g.id)
                                   from public.crm_group_members m
                                   join public.crm_groups g on g.id = m.group_id and g.user_id = v_uid
                                  where m.person_id = p.id and m.user_id = v_uid and (a or (not m.archived and not g.archived))), '[]'::jsonb))
           order by p.id), '[]'::jsonb), count(*), (array_agg(p.id order by p.id desc))[1]
      into v_items, v_cnt, v_last
      from pg p;

  elsif p_section = 'organizations' then
    with pg as (
      select o.* from public.crm_organizations o
       where o.user_id = v_uid and (a or not o.archived) and (p_after_id is null or o.id > p_after_id)
       order by o.id limit v_n
    )
    select coalesce(jsonb_agg((to_jsonb(o) - 'user_id' - 'name_normalized') || jsonb_build_object(
             'tags', coalesce((select jsonb_agg(jsonb_build_object('tag_id', t.id, 'name', t.name) order by t.name, t.id)
                                 from public.crm_entity_tags e
                                 join public.crm_tags t on t.id = e.tag_id and t.user_id = v_uid
                                where e.organization_id = o.id and e.user_id = v_uid and (a or (not e.archived and not t.archived))), '[]'::jsonb))
           order by o.id), '[]'::jsonb), count(*), (array_agg(o.id order by o.id desc))[1]
      into v_items, v_cnt, v_last
      from pg o;

  elsif p_section = 'affiliations' then
    with pg as (
      select x.* from public.crm_affiliations x
        join public.crm_people p on p.id = x.person_id and p.user_id = v_uid and (a or not p.archived)
        join public.crm_organizations o on o.id = x.organization_id and o.user_id = v_uid and (a or not o.archived)
       where x.user_id = v_uid and (a or not x.archived) and (p_after_id is null or x.id > p_after_id)
       order by x.id limit v_n
    )
    select coalesce(jsonb_agg(to_jsonb(x) - 'user_id' order by x.id), '[]'::jsonb), count(*), (array_agg(x.id order by x.id desc))[1]
      into v_items, v_cnt, v_last
      from pg x;

  elsif p_section = 'relationships' then
    with pg as (
      select x.*, t.code as type_code, t.label as type_label from public.crm_person_relationships x
        join public.crm_people p1 on p1.id = x.person_id and p1.user_id = v_uid and (a or not p1.archived)
        join public.crm_people p2 on p2.id = x.related_person_id and p2.user_id = v_uid and (a or not p2.archived)
        join public.crm_relationship_types t on t.id = x.relationship_type_id
       where x.user_id = v_uid and (a or not x.archived) and (p_after_id is null or x.id > p_after_id)
       order by x.id limit v_n
    )
    select coalesce(jsonb_agg(to_jsonb(x) - 'user_id' order by x.id), '[]'::jsonb), count(*), (array_agg(x.id order by x.id desc))[1]
      into v_items, v_cnt, v_last
      from pg x;

  elsif p_section = 'interactions' then
    with pg as (
      select i.* from public.crm_interactions i
       where i.user_id = v_uid and (a or not i.archived) and (r or i.sensitivity in ('normal','private'))
         and (p_after_id is null or i.id > p_after_id)
       order by i.id limit v_n
    )
    select coalesce(jsonb_agg((to_jsonb(i) - 'user_id' - 'search_tsv') || jsonb_build_object(
             'participants', coalesce((select jsonb_agg(to_jsonb(ip) - 'user_id' order by ip.created_at, ip.id)
                                         from public.crm_interaction_participants ip
                                        where ip.interaction_id = i.id and ip.user_id = v_uid and (a or not ip.archived)
                                          and (ip.person_id is null or exists (select 1 from public.crm_people p where p.id = ip.person_id and p.user_id = v_uid and (a or not p.archived)))
                                          and (ip.organization_id is null or exists (select 1 from public.crm_organizations o where o.id = ip.organization_id and o.user_id = v_uid and (a or not o.archived)))), '[]'::jsonb))
           order by i.id), '[]'::jsonb), count(*), (array_agg(i.id order by i.id desc))[1]
      into v_items, v_cnt, v_last
      from pg i;

  elsif p_section = 'actions' then
    with pg as (
      select x.* from public.crm_actions x
       where x.user_id = v_uid and (a or not x.archived) and (r or x.sensitivity in ('normal','private'))
         and (x.person_id is null or exists (select 1 from public.crm_people p where p.id = x.person_id and p.user_id = v_uid and (a or not p.archived)))
         and (x.organization_id is null or exists (select 1 from public.crm_organizations o where o.id = x.organization_id and o.user_id = v_uid and (a or not o.archived)))
         and (x.interaction_id is null or exists (select 1 from public.crm_interactions i where i.id = x.interaction_id and i.user_id = v_uid and (a or not i.archived) and (r or i.sensitivity in ('normal','private'))))
         and (p_after_id is null or x.id > p_after_id)
       order by x.id limit v_n
    )
    select coalesce(jsonb_agg(to_jsonb(x) - 'user_id' order by x.id), '[]'::jsonb), count(*), (array_agg(x.id order by x.id desc))[1]
      into v_items, v_cnt, v_last
      from pg x;

  elsif p_section = 'groups' then
    with pg as (
      select g.* from public.crm_groups g
       where g.user_id = v_uid and (a or not g.archived) and (p_after_id is null or g.id > p_after_id)
       order by g.id limit v_n
    )
    select coalesce(jsonb_agg(to_jsonb(g) - 'user_id' order by g.id), '[]'::jsonb), count(*), (array_agg(g.id order by g.id desc))[1]
      into v_items, v_cnt, v_last
      from pg g;

  elsif p_section = 'tags' then
    with pg as (
      select t.* from public.crm_tags t
       where t.user_id = v_uid and (a or not t.archived) and (p_after_id is null or t.id > p_after_id)
       order by t.id limit v_n
    )
    select coalesce(jsonb_agg(to_jsonb(t) - 'user_id' order by t.id), '[]'::jsonb), count(*), (array_agg(t.id order by t.id desc))[1]
      into v_items, v_cnt, v_last
      from pg t;

  else
    raise exception 'unknown export section % (people, organizations, affiliations, relationships, interactions, actions, groups, tags)', p_section
      using errcode = '22023';
  end if;

  return jsonb_build_object(
    'format', 'crm.export.v1',
    'section', p_section,
    'after_id', p_after_id,
    'page_size', v_n,
    'count', v_cnt,
    'items', v_items,
    'next_after_id', case when v_cnt = v_n then v_last else null end) ;
end $fn$;

revoke all on function public.crm_export_manifest(text, boolean, boolean) from public, anon ;
revoke all on function public.crm_export_page(text, uuid, integer, boolean, boolean) from public, anon ;

-- W2: the package's two 'grant execute ... to authenticated, service_role' lines are not carried (template: no GRANT).

CREATE OR REPLACE FUNCTION public.crm_export(p_reason text, p_include_restricted boolean DEFAULT false, p_include_archived boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare
  v_uid    uuid := auth.uid() ;
  r        boolean := coalesce(p_include_restricted, false) ;
  a        boolean := coalesce(p_include_archived, false) ;
  v_people int;
  v_rf     int;
  v_ri     int;
  v_ra     int;
  v_arch   int;
  v_itx    int;
  v_doc    jsonb;
begin
  if v_uid is null then
    raise exception 'CRM export needs a signed-in owner' using errcode = '42501';
  end if;
  if p_reason is null or p_reason !~ '^[a-z0-9_]{3,64}$' then
    raise exception 'CRM export needs a reason code (snake_case, 3-64 chars)' using errcode = '22023';
  end if;

  select count(*) into v_people from public.crm_people p where p.user_id = v_uid and (a or not p.archived) ;
  select count(*) into v_itx from public.crm_interactions i where i.user_id = v_uid and (a or not i.archived) ;
  if v_people > 1000 or v_itx > 5000 then
    raise exception 'crm_export is limited to 1000 people and 5000 interactions (owner has % and %)', v_people, v_itx
      using errcode = '54000', hint = 'Use crm_export_manifest(reason) and then crm_export_page(section, after_id, page_size <= 500).';
  end if;
  select count(*) into v_arch from public.crm_people p where p.user_id = v_uid and p.archived and not a;

  -- Restricted rows that belong to exported records (counted either way: omitted, or
  -- included and audited as a restricted read).
  select count(*) into v_rf from public.crm_facts f
    join public.crm_people p on p.id = f.person_id and p.user_id = v_uid and (a or not p.archived)
   where f.user_id = v_uid and (a or not f.archived) and f.sensitivity in ('sensitive','highly_sensitive') ;
  select count(*) into v_ri from public.crm_interactions i
   where i.user_id = v_uid and (a or not i.archived) and i.sensitivity in ('sensitive','highly_sensitive') ;
  select count(*) into v_ra from public.crm_actions x
   where x.user_id = v_uid and (a or not x.archived) and x.sensitivity in ('sensitive','highly_sensitive') ;

  -- Audit before data: if either insert fails, nothing is returned.
  perform public.crm_audit('export', 'crm_people', null, v_people, 'succeeded', p_reason, null, v_uid) ;
  if r and v_rf + v_ri + v_ra > 0 then
    perform public.crm_audit('restricted_read', 'crm_people', null, v_rf + v_ri + v_ra, 'succeeded', p_reason, null, v_uid) ;
  end if;

  with
  ppl as (
    select p.* from public.crm_people p where p.user_id = v_uid and (a or not p.archived)
  ),
  cps as (
    select c.person_id, jsonb_agg(to_jsonb(c) - 'user_id' - 'value_normalized' order by c.kind, c.created_at, c.id) j, count(*) n
      from public.crm_contact_points c join ppl on ppl.id = c.person_id
     where c.user_id = v_uid and (a or not c.archived)
     group by c.person_id
  ),
  adr as (
    select d.person_id, jsonb_agg(to_jsonb(d) - 'user_id' order by d.created_at, d.id) j, count(*) n
      from public.crm_addresses d join ppl on ppl.id = d.person_id
     where d.user_id = v_uid and (a or not d.archived)
     group by d.person_id
  ),
  dts as (
    select d.person_id, jsonb_agg(to_jsonb(d) - 'user_id' order by d.month, d.day, d.id) j, count(*) n
      from public.crm_important_dates d join ppl on ppl.id = d.person_id
     where d.user_id = v_uid and (a or not d.archived)
     group by d.person_id
  ),
  fct as (
    select f.person_id, jsonb_agg(to_jsonb(f) - 'user_id' - 'search_tsv' order by f.created_at, f.id) j, count(*) n
      from public.crm_facts f join ppl on ppl.id = f.person_id
     where f.user_id = v_uid and (a or not f.archived) and (r or f.sensitivity in ('normal','private'))
     group by f.person_id
  ),
  ptg as (
    select e.person_id, jsonb_agg(jsonb_build_object('tag_id', t.id, 'name', t.name) order by t.name, t.id) j, count(*) n
      from public.crm_entity_tags e
      join ppl on ppl.id = e.person_id
      join public.crm_tags t on t.id = e.tag_id and t.user_id = v_uid
     where e.user_id = v_uid and (a or (not e.archived and not t.archived))
     group by e.person_id
  ),
  pgr as (
    select m.person_id, jsonb_agg(jsonb_build_object('group_id', g.id, 'name', g.name, 'role', m.role) order by g.name, g.id) j, count(*) n
      from public.crm_group_members m
      join ppl on ppl.id = m.person_id
      join public.crm_groups g on g.id = m.group_id and g.user_id = v_uid
     where m.user_id = v_uid and (a or (not m.archived and not g.archived))
     group by m.person_id
  ),
  people_j as (
    select coalesce(jsonb_agg((to_jsonb(p) - 'user_id' - 'name_normalized') || jsonb_build_object(
             'contact_points',  coalesce(cps.j, '[]'::jsonb),
             'addresses',       coalesce(adr.j, '[]'::jsonb),
             'important_dates', coalesce(dts.j, '[]'::jsonb),
             'facts',           coalesce(fct.j, '[]'::jsonb),
             'tags',            coalesce(ptg.j, '[]'::jsonb),
             'groups',          coalesce(pgr.j, '[]'::jsonb))
           order by p.display_name, p.id), '[]'::jsonb) j,
           count(*) n, coalesce(sum(cps.n), 0) n_cp, coalesce(sum(adr.n), 0) n_adr, coalesce(sum(dts.n), 0) n_dt,
           coalesce(sum(fct.n), 0) n_f
      from ppl p
      left join cps on cps.person_id = p.id
      left join adr on adr.person_id = p.id
      left join dts on dts.person_id = p.id
      left join fct on fct.person_id = p.id
      left join ptg on ptg.person_id = p.id
      left join pgr on pgr.person_id = p.id
  ),
  org as (
    select o.* from public.crm_organizations o where o.user_id = v_uid and (a or not o.archived)
  ),
  otg as (
    select e.organization_id, jsonb_agg(jsonb_build_object('tag_id', t.id, 'name', t.name) order by t.name, t.id) j
      from public.crm_entity_tags e
      join org on org.id = e.organization_id
      join public.crm_tags t on t.id = e.tag_id and t.user_id = v_uid
     where e.user_id = v_uid and (a or (not e.archived and not t.archived))
     group by e.organization_id
  ),
  org_j as (
    select coalesce(jsonb_agg((to_jsonb(o) - 'user_id' - 'name_normalized') || jsonb_build_object('tags', coalesce(otg.j, '[]'::jsonb))
           order by o.name, o.id), '[]'::jsonb) j, count(*) n
      from org o left join otg on otg.organization_id = o.id
  ),
  aff_j as (
    select coalesce(jsonb_agg(to_jsonb(x) - 'user_id' order by x.created_at, x.id), '[]'::jsonb) j, count(*) n
      from public.crm_affiliations x
      join ppl on ppl.id = x.person_id
      join org on org.id = x.organization_id
     where x.user_id = v_uid and (a or not x.archived)
  ),
  rel_j as (
    select coalesce(jsonb_agg((to_jsonb(x) - 'user_id') || jsonb_build_object('type_code', t.code, 'type_label', t.label)
           order by x.created_at, x.id), '[]'::jsonb) j, count(*) n
      from public.crm_person_relationships x
      join ppl p1 on p1.id = x.person_id
      join ppl p2 on p2.id = x.related_person_id
      join public.crm_relationship_types t on t.id = x.relationship_type_id
     where x.user_id = v_uid and (a or not x.archived)
  ),
  itx as (
    select i.* from public.crm_interactions i
     where i.user_id = v_uid and (a or not i.archived) and (r or i.sensitivity in ('normal','private'))
  ),
  prt as (
    select ip.interaction_id, jsonb_agg(to_jsonb(ip) - 'user_id' order by ip.created_at, ip.id) j, count(*) n
      from public.crm_interaction_participants ip
      join itx on itx.id = ip.interaction_id
      left join ppl on ppl.id = ip.person_id
      left join org on org.id = ip.organization_id
     where ip.user_id = v_uid and (a or not ip.archived)
       and (ip.person_id is null or ppl.id is not null)
       and (ip.organization_id is null or org.id is not null)
     group by ip.interaction_id
  ),
  itx_j as (
    select coalesce(jsonb_agg((to_jsonb(i) - 'user_id' - 'search_tsv') || jsonb_build_object('participants', coalesce(prt.j, '[]'::jsonb))
           order by i.occurred_at, i.id), '[]'::jsonb) j, count(*) n, coalesce(sum(prt.n), 0) n_p
      from itx i left join prt on prt.interaction_id = i.id
  ),
  act_j as (
    select coalesce(jsonb_agg(to_jsonb(x) - 'user_id' order by x.created_at, x.id), '[]'::jsonb) j, count(*) n
      from public.crm_actions x
     where x.user_id = v_uid and (a or not x.archived) and (r or x.sensitivity in ('normal','private'))
       and (x.person_id is null or exists (select 1 from ppl where ppl.id = x.person_id))
       and (x.organization_id is null or exists (select 1 from org where org.id = x.organization_id))
       and (x.interaction_id is null or exists (select 1 from itx where itx.id = x.interaction_id))
  ),
  grp_j as (
    select coalesce(jsonb_agg(to_jsonb(g) - 'user_id' order by g.name, g.id), '[]'::jsonb) j, count(*) n
      from public.crm_groups g where g.user_id = v_uid and (a or not g.archived)
  ),
  tag_j as (
    select coalesce(jsonb_agg(to_jsonb(t) - 'user_id' order by t.name, t.id), '[]'::jsonb) j, count(*) n
      from public.crm_tags t where t.user_id = v_uid and (a or not t.archived)
  )
  select jsonb_build_object(
           'format', 'crm.export.v1',
           'exported_at', now(),
           'include_restricted', r,
           'include_archived', a,
           'counts', jsonb_build_object(
              'people', pj.n, 'contact_points', pj.n_cp, 'addresses', pj.n_adr, 'important_dates', pj.n_dt,
              'facts', pj.n_f, 'organizations', oj.n, 'affiliations', aj.n, 'relationships', rj.n,
              'interactions', ij.n, 'participants', ij.n_p, 'actions', xj.n, 'groups', gj.n, 'tags', tj.n),
           'omitted', jsonb_build_object(
              'restricted_facts',        case when r then 0 else v_rf end,
              'restricted_interactions', case when r then 0 else v_ri end,
              'restricted_actions',      case when r then 0 else v_ra end,
              'archived_people',         v_arch),
           'people', pj.j, 'organizations', oj.j, 'affiliations', aj.j, 'relationships', rj.j,
           'interactions', ij.j, 'actions', xj.j, 'groups', gj.j, 'tags', tj.j)
    into v_doc
    from people_j pj, org_j oj, aff_j aj, rel_j rj, itx_j ij, act_j xj, grp_j gj, tag_j tj;

  return v_doc;
end $function$ ;

do $postcheck$
declare
  v_bad text[] := '{}';
  v_sp  text;
begin
  v_sp := pg_catalog.current_setting('search_path');
  perform pg_catalog.set_config('search_path', '"$user", public, extensions', true);
  if (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)')) is distinct from 'ce41e5d2230b0d7669a4618b87915fb3' then v_bad := v_bad || 'crm_export prosrc is not ce41e5d2'::text; end if;
  if (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_manifest(text,boolean,boolean)')) is distinct from 'a4e6c41510e63f0848ecb8a76d91a62c' then v_bad := v_bad || 'crm_export_manifest prosrc is not a4e6c415'::text; end if;
  if (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_page(text,uuid,integer,boolean,boolean)')) is distinct from 'd9e115b6fd866de377592a806bf788be' then v_bad := v_bad || 'crm_export_page prosrc is not d9e115b6'::text; end if;
  if pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)'))) is distinct from '0486f01fbed709cafd82ebc9ed3528ff' then
    v_bad := v_bad || ('crm_export pg_get_functiondef is ' || pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)'))) || ', expected 0486f01fbed709cafd82ebc9ed3528ff (package aa275743 TC-SB568-1)');
  end if;
  if (select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner)) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_manifest(text,boolean,boolean)')) is distinct from 'f|{"search_path=\"\""}|v|f|u|postgres'
     or (select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner)) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_page(text,uuid,integer,boolean,boolean)')) is distinct from 'f|{"search_path=\"\""}|s|f|u|postgres' then
    v_bad := v_bad || ('new function attributes: manifest ' || coalesce((select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner)) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_manifest(text,boolean,boolean)')), 'absent') || ', page ' || coalesce((select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner)) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_page(text,uuid,integer,boolean,boolean)')), 'absent'));
  end if;
  if exists (select 1 from pg_catalog.pg_proc x, pg_catalog.aclexplode(coalesce(x.proacl, pg_catalog.acldefault('f', x.proowner))) a
              where x.oid in (pg_catalog.to_regprocedure('public.crm_export_manifest(text,boolean,boolean)'), pg_catalog.to_regprocedure('public.crm_export_page(text,uuid,integer,boolean,boolean)'))
                and a.privilege_type = 'EXECUTE' and (a.grantee = 0 or a.grantee = 'anon'::regrole)) then
    v_bad := v_bad || 'PUBLIC or anon can execute a new crm_export_ function'::text;
  end if;
  if (select x.proacl::text from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)')) is distinct from pg_catalog.current_setting('pkg568.acl_before', true)
     or (select pg_catalog.concat_ws('|', x.prosecdef, x.proconfig::text, x.provolatile, x.proleakproof, x.proparallel, pg_catalog.pg_get_userbyid(x.proowner)) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)')) is distinct from pg_catalog.current_setting('pkg568.attr_before', true) then
    v_bad := v_bad || 'crm_export ACL or attributes changed'::text;
  end if;
  raise notice 'SB-568 build record: crm_export % (functiondef %), crm_export_manifest % acl %, crm_export_page % acl %',
    (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)')), pg_catalog.md5(pg_catalog.pg_get_functiondef(pg_catalog.to_regprocedure('public.crm_export(text,boolean,boolean)'))),
    (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_manifest(text,boolean,boolean)')), (select x.proacl::text from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_manifest(text,boolean,boolean)')),
    (select pg_catalog.md5(x.prosrc) from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_page(text,uuid,integer,boolean,boolean)')), (select x.proacl::text from pg_catalog.pg_proc x where x.oid = pg_catalog.to_regprocedure('public.crm_export_page(text,uuid,integer,boolean,boolean)'));
  perform pg_catalog.set_config('search_path', v_sp, true);
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-568 post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-568 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-568';
  c_wi       constant uuid := '4d30abbe-44d0-443a-82e1-e689b672ce2b';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl):.*public\.crm_export(_manifest|_page)?\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := '380513b70afbe1c30bfe3d9dade81f4d';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-568/b15', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
