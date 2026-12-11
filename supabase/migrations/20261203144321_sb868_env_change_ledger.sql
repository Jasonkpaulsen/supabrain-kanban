-- ============================================================================
-- migration_PROD.sql : sb868_env_change_ledger (SB-868), PRODUCTION template. NOT APPLIED.
-- Design: System Architect (58a8ccf9), spec.md in this folder. Builder: Supabase Platform Engineer (cf702c67).
-- Apply ONCE on production (hzqqvbvhnzmgqivfigej) with apply_migration, name sb868_env_change_ledger, in an attended session
-- (application_name must not start with cloud:), only after the TEST build passed QA, outside the heartbeat slots.
-- Needs Jason's production apply words naming SB-868 and this file's md5 (see md5sums.txt). Fill the placeholders first:
--   <JASON_APPLY_WORDS>  Jason's exact apply words (inside the $w$ quotes; no quote escaping needed)
--   <JASON_SAID_AT>      when he said them, ISO-8601 with offset
-- Left unfilled, ddl_arm_override refuses (null quote / bad timestamp) and nothing is written.
-- The SHARED BODY is byte-identical to migration_TEST.sql. Below it, ONE production-only footer statement marks this
-- migration's own capture row as BOOTSTRAP (pending): the ledger does not exist before this apply, so the pre-apply check
-- cannot run for SB-868 itself. JARVIS resolves it after mirroring the TEST rows (spec section 9, step P6).
-- ============================================================================
select public.ddl_arm_override('d004215a-d352-4ebf-9f00-320a48ff6498'::uuid, nullif($w$DL-1 (standing instruction, 2026-12-02), until I say "revoke DL-1" or SB-874 replaces part 2:
1. For any ticket I have approved, TEST builds need no words from me. For tickets at L3 or below (the higher of the ticket's level and its category's level), package, prompt and profile md5s, production applies and rehearsed rollbacks need no words either, when the scope is unchanged, QA has given TEST GO and JARVIS's baseline check matches on production and TEST. JARVIS records the md5s and the evidence as its own decision in governance_audit, and may use this text as the quote to arm the ddl override for that apply.
2. The PM decides L2 items and accepts the Architect's recommended spec answers, and QA's recommended test rulings and AC fixes, below L4 when the agents agree. List them daily; I can reverse any.
3. Still mine: L4; any change to a governance object, an approval or identity function, the authority tables, or JARVIS's own prompt; security, money, legal, external or public commitments; new projects; scope changes; disagreements at L4.
4. Backup: until SB-875 recovery is live or 2026-12-16, if the nightly backup has no success for that UTC day by 22:40 ET and no run is queued or running, JARVIS may dispatch backup.yml on main once, that night after 22:40 ET or the next morning 07:15–08:20 ET, then log it and tell me. No other GitHub action.
5. Bring me at most 3 decisions a day in one digest, with what was decided for me and how to reverse it. Interrupt me only for urgent items.$w$, '<JASON'||'_APPLY_WORDS>'), '2026-12-02T20:33:00-05:00'::timestamptz);

-- PRODUCTION GATE: refuse on TEST (TEST carries _env.marker; production has none)
do $envgate$
begin
  if pg_catalog.to_regclass('_env.marker') is not null then
    raise exception 'SB-868: migration_PROD.sql refused, _env.marker exists (this is TEST)';
  end if;
end
$envgate$;

-- ===== SHARED BODY (byte-identical in migration_TEST.sql and migration_PROD.sql) =====
-- sb868_env_change_ledger (SB-868, L3, approved by Jason 2026-11-29 12:30 ET "SB-868 is approved", governance_audit 346e93a9;
-- filing words 11:59 ET, 83e4f0a4). Adds the environment change ledger, its append function, automatic migration capture,
-- the parity fingerprint and comparison, the pre-apply check and the ledger checks. Read-only functions write nothing.
-- Every new function name starts with audit_ or enforce_, so ddl_guard (G-D) protects it: replacing or dropping one needs
-- an attended override. The table is NOT added to ddl_guard's protected-table list here (see spec section 4.4).
-- Grants are explicit so the result is the same on both projects whatever their default privileges (SB-863).
set local lock_timeout = '5s';
set local statement_timeout = '120s';

do $sb868pre$
declare
  v_src text;
  v_re  text;
begin
  if coalesce(pg_catalog.current_setting('supabrain.ddl_override', true), '') = '' then
    raise exception 'SB-868: ddl_arm_override is not armed in this transaction';
  end if;
  if pg_catalog.to_regclass('public.env_change_ledger') is not null then
    raise exception 'SB-868: public.env_change_ledger already exists';
  end if;
  if pg_catalog.to_regclass('supabase_migrations.schema_migrations') is null then
    raise exception 'SB-868: supabase_migrations.schema_migrations not found';
  end if;
  select p.prosrc into v_src from pg_catalog.pg_proc p where p.oid = pg_catalog.to_regprocedure('public.ddl_guard()');
  v_re := pg_catalog.substring(v_src, 'c_protected_fn\s+constant\s+text\s*:=\s*''([^'']+)''');
  if v_re is null or 'audit_env_change_append' !~ v_re or 'enforce_env_change_ledger_append_only' !~ v_re then
    raise exception 'SB-868: ddl_guard protected-function list does not cover audit_ and enforce_ (found %)', coalesce(v_re, 'none');
  end if;
end
$sb868pre$;

-- 1. The ledger ------------------------------------------------------------------------------------------------------
create table public.env_change_ledger (
  id                  uuid        not null default pg_catalog.gen_random_uuid(),
  recorded_at         timestamptz not null default pg_catalog.clock_timestamp(),
  recorded_on         text        not null,
  environment         text        not null,
  occurred_at         timestamptz not null,
  source              text        not null,
  origin_id           uuid,
  actor               text        not null,
  actor_agent_id      uuid,
  app                 text,
  txid                bigint      not null default pg_catalog.txid_current(),
  ticket_code         text,
  jason_quote         text,
  governance_audit_id uuid,
  change_kind         text        not null,
  summary             text        not null,
  migration_name      text,
  migration_version   text,
  file_md5            text,
  stored_md5          text,
  override_tokens     text[]      not null default '{}',
  objects             jsonb       not null default '[]'::jsonb,
  persisted           boolean     not null,
  parity_class        text        not null,
  counterpart_id      uuid,
  mirrors_versions    text[]      not null default '{}',
  annotates_id        uuid,
  supersedes_id       uuid,
  object_pattern      text,
  evidence            text,
  meta                jsonb       not null default '{}'::jsonb,
  constraint env_change_ledger_pkey primary key (id),
  constraint env_change_ledger_recorded_on_chk check (recorded_on in ('prod', 'test')),
  constraint env_change_ledger_environment_chk check (environment in ('prod', 'test', 'both')),
  constraint env_change_ledger_env_scope_chk check (
    (recorded_on = 'prod' or environment in ('test', 'both'))
    and ((environment = 'both') = (change_kind = 'intentional_difference'))),
  constraint env_change_ledger_source_chk check (source in ('auto_migration', 'agent', 'backfill', 'mirror')),
  constraint env_change_ledger_mirror_chk check (
    (source = 'mirror') = (origin_id is not null)
    and (source <> 'mirror' or (recorded_on = 'prod' and environment = 'test'))),
  constraint env_change_ledger_kind_chk check (change_kind in ('migration', 'rolled_back_rehearsal', 'override_token', 'data_fix',
    'data_change', 'scheduled_task_prompt', 'registry_mirror', 'test_fixture', 'intentional_difference', 'parity_resolution', 'other')),
  constraint env_change_ledger_parity_chk check (parity_class in ('matched', 'pending', 'intentional_test_only',
    'intentional_prod_only', 'intentional_differs', 'drift', 'not_applicable')),
  constraint env_change_ledger_persisted_chk check (
    (change_kind <> 'rolled_back_rehearsal' or not persisted) and (persisted or parity_class = 'not_applicable')),
  constraint env_change_ledger_migration_chk check (change_kind <> 'migration' or migration_version is not null),
  constraint env_change_ledger_version_chk check (migration_version is null or migration_version ~ '^[0-9]{14}$'),
  constraint env_change_ledger_md5_chk check (
    (file_md5 is null or file_md5 ~ '^[0-9a-f]{8}([0-9a-f]{24})?$')
    and (stored_md5 is null or stored_md5 ~ '^[0-9a-f]{8}([0-9a-f]{24})?$')),
  constraint env_change_ledger_ticket_chk check (ticket_code is null or ticket_code ~ '^[A-Z][A-Z0-9]{1,5}-[0-9]{1,5}$'),
  constraint env_change_ledger_allowlist_chk check (
    change_kind <> 'intentional_difference'
    or (object_pattern is not null and parity_class in ('intentional_test_only', 'intentional_prod_only', 'intentional_differs')
        and jason_quote is not null and governance_audit_id is not null and persisted)),
  constraint env_change_ledger_text_chk check (
    pg_catalog.length(pg_catalog.btrim(actor)) between 1 and 120
    and pg_catalog.length(pg_catalog.btrim(summary)) between 1 and 500
    and (jason_quote is null or pg_catalog.length(jason_quote) <= 4000)
    and (evidence is null or pg_catalog.length(evidence) <= 2000)),
  constraint env_change_ledger_json_chk check (
    pg_catalog.jsonb_typeof(objects) = 'array' and pg_catalog.jsonb_typeof(meta) = 'object'),
  constraint env_change_ledger_counterpart_fkey foreign key (counterpart_id) references public.env_change_ledger (id),
  constraint env_change_ledger_annotates_fkey  foreign key (annotates_id)  references public.env_change_ledger (id),
  constraint env_change_ledger_supersedes_fkey foreign key (supersedes_id) references public.env_change_ledger (id)
);

