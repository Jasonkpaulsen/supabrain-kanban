-- SB-852 / SB-853 / SB-854: Vault-held tokens for analyze-image, generate-skill-embeddings
-- and generate-memory-embeddings (SB-702 findings rows 1-3). Migration A of 2.
--
-- Same shape as public.agent_runner_token_matches / agent_runner_headers (SB-440),
-- supabrain_sweep_* (SB-482) and lce_cleanup_* (SB-493): each edge function asks the
-- database whether the presented x-token matches; the database never returns the secret to
-- an API role. The three trigger functions build their pg_net headers with *_headers(),
-- so no pg_proc body, cron command or migration carries a literal token.
--
-- DELIBERATELY NOT IN THIS MIGRATION: the Vault secret rows. They are created out of band,
-- server side, with vault.create_secret(encode(extensions.gen_random_bytes(32),'base64'), ...)
-- and are never rendered to a transcript, a migration or a commit (this repository is
-- public). A rebuilt copy gets these functions and no secrets: the matchers fail closed
-- (false), and the headers functions omit x-token rather than sending null, so a write to
-- skills / memories / storage.objects never fails because a secret is missing.
--
-- Migration B (separate) gives service_role EXECUTE on the three matchers. In production
-- that GRANT is refused by the SB-778 DDL guard without an attended override; nothing in
-- THIS migration needs one (CREATE FUNCTION of unprotected names, REVOKE, CREATE OR REPLACE
-- of unprotected trigger functions).
--
-- Names avoid every SB-778 protected prefix (enforce_, audit_, phb_, log_scheduled_run_,
-- decide_work_item, wip_release, ddl_, external_connection_).

-- ---------------------------------------------------------------- matchers
create or replace function public.analyze_image_token_matches(p_token text)
returns boolean
language sql
stable
security definer
set search_path to ''
as $function$
  select coalesce(
           p_token = (select s.decrypted_secret
                        from vault.decrypted_secrets s
                       where s.name = 'analyze_image_token'),
           false)
$function$;

create or replace function public.skill_embeddings_token_matches(p_token text)
returns boolean
language sql
stable
security definer
set search_path to ''
as $function$
  select coalesce(
           p_token = (select s.decrypted_secret
                        from vault.decrypted_secrets s
                       where s.name = 'skill_embeddings_token'),
           false)
$function$;

create or replace function public.memory_embeddings_token_matches(p_token text)
returns boolean
language sql
stable
security definer
set search_path to ''
as $function$
  select coalesce(
           p_token = (select s.decrypted_secret
                        from vault.decrypted_secrets s
                       where s.name = 'memory_embeddings_token'),
           false)
$function$;

-- ---------------------------------------------------------------- header builders
-- Called only by the SECURITY DEFINER trigger functions below (owner postgres), so no API
-- role needs EXECUTE; like agent_runner_headers() they are postgres-only.
-- jsonb_strip_nulls: a missing secret drops the x-token key instead of sending a null
-- header value, so the trigger's insert never errors (the function then answers 403).
create or replace function public.analyze_image_headers()
returns jsonb
language sql
stable
security definer
set search_path to ''
as $function$
  select pg_catalog.jsonb_strip_nulls(pg_catalog.jsonb_build_object(
           'Content-Type', 'application/json',
           'x-token', (select s.decrypted_secret
                         from vault.decrypted_secrets s
                        where s.name = 'analyze_image_token')
         ))
$function$;

create or replace function public.skill_embeddings_headers()
returns jsonb
language sql
stable
security definer
set search_path to ''
as $function$
  select pg_catalog.jsonb_strip_nulls(pg_catalog.jsonb_build_object(
           'Content-Type', 'application/json',
           'x-token', (select s.decrypted_secret
                         from vault.decrypted_secrets s
                        where s.name = 'skill_embeddings_token')
         ))
$function$;

create or replace function public.memory_embeddings_headers()
returns jsonb
language sql
stable
security definer
set search_path to ''
as $function$
  select pg_catalog.jsonb_strip_nulls(pg_catalog.jsonb_build_object(
           'Content-Type', 'application/json',
           'x-token', (select s.decrypted_secret
                         from vault.decrypted_secrets s
                        where s.name = 'memory_embeddings_token')
         ))
$function$;

-- Explicit, by role name (SB-408 trap: default privileges may grant by name, which a
-- revoke from PUBLIC does not touch). REVOKE is not an override-only tag.
revoke all on function public.analyze_image_token_matches(text)    from public, anon, authenticated;
revoke all on function public.skill_embeddings_token_matches(text) from public, anon, authenticated;
revoke all on function public.memory_embeddings_token_matches(text) from public, anon, authenticated;
revoke all on function public.analyze_image_headers()    from public, anon, authenticated, service_role;
revoke all on function public.skill_embeddings_headers() from public, anon, authenticated, service_role;
revoke all on function public.memory_embeddings_headers() from public, anon, authenticated, service_role;

-- ---------------------------------------------------------------- trigger functions
-- Bodies identical to the deployed ones except the headers argument.
CREATE OR REPLACE FUNCTION public.trigger_image_analysis()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  project_url TEXT := 'https://hzqqvbvhnzmgqivfigej.supabase.co';
  payload JSONB;
  request_id BIGINT;
