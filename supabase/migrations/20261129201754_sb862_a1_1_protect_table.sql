-- ============================================================================
-- migration_PROD_A1_1.sql : sb862_a1_1_protect_table (SB-862 OPEN-A1-1), PRODUCTION template. NOT APPLIED.
-- Third migration of the production package: apply right after migration_PROD.sql (v1) and migration_PROD_A1.sql (A1),
-- in the same attended window, as ONE migration named sb862_a1_1_protect_table, via the attended management-API path
-- (application_name must not start with cloud:). Needs Jason's AC1 confirmation of spec v2 and his apply words.
-- Jason's OPEN-A1-1 words ("protect phb_ticket_requests in ddl_guard", 11:24 ET, governance_audit cc80ba47) approve the
-- change; they are not apply words. Fill the placeholders first:
--   <JASON_APPLY_WORDS>  Jason's exact apply words (inside the $w$ quotes; no quote escaping needed)
--   <JASON_SAID_AT>      when he said them, ISO-8601 with offset
-- Left unfilled, ddl_arm_override refuses (null quote / bad timestamp) and nothing is written.
-- Below the SHARED BODY marker this equals migration_TEST_A1_1.sql (applied on TEST) except ONE line: the precondition pin
-- on phb_ticket_requests_guard is 4262c820 (A1 with A1-2 folded in, decision a76759fb) instead of 16740725, because on
-- production A1-2 is part of sb862_a1_frame_guards, while TEST applied it later as sb862_a1_2_qualified_frames_only.
-- The ddl_guard edit and its result (734a9984) are unchanged, so the deployed ddl_guard hashes the same on both projects.
-- ============================================================================
select public.ddl_arm_override('1cb0b67d-bdf2-4902-b641-c6aad2a83031'::uuid, nullif($w$Sb-862 Drop the unqualified fallback, and apply worlds for three production migrations$w$, '<JASON'||'_APPLY_WORDS>'), '2026-11-29T12:32:00-05:00'::timestamptz);

-- PRODUCTION GATE: refuse on TEST (TEST carries _env.marker; production has none)
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-862: migration_PROD_A1_1.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

-- ===== SHARED BODY (migration_TEST_A1_1.sql's body with the guard precondition pin moved to 4262c820, A1-2) =====
-- sb862_a1_1_protect_table (SB-862 OPEN-A1-1; Jason, chat 2026-11-29 11:24 ET, "protect phb_ticket_requests in ddl_guard",
-- governance_audit cc80ba47). Adds 'phb_ticket_requests' to ddl_guard's c_protected_tbl, so ALTER TABLE ... DISABLE TRIGGER,
-- CREATE OR REPLACE TRIGGER and other DDL on the table need an attended override. Runs after sb862_a1_frame_guards.
-- Method: the live definition is edited in place (one exact replace, asserted), not retyped, and the result is pinned:
--   ddl_guard prosrc 017506d1a3c3647ee5796cff621deb2a -> 734a998497223cab8ea4a1d4bc730eb1 (same on both projects).
-- Reverse: the conditional ddl_guard restore block in rollback.sql (R5b) and rollback_A1.sql (RA3).
set local lock_timeout = '5s';
set local statement_timeout = '60s';

do $a11$
declare
  v_def text;
begin
  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') = '' then
    raise exception 'SB-862 OPEN-A1-1: ddl_arm_override not armed in this transaction';
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
     is distinct from '017506d1a3c3647ee5796cff621deb2a' then
    raise exception 'SB-862 OPEN-A1-1: ddl_guard is not 017506d1';
  end if;
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.phb_ticket_requests_guard()'))
     is distinct from '4262c820c21d2ae819ff9faf5e255285' then
    raise exception 'SB-862 OPEN-A1-1: apply after sb862_a1_frame_guards (guard is not the A1 build)';
  end if;
  v_def := pg_catalog.pg_get_functiondef('public.ddl_guard()'::regprocedure);
  if (pg_catalog.length(v_def) - pg_catalog.length(pg_catalog.replace(v_def, $s$'security_grant_baseline'];$s$, ''))) / pg_catalog.length($s$'security_grant_baseline'];$s$) <> 1 then
    raise exception 'SB-862 OPEN-A1-1: protected-table list end not found exactly once';
  end if;
  execute pg_catalog.replace(v_def, $s$'security_grant_baseline'];$s$, $s$'security_grant_baseline','phb_ticket_requests'];$s$);
  if (select pg_catalog.md5(p.prosrc) from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
     is distinct from '734a998497223cab8ea4a1d4bc730eb1' then
    raise exception 'SB-862 OPEN-A1-1: ddl_guard md5 after the change is not 734a9984';
  end if;
  if (select p.prosecdef::text || '|' || p.proconfig::text from pg_catalog.pg_proc p where p.oid = 'public.ddl_guard()'::regprocedure)
     is distinct from 'true|{"search_path=\"\""}' then
    raise exception 'SB-862 OPEN-A1-1: ddl_guard security or search_path changed';
  end if;
end
$a11$;;
