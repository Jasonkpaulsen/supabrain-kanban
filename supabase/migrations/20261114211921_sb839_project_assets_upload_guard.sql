-- sb839_project_assets_upload_guard.sql (md5 04ef0e68978d940c3e32a0a477b9ea0d)
-- SB-839 (finding 5): keep bucket project-assets public, but stop family projects writing to it.
-- Rollback: sb839_project_assets_upload_guard_rollback.sql

-- >>> SB839-DDL-BEGIN
create or replace function public.project_assets_upload_guard()
returns trigger
language plpgsql
security definer
set search_path = ''
as $fn$
declare
  c_fam_root constant uuid := 'ed8cb7f7-a604-4054-a76e-c3e1114b5316';
  c_allow    constant text := '^lce-images/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/candidate-[1-9][0-9]?\.png$';
  c_uuid     constant text := '[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}';
  v_new_path boolean;
  v_uuids    uuid[];
  v_keys     text[];
begin
  if new.bucket_id is distinct from 'project-assets' then
    return new;  -- the trigger WHEN clause already filters; kept as a second guard
  end if;

  v_new_path := tg_op = 'INSERT'
             or new.name      is distinct from old.name
             or new.bucket_id is distinct from old.bucket_id;

  -- 1. allow-list, for new paths only
  if v_new_path and (new.name is null or new.name !~ c_allow) then
    raise exception 'SB-839: project-assets accepts only LCE header image paths (lce-images/<uuid>/candidate-<n>.png)'
      using errcode = '42501',
            hint    = 'Upload through lce-image-ingest with a ticket. Family content belongs in a private bucket.';
  end if;

  -- 2. deny any reference to a FAM-tree project
  select coalesce(array_agg(distinct pg_catalog.lower(m[1])::uuid), '{}'::uuid[])
    into v_uuids
    from pg_catalog.regexp_matches(
           coalesce(new.name, '') || ' ' || coalesce(new.metadata::text, '') || ' ' || coalesce(new.user_metadata::text, ''),
           '(' || c_uuid || ')', 'g') as m;

  select coalesce(array_agg(distinct pg_catalog.upper(k)) filter (where k is not null and k <> ''), '{}'::text[])
    into v_keys
    from (
      select pg_catalog.regexp_replace(s, '\.[A-Za-z0-9]+$', '') as k
        from pg_catalog.unnest(pg_catalog.string_to_array(coalesce(new.name, ''), '/')) as s
      union all select new.metadata      ->> 'project_key'
      union all select new.metadata      ->> 'projectKey'
      union all select new.metadata      ->> 'project'
      union all select new.user_metadata ->> 'project_key'
      union all select new.user_metadata ->> 'projectKey'
      union all select new.user_metadata ->> 'project'
    ) as x;

  if exists (
    with recursive roots(id) as (
      select c_fam_root
      union select g.root_project_id from public.agent_operator_grants g where g.root_project_id is not null
      union select p.id from public.projects p where p.domain = 'family'
    ),
    tree(id, project_key, depth) as (
      select p.id, p.project_key, 0 from public.projects p join roots r on r.id = p.id
      union all
      select c.id, c.project_key, t.depth + 1
        from public.projects c join tree t on c.parent_project_id = t.id
       where t.depth < 10
    )
    select 1 from tree t
     where t.id = any (v_uuids)
        or (t.project_key is not null and pg_catalog.upper(t.project_key) = any (v_keys))
  ) then
    raise exception 'SB-839: family projects may not store objects in the public bucket project-assets'
      using errcode = '42501',
            hint    = 'Use a private bucket for family content.';
  end if;

  return new;
end
$fn$;

comment on function public.project_assets_upload_guard() is
  'SB-839: BEFORE INSERT/UPDATE guard for storage.objects in bucket project-assets (public by design, LCE header images only). New paths must match lce-images/<uuid>/candidate-<n>.png; any path segment, uuid or project key in name/metadata/user_metadata that resolves to the FAM tree (FAM root, family_gateway grant roots, domain=family, and descendants, resolved at run time) is rejected. Fixed error text, no data. Fired by trigger trg_project_assets_upload_guard (BEFORE INSERT OR UPDATE, WHEN bucket_id = project-assets), which runs before trg_analyze_image_on_upload (AFTER INSERT). Rollback: drop trigger trg_project_assets_upload_guard on storage.objects; drop function public.project_assets_upload_guard().';

revoke all on function public.project_assets_upload_guard() from public;
revoke all on function public.project_assets_upload_guard() from anon, authenticated;

drop trigger if exists trg_project_assets_upload_guard on storage.objects;
create trigger trg_project_assets_upload_guard
  before insert or update on storage.objects
  for each row
  when (new.bucket_id = 'project-assets')
  execute function public.project_assets_upload_guard();
-- <<< SB839-DDL-END;