BEGIN
  IF NEW.bucket_id != 'project-assets' THEN
    RETURN NEW;
  END IF;

  IF NOT (
    NEW.name ILIKE '%.jpg' OR
    NEW.name ILIKE '%.jpeg' OR
    NEW.name ILIKE '%.png' OR
    NEW.name ILIKE '%.gif' OR
    NEW.name ILIKE '%.webp'
  ) THEN
    RETURN NEW;
  END IF;

  payload := jsonb_build_object(
    'storage_path', NEW.name,
    'bucket', NEW.bucket_id,
    'original_filename', split_part(NEW.name, '/', array_length(string_to_array(NEW.name, '/'), 1))
  );

  SELECT net.http_post(
    url := project_url || '/functions/v1/analyze-image',
    body := payload,
    headers := public.analyze_image_headers()
  ) INTO request_id;

  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.fn_trigger_skill_embedding()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  project_url text := 'https://hzqqvbvhnzmgqivfigej.supabase.co';
  request_id bigint;
BEGIN
  SELECT net.http_post(
    url := project_url || '/functions/v1/generate-skill-embeddings',
    body := jsonb_build_object('skill_id', NEW.skill_id),
    headers := public.skill_embeddings_headers()
  ) INTO request_id;
  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.trigger_memory_embedding()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE
  project_url text := 'https://hzqqvbvhnzmgqivfigej.supabase.co';
  request_id bigint;
BEGIN
  SELECT net.http_post(
    url := project_url || '/functions/v1/generate-memory-embeddings',
    body := jsonb_build_object('memory_id', NEW.id),
    headers := public.memory_embeddings_headers()
  ) INTO request_id;
  RETURN NEW;
END;
$function$;

-- ---------------------------------------------------------------- assertions (ADR-DL-003 cl. 5)
do $$
declare
  v_bad text;
  v_n   int;
  r     record;
begin
  -- 1. no client role can execute any of the six helpers
  select string_agg(format('%s->%s', p.proname, g.r), ', ')
    into v_bad
    from pg_catalog.pg_proc p
    join pg_catalog.pg_namespace n on n.oid = p.pronamespace
    cross join (values ('anon'), ('authenticated')) g(r)
   where n.nspname = 'public'
     and p.proname in ('analyze_image_token_matches','skill_embeddings_token_matches','memory_embeddings_token_matches',
                       'analyze_image_headers','skill_embeddings_headers','memory_embeddings_headers')
     and pg_catalog.has_function_privilege(g.r, p.oid, 'execute');
  if v_bad is not null then
    raise exception 'SB-852..854: client roles can execute the auth helpers: %', v_bad;
  end if;
  select count(*) into v_n
    from information_schema.routine_privileges
   where specific_schema = 'public' and grantee = 'PUBLIC' and privilege_type = 'EXECUTE'
     and routine_name in ('analyze_image_token_matches','skill_embeddings_token_matches','memory_embeddings_token_matches',
                          'analyze_image_headers','skill_embeddings_headers','memory_embeddings_headers');
  if v_n > 0 then raise exception 'SB-852..854: PUBLIC can execute % auth helper(s)', v_n; end if;

  -- 2. the secret-returning headers are not executable by service_role either
  if pg_catalog.has_function_privilege('service_role','public.analyze_image_headers()','execute')
     or pg_catalog.has_function_privilege('service_role','public.skill_embeddings_headers()','execute')
     or pg_catalog.has_function_privilege('service_role','public.memory_embeddings_headers()','execute') then
    raise exception 'SB-852..854: a *_headers() function is executable by service_role';
  end if;

  -- 3. matchers return boolean only, refuse a wrong token and refuse NULL (missing header)
  for r in select * from (values ('analyze_image_token_matches','analyze_image_token','analyze_image_headers'),
                                 ('skill_embeddings_token_matches','skill_embeddings_token','skill_embeddings_headers'),
                                 ('memory_embeddings_token_matches','memory_embeddings_token','memory_embeddings_headers')) v(fn, sec, hdr)
  loop
    if pg_catalog.pg_get_function_result(format('public.%I(text)', r.fn)::regprocedure) <> 'boolean' then
      raise exception 'SB-852..854: % must return boolean and nothing else', r.fn;
    end if;
    execute format('select public.%I($1)', r.fn) into v_bad using 'definitely-not-the-token';
    if v_bad::boolean then raise exception 'SB-852..854: % accepted a wrong token', r.fn; end if;
    execute format('select public.%I(null)', r.fn) into v_bad;
    if v_bad is null or v_bad::boolean then raise exception 'SB-852..854: % did not return false for NULL', r.fn; end if;

    -- 4. when the secret exists (production: created before this migration), the stored
    --    value authenticates and the headers carry it. Absent (fresh rebuild): notice only.
    if exists (select 1 from vault.secrets s where s.name = r.sec) then
      execute format('select public.%I((select s.decrypted_secret from vault.decrypted_secrets s where s.name = %L))', r.fn, r.sec) into v_bad;
      if not v_bad::boolean then raise exception 'SB-852..854: % rejected the stored token', r.fn; end if;
      execute format('select coalesce(length(public.%I() ->> %L), 0)', r.hdr, 'x-token') into v_n;
      if v_n < 32 then raise exception 'SB-852..854: % carries no usable token', r.hdr; end if;
    else
      raise notice 'SB-852..854: vault secret % absent; % fails closed and % omits x-token', r.sec, r.fn, r.hdr;
    end if;
  end loop;

  -- 5. the three trigger functions now use the header builders and carry no literal token
  select count(*) into v_n
    from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public'
     and ((p.proname = 'trigger_image_analysis'     and p.prosrc like '%public.analyze_image_headers()%')
       or (p.proname = 'fn_trigger_skill_embedding' and p.prosrc like '%public.skill_embeddings_headers()%')
       or (p.proname = 'trigger_memory_embedding'   and p.prosrc like '%public.memory_embeddings_headers()%'))
     and p.prosrc not ilike '%x-token%';
  if v_n <> 3 then raise exception 'SB-852..854: expected 3 trigger functions on *_headers(), found %', v_n; end if;
end $$;
;
