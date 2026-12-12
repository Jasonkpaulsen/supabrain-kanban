-- SB-818 / SB-844 N1-N2: delete the KEL project row (cascades its 102 activity_log rows; 13 decisions keep their row, project_id set null by FK),
-- after archiving everything it takes, then drop 'prediction-markets' from projects_domain_check.
-- Confirmed by Jason in chat 2026-11-16 00:04 ET: "confirm delete KEL project" (asked 2026-11-15 23:33 ET: "Delete kel project row").
do $kelp$
declare
  c_project constant uuid := 'ef6fdb53-9fd1-4d28-a7b8-d48b00074349';
  c_tracker constant uuid := '72e5e4ba-b501-4a2c-826a-946cf332533e';
  c_words   constant text := 'confirm delete KEL project';
  c_said    constant timestamptz := '2026-11-16T00:04:00-05:00';
  v_al uuid[]; v_dec uuid[]; v_n bigint; v_status text;
begin
  if (now() at time zone 'America/New_York')::time between time '21:45' and time '22:20' then
    raise exception 'KEL project delete: inside the backup window. Nothing changed.';
  end if;
  if not exists (select 1 from public.projects where id = c_project and project_key = 'KEL' and archived and domain = 'prediction-markets') then
    raise exception 'KEL project delete: row not in the expected state. Nothing changed.';
  end if;
  v_al  := array(select id from public.activity_log where project_id = c_project order by id);
  v_dec := array(select id from public.decisions where project_id = c_project order by id);
  if cardinality(v_al) <> 102 or cardinality(v_dec) <> 13
     or (select count(*) from public.work_items where project_id = c_project) <> 0
     or (select count(*) from public.projects where parent_project_id = c_project) <> 0
     or (select count(*) from public.projects where domain = 'prediction-markets') <> 1 then
    raise exception 'KEL project delete: dependent counts changed (activity_log %, decisions %). Nothing changed.', cardinality(v_al), cardinality(v_dec);
  end if;

  create table archive.sb818_kel_project_rows (
    src_table   text        not null check (src_table in ('projects','activity_log','decisions_link')),
    src_id      uuid        not null,
    row_data    jsonb       not null,
    archived_at timestamptz not null default now(),
    purge_ref   text        not null default 'SB-818 KEL project row',
    primary key (src_table, src_id)
  );
  alter table archive.sb818_kel_project_rows enable row level security;
  revoke all on table archive.sb818_kel_project_rows from public, anon, authenticated, service_role;
  comment on table archive.sb818_kel_project_rows is 'SB-818: the KEL projects row, the 102 activity_log rows its delete cascaded, and the 13 decisions whose project_id the FK set to null (decisions_link = full row before). Keep.';

  insert into archive.sb818_kel_project_rows (src_table, src_id, row_data)
  select 'projects', p.id, to_jsonb(p) from public.projects p where p.id = c_project
  union all select 'activity_log', a.id, to_jsonb(a) from public.activity_log a where a.id = any (v_al)
  union all select 'decisions_link', d.id, to_jsonb(d) from public.decisions d where d.id = any (v_dec);
  get diagnostics v_n = row_count;
  if v_n <> 1 + 102 + 13 then raise exception 'KEL project delete: archived % rows, expected 116. Nothing changed.', v_n; end if;

  delete from public.projects where id = c_project and project_key = 'KEL' and archived;
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'KEL project delete: deleted % project rows. Rolled back.', v_n; end if;
  if exists (select 1 from public.activity_log where id = any (v_al))
     or (select count(*) from public.decisions where id = any (v_dec) and project_id is null) <> 13 then
    raise exception 'KEL project delete: post-check failed. Rolled back.';
  end if;

  perform public.ddl_arm_override('b03d90cd-cfe6-48e2-9e8f-0c973be85d82'::uuid,
    'Delete kel project row | confirm delete KEL project', c_said);
  alter table public.projects drop constraint projects_domain_check,
    add constraint projects_domain_check check (domain = any (array['products','business','career','property','operations','family','hobbies','club']));
  comment on column public.projects.domain is 'Scope boundary, required (no default since SB-624): products, business, career, property, operations, family, hobbies, club (projects_domain_check). prediction-markets removed 2026-11-16 with the KEL project row (SB-818). Agents and queries respect it unless explicitly asked to cross it.';

  select status into v_status from public.work_items where id = c_tracker;
  insert into public.governance_audit (work_item_id, from_status, to_status, authority_level, action_category, decided_by, decision, notes)
  values (c_tracker, v_status, v_status, 3, 'data_deletion', 'Jason Paulsen', 'approved',
          format('KEL projects row ef6fdb53 DELETED. Confirmed by Jason at %s: "%s" (asked 2026-11-15 23:33 ET: "Delete kel project row"). '
                 'Cascade deleted 102 activity_log rows; 13 decisions kept with project_id set null. All 116 rows archived first in archive.sb818_kel_project_rows. '
                 'projects_domain_check no longer allows prediction-markets (override armed on SB-844). Applied by JARVIS (attended).', c_said, c_words));
end
$kelp$;;