create unique index env_change_ledger_origin_uq on public.env_change_ledger (environment, origin_id) where origin_id is not null;
create unique index env_change_ledger_base_migration_uq on public.env_change_ledger (environment, migration_version)
  where change_kind = 'migration' and annotates_id is null;
create index env_change_ledger_recorded_at_idx on public.env_change_ledger (recorded_at);
create index env_change_ledger_ticket_idx on public.env_change_ledger (ticket_code, recorded_at);
create index env_change_ledger_kind_idx on public.env_change_ledger (change_kind, parity_class);

alter table public.env_change_ledger enable row level security;
revoke all on table public.env_change_ledger from public, anon, authenticated, service_role;

comment on table public.env_change_ledger is
  'SB-868 environment change ledger. One row per change on TEST or production. Append-only; written only through public.audit_env_change_append(). Production holds both environments (TEST rows arrive as source=mirror); TEST holds its own rows. Intentional differences (change_kind intentional_difference, environment both) are written on both ledgers.';

-- 2. Append-only enforcement --------------------------------------------------------------------------------------------
create function public.enforce_env_change_ledger_append_only()
returns trigger
language plpgsql
set search_path = ''
as $f$
begin
  if tg_op = 'INSERT' then
    if coalesce(pg_catalog.current_setting('sb868.ledger_writer', true), '') = 'on' then
      return new;
    end if;
    raise exception 'SB-868: env_change_ledger is written only through public.audit_env_change_append(). Nothing was changed.'
      using errcode = '42501';
  end if;
  raise exception 'SB-868: env_change_ledger is append-only; % is refused. Correct a row by appending one with supersedes_id. Nothing was changed.', tg_op
    using errcode = '42501';
end
$f$;

create trigger enforce_env_change_ledger_append_only
  before insert or update or delete on public.env_change_ledger
  for each row execute function public.enforce_env_change_ledger_append_only();
create trigger enforce_env_change_ledger_no_truncate
  before truncate on public.env_change_ledger
  for each statement execute function public.enforce_env_change_ledger_append_only();

-- 3. Environment ----------------------------------------------------------------------------------------------------------
create function public.audit_env_current()
returns text
language plpgsql
stable
security definer
set search_path = ''
as $f$
declare
  v_env text;
begin
  if pg_catalog.to_regclass('_env.marker') is null then
    return 'prod';
  end if;
  execute 'select env from _env.marker limit 1' into v_env;
  if v_env = 'supabrain-test' then
    return 'test';
  end if;
  raise exception 'SB-868: _env.marker exists but says %; refusing to guess the environment', coalesce(v_env, 'null')
    using errcode = '22023';
end
$f$;

-- 4. Append (the only writer) ---------------------------------------------------------------------------------------------
create function public.audit_env_change_append(p_row jsonb)
returns uuid
language plpgsql
volatile
security definer
set search_path = ''
as $f$
declare
  c_keys constant text[] := array['environment', 'occurred_at', 'source', 'origin_id', 'actor', 'actor_agent_id', 'ticket_code',
    'jason_quote', 'governance_audit_id', 'change_kind', 'summary', 'migration_name', 'migration_version', 'file_md5', 'stored_md5',
    'override_tokens', 'objects', 'persisted', 'parity_class', 'counterpart_id', 'mirrors_versions', 'annotates_id', 'supersedes_id',
    'object_pattern', 'evidence', 'meta'];
  c_categories constant text[] := array['function', 'function_attr', 'relation', 'column', 'view', 'index', 'constraint', 'trigger',
    'policy', 'acl', 'default_acl', 'event_trigger', 'extension', 'schema', 'core', 'registry', 'meta_key'];
  v_env     text    := public.audit_env_current();
  v_app     text    := coalesce(pg_catalog.current_setting('application_name', true), '');
  v_cloud   boolean := coalesce(pg_catalog.current_setting('application_name', true), '') ~ '^cloud:';
  v_capture boolean := coalesce(pg_catalog.current_setting('sb868.capture', true), '') = 'on';
  v_import  boolean := coalesce(pg_catalog.current_setting('sb868.import', true), '') = 'on';
  v_bad     text;
  v_row     public.env_change_ledger%rowtype;
  v_ob      jsonb;
