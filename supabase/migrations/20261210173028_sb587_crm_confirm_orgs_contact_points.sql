-- ============================================================================
-- SB-587 migration_PROD.sql: sb587_crm_confirm_orgs_contact_points, PRODUCTION template (hzqqvbvhnzmgqivfigej). NOT APPLIED. Builder: Supabase Platform Engineer (cf702c67), 2026-12-10.
-- crm_steward_run d76d08fa -> 0036d89b: confirm rules org_affiliation_corroborated and cp_person_confirmed (ADR-CRM-006 section 3 amendment).
-- Design: spec sprint_l3/prompt2/docs/SB-587-spec-2026-12-09.md 66a2c666 (ADR-CRM-006 section 3 amendment), Jason B5 2026-12-10 10:19 ET (L3). Built from process/package-template (SB-887). Basis words.
-- Order: authority (words) -> env gate -> F1 SB-868 pre-apply -> shared body -> F2-PROD same-transaction annotation (last).
-- Fill every placeholder with the template's fill.py (Jason's words verbatim from a words file and when he said them, or the
-- binding id; and this file's own unfilled md5). Unfilled, the first block refuses and nothing is written.
-- As ONE migration named sb587_crm_confirm_orgs_contact_points with apply_migration, attended (never cloud:), between slots.
-- Between the SHARED BODY markers this file is byte-identical to migration_TEST.sql.
-- ============================================================================
select pg_catalog.set_config('application_name', 'attended:SB-587', true);

-- WORDS (basis words, as SB-889): Jason's own words recorded with public.audit_record_jason_decision on SB-587, for an
-- L4 change that touches no ddl_guard-protected object. Fill the two bracketed placeholders with fill.py.
do $words$
declare
  v_quote text := nullif($w$I approve the SB-587 production apply: migration_PROD.sql md5 0957f228, crm_steward_run d76d08fa to 0036d89b with the org_affiliation_corroborated and cp_person_confirmed confirmation rules (ADR-CRM-006 section 3 amendment), restricted contact points staying with me; if a confirmation goes wrong, roll back with rollback_PROD.sql md5 84059588.$w$, '<JASON' || '_APPLY_WORDS>');
  v_said  timestamptz := '2026-12-10T12:17:00-05:00'::timestamptz;
  v_id    uuid;
begin
  if public.is_blank_text(v_quote) then
    raise exception 'SB-587: migration_PROD.sql is not filled with Jason''s words. Nothing was applied.' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(array['SB-587', 'd76d08fa', '0036d89b']) n (s) where pg_catalog.strpos(v_quote, n.s) = 0) then
    raise exception 'SB-587: migration_PROD.sql: Jason''s words must name %. Nothing was applied.', pg_catalog.array_to_string(array['SB-587', 'd76d08fa', '0036d89b'], ', ') using errcode = '22023';
  end if;
  if v_said is null or v_said < pg_catalog.now() - interval '24 hours' or v_said > pg_catalog.now() + interval '5 minutes' then
    raise exception 'SB-587: migration_PROD.sql: said_at % must be within the last 24 hours and at most 5 minutes ahead. Nothing was applied.', v_said using errcode = '22023';
  end if;
  if public.phb_dl1_quote_class(v_quote) <> 'other' then
    raise exception 'SB-587: migration_PROD.sql: production needs Jason''s own words, not the DL-1 text or text close to it. Nothing was applied.' using errcode = '22023';
  end if;
  v_id := public.audit_record_jason_decision('b493835f-6099-4da9-92ec-72042ff7ebb8'::uuid, 3, 'schema_change_minor', 'approved', v_quote, v_said,
                                             'SB-587 production apply: migration_PROD.sql');
  perform pg_catalog.set_config('sb887.words_audit', v_id::text, true);
  perform pg_catalog.set_config('sb887.words_quote', v_quote, true);
  raise notice 'SB-587 words recorded: governance_audit %', v_id;
end
$words$;

