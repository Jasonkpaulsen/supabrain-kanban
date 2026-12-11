-- SB-852 / SB-853 / SB-854 migration B, PRODUCTION form: 03_migration_B_BOTH.sql preceded by
-- the SB-778 attended override. Production default privileges for new public functions are
-- {postgres=X/postgres}, so service_role has no EXECUTE on the three matchers until this runs,
-- and GRANT is an override-only tag. One arm per ticket so governance_audit records each.
-- Override words: Jason, chat 2026-11-21 00:28 ET, verbatim.
-- Not from a scheduled session (ddl_arm_override refuses application_name 'cloud:%').
do $grant$
declare
  c_words constant text := nullif($w$execute: Send the SB-852–854 override words and "A" for SB-745$w$, '<JASON' || '_APPLY_WORDS>');
  c_said  constant timestamptz := '2026-11-21T05:28:00Z';
  r record;
begin
  if c_words is null then
    raise exception 'SB-852..854 migration B: fill in Jason''s words first. Nothing changed.';
  end if;
  if (now() at time zone 'America/New_York')::time between time '21:45' and time '22:20' then
    raise exception 'SB-852..854 migration B: inside the backup window. Nothing changed.';
  end if;
  for r in select * from (values
      ('63ac4a35-70af-4a2a-a108-16986b226c2f'::uuid, 'public.analyze_image_token_matches(text)'),     -- SB-852
      ('aa49d99f-3984-490d-a8a2-e4d25d3466d6'::uuid, 'public.skill_embeddings_token_matches(text)'),  -- SB-853
      ('0defc7f9-996e-4460-9f8c-34a7cfee4691'::uuid, 'public.memory_embeddings_token_matches(text)')  -- SB-854
    ) v(wi, fn)
  loop
    if not pg_catalog.has_function_privilege('service_role', r.fn, 'execute') then
      perform public.ddl_arm_override(r.wi, c_words, c_said);
      execute format('grant execute on function %s to service_role', r.fn);
    end if;
  end loop;
end $grant$;

do $$
begin
  if not (pg_catalog.has_function_privilege('service_role','public.analyze_image_token_matches(text)','execute')
      and pg_catalog.has_function_privilege('service_role','public.skill_embeddings_token_matches(text)','execute')
      and pg_catalog.has_function_privilege('service_role','public.memory_embeddings_token_matches(text)','execute')) then
    raise exception 'SB-852..854: service_role lacks EXECUTE on a matcher; the edge function could not authenticate';
  end if;
  if pg_catalog.has_function_privilege('anon','public.analyze_image_token_matches(text)','execute')
     or pg_catalog.has_function_privilege('authenticated','public.analyze_image_token_matches(text)','execute')
     or pg_catalog.has_function_privilege('anon','public.skill_embeddings_token_matches(text)','execute')
     or pg_catalog.has_function_privilege('authenticated','public.skill_embeddings_token_matches(text)','execute')
     or pg_catalog.has_function_privilege('anon','public.memory_embeddings_token_matches(text)','execute')
     or pg_catalog.has_function_privilege('authenticated','public.memory_embeddings_token_matches(text)','execute') then
    raise exception 'SB-852..854: a client role can execute a matcher';
  end if;
end $$;;
