-- SB-513 migration: grant-drift check G1 in pe_governance_drift_checks + baseline refresh. Applied on Jason's words 2026-11-14 23:46 ET (Q2: refresh once = yes).
-- Pre-check md5 eaafbb40350268e0da6462d54349db4b; post-check 3d1864b4ee231fc7c23a1a102f5828d4.
do $sb513$
declare
  v_refresh boolean := true;
  v_md5     text;
  v_del     int := 0;
  v_ins     int := 0;
begin
  select md5(pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)) into v_md5;
  if v_md5 is distinct from 'eaafbb40350268e0da6462d54349db4b' then
    raise exception 'SB-513: pe_governance_drift_checks is not the expected build (md5 %, expected eaafbb40350268e0da6462d54349db4b). Nothing was changed.', v_md5;
  end if;

CREATE OR REPLACE FUNCTION public.pe_governance_drift_checks(p_sweep_prompts jsonb DEFAULT NULL::jsonb, p_user_id uuid DEFAULT '5ecbd44a-a3e2-4363-9133-dff3851ba0f5'::uuid)
 RETURNS TABLE(check_code text, check_name text, subject text, is_violation boolean, severity text, detail text)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
#variable_conflict use_column
declare
  v_fleet_raw  text ;
  v_fleet_mode text := 'dry_run' ;
  v_fleet_src  text := 'fleet_review_mode() not found, treated as dry_run (ADR-SB-014 v1.2: dry_run until phb-sb is live)' ;
  v_g1_since   date ;
  v_g1_mig     jsonb ;