do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null or public.phb_is_test_env() then
    raise exception 'SB-587: migration_PROD.sql refused, _env.marker exists or phb_is_test_env() (this is TEST, or a marker was created on production: report it). Nothing was applied.';
  end if;
  if (select c.system_identifier from pg_catalog.pg_control_system() c) is distinct from 7606130613603586966::bigint then
    raise exception 'SB-587: migration_PROD.sql refused, system identifier % is not production''s (7606130613603586966); rebuild if production was re-created. Nothing was applied.', (select c.system_identifier from pg_catalog.pg_control_system() c);
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '891d5409e2ef81776d2dc134a75072d2'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamptz)')) is distinct from 'a317ad603219350b0a763c18cf6fc6f0'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_dl1_quote_class(text)')) is distinct from '13a4628e079995c309cda873c8ca2f76' then
    raise exception 'SB-587: migration_PROD.sql refused, the production guard stack is not ddl_guard 891d5409 / ddl_arm_override a317ad60 / phb_dl1_quote_class 13a4628e; rebuild on the live stack. Nothing was applied.';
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
     and l.stored_md5 = 'e43639e0614a4a81395e0a6bfb0344e3'
     and l.migration_name ~ '^sb587_crm_confirm_orgs_contact_points(_reapply[0-9]*)?$'
   order by l.migration_version desc
   limit 1;
  if v_ver is null then
    raise exception 'SB-868 PRE-APPLY (SB-587): no TEST migration with stored md5 e43639e0 named like ^sb587_crm_confirm_orgs_contact_points(_reapply[0-9]*)?$ on the production ledger; apply it on TEST and mirror the TEST ledger first. Nothing was applied.' using errcode = '42501';
  end if;
  if exists (select 1 from public.env_change_ledger r
              where r.environment = 'test' and r.change_kind = 'migration' and r.annotates_id is null and r.persisted
                and r.migration_name ~ '^sb587_crm_confirm_orgs_contact_points_rollback' and r.migration_version > v_ver) then
    raise exception 'SB-868 PRE-APPLY (SB-587): TEST was rolled back after % (%); re-apply on TEST (sb587_crm_confirm_orgs_contact_points_reapply) and mirror the ledger first. Nothing was applied.', v_ver, v_name using errcode = '42501';
  end if;
  perform public.audit_env_preapply_assert(array[v_ver], v_name);
  raise notice 'SB-868 pre-apply ok (SB-587): mirrors TEST migration % (%)', v_ver, v_name;
end
$sb868$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb587_crm_confirm_orgs_contact_points (SB-587; spec 66a2c666, ADR-CRM-006 section 3 amendment approved at L3 by Jason, B5 2026-12-10 10:19 ET).
-- crm_steward_run d76d08fa -> 0036d89b: rules org_affiliation_corroborated and cp_person_confirmed in the confirm block,
-- inside the 200-decision cap. No data is changed by this migration: rows confirm through the normal steward runs.
set local lock_timeout = '5s';

do $preflight$
declare
  v_bad text[] := '{}';
  v_h   text;
