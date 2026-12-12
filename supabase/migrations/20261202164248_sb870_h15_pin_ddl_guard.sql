-- ============================================================================
-- SB-870 migration_PROD.sql: migration sb870_h15_pin_ddl_guard (PRODUCTION hzqqvbvhnzmgqivfigej). NOT APPLIED.
-- Option A-minimal (PE correction d5e355ed): add public.ddl_guard() 734a998497223cab8ea4a1d4bc730eb1 and
-- public.ddl_arm_override(uuid,text,timestamp with time zone) 9f7d34fdde0a30ab47870bd8e9d2386b to the hardcoded H15 pin list (h15_fn VALUES) in
-- public.pe_governance_drift_checks(jsonb,uuid). Only that pin list changes (functiondef.diff): prosrc 8e158553d0114199088ed05ebeb62ce2 -> afef61babafc89ff2aae58b8805e857e.
-- pe_governance_drift_checks is NOT ddl_guard-protected (c_protected_fn has no pe_ prefix, no event-trigger tag matches
-- CREATE FUNCTION): no ddl_arm_override. Production DDL still needs Jason's apply words (SB-870 approval note 259f61f0).
-- Apply as ONE migration with apply_migration (SupaBase DDL connector), attended, between slots, after
--   select to_regclass('_env.marker') is null   (production: true; TEST: false).
-- Fill <<JASON_QUOTE>> (his exact words) and <<SAID_AT>> (ISO 8601 with offset). Filling them changes this file's md5.
-- Prepared by the Supabase Platform Engineer (cf702c67), 2026-12-01 UTC, by build_package.py.
-- ============================================================================
set local lock_timeout = '5s';
set local statement_timeout = '60s';
do $sb870apply$
declare
  c_quote   constant text := $q$I approve SB-870 sb870_h15_pin_ddl_guard to afef61babafc89ff2aae58b8805e857e, TEST first, no override.$q$;
  c_said_at constant text := '2026-12-02T08:17:00-05:00';
  c_old     constant text := $o$      ('public.approval_api_login()', '72207654ff944077e74b6d46706f4eaa')) as f (sig, pin)$o$;
  c_new     constant text := $n$      ('public.approval_api_login()', '72207654ff944077e74b6d46706f4eaa'),
      ('public.ddl_guard()', '734a998497223cab8ea4a1d4bc730eb1'),
      ('public.ddl_arm_override(uuid,text,timestamp with time zone)', '9f7d34fdde0a30ab47870bd8e9d2386b')) as f (sig, pin)$n$;
  v_said timestamptz; v_def text; v_acl text; v_cfg text; v_n integer;
begin
  perform pg_catalog.set_config('application_name', 'attended:sb870-apply', true);
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-870: production only (_env.marker exists here)';
  end if;
  -- Jason's words: filled in, said within the last 24 hours, naming the resulting function md5
  if c_quote like '%<<%' or c_said_at like '%<<%' then
    raise exception 'SB-870 apply: replace <<JASON_QUOTE>> and <<SAID_AT>> with Jason''s exact words and the time he said them';
  end if;
  v_said := c_said_at::timestamptz;
  if v_said > pg_catalog.now() + interval '5 minutes' or v_said < pg_catalog.now() - interval '24 hours' then
    raise exception 'SB-870 apply: said_at % is not within the last 24 hours', v_said;
  end if;
  if pg_catalog.strpos(c_quote, 'afef61ba') = 0 then
    raise exception 'SB-870 apply: the quote must name the pe_governance_drift_checks md5 afef61ba';
  end if;
  -- pre-checks: function body, the two guard functions at the values being pinned
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from '8e158553d0114199088ed05ebeb62ce2' then
    raise exception 'SB-870 apply: pe_governance_drift_checks prosrc is not 8e158553';
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()')) is distinct from '734a998497223cab8ea4a1d4bc730eb1'
     or (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p
          where p.oid = pg_catalog.to_regprocedure('public.ddl_arm_override(uuid,text,timestamp with time zone)')) is distinct from '9f7d34fdde0a30ab47870bd8e9d2386b' then
    raise exception 'SB-870 apply: ddl_guard is not 734a9984 or ddl_arm_override is not 9f7d34fd; stop (do not pin an unreviewed body)';
  end if;
  select p.proacl::text, pg_catalog.array_to_string(p.proconfig, ',') into v_acl, v_cfg from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure;
  -- edit the live definition in place: one exact replace, asserted, never retyped
  v_def := pg_catalog.pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure);
  v_n := (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, c_old, ''))) / pg_catalog.length(c_old);
  if v_n <> 1 then
    raise exception 'SB-870 apply: the h15_fn pin-list end was found % times, expected exactly once', v_n;
  end if;
  execute pg_catalog.replace(v_def, c_old, c_new);
  -- read-back: new body md5, ACL, config and security unchanged
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from 'afef61babafc89ff2aae58b8805e857e' then
    raise exception 'SB-870 apply: pe_governance_drift_checks md5 after the change is not afef61ba';
  end if;
  if (select p.proacl::text from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from v_acl
     or (select pg_catalog.array_to_string(p.proconfig, ',') from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) is distinct from v_cfg
     or (select p.prosecdef from pg_catalog.pg_proc p where p.oid = 'public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure) then
    raise exception 'SB-870 apply: ACL, proconfig or security changed';
  end if;
  insert into public.governance_audit (work_item_id, authority_level, action_category, decided_by, decision, notes)
  values ((select w.id from public.work_items w where w.id = 'd2e0ebab-a04b-49b2-91e5-5fd06669e866'), 3, 'governance_change', 'Jason Paulsen', 'approved',
          'SB-870 production apply, H15 re-pin. Quote, ' || c_said_at || ': "' || c_quote || '". pe_governance_drift_checks(jsonb,uuid) prosrc 8e158553 -> afef61ba: '
          || 'H15 h15_fn pins + public.ddl_guard() 734a9984 and public.ddl_arm_override(uuid,text,timestamptz) 9f7d34fd. '
          || 'Not a ddl_guard-protected object: no ddl_arm_override. Applied by the Supabase Platform Engineer.');
  raise notice 'SB-870 apply done: pe_governance_drift_checks %', 'afef61babafc89ff2aae58b8805e857e';
end $sb870apply$;
;