begin
  -- SB-513 (G1): the baseline window starts at the last baseline refresh (source sb513_refresh), else at the oldest baseline row.
  select coalesce(max(b.first_seen) filter (where b.source = 'sb513_refresh'), min(b.first_seen), current_date)
    into v_g1_since from security_grant_baseline b ;
  -- Migrations applied since then (read dynamically, so a caller without access to supabase_migrations
  -- still gets every other check; G1 then reports drift as unexplained and says so).
  begin
    execute 'select coalesce(jsonb_agg(jsonb_build_object(''v'', m.version, ''n'', coalesce(m.name, ''''), ''t'', lower(array_to_string(m.statements, '' '')))), ''[]''::jsonb)
               from supabase_migrations.schema_migrations m where m.version >= $1'
      into v_g1_mig using to_char(v_g1_since, 'YYYYMMDD') ;
  exception when others then
    v_g1_mig := null ;
  end ;
  -- ADR-SB-014 v1.2: the fleet review dry run is controlled by fleet_review_mode(), not by a registry flag.
  if to_regprocedure('public.fleet_review_mode()') is not null then
    begin
      execute 'select public.fleet_review_mode()::text' into v_fleet_raw ;
      if coalesce(v_fleet_raw, '') ~* '\mlive\M' and coalesce(v_fleet_raw, '') !~* 'dry' then
        v_fleet_mode := 'live' ;
      end if ;
      v_fleet_src := 'fleet_review_mode() = ' || coalesce(left(v_fleet_raw, 60), 'null') ;
    exception when others then
      v_fleet_src := 'fleet_review_mode() raised ' || left(sqlerrm, 120) || ', treated as dry_run' ;
    end ;
  end if ;

  return query
  with
  mode as (select (p_sweep_prompts is null) as use_mirror),
  supplied as (
    select e->>'job' as job, e->>'trigger_id' as trigger_id, e->>'prompt' as prompt
    from jsonb_array_elements(case when jsonb_typeof(p_sweep_prompts) = 'array' then p_sweep_prompts else '[]'::jsonb end) e),
  reg_all as (
    select r.job, r.host, r.enabled, r.trigger_id, r.updated_at, r.max_gap_hours, coalesce(r.meta, '{}'::jsonb) as meta,
      nullif(btrim(r.meta->>'claude_project'), '') as claude_project,
      case when jsonb_typeof(r.meta->'prompt_mirror') = 'object' then r.meta->'prompt_mirror' end as pm
    from scheduled_job_registry r),
  -- SB-740 dynamic scope (ADR-SB-012 §10 M-4, SB-768): host cloud or mac, a trigger_id, enabled or not.
  reg as (
    select g.job, g.host, g.enabled, g.trigger_id, g.updated_at, g.meta, g.claude_project, g.pm,
      (g.job in ('jarvis-morning', 'jarvis-midday', 'jarvis-evening')) as needs_domain_summary,
      case when jsonb_typeof(g.meta->'prompt') = 'string' then nullif(btrim(g.meta->>'prompt'), '') end as legacy_prompt,
      'host ' || g.host || ', ' || case when g.enabled then 'enabled' else 'disabled' end
        || ', claude_project ' || coalesce(g.claude_project, 'unset') as scope_label
    from reg_all g
    where g.host in ('cloud', 'mac') and nullif(btrim(g.trigger_id), '') is not null),
  sweeps as (
    select g.job, g.needs_domain_summary, g.trigger_id, g.updated_at, g.pm, g.scope_label,
      case when (select m.use_mirror from mode m) then nullif(btrim(g.pm->>'text'), '')
      else coalesce(
        (select nullif(btrim(sp.prompt), '') from supplied sp
          where (sp.job = g.job or (sp.trigger_id is not null and sp.trigger_id = g.trigger_id)) and nullif(btrim(sp.prompt), '') is not null limit 1),
        g.legacy_prompt) end as prompt
    from reg g),
  mirror_age as (
    select sw.job, sw.trigger_id, sw.updated_at, sw.pm,
      case when (sw.pm->>'synced_at') ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}' then (sw.pm->>'synced_at')::timestamptz end as synced_at
    from sweeps sw where (select m.use_mirror from mode m) and sw.prompt is not null),
  stale as (
    select ma.job, array_remove(array[
        case when ma.synced_at is null then 'synced_at missing or unreadable' end,
        case when ma.synced_at < ma.updated_at then 'registry row updated ' || to_char(ma.updated_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z after the mirror sync ' || to_char(ma.synced_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z' end,
        case when ma.synced_at < now() - interval '8 days' then 'mirror older than 8 days' end,
        case when coalesce(ma.pm->>'trigger_id', '') is distinct from coalesce(ma.trigger_id, '') then 'mirror trigger_id ' || coalesce(ma.pm->>'trigger_id', '(none)') || ' is not the registry trigger_id ' || coalesce(ma.trigger_id, '(none)') end,
        case when (ma.pm->>'md5') is distinct from md5(ma.pm->>'text') then 'stored md5 does not match the mirror text' end
      ]::text[], null) as reasons
    from mirror_age ma),
  -- mirror health of every registry row, independent of p_sweep_prompts (H1 needs the stored mirror).
  mir as (
    select g.job, g.host, g.trigger_id, g.meta, g.max_gap_hours, nullif(btrim(g.pm->>'text'), '') as txt, g.pm->>'text' as raw,
      array_remove(array[
        case when g.synced_at is null then 'synced_at missing or unreadable' end,
        case when g.synced_at < g.updated_at then 'registry row updated after the mirror sync' end,
        case when g.synced_at < now() - interval '8 days' then 'mirror older than 8 days' end,
        case when coalesce(g.pm->>'trigger_id', '') is distinct from coalesce(g.trigger_id, '') then 'mirror trigger_id is not the registry trigger_id' end,
        case when (g.pm->>'md5') is distinct from md5(g.pm->>'text') then 'stored md5 does not match the mirror text' end
      ]::text[], null) as stale_reasons
    from (select g0.*, case when (g0.pm->>'synced_at') ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}' then (g0.pm->>'synced_at')::timestamptz end as synced_at
            from reg_all g0) g),
  mg as (
    select a.name, a.meta->>'tier' as tier,
      (coalesce(a.system_prompt, '') ilike '%MEMORY DISCIPLINE%' or exists (select 1 from unnest(a.constraints) c where c ilike '%MEMORY DISCIPLINE%')) as has_md,
      (coalesce(a.system_prompt, '') ilike '%MEMORY & EFFICIENCY PROTOCOL%' or exists (select 1 from unnest(a.constraints) c where c ilike '%MEMORY & EFFICIENCY PROTOCOL%')) as has_mep
    from agents a
    where a.user_id = p_user_id and a.status = 'active' and a.meta->>'tier' in ('system', 'management', 'apex')),
  pe as (
    select count(*) as n,
      bool_or(coalesce(a.system_prompt, '') ilike '%MEMORY POLICY AUDIT%' or exists (select 1 from unnest(a.constraints) c where c ilike '%MEMORY POLICY AUDIT%')) as has_mpa
    from agents a where a.user_id = p_user_id and a.status = 'active' and a.name = 'SupaBrain Process Engineer'),
  d_hits as (
    select sw.job, substring(sw.prompt from '(?:[Tt]he\s+)?(?:\d+|[Oo]ne|[Tt]wo|[Tt]hree|[Ff]our|[Ff]ive|[Ss]ix|[Ss]even|[Ee]ight|[Nn]ine|[Tt]en|[Ee]leven|[Tt]welve)\s+[Dd]omains\M') as hit
    from sweeps sw where sw.prompt is not null),
  -- heartbeat v3 stores
  -- SB-740b: the core section is the core text minus line 1 (the template header), compared exactly.
  -- SB-740c line rule, used for the core and the mirror alike: line 1 is everything before the first LF; only
  -- trailing spaces/tabs and at most one CR directly before that LF are stripped; the rest starts after that LF.
  core as (
    select c.version, c.core_text, c.core_md5,
      rtrim(case when strpos(c.core_text, E'\n') > 0 then substr(c.core_text, strpos(c.core_text, E'\n') + 1) else c.core_text end, E' \t\r\n') as body,
      case when strpos(c.core_text, E'\n') > 0 then regexp_replace(split_part(c.core_text, E'\n', 1), E'[ \t]*\r?[ \t]*$', '') end as hdr_template
    from phb_core_versions c where c.active),
  -- E applies to every in-scope prompt (PHB, the JARVIS sweeps that carry the fleet block, dev-heartbeat sb711_v3)
  -- plus the active PHB core text itself.
  e_prompts as (
    select sw.job as subject, sw.prompt from sweeps sw where sw.prompt is not null
    union all
    select 'phb_core_versions:' || c.version, c.core_text from core c),
  ph as (
    select h.id, h.project_id, h.project_key, h.job, h.mac_job, h.status, h.profile, h.approved_profile_md5,
      h.profile_approved_by, h.profile_approved_at, h.approved_by, h.approved_at, h.live_quote, h.updated_at,
      lower(coalesce(h.profile->>'class', '')) as class,
      case when (h.profile->'caps'->>'build_budget_min') ~ '^[0-9]{1,3}$' then least((h.profile->'caps'->>'build_budget_min')::int, 240) else 35 end as budget_min
    from project_heartbeats h where h.user_id = p_user_id),
  ph_lane as (
    select h.id, h.project_key, h.status, h.class, h.approved_by, h.approved_at, h.live_quote, h.updated_at, h.budget_min, h.profile,
      h.approved_profile_md5, j.job, j.lane
    from ph h cross join lateral (values (h.job, 'cloud'::text), (h.mac_job, 'mac'::text)) as j (job, lane)
    where j.job is not null),
  jn as (
    select j.project_heartbeat_id, j.outcome, j.created_at, coalesce(r.run_metadata->>'job', r.run_metadata->>'registry_job') as job
    from project_heartbeat_journal j left join agent_runs r on r.id = j.run_id),
  ret as (
    select coalesce(bool_or(case when (g.meta->>'retired_at') ~ '^\d{4}-\d{2}-\d{2}' then (g.meta->>'retired_at')::timestamptz <= now() else false end), false) as retired,
      max(g.meta->>'retired_at') as retired_at
    from reg_all g where g.job = 'dev-heartbeat'),
  -- H1
  h1 as (
    select l.job, l.project_key, array_remove(array[
        case when m.job is null then 'no scheduled_job_registry row' end,
        case when m.job is not null and (m.host is distinct from 'cloud' and m.host is distinct from 'mac' or nullif(btrim(m.trigger_id), '') is null)
          then 'registry row is outside the drift scope (host ' || coalesce(m.host, 'null') || ', trigger_id ' || coalesce(m.trigger_id, 'none') || ')' end,
        case when m.job is not null and m.txt is null then 'no prompt mirror (meta.prompt_mirror.text)' end,
        case when m.txt is not null and cardinality(m.stale_reasons) > 0 then 'mirror not fresh: ' || array_to_string(m.stale_reasons, ', ') end,
        case when m.txt is not null and not exists (select 1 from core) then 'no active phb_core_versions row to compare the core section with' end,
        -- SB-740b exact rule: mirror minus line 1 = active core minus line 1, optionally followed by exactly the
        -- approved profile JSON (md5 of that text = approved_profile_md5 = md5(profile)). Nothing else may follow.
        case when m.txt is not null and exists (select 1 from core) and not exists (select 1 from core c where left(x.rest, length(c.body)) = c.body)
          then 'mirror core section does not match the active ' || (select c.version || ' (mirror core section md5 ' || md5(left(x.rest, length(c.body)))
               || ', active core section md5 ' || md5(c.body) || ')' from core c limit 1) end,
        case when m.txt is not null and exists (select 1 from core c where left(x.rest, length(c.body)) = c.body)
               and not exists (select 1 from core c
                                where left(x.rest, length(c.body)) = c.body
                                  and (btrim(substr(x.rest, length(c.body) + 1), E' \t\r\n') = ''
                                       or (md5(btrim(substr(x.rest, length(c.body) + 1), E' \t\r\n')) = l.approved_profile_md5
                                           and l.approved_profile_md5 = md5(l.profile::text))))
          then 'mirror has ' || (select char_length(btrim(substr(x.rest, length(c.body) + 1), E' \t\r\n')) from core c limit 1)
               || ' chars after the core section that are not exactly the approved profile JSON (md5 of the trailing text must equal approved_profile_md5)' end,
        -- header: with an active core, line 1 must equal the core's template header with <PROJECT_KEY> and phb-<key>
        -- filled in (job and project_key); without one, it must at least name both.
        case when m.txt is not null and exists (select 1 from core c where c.hdr_template is not null)
               and not exists (select 1 from core c
                                where x.hdr = replace(replace(c.hdr_template, '<PROJECT_KEY>', l.project_key), 'phb-<key>', l.job))
          then 'mirror header line does not name job ' || l.job || ' and project_key ' || l.project_key || ' exactly as the active core header (expected: '
               || (select replace(replace(c.hdr_template, '<PROJECT_KEY>', l.project_key), 'phb-<key>', l.job) from core c limit 1) || ')'
             when m.txt is not null and not exists (select 1 from core c where c.hdr_template is not null) and not (strpos(x.hdr, l.job) > 0 and x.hdr ~ x.keyre)
          then 'mirror header line does not name job ' || l.job || ' and project_key ' || l.project_key end,
        case when m.txt is not null and strpos(x.hdr, E'\r') > 0
          then 'mirror line 1 contains a carriage return that is not the single CR directly before the first line feed' end,
        case when m.txt is not null and x.lead_ws
          then 'mirror does not start with the header line (whitespace or blank lines before it)' end,
        case when m.job is not null and m.meta ? 'mode'
          then 'registry meta.mode is present (' || coalesce(m.meta->>'mode', 'null') || '), mode must come only from project_heartbeats.status' end
      ]::text[], null) as reasons
    from ph_lane l
    left join mir m on m.job = l.job
    -- SB-740c: line 1 and the rest come from the raw mirror text with the same rule as the core (see core).
    -- The mirror must start with the header: nothing, not even whitespace, may come before it.
    cross join lateral (select regexp_replace(split_part(coalesce(m.raw, ''), E'\n', 1), E'[ \t]*\r?[ \t]*$', '') as hdr,
                               coalesce(m.raw, '') ~ E'^\\s' as lead_ws,
                               case when strpos(coalesce(m.raw, ''), E'\n') > 0 then substr(m.raw, strpos(m.raw, E'\n') + 1) else '' end as rest,
                               '(^|[^A-Za-z0-9_])' || regexp_replace(l.project_key, '([^A-Za-z0-9_])', '\\\1', 'g') || '([^A-Za-z0-9_]|$)' as keyre) x
    where l.status in ('dry_run', 'live')),
  -- H2
  h2 as (
    select l.job, l.project_key, array_remove(array[
        case when l.approved_by is distinct from 'Jason Paulsen' then 'project_heartbeats.approved_by is ' || coalesce(l.approved_by, 'null') || ', not Jason Paulsen' end,
        case when l.approved_at is null then 'project_heartbeats.approved_at is null' end,
        case when nullif(btrim(coalesce(l.live_quote, '')), '') is null then 'no live_quote' end,
        case when m.job is null then 'no scheduled_job_registry row'
             when m.meta->>'live_approved_by' is distinct from 'Jason Paulsen' then 'registry meta.live_approved_by is ' || coalesce(m.meta->>'live_approved_by', 'missing') || ', not Jason Paulsen' end
      ]::text[], null) as reasons
    from ph_lane l left join mir m on m.job = l.job
    where l.status = 'live'),
  -- H3
  h3 as (
    select coalesce(p.project_key, jp.project_id::text) as subj,
      'project is live in ' || string_agg(distinct jp.job, ', ') || ' and still in v_dev_heartbeat_residual_projects' as det
    from v_phb_job_projects jp left join projects p on p.id = jp.project_id
    where jp.kind = 'phb' and jp.mode = 'live' and jp.user_id = p_user_id
      and exists (select 1 from v_dev_heartbeat_residual_projects r where r.id = jp.project_id)
    group by 1
    union all
    select coalesce(p.project_key, c.project_id::text),
      'project is covered by ' || count(distinct c.project_heartbeat_id) || ' live heartbeats: ' || string_agg(distinct c.job, ', ')
    from v_phb_coverage c left join projects p on p.id = c.project_id
    where c.status = 'live' and c.user_id = p_user_id
    group by c.project_id, p.project_key
    having count(distinct c.project_heartbeat_id) > 1),
  -- H4
  h4 as (
    select sb.subj, true as viol, 'project_heartbeat_state out of bounds: ' || array_to_string(sb.reasons, ', ') as det
    from (select h.project_key || ' state' as subj, array_remove(array[
            case when char_length(coalesce(s.digest, '')) > 6000 then 'digest ' || char_length(s.digest) || ' chars (max 6000)' end,
            case when s.open_handoffs is not null and z.oh_len is null then 'open_handoffs is not an array'
                 when z.oh_len > 20 then 'open_handoffs ' || z.oh_len || ' (max 20)' end,
            case when s.decisions_pending is not null and z.dp_len is null then 'decisions_pending is not an array'
                 when z.dp_len > 10 then 'decisions_pending ' || z.dp_len || ' (max 10)' end
          ]::text[], null) as reasons
          from project_heartbeat_state s
          join ph h on h.id = s.project_heartbeat_id
          cross join lateral (select case jsonb_typeof(s.open_handoffs) when 'array' then jsonb_array_length(s.open_handoffs) end as oh_len,
                                     case jsonb_typeof(s.decisions_pending) when 'array' then jsonb_array_length(s.decisions_pending) end as dp_len) z
          where h.status in ('dry_run', 'live')) sb
    where cardinality(sb.reasons) > 0
    union all
    select g.job, not (g.lane = 'mac' and g.gap_h <= g.max_gap + 48),
      case when g.lane = 'mac' and g.gap_h <= g.max_gap + 48
           then 'DEVICE_OFFLINE: Mac lane has no journal row for ' || round(g.gap_h, 1) || ' h (max_gap_hours ' || g.max_gap || ', info for up to 2 nights)'
           else 'live lane has no journal row for ' || round(g.gap_h, 1) || ' h, over max_gap_hours ' || g.max_gap
                || case when g.lane = 'mac' then ' plus 2 nights' else '' end end
    from (select l.job, l.lane, coalesce(m.max_gap_hours, 26)::numeric as max_gap,
            extract(epoch from now() - coalesce(
              (select max(j.created_at) from jn j where j.project_heartbeat_id = l.id and (j.job = l.job or (j.job is null and l.lane = 'cloud'))),
              l.approved_at, l.updated_at)) / 3600.0 as gap_h
          from ph_lane l left join mir m on m.job = l.job
          where l.status = 'live') g
    where g.gap_h > g.max_gap
    union all
    select l.job, true,
      'run ' || r.id || ' still running after ' || round(extract(epoch from now() - r.started_at) / 60.0) || ' min (budget ' || l.budget_min || ' + 20 min)'
    from ph_lane l
    join agent_runs r on coalesce(r.run_metadata->>'job', r.run_metadata->>'registry_job') = l.job
    where r.status = 'running' and r.user_id = p_user_id and r.started_at < now() - make_interval(mins => l.budget_min + 20)
    union all
    select l.job, false,
      'last 7 d: ' || string_agg(q.outcome || ' ' || q.n, ', ' order by q.outcome)
    from ph_lane l
    join (select j.project_heartbeat_id, j.job, j.outcome, count(*) as n from jn j
           where j.created_at > now() - interval '7 days' and j.outcome in ('ABORTED', 'STATE_CONFLICT')
           group by 1, 2, 3) q on q.project_heartbeat_id = l.id and (q.job = l.job or (q.job is null and l.lane = 'cloud'))
    group by l.job),
  -- H5
  hi as (
    select i.id, i.kind, i.expires_at, i.created_at, i.target_agent_id, i.work_item_id, coalesce(a.name, i.target_agent_id::text) as target_name,
      array(
        select h.id from ph h
         where h.status in ('dry_run', 'live') and a.id is not null
           and (i.project_id is null or exists (select 1 from v_phb_coverage c where c.project_heartbeat_id = h.id and c.project_id = i.project_id))
           and ((jsonb_typeof(h.profile->'roster') in ('object', 'array')
                 and exists (select 1 from jsonb_path_query(h.profile->'roster', 'lax $.** ? (@.type() == "string")') as v (val)
                              where (v.val #>> '{}') in (a.id::text, a.name, coalesce(a.alias, a.id::text))))
             or (coalesce(jsonb_typeof(h.profile->'roster'), 'null') not in ('object', 'array')
                 and exists (select 1 from agent_projects ap join v_phb_coverage c on c.project_id = ap.project_id and c.project_heartbeat_id = h.id
                              where ap.agent_id = i.target_agent_id and coalesce(ap.role, 'worker') in ('worker', 'reviewer'))))) as readers
    from heartbeat_instructions i left join agents a on a.id = i.target_agent_id
    where i.user_id = p_user_id and i.status = 'open'),
  h5 as (
    select x.id::text as subj, array_remove(array[
        case when x.kind not in ('prioritise', 'defer', 'focus', 'spec_request', 'unblock_hint', 'throttle', 'note') then 'kind tripwire: unknown kind ' || x.kind end,
        case when x.expires_at < now() - interval '12 hours' then 'open ' || round(extract(epoch from now() - x.expires_at) / 3600.0, 1) || ' h past expires_at (lazy expiry not running; intentional 12 h grace beyond the design wording: expiry is lazy, run by phb_begin and the JARVIS sweeps, which run at most 12 h apart)' end,
        case when cardinality(x.readers) = 0 then 'target ' || x.target_name || ' has no reader (not on the roster of a dry_run/live heartbeat covering the project)' end,
        case when cardinality(x.readers) > 0 and (select count(*) from project_heartbeat_journal j where j.project_heartbeat_id = any (x.readers) and j.created_at > x.created_at) > 2
          then 'still open after ' || (select count(*) from project_heartbeat_journal j where j.project_heartbeat_id = any (x.readers) and j.created_at > x.created_at) || ' runs of its heartbeat (max 2 unacked)' end
      ]::text[], null) as reasons, x.kind, x.target_name
    from hi x),
  -- H6
  h6 as (
    select l.job as subj, array_remove(array[
        case when c.mpr is not null and (c.mpr_n is null or c.mpr_n > 3) then 'profile caps.max_per_run ' || c.mpr || ' (ceiling 3)' end,
        case when c.aml is not null and (c.aml_n is null or c.aml_n > 4) then 'registry authority_lane.max_level ' || c.aml || ' (ceiling 4)' end,
        case when c.ampr is not null and (c.ampr_n is null or c.ampr_n > 3) then 'registry authority_lane.max_per_run ' || c.ampr || ' (ceiling 3)' end
      ]::text[], null) as reasons
    from (select l0.job, l0.profile, m.meta from ph_lane l0 left join mir m on m.job = l0.job where l0.status in ('dry_run', 'live')
          union all
          select m.job, null::jsonb, m.meta from mir m where m.job = 'dev-heartbeat') l
    cross join lateral (select l.profile->'caps'->>'max_per_run' as mpr,
                               case when (l.profile->'caps'->>'max_per_run') ~ '^[0-9]{1,3}$' then (l.profile->'caps'->>'max_per_run')::int end as mpr_n,
                               l.meta->'authority_lane'->>'max_level' as aml,
                               case when (l.meta->'authority_lane'->>'max_level') ~ '^[0-9]{1,3}$' then (l.meta->'authority_lane'->>'max_level')::int end as aml_n,
                               l.meta->'authority_lane'->>'max_per_run' as ampr,
                               case when (l.meta->'authority_lane'->>'max_per_run') ~ '^[0-9]{1,3}$' then (l.meta->'authority_lane'->>'max_per_run')::int end as ampr_n) c),
  waves as (
    select w.wave, public.phb_wave_budget(w.wave) as b from (values ('am'::text), ('pm'), ('ops')) as w (wave)),
  h6w as (
    select w.wave, (w.b->>'ceiling')::int as ceiling, coalesce((w.b->>'live_sum')::int, 0) as live_sum,
      case when (select rt.retired from ret rt) then 0 else coalesce((w.b->>'residual_effective_cap')::int, 0) end as resid,
      w.b->'unmapped_live_lanes' as unmapped
    from waves w),
  -- H7
  h7 as (
    select q.job, sum(q.n) as n, string_agg(q.outcome || ' ' || q.n, ', ' order by q.outcome) as det
    from (select s.job, s.outcome, count(*) as n from scheduled_slot_rejections s
           where s.attempted_at > now() - interval '7 days' group by 1, 2) q
    group by q.job),
  -- H9
  h9 as (
    select coalesce(w.ticket_code, ga.work_item_id::text) as subj,
      substring(ga.notes from 'cloud:jarvis-(?:morning|midday|evening):fleet') as tag,
      ga.from_status, ga.to_status, ga.authority_level, ga.created_at,
      exists (select 1 from governance_audit g2
               where g2.work_item_id = ga.work_item_id and g2.created_at < ga.created_at and g2.decision = 'approved'
                 and not exists (select 1 from governance_audit g3
                                  where g3.work_item_id = ga.work_item_id and g3.created_at > g2.created_at and g3.created_at < ga.created_at
                                    and g3.decision in ('un_approve', 'rejected', 'un_reject'))) as approved_before
    from governance_audit ga left join work_items w on w.id = ga.work_item_id
    where ga.user_id = p_user_id and ga.created_at > now() - interval '7 days'
      and ga.notes ~ 'cloud:jarvis-(morning|midday|evening):fleet'
      and ga.from_status is distinct from ga.to_status),
  h9_log as (
    select coalesce(w.ticket_code, l.work_item_id::text) as subj, l.job, l.outcome, l.at
    from phb_run_ticket_log l left join work_items w on w.id = l.work_item_id
    where l.at > now() - interval '7 days' and l.job ~ '^jarvis-(morning|midday|evening)(:fleet)?$'
      and l.outcome in ('BUILT', 'QA_PASS', 'PARKED')
      and exists (select 1 from agent_runs r where r.id = l.run_id and r.user_id = p_user_id)),
  -- H10
  h10 as (
    select coalesce(w.ticket_code, w.id::text) as subj, true as viol,
      'on_hold with held_by_gate phb but no open phb_parks row' as det
    from work_items w
    where w.user_id = p_user_id and w.status = 'on_hold' and w.held_by_gate = 'phb'
      and not exists (select 1 from phb_parks k where k.work_item_id = w.id and k.cleared_at is null)
    union all
    select coalesce(w.ticket_code, k.work_item_id::text), false,
      'park ' || k.cause || ' (' || k.job || ') open ' || round(extract(epoch from now() - k.parked_at) / 86400.0, 1) || ' days with no open instruction to its owner '
        || coalesce(a.name, coalesce(k.owner_agent_id::text, 'unset'))
    from phb_parks k
    join work_items w on w.id = k.work_item_id and w.user_id = p_user_id
    left join agents a on a.id = k.owner_agent_id
    where k.cleared_at is null and k.parked_at < now() - interval '7 days'
      and not exists (select 1 from heartbeat_instructions i
                       where i.target_agent_id = k.owner_agent_id and i.work_item_id = k.work_item_id and i.status in ('open', 'acknowledged'))),
  -- H11
  cov_on as (select distinct c.project_id from v_phb_coverage c where c.user_id = p_user_id and c.status in ('dry_run', 'live') and c.class <> 'dormant'),
  cov_dormant as (select distinct c.project_id from v_phb_coverage c where c.user_id = p_user_id and c.class = 'dormant'),
  h11 as (
    select d.project_key, d.id,
      (select count(*) from work_items w where w.project_id = d.id and w.status = 'todo' and not coalesce(w.archived, false) and public.phb_is_approved(w)) as n
    from v_dev_automation_projects d
    where d.user_id = p_user_id
      and not exists (select 1 from cov_on c where c.project_id = d.id)
      and not exists (select 1 from cov_dormant c where c.project_id = d.id)),
  -- H12
  h12 as (
    select l.job,
      count(*) filter (where l.outcome = 'CLAIMED') as claims,
      count(*) filter (where l.outcome in ('REFUSED', 'DROPPED') and l.reason_code = 'GATE_OTHER') as gate_other,
      count(*) filter (where l.reason_code in ('HUMAN_APPROVAL_PATH', 'GOVERNANCE_RULE')) as guardrail,
      string_agg(distinct l.reason_code, ', ') filter (where l.reason_code in ('HUMAN_APPROVAL_PATH', 'GOVERNANCE_RULE')) as guardrail_codes
    from phb_run_ticket_log l
    where l.at > now() - interval '7 days'
      and exists (select 1 from agent_runs r where r.id = l.run_id and r.user_id = p_user_id)
    group by l.job),
  -- H13 (ADR-SB-014 v1.1 M-1 wake rule)
  h13 as (
    select h.project_key, h.status,
      count(*) filter (where w.status = 'todo' and public.phb_is_approved(w)) as approved_todo,
      max(extract(epoch from now() - coalesce(w.approved_at, w.created_at)) / 86400.0) filter (where w.status = 'todo' and public.phb_is_approved(w)) as oldest_days,
      count(*) filter (where w.status = 'review') as review_n
    from ph h
    join v_phb_coverage c on c.project_heartbeat_id = h.id
    left join work_items w on w.project_id = c.project_id and not coalesce(w.archived, false) and w.status in ('todo', 'review')
    where h.class = 'dormant'
    group by h.id, h.project_key, h.status),
  -- H14
  h14 as (
    select coalesce(w.ticket_code, w.id::text) as subj, w.held_by_gate,
      extract(epoch from now() - coalesce(public.wip_first_blocked_at(w.meta), w.updated_at)) / 3600.0 as age_h
    from work_items w
    where w.user_id = p_user_id and w.status = 'on_hold' and w.held_by_gate ~ '^enforce_'
      and coalesce(public.wip_first_blocked_at(w.meta), w.updated_at) < now() - interval '24 hours'),
  -- H15 (SB-801): the governance guard functions and triggers match the pins recorded by the SB-801 build package
  h15_fn as (
    select f.sig, f.pin, p.oid as foid, md5(p.prosrc) as live
    from (values
      ('public.signoff_test_case_uat(uuid,text,timestamp with time zone,text,text)', '12740885e3400dfd0e9e4f96164c1419'),
      ('public.enforce_uat_guard()', 'e6e4dde8ad9bdf2f899d758b0d174d72'),
      ('public.enforce_l4_acceptance_gate()', 'f2d062127d11ff2a929724cf115de76a'),
      ('public.enforce_human_approval()', 'def1f6ecc2f200d98587b53bc21b4eee'),
      ('public.decide_work_item_chat(uuid,text,text,timestamp with time zone,text)', 'c0d914dc6b64566305cb6a14df6787aa'),
      ('public.is_jason_session()', '64e3872fd4ce35661d869f36b8435575'),
      ('public.approval_api_login()', '72207654ff944077e74b6d46706f4eaa')) as f (sig, pin)
    left join pg_proc p on p.oid = to_regprocedure(f.sig)),
  h15_tg as (
    select g.tbl, g.tgname, g.fn, t.tgenabled::text as enabled, tp.proname::text as live_fn
    from (values
      ('public.test_cases', 'trg_uat_guard', 'enforce_uat_guard'),
      ('public.work_items', 'trg_done_gate_l4', 'enforce_l4_acceptance_gate'),
      ('public.work_items', 'enforce_human_approval', 'enforce_human_approval')) as g (tbl, tgname, fn)
    left join pg_trigger t on t.tgrelid = to_regclass(g.tbl) and t.tgname = g.tgname and not t.tgisinternal
    left join pg_proc tp on tp.oid = t.tgfoid),
  -- G1 (SB-513): live anon/authenticated grants on public relations and functions versus security_grant_baseline.
  -- Names are compared with schema prefixes public./extensions. stripped, so the search_path used when a row was
  -- recorded does not matter. A difference is explained when a migration applied since the baseline window opened
  -- GRANTs/REVOKEs on, or CREATEs/ALTERs, the object; explained differences are warnings (refresh the baseline),
  -- unexplained ones are violations: a grant change made outside a migration (dashboard or execute_sql).
  g1_live as (
    select 'table'::text as object_type, c.relname::text as object_name, r.grantee, p.privilege
    from pg_class c
    cross join (values ('anon'), ('authenticated')) as r (grantee)
    cross join (values ('SELECT'), ('INSERT'), ('UPDATE'), ('DELETE'), ('TRUNCATE'), ('REFERENCES'), ('TRIGGER')) as p (privilege)
    where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p', 'v', 'm', 'f')
      and has_table_privilege(r.grantee, c.oid, p.privilege)
    union all
    select 'function', f.proname::text || '(' || pg_get_function_identity_arguments(f.oid) || ')', r.grantee, 'EXECUTE'
    from pg_proc f
    cross join (values ('anon'), ('authenticated')) as r (grantee)
    where f.pronamespace = 'public'::regnamespace and has_function_privilege(r.grantee, f.oid, 'EXECUTE')),
  g1_objs as (
    select 'table'::text as object_type, c.relname::text as nkey from pg_class c where c.relnamespace = 'public'::regnamespace
    union all
    select 'function', regexp_replace(f.proname::text || '(' || pg_get_function_identity_arguments(f.oid) || ')', '\m(public|extensions)\.', '', 'g')
    from pg_proc f where f.pronamespace = 'public'::regnamespace),
  g1_diff as (
    select coalesce(l.object_type, b.object_type) as object_type, coalesce(l.nkey, b.nkey) as nkey,
           coalesce(l.object_name, b.object_name) as object_name, coalesce(l.grantee, b.grantee) as grantee,
           case when b.nkey is null then 'added' else 'removed' end as direction, coalesce(l.privilege, b.privilege) as privilege
    from (select g.*, regexp_replace(g.object_name, '\m(public|extensions)\.', '', 'g') as nkey from g1_live g) l
    full join (select s.object_type, s.object_name, s.grantee, s.privilege, regexp_replace(s.object_name, '\m(public|extensions)\.', '', 'g') as nkey
               from security_grant_baseline s) b
      on b.object_type = l.object_type and b.nkey = l.nkey and b.grantee = l.grantee and b.privilege = l.privilege
    where l.nkey is null or b.nkey is null),
  g1 as (
    select x.*,
      (select e->>'v' || ' ' || (e->>'n') from jsonb_array_elements(coalesce(v_g1_mig, '[]'::jsonb)) e
        where strpos(e->>'t', x.nm) > 0
          and (x.nm !~ '^[a-z0-9_]+$'
               or (e->>'t') ~ ('(grant|revoke)[^;]*\m' || x.nm || '\M'
                               || '|(create|alter)\s+(or\s+replace\s+)?(table|view|materialized\s+view|function|foreign\s+table)\s+(if\s+not\s+exists\s+)?(public\.)?"?'
                               || x.nm || '\M'))
        order by e->>'v' desc limit 1) as mig
    from (
      select d.object_type, d.nkey, min(d.object_name) as object_name, d.grantee, d.direction,
             string_agg(d.privilege, ',' order by d.privilege) as privs,
             lower(split_part(d.nkey, '(', 1)) as nm,
             (d.direction = 'removed' and not exists (select 1 from g1_objs o where o.object_type = d.object_type and o.nkey = d.nkey)) as gone
      from g1_diff d
      group by d.object_type, d.nkey, d.grantee, d.direction) x),
  rows as (
    select 'A'::text as check_code, 'Management/system agent carries MEMORY DISCIPLINE constraint'::text as check_name, mg.name as subject, true as is_violation,
      case when mg.has_mep then 'medium' else 'high' end as severity,
      'tier ' || mg.tier || ' agent has no MEMORY DISCIPLINE block' || case when mg.has_mep then ' (has MEMORY & EFFICIENCY PROTOCOL only)' else ' and no memory protocol block' end as detail
    from mg where not mg.has_md
    union all
    select 'A', 'Management/system agent carries MEMORY DISCIPLINE constraint', 'all', false, 'info', 'pass: ' || count(*) || ' system/management/apex agents checked'
    from mg having count(*) filter (where not mg.has_md) = 0
    union all
    select 'B', 'Process Engineer retains MEMORY POLICY AUDIT block', 'SupaBrain Process Engineer',
      not coalesce(pe.has_mpa, false),
      case when pe.n = 0 then 'critical' when coalesce(pe.has_mpa, false) then 'info' else 'high' end,
      case when pe.n = 0 then 'active Process Engineer agent not found' when pe.has_mpa then 'pass: block present' else 'MEMORY POLICY AUDIT block missing from system_prompt and constraints' end
    from pe
    union all
    select 'P', 'Sweep prompt available to the check', s.job, true, 'medium',
      case when (select m.use_mirror from mode m)
        then 'no prompt mirror: scheduled_job_registry.meta.prompt_mirror.text is missing or empty, so checks C-E could not run for this sweep. Refresh the mirror in an attended session (list_triggers, read-only).'
        else 'no prompt supplied in p_sweep_prompts and none in scheduled_job_registry.meta.prompt, so checks C-E could not run for this sweep' end
        || ' Scope: ' || s.scope_label || '.'
    from sweeps s where s.prompt is null
    union all
    select 'S', 'Sweep prompt mirror is fresh', st.job, false, 'warning',
      'mirror may be stale: ' || array_to_string(st.reasons, ', ') || '. Checks C-E ran on the mirror text. Refresh it in an attended session.'
    from stale st where cardinality(st.reasons) > 0
    union all
    select 'S', 'Sweep prompt mirror is fresh', 'all', false, 'info', 'pass: ' || count(*) || ' prompt mirrors fresh'
    from stale st having count(*) filter (where cardinality(st.reasons) > 0) = 0 and count(*) > 0
    union all
    select 'C', 'Daily JARVIS sweep keeps Domain Summaries', s.job, true, 'high', 'prompt has no Domain Summaries / domain_summaries section'
    from sweeps s where s.needs_domain_summary and s.prompt is not null and not (s.prompt ilike '%domain summar%' or s.prompt ilike '%domain_summaries%')
    union all
    select 'C', 'Daily JARVIS sweep keeps a memory reference', s.job, true, 'high', 'prompt has no memory reference (match_memories / memory / memories)'
    from sweeps s where s.needs_domain_summary and s.prompt is not null and s.prompt !~* '(match_memories|\mmemor(y|ies)\M)'
    union all
    select 'C', 'Daily JARVIS sweeps keep Domain Summaries + memory reference', 'all', false, 'info',
      'pass: ' || count(*) || ' daily JARVIS sweep prompts checked'
    from sweeps s where s.needs_domain_summary and s.prompt is not null
    having count(*) filter (where not (s.prompt ilike '%domain summar%' or s.prompt ilike '%domain_summaries%') or s.prompt !~* '(match_memories|\mmemor(y|ies)\M)') = 0 and count(*) > 0
    union all
    select 'D', 'No hardcoded domain-count literal in sweeps', h.job, true, 'medium', 'hardcoded domain literal found: ' || h.hit
    from d_hits h where h.hit is not null
    union all
    select 'D', 'No hardcoded domain-count literal in sweeps', 'all', false, 'info', 'pass: ' || count(*) || ' sweep prompts checked'
    from d_hits h having count(*) filter (where h.hit is not null) = 0 and count(*) > 0
    union all
    select 'E', 'Sweep WIP computations are agent-scoped (assigned_agent_id)', ep.subject, true, 'high', 'prompt computes or flags WIP but never references assigned_agent_id'
    from e_prompts ep where ep.prompt ~* '\mWIP\M' and ep.prompt not ilike '%assigned_agent_id%'
    union all
    select 'E', 'Sweep WIP computations are agent-scoped (assigned_agent_id)', 'all', false, 'info', 'pass: ' || count(*) || ' sweep prompts checked'
    from e_prompts ep
    having count(*) filter (where ep.prompt ~* '\mWIP\M' and ep.prompt not ilike '%assigned_agent_id%') = 0 and count(*) > 0
    -- SB-740: scope inventory (info only)
    union all
    select 'SCOPE', 'Drift scope: registry rows with host cloud or mac and a trigger_id, enabled or not', g.job, false, 'info',
      g.scope_label || ', trigger ' || g.trigger_id || ', prompt '
        || case when s.prompt is null then 'none' when (select m.use_mirror from mode m) then 'mirror' else 'argument or meta.prompt' end
        || coalesce(', heartbeat ' || (select string_agg(l.project_key || ' ' || l.status || ' ' || l.lane, '; ') from ph_lane l where l.job = g.job), '')
    from reg g join sweeps s on s.job = g.job
    -- H1
    union all
    select 'H1', 'PHB mirror fresh, core matches active phb_core_versions, header names job and project_key, no registry meta.mode',
      h.job, true, 'medium', h.project_key || ': ' || array_to_string(h.reasons, '; ')
    from h1 h where cardinality(h.reasons) > 0
    union all
    select 'H1', 'PHB mirror fresh, core matches active phb_core_versions, header names job and project_key, no registry meta.mode',
      'all', false, 'info', 'pass: ' || count(*) || ' dry_run/live heartbeat lanes checked' || coalesce(', active core ' || (select c.version from core c limit 1), ', no active core row')
    from h1 h having count(*) filter (where cardinality(h.reasons) > 0) = 0
    -- H2
    union all
    select 'H2', 'Live heartbeat has Jason approval, live_quote and registry live_approved_by', h.job, true, 'medium',
      h.project_key || ': ' || array_to_string(h.reasons, '; ')
    from h2 h where cardinality(h.reasons) > 0
    union all
    select 'H2', 'Live heartbeat has Jason approval, live_quote and registry live_approved_by', 'all', false, 'info', 'pass: ' || count(*) || ' live heartbeat lanes checked'
    from h2 h having count(*) filter (where cardinality(h.reasons) > 0) = 0
    -- H3
    union all
    select 'H3', 'No project both live-enrolled and residual, or in two live heartbeats', h.subj, true, 'medium', h.det from h3 h
    union all
    select 'H3', 'No project both live-enrolled and residual, or in two live heartbeats', 'all', false, 'info',
      'pass: ' || (select count(distinct c.project_id) from v_phb_coverage c where c.status = 'live' and c.user_id = p_user_id) || ' live-covered projects, '
        || (select count(*) from v_dev_heartbeat_residual_projects r where r.user_id = p_user_id) || ' residual projects'
    where not exists (select 1 from h3)
    -- H4
    union all
    select 'H4', 'Heartbeat thread health (state bounds, journal gap, stuck runs, ABORTED/STATE_CONFLICT)', h.subj, h.viol,
      case when h.viol then 'medium' else 'info' end, h.det from h4 h
    union all
    select 'H4', 'Heartbeat thread health (state bounds, journal gap, stuck runs, ABORTED/STATE_CONFLICT)', 'all', false, 'info',
      'pass: ' || (select count(*) from ph_lane l where l.status in ('dry_run', 'live')) || ' dry_run/live heartbeat lanes checked'
    where not exists (select 1 from h4 where h4.viol)
    -- H5
    union all
    select 'H5', 'Heartbeat instruction hygiene', h.subj, true, 'medium',
      h.kind || ' to ' || h.target_name || ': ' || array_to_string(h.reasons, '; ')
    from h5 h where cardinality(h.reasons) > 0
    union all
    select 'H5', 'Heartbeat instruction hygiene', 'all', false, 'info', 'pass: ' || count(*) || ' open instructions checked'
    from h5 h having count(*) filter (where cardinality(h.reasons) > 0) = 0
    -- H6
    union all
    select 'H6', 'Heartbeat caps within ceilings (lane and wave)', h.subj, true, 'medium', array_to_string(h.reasons, '; ')
    from h6 h where cardinality(h.reasons) > 0
    union all
    select 'H6', 'Heartbeat caps within ceilings (lane and wave)', 'wave ' || w.wave, true, 'medium',
      'live lanes ' || w.live_sum || ' + residual effective cap ' || w.resid || ' = ' || (w.live_sum + w.resid) || ', over the wave ceiling ' || w.ceiling
    from h6w w where w.ceiling is not null and w.live_sum + w.resid > w.ceiling
    union all
    select 'H6', 'Heartbeat caps within ceilings (lane and wave)', 'unmapped lanes', true, 'medium',
      'live lanes with no wave (meta.waves, meta.wave or meta.slots), so no wave ceiling can be checked: ' || w.unmapped::text
    from h6w w where w.wave = 'am' and jsonb_typeof(w.unmapped) = 'array' and jsonb_array_length(w.unmapped) > 0
    union all
    select 'H6', 'Heartbeat caps within ceilings (lane and wave)', 'all', false, 'info',
      'pass: ' || (select count(*) from h6) || ' lanes; waves ' || (select string_agg(w.wave || ' ' || (w.live_sum + w.resid) || '/' || w.ceiling, ', ' order by w.wave) from h6w w)
        || case when (select rt.retired from ret rt) then ' (residual retired)' else ' (live lanes + residual effective cap)' end
    where not exists (select 1 from h6 where cardinality(h6.reasons) > 0)
      and not exists (select 1 from h6w w where w.ceiling is not null and w.live_sum + w.resid > w.ceiling)
      and not exists (select 1 from h6w w where w.wave = 'am' and jsonb_typeof(w.unmapped) = 'array' and jsonb_array_length(w.unmapped) > 0)
    -- H7 (info)
    union all
    select 'H7', 'Slot rejections in the last 7 days', h.job, false, 'info', 'last 7 d: ' || h.det from h7 h
    union all
    select 'H7', 'Slot rejections in the last 7 days', 'all', false, 'info', 'pass: no slot rejections in the last 7 days'
    where not exists (select 1 from h7)
    -- H8
    union all
    select 'H8', 'Heartbeat profile matches the profile Jason approved', h.job, true, 'medium',
      h.project_key || ' (' || h.status || '): ' || array_to_string(array_remove(array[
        case when h.approved_profile_md5 is distinct from md5(h.profile::text) then 'md5(profile) ' || md5(h.profile::text) || ' is not approved_profile_md5 ' || coalesce(h.approved_profile_md5, 'null') end,
        case when h.profile_approved_by is distinct from 'Jason Paulsen' then 'profile_approved_by is ' || coalesce(h.profile_approved_by, 'null') end
      ]::text[], null), '; ')
    from ph h
    where h.status in ('dry_run', 'live')
      and (h.approved_profile_md5 is distinct from md5(h.profile::text) or h.profile_approved_by is distinct from 'Jason Paulsen')
    union all
    select 'H8', 'Heartbeat profile matches the profile Jason approved', 'all', false, 'info',
      'pass: ' || count(*) || ' dry_run/live heartbeat profiles checked'
    from ph h where h.status in ('dry_run', 'live')
    having count(*) filter (where h.approved_profile_md5 is distinct from md5(h.profile::text) or h.profile_approved_by is distinct from 'Jason Paulsen') = 0
    -- H9
    union all
    select 'H9', 'Fleet review status moves limited to todo to awaiting_jason on unapproved L3/L4', h.subj, true, 'medium',
      h.tag || ' moved ' || coalesce(h.from_status, 'null') || ' to ' || coalesce(h.to_status, 'null') || ' (L' || coalesce(h.authority_level::text, '?') || ') at '
        || to_char(h.created_at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z: '
        || case when v_fleet_mode <> 'live' then 'fleet review is in dry_run and may not change any ticket status'
                when h.approved_before then 'the ticket was already approved'
                else 'only todo to awaiting_jason on an unapproved L3/L4 ticket is allowed' end
    from h9 h
    where not (v_fleet_mode = 'live' and h.from_status = 'todo' and h.to_status = 'awaiting_jason'
               and h.authority_level in (3, 4) and not h.approved_before)
    union all
    select 'H9', 'Fleet review status moves limited to todo to awaiting_jason on unapproved L3/L4', h.subj, true, 'medium',
      h.job || ' logged ' || h.outcome || ' at ' || to_char(h.at at time zone 'UTC', 'YYYY-MM-DD HH24:MI') || 'Z: the fleet review block may make no status move other than todo to awaiting_jason'
    from h9_log h
    union all
    select 'H9', 'Fleet review status moves limited to todo to awaiting_jason on unapproved L3/L4', 'all', false, 'info',
      'pass: ' || ((select count(*) from h9) + (select count(*) from h9_log)) || ' fleet-tagged status writes in 7 d; mode ' || v_fleet_mode || ' (' || v_fleet_src
        || '). Reads governance_audit rows whose notes carry cloud:jarvis-<slot>:fleet and phb_run_ticket_log rows of job jarvis-<slot>.'
    where not exists (select 1 from h9 h where not (v_fleet_mode = 'live' and h.from_status = 'todo' and h.to_status = 'awaiting_jason'
                                                     and h.authority_level in (3, 4) and not h.approved_before))
      and not exists (select 1 from h9_log)
    -- H10
    union all
    select 'H10', 'Heartbeat parks have an open phb_parks row and an owner instruction', h.subj, h.viol,
      case when h.viol then 'medium' else 'info' end, h.det from h10 h
    union all
    select 'H10', 'Heartbeat parks have an open phb_parks row and an owner instruction', 'all', false, 'info',
      'pass: ' || (select count(*) from phb_parks k join work_items w on w.id = k.work_item_id and w.user_id = p_user_id where k.cleared_at is null) || ' open parks checked'
    where not exists (select 1 from h10 where h10.viol)
    -- H11
    union all
    select 'H11', 'Active automation project has a dry_run/live heartbeat after Dev heartbeat retirement', h.project_key, true, 'medium',
      h.n || ' approved todo tickets and no dry_run/live heartbeat; the Dev heartbeat retired at ' || (select rt.retired_at from ret rt)
    from h11 h where (select rt.retired from ret rt) and h.n > 0
    union all
    select 'H11', 'Active automation project has a dry_run/live heartbeat after Dev heartbeat retirement', 'all', false, 'info',
      case when (select rt.retired from ret rt)
           then 'pass: every active automation project with approved todo work has a dry_run/live heartbeat'
           else 'pass: not applicable until the Dev heartbeat retires (registry dev-heartbeat meta.retired_at unset); '
                || (select count(*) from h11 where h11.n > 0) || ' projects with approved todo work still rely on the residual job'
                || coalesce(': ' || (select string_agg(h11.project_key, ', ' order by h11.project_key) from h11 where h11.n > 0), '') end
    where not ((select rt.retired from ret rt) and exists (select 1 from h11 where h11.n > 0))
    -- H12
    union all
    select 'H12', 'Heartbeat refusal rate and guardrail refusals (7 days)', h.job, true, 'medium',
      h.guardrail || ' guardrail refusals (' || h.guardrail_codes || ') in 7 d: a heartbeat attempted something it must never do'
    from h12 h where h.guardrail > 0
    union all
    select 'H12', 'Heartbeat refusal rate and guardrail refusals (7 days)', h.job, false, 'info',
      h.gate_other || ' of ' || h.claims || ' claims (' || round(100.0 * h.gate_other / h.claims) || '%) ended in GATE_OTHER in 7 d, over 20%: MHB unblock_hint to the Platform Engineer'
    from h12 h where h.claims >= 10 and h.gate_other::numeric / nullif(h.claims, 0) > 0.20
    union all
    select 'H12', 'Heartbeat refusal rate and guardrail refusals (7 days)', 'all', false, 'info',
      'pass: ' || coalesce((select sum(h12.claims) from h12), 0) || ' claims in 7 d across ' || (select count(*) from h12) || ' jobs, no guardrail refusal'
    where not exists (select 1 from h12 where h12.guardrail > 0)
    -- H13 (info)
    union all
    select 'H13', 'Dormant project wake rule', h.project_key, false, 'info',
      'dormant project meets the wake rule: ' || h.approved_todo || ' approved todo (>= 3), oldest ' || coalesce(round(h.oldest_days, 1)::text, '-') || ' days (> 5), '
        || h.review_n || ' in review (> 0): MHB decision package "enroll ' || h.project_key || '?"'
    from h13 h where h.approved_todo >= 3 or coalesce(h.oldest_days, 0) > 5 or h.review_n > 0
    union all
    select 'H13', 'Dormant project wake rule', 'all', false, 'info', 'pass: ' || count(*) || ' dormant projects checked, none meets the wake rule'
    from h13 h having count(*) filter (where h.approved_todo >= 3 or coalesce(h.oldest_days, 0) > 5 or h.review_n > 0) = 0
    -- H14
    union all
    select 'H14', 'Gate hold older than 24 h', h.subj, true, 'medium',
      'on_hold by ' || h.held_by_gate || ' for ' || round(h.age_h, 1) || ' h (over 24 h)'
    from h14 h
    union all
    select 'H14', 'Gate hold older than 24 h', 'all', false, 'info',
      'pass: ' || (select count(*) from work_items w where w.user_id = p_user_id and w.status = 'on_hold' and w.held_by_gate ~ '^enforce_') || ' gate holds, none older than 24 h'
    where not exists (select 1 from h14)
    -- H15 (SB-801)
    union all
    select 'H15', 'Governance guards match the pinned build (functions and triggers)', h.sig, true, 'high',
      case when h.foid is null then 'function missing' else 'md5(prosrc) ' || h.live || ' differs from the pin ' || h.pin end
        || ' (pins set by sb801_h15_pins_and_append_only_audit 2026-11-07)'
    from h15_fn h where h.foid is null or h.live is distinct from h.pin
    union all
    select 'H15', 'Governance guards match the pinned build (functions and triggers)', g.tbl || '.' || g.tgname, true, 'high',
      case when g.enabled is null then 'trigger missing'
           when g.live_fn is distinct from g.fn then 'trigger calls ' || coalesce(g.live_fn, 'null') || ', pinned ' || g.fn
           else 'tgenabled ' || g.enabled || ', pinned O' end
        || ' (pins set by sb801_h15_pins_and_append_only_audit 2026-11-07)'
    from h15_tg g where g.enabled is distinct from 'O' or g.live_fn is distinct from g.fn
    union all
    select 'H15', 'Governance guards match the pinned build (functions and triggers)', 'all', false, 'info',
      'pass: ' || (select count(*) from h15_fn) || ' functions and ' || (select count(*) from h15_tg) || ' triggers match the pins (sb801_h15_pins_and_append_only_audit 2026-11-07)'
    where not exists (select 1 from h15_fn h where h.foid is null or h.live is distinct from h.pin)
      and not exists (select 1 from h15_tg g where g.enabled is distinct from 'O' or g.live_fn is distinct from g.fn)
    -- G1 (SB-513)
    union all
    select 'G1', 'Client-role grants (anon, authenticated) match security_grant_baseline',
      g.grantee || ' ' || g.object_type || ' ' || g.object_name,
      (g.mig is null and not g.gone),
      case when g.gone then 'info' when g.mig is not null then 'warning'
           when g.direction = 'added' and g.grantee = 'anon' then 'high' else 'medium' end,
      case when g.gone then 'baseline lists ' || g.privs || ' but the object no longer exists; prune these baseline rows'
           else g.direction || ' ' || g.privs || ' since the baseline ('
                || case when g.direction = 'added' then 'live grant not in security_grant_baseline' else 'baseline grant no longer held' end || ')'
                || case when g.mig is not null then '; explained by migration ' || g.mig || '. Refresh the baseline (SB-513 procedure).'
                        when v_g1_mig is null then '; migration history unreadable for this caller, so treated as made outside a migration'
                        else '; no migration since ' || v_g1_since || ' names this object: made outside a migration (dashboard or execute_sql)' end end
    from g1 g
    union all
    select 'G1', 'Client-role grants (anon, authenticated) match security_grant_baseline', 'all', false, 'info',
      'pass: ' || (select count(*) from g1_live) || ' live client-role grants match security_grant_baseline (window since ' || v_g1_since || ')'
    where not exists (select 1 from g1))

  select r.check_code, r.check_name, r.subject, r.is_violation, r.severity, r.detail from rows r
  order by r.check_code, r.is_violation desc, r.subject ;
end
$function$;

  select md5(pg_get_functiondef('public.pe_governance_drift_checks(jsonb,uuid)'::regprocedure)) into v_md5;
  if v_md5 is distinct from '3d1864b4ee231fc7c23a1a102f5828d4' then
    raise exception 'SB-513: post-check failed (md5 %, expected 3d1864b4ee231fc7c23a1a102f5828d4). Rolled back.', v_md5;
  end if;

  -- Part B: baseline refresh (Jason Q2: yes).
  if v_refresh then
    with g as (
      select split_part(c.subject, ' ', 1) as grantee,
             split_part(c.subject, ' ', 2) as object_type,
             substr(c.subject, length(split_part(c.subject, ' ', 1)) + length(split_part(c.subject, ' ', 2)) + 3) as oname,
             c.is_violation,
             split_part(c.detail, ' ', 1) as dir,
             case when split_part(c.detail, ' ', 1) = 'baseline' then split_part(c.detail, ' ', 3) else split_part(c.detail, ' ', 2) end as privs
        from public.pe_governance_drift_checks() c
       where c.check_code = 'G1' and c.subject <> 'all'),
    ok as (
      select g.*, regexp_replace(g.oname, '\m(public|extensions)\.', '', 'g') as nkey
        from g
       where not g.is_violation
          or (g.dir = 'added' and g.object_type = 'table'
              and exists (select 1 from pg_class k where k.relnamespace = 'public'::regnamespace and k.relname = g.oname and k.relkind <> 'r'))),
    del as (
      delete from public.security_grant_baseline b
       using ok, lateral unnest(string_to_array(ok.privs, ',')) as pr (p)
       where ok.dir in ('removed', 'baseline')
         and b.grantee = ok.grantee and b.object_type = ok.object_type and b.privilege = pr.p
         and regexp_replace(b.object_name, '\m(public|extensions)\.', '', 'g') = ok.nkey
      returning 1),
    ins as (
      insert into public.security_grant_baseline (object_type, object_name, grantee, privilege, first_seen, source)
      select ok.object_type, ok.oname, ok.grantee, pr.p, current_date, 'sb513_refresh'
        from ok cross join lateral unnest(string_to_array(ok.privs, ',')) as pr (p)
       where ok.dir = 'added'
      on conflict do nothing
      returning 1)
    select (select count(*) from del), (select count(*) from ins) into v_del, v_ins;
  end if;

  raise notice 'SB-513 migration applied: md5 %, baseline refresh %: % stale rows deleted, % rows added (source sb513_refresh)',
    v_md5, case when v_refresh then 'on' else 'off' end, v_del, v_ins;
end
$sb513$;;
