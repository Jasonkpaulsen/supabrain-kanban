select set_config('application_name', 'attended:SB-667', true) ;
-- SB-667 part A (REBASED from package 47ab1dfe, md5 bfec41fa): package steps 1-2 only. Changes: reference_items.type 'config' -> 'note'
-- (reference_items_type_check allows snippet|template|prompt|document|link|note; 'config' raised 23514). Keywords stay empty, so the
-- function raises P0002 until the keyword decision is made (package step 1b). No cron job, no registry write here (part B).
-- 1. one config row = the single compliance scope definition (AC1)
insert into public.reference_items (project_id, user_id, title, type, content, tags, meta)
select w.project_id, w.user_id, 'compliance_flag_sweep config', 'note',
       'Single compliance scope definition read by public.compliance_flag_sweep() (SB-667).',
       array['compliance','config','SB-667'],
       jsonb_build_object('config_key', 'compliance_flag_sweep', 'ticket', 'SB-667',
                          'scope_prefixes', jsonb_build_array('CIP','DEN','CS'),
                          'keywords', '[]'::jsonb)
from public.work_items w
where w.id = '5da997ee-bdd8-464c-baf5-43908ea8e3e0'
  and not exists (select 1 from public.reference_items r where r.meta->>'config_key' = 'compliance_flag_sweep' and coalesce(r.archived,false) = false) ;
-- 2. the deterministic flagger (dry by default)
create or replace function public.compliance_flag_sweep(p_dry boolean default true)
returns table(work_item_id uuid, ticket_code text, matched text[], applied boolean)
language plpgsql security definer set search_path = public as $f$
#variable_conflict use_column
declare v_cfg jsonb ;
begin
  select r.meta into v_cfg from public.reference_items r
   where r.meta->>'config_key' = 'compliance_flag_sweep' and coalesce(r.archived,false) = false
   order by r.updated_at desc limit 1 ;
  if v_cfg is null or jsonb_array_length(coalesce(v_cfg->'keywords','[]'::jsonb)) = 0 then
    raise exception 'compliance_flag_sweep: config row missing or keyword list empty' using errcode = 'P0002' ;
  end if ;
  return query
  with cand as (
    select w.id as h_id, w.ticket_code as h_code,
           array(select k from jsonb_array_elements_text(v_cfg->'keywords') k
                  where (coalesce(w.title,'') || ' ' || coalesce(w.description,'')) ilike '%' || k || '%') as h_hits
      from public.work_items w
     where split_part(w.ticket_code, '-', 1) in (select jsonb_array_elements_text(v_cfg->'scope_prefixes'))
       and w.status not in ('done','cancelled','archived')
       and coalesce((w.meta->>'compliance_flagged')::boolean, false) = false
       and coalesce((w.meta->>'compliance_screened')::boolean, false) = false ),
  hits as (select * from cand where cardinality(h_hits) > 0),
  upd as (
    update public.work_items w
       set meta = coalesce(w.meta,'{}'::jsonb) || jsonb_build_object(
             'compliance_flagged', true, 'flagged_by', 'compliance_flag_sweep',
             'flagged_date', to_char(now() at time zone 'America/New_York', 'YYYY-MM-DD'))
      from hits
     where w.id = hits.h_id and not p_dry
    returning w.id )
  select h.h_id, h.h_code, h.h_hits, (not p_dry) from hits h order by h.h_code ;
end $f$ ;
revoke all on function public.compliance_flag_sweep(boolean) from public, anon, authenticated ;
;