begin
  if session_user::text <> 'postgres' then
    raise exception 'SB-587 apply preflight: needs a postgres session (session_user %). Nothing was applied.', session_user;
  end if;
  select pg_catalog.md5(p.prosrc) into v_h from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.crm_steward_run(boolean,integer)');
  if v_h is distinct from 'd76d08fa099fb3bfb927fa75decafb77' then
    v_bad := v_bad || ('crm_steward_run(boolean,integer) is ' || coalesce(v_h, 'absent') || ', not d76d08fa099fb3bfb927fa75decafb77');
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'crm_policy_confirm_person') is distinct from '1593b54052da3bca964772bcacd94bfb'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'crm_source_tier') is distinct from 'de04f0e7114112818d131f08cc8e96e7'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'crm_steward_digest') is distinct from '856b6b050ac46ec3aa453b0ce14287fa'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'crm_steward_qa_sample') is distinct from '2db52bfdf26524e54c5db71795bf9b8c'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'crm_steward_scheduled') is distinct from '12c91c4a5479ea7238213dfe27e4a7a4'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'crm_steward_suspended') is distinct from '682c4f9317bc2786ecf9b325d9038aba' then
    v_bad := v_bad || 'a crm function the design read changed (crm_policy_confirm_person 1593b540, crm_source_tier de04f0e7, crm_steward_digest 856b6b05, crm_steward_qa_sample 2db52bfd, crm_steward_scheduled 12c91c4a, crm_steward_suspended 682c4f93)'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-587 apply preflight failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  perform pg_catalog.set_config('sb587.attr_before', (select pg_catalog.format('%s|%s|%s|%s|%s', p.prosecdef, coalesce(pg_catalog.array_to_string(p.proconfig, ','), ''), p.provolatile, p.proowner::regrole, coalesce(p.proacl::text, 'null'))
       from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.crm_steward_run(boolean,integer)')), true);
end
$preflight$;

create or replace function public.crm_steward_run(p_dry_run boolean default false, p_limit integer default 200)
 returns jsonb
 language plpgsql
 set search_path to ''
as $function$
declare
  v_uid       uuid := auth.uid();
  v_lim       int := least(greatest(coalesce(p_limit, 200), 1), 200);
  v_run       uuid := gen_random_uuid();
  v_enabled   boolean;
  v_suspended boolean;
  v_n         int := 0;     -- decisions made this run
  -- counters
  c_took int := 0; c_kept int := 0; c_left_aa int := 0; c_res_err int := 0;
  c_merged int := 0; c_merge_err int := 0;
  v_merge_errs jsonb := '[]'::jsonb;
  c_dismissed int := 0; c_gray_left int := 0;
  c_conf_a int := 0; c_conf_b int := 0; c_conf_c int := 0;
  c_conf_o int := 0; c_conf_cp int := 0;   -- SB-587 (ADR-CRM-006 section 3 amendment)
  c_exp_f int := 0; c_exp_i int := 0;
  v_summary   jsonb;
  -- work
  ic          record;
  cand        record;
  pa          public.crm_people%rowtype;
  pb          public.crm_people%rowtype;
  v_exist     text;
  v_in        text;
  v_res       text;
  v_rule      text;
  v_keep      uuid;
  v_merge     uuid;
  v_log       uuid;
  v_dis       uuid;
  v_k         int;
  v_dups      uuid[];
  r           record;
  names_ok    boolean;
  by_email    boolean;
  by_phone    boolean;
begin
  if v_uid is null then
    raise exception 'the steward run needs a signed-in owner' using errcode = '42501';
  end if;
  select exists (select 1 from public.agents a
                  where a.user_id = v_uid and a.name = 'CRM Data Steward'
                    and a.automation_enabled and coalesce(a.status, 'active') = 'active')
    into v_enabled;
  if not coalesce(p_dry_run, false) and not v_enabled then
    return jsonb_build_object('disabled', true, 'dry_run', false,
                              'reason', 'no active CRM Data Steward agent with automation enabled');
  end if;
  v_suspended := public.crm_steward_suspended();  -- SB-585: deterministic (seq)

  begin  -- a dry run does everything here, then rolls this block back
    perform set_config('crm.steward_run_id', v_run::text, true);

    -- ---------------------------------------------- 1. import conflicts by tier (§5)
    for ic in
      select c.*, b.source, b.source_label
        from public.crm_import_conflicts c
        join public.crm_import_batches b on b.id = c.batch_id and b.user_id = c.user_id
       where c.user_id = v_uid and c.status = 'open' and not c.archived
       order by c.created_at, c.id
    loop
      exit when v_n >= v_lim;
      v_exist := null;
      if ic.field in ('given_name','middle_name','family_name','preferred_name','display_name') then
        select public.crm_source_tier(p.source_type, p.source_ref) into v_exist
          from public.crm_people p where p.id = ic.person_id and p.user_id = v_uid;
      elsif ic.field = 'birthday' then
        select public.crm_source_tier(d.source_type, d.source_ref) into v_exist
          from public.crm_important_dates d
         where d.user_id = v_uid and d.person_id = ic.person_id and d.kind = 'birthday' and not d.archived
         order by d.created_at limit 1;
      elsif ic.field like 'role_title@%' then
        select public.crm_source_tier(a.source_type, a.source_ref) into v_exist
          from public.crm_affiliations a
         where a.user_id = v_uid and a.person_id = ic.person_id
           and a.organization_id = substr(ic.field, 12)::uuid and not a.archived
         order by a.created_at limit 1;
      end if;
      continue when v_exist is null;
      v_in := public.crm_source_tier('import', ic.source || coalesce(':' || ic.source_label, ''));
      if v_exist = 'A' and v_in = 'A' then
        c_left_aa := c_left_aa + 1;
        continue;
      end if;
      if position(v_in in 'CBA') > position(v_exist in 'CBA') then
        v_res := 'took_incoming'; v_rule := 'auto_resolve_higher_tier';
      elsif position(v_in in 'CBA') < position(v_exist in 'CBA') then
        v_res := 'kept_existing'; v_rule := 'auto_resolve_lower_tier';
      elsif ic.field like 'role_title@%' then
        v_res := 'took_incoming'; v_rule := 'auto_resolve_newer';
      elsif ic.field = 'birthday' then
        v_res := 'kept_existing'; v_rule := 'auto_resolve_keep_date';
      else
        v_res := 'kept_existing'; v_rule := 'auto_resolve_keep_name';
      end if;
      begin
        perform public.crm_resolve_import_conflict(ic.id, v_res);
      exception when others then
        c_res_err := c_res_err + 1;
        continue;
      end;
      if v_res = 'took_incoming' then
        if ic.field like 'role_title@%' then
          update public.crm_affiliations set meta = meta || '{"confirmed_by":"policy:auto_resolve"}'
           where id = (select a.id from public.crm_affiliations a
                        where a.user_id = v_uid and a.person_id = ic.person_id
                          and a.organization_id = substr(ic.field, 12)::uuid and not a.archived
                        order by a.created_at limit 1);
        else
          update public.crm_people set meta = meta || '{"confirmed_by":"policy:auto_resolve"}'
           where id = ic.person_id and user_id = v_uid;
        end if;
        c_took := c_took + 1;
      else
        c_kept := c_kept + 1;
      end if;
      insert into public.crm_steward_decisions (decision, rule, entity_type, entity_id, reason_code, run_id)
      values ('auto_resolve', v_rule, 'crm_import_conflicts', ic.id, v_rule, v_run);
      v_n := v_n + 1;
    end loop;

    -- ---------------------------------------------- 2. auto-merge (§4), unless suspended
    if not v_suspended then
      for cand in select * from public.crm_duplicate_candidates(1000) loop
        exit when v_n >= v_lim;
        select * into pa from public.crm_people where id = cand.person_a and user_id = v_uid and not archived;
        select * into pb from public.crm_people where id = cand.person_b and user_id = v_uid and not archived;
        continue when pa.id is null or pb.id is null;   -- merged earlier in this run
        names_ok := (pa.family_name is not null and pb.family_name is not null
                     and lower(btrim(pa.family_name)) = lower(btrim(pb.family_name)))
                    or strpos(pa.name_normalized, pb.name_normalized) > 0
                    or strpos(pb.name_normalized, pa.name_normalized) > 0;
        v_rule := null;
        -- SB-583: a shared phone also needs compatible given names (same surname is not enough).
        by_email := exists (select 1 from unnest(cand.reasons) x where x like 'same email %');
        by_phone := exists (select 1 from unnest(cand.reasons) x where x like 'same phone %')
                    and public.crm_given_names_compatible(
                          public.crm_name_tokens(pa.given_name, pa.preferred_name, pa.display_name),
                          public.crm_name_tokens(pb.given_name, pb.preferred_name, pb.display_name));
        if names_ok and (by_email or by_phone) then
          v_rule := 'auto_merge_contact';
        elsif pa.name_normalized = pb.name_normalized
              and exists (select 1 from public.crm_affiliations a1
                            join public.crm_affiliations a2 on a2.organization_id = a1.organization_id
                                                           and a2.person_id = pb.id and not a2.archived
                           where a1.person_id = pa.id and not a1.archived) then
          v_rule := 'auto_merge_name_org';
        end if;
        continue when v_rule is null;
        -- restricted data is never moved without a person
        continue when exists (select 1 from public.crm_facts f where f.person_id in (pa.id, pb.id)
                                and f.sensitivity in ('sensitive','highly_sensitive') and not f.archived)
                   or exists (select 1 from public.crm_actions x where x.person_id in (pa.id, pb.id)
                                and x.sensitivity in ('sensitive','highly_sensitive') and not x.archived)
                   or exists (select 1 from public.crm_interaction_participants ip
                                join public.crm_interactions i on i.id = ip.interaction_id
                               where ip.person_id in (pa.id, pb.id) and not i.archived
                                 and i.sensitivity in ('sensitive','highly_sensitive'));
        -- keeper: higher tier, then confirmed, then more interactions, then older
        select k.id into v_keep from (
          select p.id,
                 position(public.crm_source_tier(p.source_type, p.source_ref) in 'CBA') as tier_rank,
                 p.is_confirmed,
                 (select count(*) from public.crm_interaction_participants ip where ip.person_id = p.id) as n_int,
                 p.created_at
            from public.crm_people p where p.id in (pa.id, pb.id)) k
         order by k.tier_rank desc, k.is_confirmed desc, k.n_int desc, k.created_at, k.id
         limit 1;
        v_merge := case when v_keep = pa.id then pb.id else pa.id end;
        begin
          v_log := public.crm_merge_people(v_keep, v_merge, v_rule);
        exception when others then
          c_merge_err := c_merge_err + 1;
          v_merge_errs := v_merge_errs || jsonb_build_object('keep', v_keep, 'merge', v_merge, 'rule', v_rule, 'sqlstate', sqlstate);
          continue;
        end;
        insert into public.crm_steward_decisions (decision, rule, entity_type, entity_id, reason_code, merge_log_id, run_id)
        values ('auto_merge', v_rule, 'crm_people', v_merge, v_rule, v_log, v_run);
        c_merged := c_merged + 1;
        v_n := v_n + 1;
      end loop;
    end if;

    -- ---------------------------------------------- 3. gray zone (§4)
    for cand in select * from public.crm_duplicate_candidates(1000) where strength = 'possible' loop
      if exists (select 1 from unnest(cand.reasons) x where x like 'both at %')
         or exists (select 1 from public.crm_group_members g1
                      join public.crm_group_members g2 on g2.group_id = g1.group_id and g2.person_id = cand.person_b and not g2.archived
                     where g1.person_id = cand.person_a and not g1.archived)
         or exists (select 1 from public.crm_person_relationships x
                     where not x.archived
                       and ((x.person_id = cand.person_a and x.related_person_id = cand.person_b)
                         or (x.person_id = cand.person_b and x.related_person_id = cand.person_a))) then
        c_gray_left := c_gray_left + 1;   -- shares context: for Jason's digest
        continue;
      end if;
      continue when exists (select 1 from public.crm_people p
                             where p.id in (cand.person_a, cand.person_b) and p.created_at > now() - interval '30 days');
      exit when v_n >= v_lim;
      begin
        v_dis := public.crm_dismiss_duplicate(cand.person_a, cand.person_b, 'auto_dismiss_gray_zone');
      exception when others then
        continue;
      end;
      insert into public.crm_steward_decisions (decision, rule, entity_type, entity_id, reason_code, run_id)
      values ('auto_dismiss', 'gray_zone_30d', 'crm_duplicate_dismissals', v_dis, 'auto_dismiss_gray_zone', v_run);
      c_dismissed := c_dismissed + 1;
      v_n := v_n + 1;
    end loop;

    -- ---------------------------------------------- 4. confirm (§3)
    for r in select p.id from public.crm_people p
              where p.user_id = v_uid and not p.archived and p.confirmed_at is null and p.source_type <> 'manual'
                and public.crm_source_tier(p.source_type, p.source_ref) = 'A'
              order by p.created_at, p.id loop
      exit when v_n >= v_lim;
      v_k := public.crm_policy_confirm_person(r.id, 'tier_a');
      c_conf_a := c_conf_a + v_k;
      v_n := v_n + v_k;
    end loop;

    v_dups := array(select person_a from public.crm_duplicate_candidates(1000)
                    union select person_b from public.crm_duplicate_candidates(1000));
    for r in select p.id from public.crm_people p
              where p.user_id = v_uid and not p.archived and p.confirmed_at is null
                and public.crm_source_tier(p.source_type, p.source_ref) = 'B'
                and p.captured_at <= now() - interval '14 days'
                and not (p.id = any(v_dups))
              order by p.created_at, p.id loop
      exit when v_n >= v_lim;
      begin
        v_k := public.crm_policy_confirm_person(r.id, 'tier_b_14d');
      exception when sqlstate '22023' then
        continue;   -- not eligible after all (open conflict or shared contact)
      end;
      c_conf_b := c_conf_b + v_k;
      v_n := v_n + v_k;
    end loop;

    for r in select f.id from public.crm_facts f
              where f.user_id = v_uid and not f.archived and f.confirmed_at is null
                and f.sensitivity in ('normal','private')
                and public.crm_source_tier(f.source_type, f.source_ref) = 'C'
                and exists (select 1 from public.crm_facts g
                             where g.user_id = v_uid and g.person_id = f.person_id and g.id <> f.id and not g.archived
                               and g.fact_type = f.fact_type and lower(btrim(g.value)) = lower(btrim(f.value))
                               and coalesce(g.source_ref, '') <> coalesce(f.source_ref, ''))
              order by f.created_at, f.id loop
      exit when v_n >= v_lim;
      update public.crm_facts set confirmed_at = now(), meta = meta || '{"confirmed_by":"policy:tier_c_corroborated"}'
       where id = r.id and user_id = v_uid;
      insert into public.crm_steward_decisions (decision, rule, entity_type, entity_id, reason_code, run_id)
      values ('auto_confirm', 'tier_c_corroborated', 'crm_facts', r.id, 'auto_confirm_tier_c_corroborated', v_run);
      c_conf_c := c_conf_c + 1;
      v_n := v_n + 1;
    end loop;

    -- SB-587 (ADR-CRM-006 section 3 amendment), rule org_affiliation_corroborated: a live, unconfirmed, non-manual organization
    -- is confirmed when a live confirmed (or manual) affiliation of a live confirmed (or manual) person points to it.
    -- No Tier A on sight: crm_source_tier() is not applied to organizations.
    for r in select o.id from public.crm_organizations o
              where o.user_id = v_uid and not o.archived and o.confirmed_at is null and o.source_type <> 'manual'
                and exists (select 1 from public.crm_affiliations a
                              join public.crm_people p on p.id = a.person_id and p.user_id = v_uid and not p.archived and p.is_confirmed
                             where a.user_id = v_uid and a.organization_id = o.id and not a.archived and a.is_confirmed)
              order by o.created_at, o.id loop
      exit when v_n >= v_lim;
      update public.crm_organizations set confirmed_at = now(), meta = meta || '{"confirmed_by":"policy:org_affiliation_corroborated"}'
       where id = r.id and user_id = v_uid;
      insert into public.crm_steward_decisions (decision, rule, entity_type, entity_id, reason_code, run_id)
      values ('auto_confirm', 'org_affiliation_corroborated', 'crm_organizations', r.id, 'auto_confirm_org_affiliation_corroborated', v_run);
      c_conf_o := c_conf_o + 1;
      v_n := v_n + 1;
    end loop;

    -- SB-587, rule cp_person_confirmed: a live, unconfirmed, non-manual contact point is confirmed when its person is live and
    -- confirmed (or manual), no other live person holds the same (kind, value_normalized) (SB-583: a shared email is an
    -- identity conflict, a shared phone is no evidence), and the person has no live sensitive or highly_sensitive fact
    -- (restricted data is never inferred; those stay for Jason). No same-source or unedited condition (unlike the cascade).
    for r in select cp.id from public.crm_contact_points cp
               join public.crm_people p on p.id = cp.person_id and p.user_id = v_uid and not p.archived and p.is_confirmed
              where cp.user_id = v_uid and not cp.archived and cp.confirmed_at is null and cp.source_type <> 'manual'
                and not exists (select 1 from public.crm_contact_points o
                                  join public.crm_people op on op.id = o.person_id and not op.archived
                                 where o.user_id = v_uid and o.kind = cp.kind and o.value_normalized = cp.value_normalized
                                   and o.person_id <> cp.person_id and not o.archived)
                and not exists (select 1 from public.crm_facts f
                                 where f.user_id = v_uid and f.person_id = cp.person_id and not f.archived
                                   and f.sensitivity in ('sensitive','highly_sensitive'))
              order by cp.created_at, cp.id loop
      exit when v_n >= v_lim;
      update public.crm_contact_points set confirmed_at = now(), meta = meta || '{"confirmed_by":"policy:cp_person_confirmed"}'
       where id = r.id and user_id = v_uid;
      insert into public.crm_steward_decisions (decision, rule, entity_type, entity_id, reason_code, run_id)
      values ('auto_confirm', 'cp_person_confirmed', 'crm_contact_points', r.id, 'auto_confirm_cp_person_confirmed', v_run);
      c_conf_cp := c_conf_cp + 1;
      v_n := v_n + 1;
    end loop;

    -- ---------------------------------------------- 5. expire Tier C after 60 days (archive only)
    for r in select f.id from public.crm_facts f
              where f.user_id = v_uid and not f.archived and f.confirmed_at is null
                and f.sensitivity in ('normal','private') and f.captured_at <= now() - interval '60 days'
                and public.crm_source_tier(f.source_type, f.source_ref) = 'C'
              order by f.captured_at, f.id loop
      exit when v_n >= v_lim;
      update public.crm_facts set archived = true where id = r.id and user_id = v_uid;
      insert into public.crm_steward_decisions (decision, rule, entity_type, entity_id, reason_code, run_id)
      values ('auto_expire', 'tier_c_60d', 'crm_facts', r.id, 'auto_expire_tier_c', v_run);
      c_exp_f := c_exp_f + 1;
      v_n := v_n + 1;
    end loop;
    for r in select i.id from public.crm_interactions i
              where i.user_id = v_uid and not i.archived and i.confirmed_at is null
                and i.sensitivity in ('normal','private') and i.captured_at <= now() - interval '60 days'
                and public.crm_source_tier(i.source_type, i.source_ref) = 'C'
              order by i.captured_at, i.id loop
      exit when v_n >= v_lim;
      update public.crm_interactions set archived = true where id = r.id and user_id = v_uid;
      insert into public.crm_steward_decisions (decision, rule, entity_type, entity_id, reason_code, run_id)
      values ('auto_expire', 'tier_c_60d', 'crm_interactions', r.id, 'auto_expire_tier_c', v_run);
      c_exp_i := c_exp_i + 1;
      v_n := v_n + 1;
    end loop;

    v_summary := jsonb_build_object(
      'run_id', v_run, 'limit', v_lim, 'decisions', v_n, 'capped', v_n >= v_lim,
      'conflicts', jsonb_build_object('took_incoming', c_took, 'kept_existing', c_kept,
                                      'left_tier_a_vs_a', c_left_aa, 'errors', c_res_err),
      'merges', jsonb_build_object('merged', c_merged, 'errors', c_merge_err, 'suspended', v_suspended, 'error_pairs', v_merge_errs),
      'gray_zone', jsonb_build_object('dismissed', c_dismissed, 'left_for_jason', c_gray_left),
      'confirmed', jsonb_build_object('tier_a', c_conf_a, 'tier_b_14d', c_conf_b, 'tier_c_corroborated', c_conf_c,
                                      'organizations', c_conf_o, 'contact_points', c_conf_cp),
      'expired', jsonb_build_object('facts', c_exp_f, 'interactions', c_exp_i));

    if coalesce(p_dry_run, false) then
      raise exception 'steward dry run: roll back' using errcode = 'X5730';
    end if;
  exception when sqlstate 'X5730' then
    null;   -- dry run: everything above is undone; v_summary keeps what would have happened
  end;

  return v_summary || jsonb_build_object('dry_run', coalesce(p_dry_run, false), 'enabled', v_enabled);
end $function$;

do $postcheck$
declare
  v_bad text[] := '{}';
  v_h   text;
  v_a   text;
begin
  select pg_catalog.md5(p.prosrc) into v_h from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.crm_steward_run(boolean,integer)');
  if v_h is distinct from '0036d89bb9bf776719545afc158b0716' then
    v_bad := v_bad || ('crm_steward_run is ' || coalesce(v_h, 'absent') || ', not 0036d89bb9bf776719545afc158b0716');
  end if;
  v_a := (select pg_catalog.format('%s|%s|%s|%s|%s', p.prosecdef, coalesce(pg_catalog.array_to_string(p.proconfig, ','), ''), p.provolatile, p.proowner::regrole, coalesce(p.proacl::text, 'null'))
       from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.crm_steward_run(boolean,integer)'));
  if v_a is distinct from pg_catalog.current_setting('sb587.attr_before', true) then
    v_bad := v_bad || ('attributes/ACL changed: ' || coalesce(v_a, 'null') || ' (before ' || pg_catalog.current_setting('sb587.attr_before', true) || ')');
  end if;
  if (select pg_catalog.count(*) from pg_catalog.pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname = 'crm_steward_run') <> 1 then
    v_bad := v_bad || 'more than one crm_steward_run overload'::text;
  end if;
  if pg_catalog.cardinality(v_bad) > 0 then
    raise exception 'SB-587 apply post-check failed: %. Nothing was applied.', pg_catalog.array_to_string(v_bad, '; ');
  end if;
  raise notice 'SB-587 apply build record: crm_steward_run d76d08fa -> %, attributes and ACL unchanged (%)%', v_h, v_a,
    coalesce('; ' || pg_catalog.current_setting('sb587.reverted', true), '');
end
$postcheck$;
-- ===== END SHARED BODY =====

-- ===== F2 SB-887 SAME-TRANSACTION LEDGER ANNOTATION (package template fixed block F2-PROD; the last block of the file) =====
-- Puts this apply's annotation in the transaction-local setting sb887.annotation. public.audit_env_migration_capture()
-- (SB-887 body) writes it right after the capture row, in the same transaction, with annotates_id = that capture.
-- Basis words: arm = the quote of the override armed in this transaction on SB-587 and its arm row;
-- words = sb887.words_audit / sb887.words_quote set by the words block; binding = sb887.binding_audit set by the binding block.
do $sb887$
declare
  c_ticket   constant text := 'SB-587';
  c_wi       constant uuid := 'b493835f-6099-4da9-92ec-72042ff7ebb8';
  c_basis    constant text := 'words';
  c_file     constant text := 'migration_PROD.sql';
  c_objre    constant text := '^(function|function_attr|acl):.*public\.crm_steward_run\(';
  c_objempty constant boolean := false;
  c_unfilled constant text := '0957f2285fe5b4575e3f5508ba5b2179';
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
    'meta', pg_catalog.jsonb_build_object('basis', c_basis, 'unfilled_md5', c_unfilled, 'package', 'sprint_l3/SB-587/build', 'file', c_file))::text, true);
  raise notice 'SB-887 F2 (%): annotation set for the capture (basis %, governance_audit %, % objects)', c_ticket, c_basis, v_audit, pg_catalog.jsonb_array_length(v_objs);
end
$sb887$;
;