begin
  if pg_catalog.jsonb_typeof(p_row) is distinct from 'object' then
    raise exception 'SB-868: p_row must be a JSON object' using errcode = '22023';
  end if;
  select pg_catalog.string_agg(k, ', ' order by k) into v_bad
    from pg_catalog.jsonb_object_keys(p_row) k where k <> all (c_keys);
  if v_bad is not null then
    raise exception 'SB-868: unknown ledger field(s): %', v_bad using errcode = '22023';
  end if;

  v_row.id                  := pg_catalog.gen_random_uuid();
  v_row.recorded_at         := pg_catalog.clock_timestamp();
  v_row.recorded_on         := v_env;
  v_row.environment         := coalesce(p_row->>'environment', v_env);
  v_row.occurred_at         := coalesce((p_row->>'occurred_at')::timestamptz, pg_catalog.clock_timestamp());
  v_row.source              := coalesce(p_row->>'source', 'agent');
  v_row.origin_id           := (p_row->>'origin_id')::uuid;
  v_row.actor               := p_row->>'actor';
  v_row.actor_agent_id      := (p_row->>'actor_agent_id')::uuid;
  v_row.app                 := pg_catalog.left(v_app, 200);
  v_row.txid                := pg_catalog.txid_current();
  v_row.ticket_code         := p_row->>'ticket_code';
  v_row.jason_quote         := p_row->>'jason_quote';
  v_row.governance_audit_id := (p_row->>'governance_audit_id')::uuid;
  v_row.change_kind         := p_row->>'change_kind';
  v_row.summary             := p_row->>'summary';
  v_row.migration_name      := p_row->>'migration_name';
  v_row.migration_version   := p_row->>'migration_version';
  v_row.file_md5            := pg_catalog.lower(p_row->>'file_md5');
  v_row.stored_md5          := pg_catalog.lower(p_row->>'stored_md5');
  v_row.override_tokens     := coalesce((select pg_catalog.array_agg(pg_catalog.lower(t.x) order by t.n)
                                           from pg_catalog.jsonb_array_elements_text(
                                                  case when pg_catalog.jsonb_typeof(p_row->'override_tokens') = 'array'
                                                       then p_row->'override_tokens' else '[]'::jsonb end) with ordinality t (x, n)), '{}');
  v_row.objects             := coalesce(p_row->'objects', '[]'::jsonb);
  v_row.persisted           := (p_row->>'persisted')::boolean;
  v_row.parity_class        := p_row->>'parity_class';
  v_row.counterpart_id      := (p_row->>'counterpart_id')::uuid;
  v_row.mirrors_versions    := coalesce((select pg_catalog.array_agg(t.x order by t.n)
                                           from pg_catalog.jsonb_array_elements_text(
                                                  case when pg_catalog.jsonb_typeof(p_row->'mirrors_versions') = 'array'
                                                       then p_row->'mirrors_versions' else '[]'::jsonb end) with ordinality t (x, n)), '{}');
  v_row.annotates_id        := (p_row->>'annotates_id')::uuid;
  v_row.supersedes_id       := (p_row->>'supersedes_id')::uuid;
  v_row.object_pattern      := p_row->>'object_pattern';
  v_row.evidence            := p_row->>'evidence';
  v_row.meta                := coalesce(p_row->'meta', '{}'::jsonb);

  -- who may write what
  if v_row.source = 'auto_migration' and not v_capture then
    raise exception 'SB-868: source auto_migration is written only by the migration capture trigger' using errcode = '42501';
  end if;
  if v_capture and v_row.source <> 'auto_migration' then
    raise exception 'SB-868: the capture trigger writes source auto_migration only' using errcode = '42501';
  end if;
  if v_row.source = 'mirror' and not v_import then
    raise exception 'SB-868: source mirror is written only by public.audit_env_ledger_import()' using errcode = '42501';
  end if;
  if v_cloud and not v_capture then
    if v_row.source <> 'agent'
       or v_row.change_kind not in ('migration', 'data_fix', 'data_change', 'override_token', 'rolled_back_rehearsal', 'other')
       or v_row.parity_class not in ('pending', 'drift', 'not_applicable')
       or v_row.supersedes_id is not null then
      raise exception 'SB-868: a scheduled session (%) may append only agent rows of kind migration, data_fix, data_change, override_token, rolled_back_rehearsal or other, with parity pending, drift or not_applicable, and may not supersede', v_app
        using errcode = '42501';
    end if;
  end if;
  if v_env = 'test' and v_row.environment not in ('test', 'both') then
    raise exception 'SB-868: the TEST ledger records TEST changes only; production changes are recorded on production' using errcode = '22023';
  end if;
  if v_env = 'prod' and v_row.environment = 'test' and v_row.source <> 'mirror' then
    raise exception 'SB-868: record a TEST change on the TEST ledger; it reaches production through audit_env_ledger_export / audit_env_ledger_import'
      using errcode = '22023';
  end if;

  -- content
  if v_row.occurred_at > pg_catalog.clock_timestamp() + interval '5 minutes' then
    raise exception 'SB-868: occurred_at % is in the future', v_row.occurred_at using errcode = '22023';
  end if;
  if pg_catalog.jsonb_typeof(v_row.objects) is distinct from 'array' or pg_catalog.jsonb_array_length(v_row.objects) > 500 then
    raise exception 'SB-868: objects must be a JSON array of at most 500 {category, object_key, fp} entries' using errcode = '22023';
  end if;
  for v_ob in select e from pg_catalog.jsonb_array_elements(v_row.objects) e loop
    if pg_catalog.jsonb_typeof(v_ob) is distinct from 'object'
       or coalesce(v_ob->>'category', '') <> all (c_categories)
       or coalesce(pg_catalog.btrim(v_ob->>'object_key'), '') = ''
       or pg_catalog.jsonb_typeof(v_ob->'fp') not in ('string', 'null') then
      raise exception 'SB-868: bad objects entry %; use {"category": one of the fingerprint categories, "object_key": text, "fp": text or null}',
        pg_catalog.left(v_ob::text, 200) using errcode = '22023';
    end if;
  end loop;
  if exists (select 1 from pg_catalog.unnest(v_row.override_tokens) x
              where x !~ '^[0-9a-f]{8}(-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})?$') then
    raise exception 'SB-868: override_tokens entries must be token uuids or their first 8 hex characters' using errcode = '22023';
  end if;
  if exists (select 1 from pg_catalog.unnest(v_row.mirrors_versions) x where x !~ '^[0-9]{14}$') then
    raise exception 'SB-868: mirrors_versions entries must be 14-digit migration versions' using errcode = '22023';
  end if;
  if v_row.change_kind = 'intentional_difference' then
    if v_cloud then
      raise exception 'SB-868: intentional differences are attended only' using errcode = '42501';
    end if;
    if v_row.object_pattern is null or pg_catalog.btrim(v_row.object_pattern) = '' or pg_catalog.left(v_row.object_pattern, 1) <> '^' then
      raise exception 'SB-868: object_pattern must be an anchored regular expression (starting with ^) over category:object_key' using errcode = '22023';
    end if;
    begin
      perform '' ~ v_row.object_pattern;
    exception when others then
      raise exception 'SB-868: object_pattern is not a valid regular expression: %', sqlerrm using errcode = '22023';
    end;
  elsif v_row.object_pattern is not null then
    raise exception 'SB-868: object_pattern is only for change_kind intentional_difference' using errcode = '22023';
  end if;
  if v_row.change_kind = 'parity_resolution' and v_row.supersedes_id is null and v_row.counterpart_id is null then
    raise exception 'SB-868: a parity_resolution row names the row it resolves (supersedes_id) or its counterpart (counterpart_id)' using errcode = '22023';
  end if;
  if v_row.supersedes_id is not null and v_cloud then
    raise exception 'SB-868: superseding a row is attended only' using errcode = '42501';
  end if;
  if v_env = 'prod' and v_row.governance_audit_id is not null
     and not exists (select 1 from public.governance_audit g where g.id = v_row.governance_audit_id) then
    raise exception 'SB-868: governance_audit % not found on production', v_row.governance_audit_id using errcode = '23503';
  end if;
  if v_env = 'prod' and v_row.change_kind = 'intentional_difference'
     and not exists (select 1 from public.governance_audit g
                      where g.id = v_row.governance_audit_id and g.decided_by = 'Jason Paulsen' and g.decision = 'approved') then
    raise exception 'SB-868: an intentional difference needs a governance_audit row approved by Jason Paulsen' using errcode = '42501';
  end if;
  -- a migration row for a version that already has a base row on this ledger annotates it
  if v_row.change_kind = 'migration' and v_row.annotates_id is null and v_row.source in ('agent', 'backfill') then
    v_row.annotates_id := (select l.id from public.env_change_ledger l
                            where l.environment = v_row.environment and l.change_kind = 'migration'
                              and l.migration_version = v_row.migration_version and l.annotates_id is null);
  end if;

  perform pg_catalog.set_config('sb868.ledger_writer', 'on', true);
  insert into public.env_change_ledger values (v_row.*);
  perform pg_catalog.set_config('sb868.ledger_writer', '', true);
  return v_row.id;
end
$f$;

-- 5. Fingerprint objects (read-only) --------------------------------------------------------------------------------------
create function public.audit_env_allowlist()
returns table (id uuid, object_pattern text, parity_class text, governance_audit_id uuid, ticket_code text)
language sql
stable
set search_path = ''
as $f$
  select l.id, l.object_pattern, l.parity_class, l.governance_audit_id, l.ticket_code
    from public.env_change_ledger l
   where l.change_kind = 'intentional_difference'
     and not exists (select 1 from public.env_change_ledger r where r.supersedes_id = l.id)
$f$;

create function public.audit_env_fp_objects()
returns table (category text, object_key text, fp text, listed boolean)
language sql
stable
set search_path = ''
as $f$
with sch as (
  select n.oid, n.nspname, n.nspowner, n.nspacl from pg_catalog.pg_namespace n
   where n.nspname in ('public', 'family_gateway', 'archive', '_env')
),
fns as (
  select p.oid, s.nspname || '.' || p.proname || '(' || pg_catalog.pg_get_function_identity_arguments(p.oid) || ')' as sig
    from pg_catalog.pg_proc p join sch s on s.oid = p.pronamespace
   where not exists (select 1 from pg_catalog.pg_depend d
                      where d.classid = 'pg_catalog.pg_proc'::pg_catalog.regclass and d.objid = p.oid and d.deptype = 'e')
),
rels as (
  select c.oid, s.nspname || '.' || c.relname as qn, c.relkind
    from pg_catalog.pg_class c join sch s on s.oid = c.relnamespace
   where c.relkind in ('r', 'p', 'v', 'm', 'S', 'f')
     and not exists (select 1 from pg_catalog.pg_depend d
                      where d.classid = 'pg_catalog.pg_class'::pg_catalog.regclass and d.objid = c.oid and d.deptype = 'e')
),
fp as (
  select 'function'::text as category, f.sig as object_key, pg_catalog.md5(p.prosrc) as fp
    from fns f join pg_catalog.pg_proc p on p.oid = f.oid
  union all
  select 'function_attr', f.sig,
         pg_catalog.md5(pg_catalog.concat_ws('|', p.prokind, p.prosecdef, p.provolatile, p.proisstrict, p.proleakproof, p.proparallel,
                        l.lanname, pg_catalog.pg_get_function_result(p.oid), pg_catalog.array_to_string(p.proconfig, ','),
                        pg_catalog.pg_get_userbyid(p.proowner)))
    from fns f join pg_catalog.pg_proc p on p.oid = f.oid join pg_catalog.pg_language l on l.oid = p.prolang
  union all
  select 'relation', r.qn,
         pg_catalog.md5(pg_catalog.concat_ws('|', c.relkind, c.relrowsecurity, c.relforcerowsecurity, c.relpersistence,
                        pg_catalog.pg_get_userbyid(c.relowner), pg_catalog.array_to_string(c.reloptions, ',')))
    from rels r join pg_catalog.pg_class c on c.oid = r.oid
  union all
  select 'column', r.qn || '.' || a.attname,
         pg_catalog.md5(pg_catalog.concat_ws('|', pg_catalog.format_type(a.atttypid, a.atttypmod), a.attnotnull,
                        pg_catalog.pg_get_expr(ad.adbin, ad.adrelid), a.attidentity, a.attgenerated))
    from rels r
    join pg_catalog.pg_attribute a on a.attrelid = r.oid and a.attnum > 0 and not a.attisdropped
    left join pg_catalog.pg_attrdef ad on ad.adrelid = a.attrelid and ad.adnum = a.attnum
   where r.relkind in ('r', 'p', 'v', 'm', 'f')
  union all
  select 'view', r.qn, pg_catalog.md5(pg_catalog.pg_get_viewdef(r.oid, true))
    from rels r where r.relkind in ('v', 'm')
  union all
  select 'index', s.nspname || '.' || ic.relname, pg_catalog.md5(pg_catalog.pg_get_indexdef(i.indexrelid))
    from pg_catalog.pg_index i
    join pg_catalog.pg_class ic on ic.oid = i.indexrelid
    join rels r on r.oid = i.indrelid
    join sch s on s.oid = ic.relnamespace
  union all
  select 'constraint', r.qn || '.' || co.conname, pg_catalog.md5(pg_catalog.pg_get_constraintdef(co.oid))
    from pg_catalog.pg_constraint co join rels r on r.oid = co.conrelid
  union all
  select 'trigger', r.qn || '.' || t.tgname, pg_catalog.md5(pg_catalog.pg_get_triggerdef(t.oid) || '|' || t.tgenabled::text)
    from pg_catalog.pg_trigger t join rels r on r.oid = t.tgrelid
   where not t.tgisinternal
  union all
  select 'trigger', 'supabase_migrations.schema_migrations.' || t.tgname,
         pg_catalog.md5(pg_catalog.pg_get_triggerdef(t.oid) || '|' || t.tgenabled::text)
    from pg_catalog.pg_trigger t
   where t.tgrelid = pg_catalog.to_regclass('supabase_migrations.schema_migrations') and not t.tgisinternal
  union all
  select 'policy', r.qn || '.' || po.polname,
         pg_catalog.md5(pg_catalog.concat_ws('|', po.polcmd, po.polpermissive,
                        (select pg_catalog.string_agg(x::pg_catalog.regrole::text, ',' order by x::pg_catalog.regrole::text)
                           from pg_catalog.unnest(po.polroles) x),
                        pg_catalog.pg_get_expr(po.polqual, po.polrelid), pg_catalog.pg_get_expr(po.polwithcheck, po.polrelid)))
    from pg_catalog.pg_policy po join rels r on r.oid = po.polrelid
  union all
  select 'acl', 'relation:' || r.qn,
         pg_catalog.md5(coalesce((select pg_catalog.string_agg(x::text, ',' order by x::text)
                                    from pg_catalog.unnest(coalesce(c.relacl, pg_catalog.acldefault(
                                           case when c.relkind = 'S' then 's' else 'r' end::"char", c.relowner))) x), ''))
    from rels r join pg_catalog.pg_class c on c.oid = r.oid
  union all
  select 'acl', 'function:' || f.sig,
         pg_catalog.md5(coalesce((select pg_catalog.string_agg(x::text, ',' order by x::text)
                                    from pg_catalog.unnest(coalesce(p.proacl, pg_catalog.acldefault('f', p.proowner))) x), ''))
    from fns f join pg_catalog.pg_proc p on p.oid = f.oid
  union all
  select 'acl', 'schema:' || s.nspname,
         pg_catalog.md5(coalesce((select pg_catalog.string_agg(x::text, ',' order by x::text)
                                    from pg_catalog.unnest(coalesce(s.nspacl, pg_catalog.acldefault('n', s.nspowner))) x), ''))
    from sch s
  union all
  select 'default_acl', pg_catalog.pg_get_userbyid(d.defaclrole) || ':' || coalesce(n.nspname, '*') || ':' || d.defaclobjtype::text,
         pg_catalog.md5(coalesce((select pg_catalog.string_agg(x::text, ',' order by x::text) from pg_catalog.unnest(d.defaclacl) x), ''))
    from pg_catalog.pg_default_acl d left join pg_catalog.pg_namespace n on n.oid = d.defaclnamespace
  union all
  select 'event_trigger', e.evtname,
         pg_catalog.md5(pg_catalog.concat_ws('|', e.evtevent, e.evtfoid::pg_catalog.regprocedure::text, e.evtenabled,
                        pg_catalog.array_to_string(e.evttags, ',')))
    from pg_catalog.pg_event_trigger e
  union all
  select 'extension', x.extname, x.extversion from pg_catalog.pg_extension x
  union all
  select 'schema', s.nspname, pg_catalog.md5(pg_catalog.pg_get_userbyid(s.nspowner)) from sch s
  union all
  select 'core', 'phb_core_versions.active',
         coalesce((select pg_catalog.string_agg(v.version || ':' || v.core_md5, ',' order by v.version)
                     from public.phb_core_versions v where v.active), 'none')
  union all
  select 'registry', r.job, pg_catalog.md5(pg_catalog.concat_ws('|', r.host, r.enabled))
    from public.scheduled_job_registry r
  union all
  select 'meta_key', m.table_name || '.' || m.key_name, pg_catalog.md5(coalesce(m.owner, ''))
    from public.meta_key_registry m
),
al as (select a.object_pattern from public.audit_env_allowlist() a)
select f.category, f.object_key, f.fp,
       exists (select 1 from al where (f.category || ':' || f.object_key) ~ al.object_pattern) as listed
  from fp f
$f$;

-- 6. Fingerprint (read-only). No category: one row per category plus env, listed, allowlist and ledger rows.
--    With a category: buckets (md5(object_key) prefixes) while the scope holds more than 32 objects, else objects.
create function public.audit_env_parity_fingerprint(p_category text default null, p_prefix text default '',
                                                    p_include_listed boolean default false, p_granularity text default 'auto')
returns table (kind text, category text, bucket text, object_key text, fp text, n integer)
language plpgsql
stable
set search_path = ''
as $f$
#variable_conflict use_column
declare
  v_prefix text := coalesce(p_prefix, '');
  v_env    text := public.audit_env_current();
  v_n      integer;
begin
  if v_prefix !~ '^[0-9a-f]{0,8}$' then
    raise exception 'SB-868: p_prefix must be 0 to 8 lowercase hex characters' using errcode = '22023';
  end if;
  if coalesce(p_granularity, '') not in ('auto', 'bucket', 'object') then
    raise exception 'SB-868: p_granularity must be auto, bucket or object' using errcode = '22023';
  end if;
  if p_category is null then
    return query
      with o as (select * from public.audit_env_fp_objects())
      select 'env'::text, null::text, null::text, v_env, pg_catalog.current_setting('server_version'), null::integer
      union all
      select 'category', o.category, ''::text, null::text,
             pg_catalog.md5(coalesce(pg_catalog.string_agg(o.object_key || '=' || coalesce(o.fp, ''), E'\n' order by o.object_key)
                                       filter (where not o.listed), '')),
             (pg_catalog.count(*) filter (where not o.listed))::integer
        from o group by o.category
      union all
      select 'listed', o.category, null, null, null, pg_catalog.count(*)::integer
        from o where o.listed group by o.category
      union all
      select 'allowlist', null, null, null,
             pg_catalog.md5(coalesce((select pg_catalog.string_agg(a.object_pattern || '|' || a.parity_class || '|' || coalesce(a.governance_audit_id::text, ''),
                                                                   E'\n' order by a.object_pattern, a.parity_class)
                                        from public.audit_env_allowlist() a), '')),
             (select pg_catalog.count(*)::integer from public.audit_env_allowlist())
      union all
      select 'ledger', null, null, null,
             pg_catalog.md5(coalesce((select pg_catalog.string_agg(l.id::text, ',' order by l.id)
                                        from public.env_change_ledger l where l.environment = v_env and l.source <> 'mirror'), '')),
             (select pg_catalog.count(*)::integer from public.env_change_ledger l where l.environment = v_env and l.source <> 'mirror');
    return;
  end if;

  select pg_catalog.count(*)::integer into v_n
    from public.audit_env_fp_objects() o
   where o.category = p_category and (p_include_listed or not o.listed)
     and pg_catalog.left(pg_catalog.md5(o.object_key), pg_catalog.length(v_prefix)) = v_prefix;

  if p_granularity = 'bucket' or (p_granularity = 'auto' and v_n > 32 and pg_catalog.length(v_prefix) < 8) then
    return query
      select 'bucket'::text, o.category, pg_catalog.left(pg_catalog.md5(o.object_key), pg_catalog.length(v_prefix) + 1), null::text,
             pg_catalog.md5(pg_catalog.string_agg(o.object_key || '=' || coalesce(o.fp, ''), E'\n' order by o.object_key)),
             pg_catalog.count(*)::integer
        from public.audit_env_fp_objects() o
       where o.category = p_category and (p_include_listed or not o.listed)
         and pg_catalog.left(pg_catalog.md5(o.object_key), pg_catalog.length(v_prefix)) = v_prefix
       group by o.category, pg_catalog.left(pg_catalog.md5(o.object_key), pg_catalog.length(v_prefix) + 1);
  else
    return query
      select case when o.listed then 'object_listed' else 'object' end, o.category, v_prefix, o.object_key, o.fp, 1
        from public.audit_env_fp_objects() o
       where o.category = p_category and (p_include_listed or not o.listed)
         and pg_catalog.left(pg_catalog.md5(o.object_key), pg_catalog.length(v_prefix)) = v_prefix;
  end if;
end
$f$;

-- 7. Comparison (read-only; run on production with TEST's fingerprint rows as input) -------------------------------------
--    p_mode full:   p_other = jsonb_agg of TEST audit_env_parity_fingerprint(...) rows (any level, any mix).
--    p_mode subset: p_other = [{category, object_key, fp}] expected on THIS environment (post-apply check; fp null = absent).
create function public.audit_env_parity_compare(p_other jsonb, p_mode text default 'full')
returns table (check_code text, check_name text, subject text, is_violation boolean, severity text, detail text)
language plpgsql
stable
set search_path = ''
as $f$
#variable_conflict use_column
declare
  c_prot constant text := '^(public\.)?(enforce_|audit_|phb_|log_scheduled_run_|decide_work_item|wip_release|ddl_|external_connection_)';
  v_env   text := public.audit_env_current();
  v_other text;
  v_cnt   bigint;
  v_rows  bigint;
  r       record;
begin
  if pg_catalog.jsonb_typeof(p_other) is distinct from 'array' then
    raise exception 'SB-868: p_other must be a JSON array' using errcode = '22023';
  end if;
  if coalesce(p_mode, '') not in ('full', 'subset') then
    raise exception 'SB-868: p_mode must be full or subset' using errcode = '22023';
  end if;

  if p_mode = 'subset' then
    return query
      with e as (
        select x->>'category' as category, x->>'object_key' as object_key, x->>'fp' as fp
          from pg_catalog.jsonb_array_elements(p_other) x),
      o as (select * from public.audit_env_fp_objects())
      select 'P5'::text, 'Objects match the expected fingerprints (post-apply)'::text, e.category || ':' || e.object_key, true, 'high'::text,
             'expected ' || coalesce(pg_catalog.left(e.fp, 8), 'absent') || ', found ' || coalesce(pg_catalog.left(o.fp, 8), 'absent')
               || ' on ' || v_env
        from e left join o on o.category = e.category and o.object_key = e.object_key
       where o.fp is distinct from e.fp;
    get diagnostics v_cnt = row_count;
    if v_cnt = 0 then
      return query select 'P5'::text, 'Objects match the expected fingerprints (post-apply)'::text, 'all'::text, false, 'info'::text,
        'pass: ' || pg_catalog.jsonb_array_length(p_other) || ' expected objects match on ' || v_env;
    end if;
    return;
  end if;

  -- full mode
  if v_env <> 'prod' then
    raise exception 'SB-868: run the comparison on production, with the TEST fingerprint rows as input' using errcode = '22023';
  end if;
  select x->>'object_key' into v_other from pg_catalog.jsonb_array_elements(p_other) x where x->>'kind' = 'env' limit 1;
  if v_other is not null and v_other <> 'test' then
    raise exception 'SB-868: the input fingerprint is from %, expected test', v_other using errcode = '22023';
  end if;

  v_rows := pg_catalog.jsonb_array_length(p_other);

  -- P1 allowlist
  return query
    with l as (select * from public.audit_env_parity_fingerprint() f where f.kind = 'allowlist')
    select 'P1'::text, 'Intentional-difference allowlists are identical on both ledgers'::text, 'allowlist'::text,
           (o.fp is distinct from l.fp), case when o.fp is distinct from l.fp then 'high' else 'info' end,
           case when o.fp is distinct from l.fp
                then 'production has ' || l.n || ' entries (' || pg_catalog.left(l.fp, 8) || '), TEST has ' || o.n || ' (' || pg_catalog.left(o.fp, 8)
                     || '); write the missing intentional_difference rows on the side that lacks them'
                else 'pass: ' || l.n || ' entries on both (' || pg_catalog.left(l.fp, 8) || ')' end
      from pg_catalog.jsonb_to_recordset(p_other) as o (kind text, category text, bucket text, object_key text, fp text, n integer) cross join l where o.kind = 'allowlist';

  -- P4 TEST ledger mirrored to production
  return query
    with m as (
      select pg_catalog.md5(coalesce(pg_catalog.string_agg(l.origin_id::text, ',' order by l.origin_id), '')) as fp, pg_catalog.count(*)::integer as n
        from public.env_change_ledger l where l.environment = 'test' and l.source = 'mirror')
    select 'P4'::text, 'Every TEST ledger row is mirrored on production'::text, 'ledger'::text,
           (o.fp is distinct from m.fp), case when o.fp is distinct from m.fp then 'warning' else 'info' end,
           case when o.fp is distinct from m.fp
                then 'TEST ledger has ' || o.n || ' rows, production holds ' || m.n
                     || ' mirrors; run select public.audit_env_ledger_export(<last mirrored recorded_at>) on TEST and pass the result to public.audit_env_ledger_import() here'
                else 'pass: ' || m.n || ' TEST rows mirrored' end
      from pg_catalog.jsonb_to_recordset(p_other) as o (kind text, category text, bucket text, object_key text, fp text, n integer) cross join m where o.kind = 'ledger';

  -- P2 categories
  if exists (select 1 from pg_catalog.jsonb_to_recordset(p_other) as q (kind text, category text, bucket text, object_key text, fp text, n integer) where q.kind = 'category') then
    return query
      with l as (select f.category, f.fp, f.n from public.audit_env_parity_fingerprint() f where f.kind = 'category'),
      o as (select s.category, s.fp, s.n from pg_catalog.jsonb_to_recordset(p_other) as s (kind text, category text, bucket text, object_key text, fp text, n integer) where s.kind = 'category'),
      d as (
        select coalesce(l.category, o.category) as category, coalesce(l.fp, pg_catalog.md5('')) as lfp, coalesce(l.n, 0) as ln,
               coalesce(o.fp, pg_catalog.md5('')) as ofp, coalesce(o.n, 0) as onn
          from l full join o on o.category = l.category)
      select 'P2'::text, 'TEST and production objects match (allowlisted objects excluded)'::text, 'category:' || d.category, true, 'warning'::text,
             'production ' || d.ln || ' objects (' || pg_catalog.left(d.lfp, 8) || '), TEST ' || d.onn || ' (' || pg_catalog.left(d.ofp, 8)
               || '); drill: run select jsonb_agg(f) from public.audit_env_parity_fingerprint(''' || d.category
               || ''') f on TEST and pass it to this function'
        from d where d.lfp is distinct from d.ofp;
    get diagnostics v_cnt = row_count;
    if v_cnt = 0 then
      return query select 'P2'::text, 'TEST and production objects match (allowlisted objects excluded)'::text, 'all'::text, false, 'info'::text,
        'pass: ' || (select pg_catalog.count(*) from pg_catalog.jsonb_to_recordset(p_other) as q (kind text, category text, bucket text, object_key text, fp text, n integer) where q.kind = 'category') || ' categories match; allowlisted objects: '
          || coalesce((select pg_catalog.sum(q.n) from pg_catalog.jsonb_to_recordset(p_other) as q (kind text, category text, bucket text, object_key text, fp text, n integer) where q.kind = 'listed'), 0) || ' on TEST, '
          || coalesce((select pg_catalog.sum(f.n) from public.audit_env_parity_fingerprint() f where f.kind = 'listed'), 0) || ' on production';
    end if;
  end if;

  -- P2 buckets: compare at the same granularity as the input
  for r in select distinct s.category, pg_catalog.left(s.bucket, pg_catalog.length(s.bucket) - 1) as parent
             from pg_catalog.jsonb_to_recordset(p_other) as s (kind text, category text, bucket text, object_key text, fp text, n integer) where s.kind = 'bucket' loop
    return query
      with l as (select f.bucket, f.fp, f.n from public.audit_env_parity_fingerprint(r.category, r.parent, false, 'bucket') f),
      o as (select s.bucket, s.fp, s.n from pg_catalog.jsonb_to_recordset(p_other) as s (kind text, category text, bucket text, object_key text, fp text, n integer) where s.kind = 'bucket' and s.category = r.category
              and pg_catalog.left(s.bucket, pg_catalog.length(s.bucket) - 1) = r.parent)
      select 'P2'::text, 'TEST and production objects match (allowlisted objects excluded)'::text,
             r.category || ':bucket ' || coalesce(l.bucket, o.bucket), true, 'warning'::text,
             'production ' || coalesce(l.n, 0) || ' objects, TEST ' || coalesce(o.n, 0) || '; drill: audit_env_parity_fingerprint('''
               || r.category || ''', ''' || coalesce(l.bucket, o.bucket) || ''')'
        from l full join o on o.bucket = l.bucket
       where l.fp is distinct from o.fp;
  end loop;

  -- P2/P3 objects: classify every difference
  for r in select s.category, s.bucket as scope, pg_catalog.bool_or(s.kind = 'object_listed') as incl from pg_catalog.jsonb_to_recordset(p_other) as s (kind text, category text, bucket text, object_key text, fp text, n integer) where s.kind in ('object', 'object_listed') group by s.category, s.bucket loop
    return query
      with l as (select f.object_key, f.fp, f.kind from public.audit_env_parity_fingerprint(r.category, coalesce(r.scope, ''), r.incl, 'object') f),
      o as (select s.object_key, s.fp, s.kind from pg_catalog.jsonb_to_recordset(p_other) as s (kind text, category text, bucket text, object_key text, fp text, n integer)
             where s.kind in ('object', 'object_listed') and s.category = r.category and coalesce(s.bucket, '') = coalesce(r.scope, '')),
      d as (
        select coalesce(l.object_key, o.object_key) as object_key, l.fp as pfp, o.fp as tfp,
               (l.object_key is not null) as on_prod, (o.object_key is not null) as on_test,
               (coalesce(l.kind, '') = 'object_listed' or coalesce(o.kind, '') = 'object_listed') as listed
          from l full join o on o.object_key = l.object_key
         where l.object_key is null or o.object_key is null or l.fp is distinct from o.fp),
      c as (
        select d.*,
               (select pg_catalog.jsonb_build_object('id', b.id, 'ticket', coalesce(l2.ticket_code, b.ticket_code, ''), 'age_days',
                         pg_catalog.date_part('day', pg_catalog.now() - b.occurred_at)::integer)
                  from public.env_change_ledger l2
                  cross join lateral pg_catalog.jsonb_array_elements(l2.objects) ob
                  join public.env_change_ledger b on b.id = coalesce(l2.annotates_id, l2.id)
                 where l2.environment = 'test' and l2.parity_class = 'pending' and l2.persisted
                   and ob->>'category' = r.category and ob->>'object_key' = d.object_key
                   and (ob->>'fp') is not distinct from d.tfp
                   and not exists (select 1 from public.env_change_ledger x
                                    where x.counterpart_id = b.id or x.supersedes_id = b.id
                                       or (b.migration_version is not null and b.migration_version = any (x.mirrors_versions)))
                 order by l2.occurred_at desc limit 1) as pend,
               (select coalesce(l3.ticket_code, '?') || ' ' || l3.change_kind || ' ' || pg_catalog.to_char(l3.occurred_at, 'YYYY-MM-DD') || ' (' || l3.environment || ')'
                  from public.env_change_ledger l3
                  cross join lateral pg_catalog.jsonb_array_elements(l3.objects) ob3
                 where ob3->>'category' = r.category and ob3->>'object_key' = d.object_key
                 order by l3.occurred_at desc limit 1) as last_change
          from d)
      select case when c.listed then 'P2' when c.pend is not null then 'P3' else 'P2' end,
             case when c.pend is not null and not c.listed then 'TEST changes awaiting production (pending)'
                  else 'TEST and production objects match (allowlisted objects excluded)' end,
             r.category || ':' || c.object_key,
             (not c.listed and c.pend is null),
             case when c.listed then 'info'
                  when c.pend is not null then case when (c.pend->>'age_days')::integer > 7 then 'warning' else 'info' end
                  when r.category in ('acl', 'default_acl', 'policy', 'event_trigger') then 'high'
                  when c.object_key ~ c_prot then 'high'
                  else 'medium' end,
             case when not c.on_test then 'only on production (' || pg_catalog.left(coalesce(c.pfp, ''), 8) || ')'
                  when not c.on_prod then 'only on TEST (' || pg_catalog.left(coalesce(c.tfp, ''), 8) || ')'
                  else 'production ' || pg_catalog.left(coalesce(c.pfp, ''), 8) || ', TEST ' || pg_catalog.left(coalesce(c.tfp, ''), 8) end
               || case when c.listed then '; allowlisted'
                       when c.pend is not null then '; pending ' || (c.pend->>'ticket') || ' (TEST ledger row ' || (c.pend->>'id') || ', '
                                                    || (c.pend->>'age_days') || ' days)'
                       else '; DRIFT, not in the allowlist and no pending TEST change' end
               || coalesce('; last ledger change: ' || c.last_change, '; no ledger row names this object')
        from c;
  end loop;

  if v_rows = 0 then
    return query select 'P2'::text, 'TEST and production objects match (allowlisted objects excluded)'::text, 'input'::text, true, 'warning'::text,
      'no TEST fingerprint rows were given'::text;
  end if;
end
$f$;

-- 8. Ledger checks on this environment (read-only) -----------------------------------------------------------------------
create function public.audit_env_ledger_checks(p_hours integer default 24)
returns table (check_code text, check_name text, subject text, is_violation boolean, severity text, detail text)
language plpgsql
stable
set search_path = ''
as $f$
#variable_conflict use_column
declare
  c_window constant text := '20261115000000';
  v_env    text := public.audit_env_current();
  v_golive text;
  v_cnt    bigint;
begin
  select pg_catalog.min(l.migration_version) into v_golive
    from public.env_change_ledger l where l.source = 'auto_migration' and l.environment = v_env;

  -- P0 capture trigger present and enabled
  return query
    select 'P0'::text, 'Migration capture trigger is installed and enabled'::text, 'supabase_migrations.schema_migrations'::text,
           not ok, case when ok then 'info' else 'high' end,
           case when ok then 'pass: audit_env_migration_capture enabled'
                else 'trigger audit_env_migration_capture missing or disabled: migrations on ' || v_env || ' are not being recorded' end
      from (select exists (select 1 from pg_catalog.pg_trigger t join pg_catalog.pg_proc p on p.oid = t.tgfoid
                            where t.tgrelid = pg_catalog.to_regclass('supabase_migrations.schema_migrations')
                              and p.proname = 'audit_env_migration_capture' and t.tgenabled in ('O', 'A')) as ok) z;

  -- P6 every migration has a base ledger row
  return query
    select 'P6'::text, 'Every migration on this environment has a ledger row'::text, m.version || ' ' || coalesce(m.name, ''), true,
           case when v_golive is not null and m.version >= v_golive then 'high' else 'medium' end,
           case when v_golive is not null and m.version >= v_golive
                then 'applied after go-live (' || v_golive || ') but not captured on ' || v_env
                else 'before go-live: backfill with public.audit_env_backfill_migrations()' end
      from supabase_migrations.schema_migrations m
     where m.version >= c_window
       and not exists (select 1 from public.env_change_ledger l
                        where l.environment = v_env and l.change_kind = 'migration' and l.migration_version = m.version and l.annotates_id is null);
  get diagnostics v_cnt = row_count;
  if v_cnt = 0 then
    return query select 'P6'::text, 'Every migration on this environment has a ledger row'::text, 'all'::text, false, 'info'::text,
      'pass: ' || (select pg_catalog.count(*) from supabase_migrations.schema_migrations m where m.version >= c_window)
        || ' migrations since ' || c_window || ' on ' || v_env || ' have ledger rows (go-live ' || coalesce(v_golive, 'not yet') || ')';
  end if;

  -- P7 every override token since the window is named by a ledger row
  return query
    select 'P7'::text, 'Every override token is recorded in the ledger'::text,
           'token ' || pg_catalog.left(t.id::text, 8) || ' armed ' || pg_catalog.to_char(t.armed_at, 'YYYY-MM-DD HH24:MI'), true, 'warning'::text,
           'no ledger row on ' || v_env || ' lists this token; record it (change_kind override_token, or on the migration row)'
      from public.ddl_override_tokens t
     where t.armed_at >= pg_catalog.to_timestamp(c_window, 'YYYYMMDDHH24MISS')
       and not exists (select 1 from public.env_change_ledger l cross join lateral pg_catalog.unnest(l.override_tokens) x
                        where l.environment = v_env and t.id::text like x || '%');
  get diagnostics v_cnt = row_count;
  if v_cnt = 0 then
    return query select 'P7'::text, 'Every override token is recorded in the ledger'::text, 'all'::text, false, 'info'::text,
      'pass: every override token since ' || c_window || ' is named by a ledger row on ' || v_env;
  end if;

  -- P8 automatic rows are annotated (ticket, Jason's words) within p_hours
  return query
    select 'P8'::text, 'Captured migrations are annotated with ticket and Jason''s words'::text,
           a.migration_version || ' ' || coalesce(a.migration_name, ''), true, 'warning'::text,
           'captured ' || pg_catalog.to_char(a.occurred_at, 'YYYY-MM-DD HH24:MI') || ' with no agent annotation (ticket, quote, file md5, objects)'
      from public.env_change_ledger a
     where a.environment = v_env and a.source = 'auto_migration'
       and a.occurred_at < pg_catalog.now() - pg_catalog.make_interval(hours => p_hours)
       and not exists (select 1 from public.env_change_ledger n where n.annotates_id = a.id);

  if v_env = 'prod' then
    -- P9 production migrations applied without a matching TEST entry (AC3 after the fact)
    return query
      select 'P9'::text, 'Production migrations name the TEST migration they mirror'::text,
             a.migration_version || ' ' || coalesce(a.migration_name, ''), true, 'high'::text,
             'parity_class drift: ' || coalesce(a.meta->>'preapply', 'no pre-apply check') || coalesce('; ' || (a.meta->>'postapply'), '')
        from public.env_change_ledger a
       where a.environment = 'prod' and a.source = 'auto_migration' and a.change_kind = 'migration' and a.parity_class = 'drift'
         and not exists (select 1 from public.env_change_ledger x where x.supersedes_id = a.id);
    get diagnostics v_cnt = row_count;
    if v_cnt = 0 then
      return query select 'P9'::text, 'Production migrations name the TEST migration they mirror'::text, 'all'::text, false, 'info'::text,
        'pass: no unresolved production migration without a TEST entry'::text;
    end if;
    -- P10 pending TEST changes older than 7 days
    return query
      select 'P10'::text, 'TEST changes reach production or are declared TEST-only within 7 days'::text,
             b.migration_version || ' ' || coalesce(b.migration_name, b.summary), false, 'warning'::text,
             'pending since ' || pg_catalog.to_char(b.occurred_at, 'YYYY-MM-DD') || coalesce(' (' || b.ticket_code || ')', '')
        from public.env_change_ledger b
       where b.environment = 'test' and b.annotates_id is null and b.change_kind = 'migration' and b.persisted
         and b.occurred_at < pg_catalog.now() - interval '7 days'
         and exists (select 1 from public.env_change_ledger n where (n.id = b.id or n.annotates_id = b.id) and n.parity_class = 'pending')
         and not exists (select 1 from public.env_change_ledger n where (n.id = b.id or n.annotates_id = b.id) and n.parity_class <> 'pending')
         and not exists (select 1 from public.env_change_ledger x
                          where x.counterpart_id = b.id or x.supersedes_id = b.id or b.migration_version = any (x.mirrors_versions));
  end if;
end
$f$;

-- 9. Pre-apply check and assert (production) ------------------------------------------------------------------------------
create function public.audit_env_preapply_check(p_test_versions text[], p_migration_name text default null,
                                                p_prod_only_ledger_id uuid default null)
returns table (ok boolean, code text, detail text, counterpart_id uuid)
language plpgsql
stable
set search_path = ''
as $f$
#variable_conflict use_column
declare
  v_env   text := public.audit_env_current();
  v       text;
  r       record;
  v_first uuid;
  v_n     integer := coalesce(pg_catalog.cardinality(p_test_versions), 0);
begin
  if v_env <> 'prod' then
    return query select false, 'NOT_PRODUCTION'::text, 'the pre-apply check runs on production only'::text, null::uuid;
    return;
  end if;
  if p_prod_only_ledger_id is not null then
    if v_n > 0 then
      return query select false, 'BOTH_GIVEN'::text, 'name TEST versions or a production-only allowlist row, not both'::text, null::uuid;
    elsif exists (select 1 from public.audit_env_allowlist() a where a.id = p_prod_only_ledger_id and a.parity_class = 'intentional_prod_only') then
      return query select true, 'PROD_ONLY'::text, ('declared production-only by ledger row ' || p_prod_only_ledger_id)::text, p_prod_only_ledger_id;
    else
      return query select false, 'PROD_ONLY_NOT_DECLARED'::text,
        ('ledger row ' || p_prod_only_ledger_id || ' is not an active intentional_prod_only allowlist entry')::text, null::uuid;
    end if;
    return;
  end if;
  if v_n = 0 then
    return query select false, 'NO_TEST_VERSION'::text, 'name the TEST migration version(s) this production migration mirrors'::text, null::uuid;
    return;
  end if;
  foreach v in array p_test_versions loop
    select l.id, l.migration_name, l.persisted,
           exists (select 1 from public.env_change_ledger x where x.counterpart_id = l.id or v = any (x.mirrors_versions)) as used
      into r
      from public.env_change_ledger l
     where l.environment = 'test' and l.change_kind = 'migration' and l.migration_version = v and l.annotates_id is null;
    if not found then
      return query select false, 'NO_TEST_ENTRY'::text,
        ('no TEST ledger row for migration ' || v || ' on production; mirror the TEST ledger first (audit_env_ledger_export on TEST, audit_env_ledger_import here)')::text,
        null::uuid;
      return;
    end if;
    if not r.persisted then
      return query select false, 'NOT_PERSISTED'::text, ('TEST migration ' || v || ' is recorded as not persisted')::text, null::uuid;
      return;
    end if;
    if r.used then
      return query select false, 'ALREADY_MIRRORED'::text, ('TEST migration ' || v || ' is already mirrored by a production migration')::text, null::uuid;
      return;
    end if;
    if v_n = 1 and p_migration_name is not null and r.migration_name is distinct from p_migration_name then
      return query select false, 'NAME_MISMATCH'::text,
        ('TEST migration ' || v || ' is ' || coalesce(r.migration_name, 'unnamed') || ', not ' || p_migration_name)::text, null::uuid;
      return;
    end if;
    v_first := coalesce(v_first, r.id);
  end loop;
  return query select true, 'OK'::text,
    ('TEST migration(s) ' || pg_catalog.array_to_string(p_test_versions, ', ') || ' found; expected objects are on the rows annotating ' || v_first)::text,
    v_first;
end
$f$;

create function public.audit_env_preapply_assert(p_test_versions text[], p_migration_name text default null,
                                                 p_prod_only_ledger_id uuid default null)
returns uuid
language plpgsql
volatile
set search_path = ''
as $f$
declare
  r record;
begin
  select * into r from public.audit_env_preapply_check(p_test_versions, p_migration_name, p_prod_only_ledger_id) c limit 1;
  if not r.ok then
    raise exception 'SB-868 PRE-APPLY: % (%). Nothing was applied.', r.detail, r.code using errcode = '42501';
  end if;
  perform pg_catalog.set_config('sb868.preapply',
    pg_catalog.jsonb_build_object('code', r.code, 'counterpart_id', r.counterpart_id,
                                  'test_versions', pg_catalog.to_jsonb(coalesce(p_test_versions, '{}'::text[])),
                                  'prod_only_ledger_id', p_prod_only_ledger_id)::text, true);
  return r.counterpart_id;
end
$f$;

-- 10. Automatic capture of every applied migration -----------------------------------------------------------------------
create function public.audit_env_migration_capture()
returns trigger
language plpgsql
security definer
set search_path = ''
as $f$
declare
  v_env      text;
  v_pre      jsonb;
  v_class    text;
  v_cp       uuid;
  v_expected jsonb;
  v_mism     integer;
  v_post     text;
  v_mirrors  text[] := '{}';
begin
  begin
    v_env := public.audit_env_current();
    v_pre := nullif(coalesce(pg_catalog.current_setting('sb868.preapply', true), ''), '')::jsonb;
    if v_env = 'test' then
      v_class := 'pending';
    elsif v_pre is null then
      v_class := 'drift';
    elsif v_pre->>'code' = 'BOOTSTRAP' then
      v_class := 'pending';
    elsif v_pre->>'code' = 'PROD_ONLY' then
      v_class := 'intentional_prod_only';
    else
      v_cp := (v_pre->>'counterpart_id')::uuid;
      select coalesce(pg_catalog.array_agg(x), '{}') into v_mirrors from pg_catalog.jsonb_array_elements_text(v_pre->'test_versions') x;
      select coalesce(pg_catalog.jsonb_agg(ob), '[]'::jsonb) into v_expected
        from public.env_change_ledger l cross join lateral pg_catalog.jsonb_array_elements(l.objects) ob
       where l.environment = 'test' and l.change_kind = 'migration' and l.migration_version = any (v_mirrors);
      if pg_catalog.jsonb_array_length(v_expected) = 0 then
        v_class := 'pending';
        v_post := 'no expected objects recorded on the TEST rows';
      else
        select pg_catalog.count(*) into v_mism from public.audit_env_parity_compare(v_expected, 'subset') c where c.is_violation;
        v_class := case when v_mism = 0 then 'matched' else 'drift' end;
        v_post := case when v_mism = 0 then 'post-apply: ' || pg_catalog.jsonb_array_length(v_expected) || ' expected objects match'
                       else 'post-apply: ' || v_mism || ' expected objects differ' end;
      end if;
    end if;
    perform pg_catalog.set_config('sb868.capture', 'on', true);
    perform public.audit_env_change_append(pg_catalog.jsonb_build_object(
      'source', 'auto_migration', 'change_kind', 'migration', 'actor', 'auto', 'occurred_at', pg_catalog.now(),
      'migration_version', new.version, 'migration_name', new.name,
      'stored_md5', pg_catalog.md5(coalesce(pg_catalog.array_to_string(new.statements, E'\n'), '')),
      'override_tokens', (select coalesce(pg_catalog.jsonb_agg(t.id::text order by t.armed_at), '[]'::jsonb)
                            from public.ddl_override_tokens t where t.txid = pg_catalog.txid_current()),
      'persisted', true, 'parity_class', v_class, 'counterpart_id', v_cp, 'mirrors_versions', pg_catalog.to_jsonb(v_mirrors),
      'summary', 'auto: migration ' || coalesce(new.name, new.version) || ' applied on ' || v_env,
      'meta', pg_catalog.jsonb_strip_nulls(pg_catalog.jsonb_build_object(
                'statements', pg_catalog.cardinality(new.statements), 'created_by', new.created_by,
                'preapply', case when v_env = 'prod' then coalesce(v_pre->>'code', 'missing') end, 'postapply', v_post))));
    perform pg_catalog.set_config('sb868.capture', '', true);
  exception when others then
    perform pg_catalog.set_config('sb868.capture', '', true);
    raise warning 'SB-868: ledger capture failed for migration % (%): % (%)', new.version, new.name, sqlerrm, sqlstate;
  end;
  return null;
end
$f$;

create trigger audit_env_migration_capture
  after insert on supabase_migrations.schema_migrations
  for each row execute function public.audit_env_migration_capture();

-- 11. Mirror TEST rows to production, and backfill --------------------------------------------------------------------------
create function public.audit_env_ledger_export(p_since timestamptz default '-infinity')
returns jsonb
language plpgsql
stable
set search_path = ''
as $f$
begin
  if public.audit_env_current() <> 'test' then
    raise exception 'SB-868: export runs on TEST; production is the receiving side' using errcode = '22023';
  end if;
  return coalesce((select pg_catalog.jsonb_agg(pg_catalog.to_jsonb(l) order by l.recorded_at, l.id)
                     from public.env_change_ledger l
                    where l.environment = 'test' and l.recorded_at >= p_since), '[]'::jsonb);
end
$f$;

create function public.audit_env_ledger_import(p_rows jsonb)
returns integer
language plpgsql
volatile
security definer
set search_path = ''
as $f$
declare
  x     jsonb;
  v_n   integer := 0;
  v_ga  uuid;
  v_ref jsonb;
  v_map uuid;
  k     text;
  v_new jsonb;
begin
  if public.audit_env_current() <> 'prod' then
    raise exception 'SB-868: import runs on production' using errcode = '22023';
  end if;
  if coalesce(pg_catalog.current_setting('application_name', true), '') ~ '^cloud:' then
    raise exception 'SB-868: mirroring the TEST ledger is attended only' using errcode = '42501';
  end if;
  if pg_catalog.jsonb_typeof(p_rows) is distinct from 'array' then
    raise exception 'SB-868: p_rows must be the JSON array returned by audit_env_ledger_export on TEST' using errcode = '22023';
  end if;
  perform pg_catalog.set_config('sb868.import', 'on', true);
  for x in select e from pg_catalog.jsonb_array_elements(p_rows) e order by (e->>'recorded_at')::timestamptz, e->>'id' loop
    if x->>'recorded_on' is distinct from 'test' or x->>'environment' is distinct from 'test' then
      raise exception 'SB-868: row % is not a TEST row (recorded_on %, environment %)', x->>'id', x->>'recorded_on', x->>'environment'
        using errcode = '22023';
    end if;
    continue when exists (select 1 from public.env_change_ledger l where l.environment = 'test' and l.origin_id = (x->>'id')::uuid);
    v_ref := '{}'::jsonb;
    v_new := pg_catalog.jsonb_build_object('environment', 'test', 'source', 'mirror', 'origin_id', x->>'id');
    foreach k in array array['annotates_id', 'supersedes_id', 'counterpart_id'] loop
      if x->>k is not null then
        select l.id into v_map from public.env_change_ledger l where l.environment = 'test' and l.origin_id = (x->>k)::uuid;
        if v_map is null then
          v_ref := v_ref || pg_catalog.jsonb_build_object(k, x->>k);
        else
          v_new := v_new || pg_catalog.jsonb_build_object(k, v_map);
        end if;
        v_map := null;
      end if;
    end loop;
    v_ga := (x->>'governance_audit_id')::uuid;
    if v_ga is not null and not exists (select 1 from public.governance_audit g where g.id = v_ga) then
      v_ref := v_ref || pg_catalog.jsonb_build_object('governance_audit_id', v_ga);
      v_ga := null;
    end if;
    v_new := v_new || pg_catalog.jsonb_build_object(
      'occurred_at', x->'occurred_at', 'actor', x->'actor', 'actor_agent_id', x->'actor_agent_id', 'ticket_code', x->'ticket_code',
      'jason_quote', x->'jason_quote', 'governance_audit_id', v_ga, 'change_kind', x->'change_kind', 'summary', x->'summary',
      'migration_name', x->'migration_name', 'migration_version', x->'migration_version', 'file_md5', x->'file_md5',
      'stored_md5', x->'stored_md5', 'override_tokens', x->'override_tokens', 'objects', x->'objects', 'persisted', x->'persisted',
      'parity_class', x->'parity_class', 'mirrors_versions', x->'mirrors_versions', 'evidence', x->'evidence',
      'meta', coalesce(x->'meta', '{}'::jsonb) || pg_catalog.jsonb_build_object(
                'origin_source', x->'source', 'origin_recorded_at', x->'recorded_at', 'origin_app', x->'app', 'origin_txid', x->'txid')
              || case when v_ref = '{}'::jsonb then '{}'::jsonb else pg_catalog.jsonb_build_object('origin_refs', v_ref) end);
    perform public.audit_env_change_append(pg_catalog.jsonb_strip_nulls(v_new));
    v_n := v_n + 1;
  end loop;
  perform pg_catalog.set_config('sb868.import', '', true);
  return v_n;
end
$f$;

create function public.audit_env_backfill_migrations(p_since_version text, p_actor text, p_quote text,
                                                     p_governance_audit_id uuid, p_classes jsonb default '{}'::jsonb)
returns integer
language plpgsql
volatile
security definer
set search_path = ''
as $f$
declare
  v_env text := public.audit_env_current();
  m     record;
  v_n   integer := 0;
  v_ts  timestamptz;
  v_cp  uuid;
  v_cls text;
  v_tok jsonb;
begin
  if coalesce(pg_catalog.current_setting('application_name', true), '') ~ '^cloud:' then
    raise exception 'SB-868: backfill is attended only' using errcode = '42501';
  end if;
  if p_since_version !~ '^[0-9]{14}$' then
    raise exception 'SB-868: p_since_version must be a 14-digit migration version' using errcode = '22023';
  end if;
  if pg_catalog.jsonb_typeof(coalesce(p_classes, '{}'::jsonb)) <> 'object' then
    raise exception 'SB-868: p_classes must be a JSON object {version: parity_class}' using errcode = '22023';
  end if;
  for m in select s.version, s.name, s.statements from supabase_migrations.schema_migrations s
            where s.version >= p_since_version
              and not exists (select 1 from public.env_change_ledger l where l.environment = v_env and l.change_kind = 'migration'
                                and l.migration_version = s.version and l.annotates_id is null)
            order by s.version loop
    v_ts := pg_catalog.to_timestamp(m.version, 'YYYYMMDDHH24MISS')::timestamp at time zone 'UTC';
    select coalesce(pg_catalog.jsonb_agg(t.id::text order by t.armed_at), '[]'::jsonb) into v_tok
      from public.ddl_override_tokens t where t.armed_at >= v_ts and t.armed_at < v_ts + interval '5 seconds';
    v_cp := null;
    if v_env = 'prod' then
      select l.id into v_cp from public.env_change_ledger l
       where l.environment = 'test' and l.change_kind = 'migration' and l.annotates_id is null and l.migration_name = m.name
         and not exists (select 1 from public.env_change_ledger x where x.counterpart_id = l.id)
       order by l.migration_version desc limit 1;
    end if;
    v_cls := coalesce(p_classes->>m.version, case when v_cp is not null then 'matched' when v_env = 'test' then 'pending' else 'drift' end);
    perform public.audit_env_change_append(pg_catalog.jsonb_build_object(
      'source', 'backfill', 'change_kind', 'migration', 'actor', p_actor, 'occurred_at', v_ts,
      'ticket_code', pg_catalog.upper(pg_catalog.substring(m.name, '^(?:phb_)?([a-z]{2,4})_?[0-9]')) || '-'
                     || pg_catalog.substring(m.name, '^(?:phb_)?[a-z]{2,4}_?([0-9]{1,5})'),
      'jason_quote', p_quote, 'governance_audit_id', p_governance_audit_id,
      'migration_version', m.version, 'migration_name', m.name,
      'stored_md5', pg_catalog.md5(coalesce(pg_catalog.array_to_string(m.statements, E'\n'), '')),
      'override_tokens', v_tok, 'persisted', true, 'parity_class', v_cls, 'counterpart_id', v_cp,
      'summary', 'backfill: migration ' || coalesce(m.name, m.version) || ' (from supabase_migrations.schema_migrations)',
      'meta', pg_catalog.jsonb_build_object('tokens_matched_by', 'armed within 5 s of the version timestamp')));
    v_n := v_n + 1;
  end loop;
  return v_n;
end
$f$;

-- 12. Privileges: owner (postgres) only, the same on both projects ---------------------------------------------------------
revoke all on function public.enforce_env_change_ledger_append_only() from public, anon, authenticated, service_role;
revoke all on function public.audit_env_current() from public, anon, authenticated, service_role;
revoke all on function public.audit_env_change_append(jsonb) from public, anon, authenticated, service_role;
revoke all on function public.audit_env_allowlist() from public, anon, authenticated, service_role;
revoke all on function public.audit_env_fp_objects() from public, anon, authenticated, service_role;
revoke all on function public.audit_env_parity_fingerprint(text, text, boolean, text) from public, anon, authenticated, service_role;
revoke all on function public.audit_env_parity_compare(jsonb, text) from public, anon, authenticated, service_role;
revoke all on function public.audit_env_ledger_checks(integer) from public, anon, authenticated, service_role;
revoke all on function public.audit_env_preapply_check(text[], text, uuid) from public, anon, authenticated, service_role;
revoke all on function public.audit_env_preapply_assert(text[], text, uuid) from public, anon, authenticated, service_role;
revoke all on function public.audit_env_migration_capture() from public, anon, authenticated, service_role;
revoke all on function public.audit_env_ledger_export(timestamptz) from public, anon, authenticated, service_role;
revoke all on function public.audit_env_ledger_import(jsonb) from public, anon, authenticated, service_role;
revoke all on function public.audit_env_backfill_migrations(text, text, text, uuid, jsonb) from public, anon, authenticated, service_role;
-- ===== END SHARED BODY =====

-- ===== PRODUCTION FOOTER (not part of the shared body) =====
-- Marks this migration's own capture row as BOOTSTRAP (parity pending) instead of drift. Read by
-- public.audit_env_migration_capture() when apply_migration records this migration in supabase_migrations.schema_migrations.
select pg_catalog.set_config('sb868.preapply', '{"code": "BOOTSTRAP", "note": "SB-868 creates the ledger; its TEST counterpart is mirrored after this apply"}', true);
;
