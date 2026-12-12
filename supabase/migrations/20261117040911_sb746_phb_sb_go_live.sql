-- SB-746 (HB3 B5b): phb-sb go-live. Jason in chat 2026-11-16: 22:53 ET "go live phb-sb"; 22:58 ET "light ruleset on, go live".
-- Preconditions verified: SB-714 done; SB-743 shipped (qa-gate-runner v1.3, residual view); SB-744 4 clean dry-run slots after SB-840
-- (11-15 08:41, 14:41; 11-16 08:41, 14:41, all OK; the last two on core v1.4); main ruleset main-history-protection (id 27431207,
-- active, deletion + non_fast_forward, empty bypass) verified via API at 23:08 ET, replacing decision 6's full ruleset on Jason's words.
-- fleet_review_mode() created returning 'dry_run' (fleet review stays dry until SB-745 ships its block), as Jason was told.
do $golive$
declare v_n int; v_reg_before text;
begin
  if not exists (select 1 from public.project_heartbeats h where h.job = 'phb-sb' and h.status = 'dry_run'
                  and h.approved_profile_md5 = md5(h.profile::text) and h.profile->>'core_version' = 'phb_core_v1.4') then
    raise exception 'SB-746: phb-sb is not in the expected dry_run / approved v1.4 state. Nothing changed.';
  end if;
  if (select trigger_id from public.scheduled_job_registry where job = 'phb-sb') is distinct from 'trig_01ESRcqM5Frqar7a52T8Szsh' then
    raise exception 'SB-746: registry phb-sb does not point at the current task. Nothing changed.';
  end if;
  if (now() at time zone 'America/New_York')::time between time '21:45' and time '22:20' then
    raise exception 'SB-746: inside the backup window. Nothing changed.';
  end if;

  update public.project_heartbeats
     set status = 'live', approved_by = 'Jason Paulsen', approved_at = now(),
         live_quote = 'go live phb-sb (2026-11-16 22:53 ET) | light ruleset on, go live (22:58 ET)'
   where job = 'phb-sb' and status = 'dry_run';
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'SB-746: updated % heartbeat rows. Rolled back.', v_n; end if;

  update public.scheduled_job_registry r
     set meta = jsonb_set(
                  coalesce(r.meta, '{}'::jsonb) || jsonb_build_object(
                    'live_approved_by', 'Jason Paulsen', 'live_approved_at', now(),
                    'live_quote', 'go live phb-sb (2026-11-16 22:53 ET) | light ruleset on, go live (22:58 ET)'),
                  '{prompt_mirror,synced_at}', to_jsonb(now()))
   where r.job = 'phb-sb' and md5(r.meta->'prompt_mirror'->>'text') = '647653057436a0a030e075e018f8f86e';
  get diagnostics v_n = row_count;
  if v_n <> 1 then raise exception 'SB-746: registry update matched % rows (mirror md5 changed?). Rolled back.', v_n; end if;
end $golive$;

create function public.fleet_review_mode() returns text language sql immutable set search_path to '' as $f$ select 'dry_run'::text $f$;
comment on function public.fleet_review_mode() is 'ADR-SB-014: mode of the JARVIS fleet review block (H9). dry_run until SB-745 ships the block and Jason switches it; created at the phb-sb go-live (SB-746) on 2026-11-16.';
revoke all on function public.fleet_review_mode() from public, anon, authenticated;

insert into public.governance_audit (work_item_id, from_status, to_status, authority_level, action_category, decided_by, decision, notes)
select w.id, w.status, w.status, 3, 'go_live', 'Jason Paulsen', 'approved',
  'phb-sb GO-LIVE (SB-746). Jason in chat 2026-11-16 22:53 ET: "go live phb-sb"; 22:58 ET: "light ruleset on, go live". project_heartbeats phb-sb dry_run -> live with approved_by Jason Paulsen and live_quote; registry live_approved_by set and mirror re-stamped. Replaces decision 6 (2026-11-06) full main ruleset with the light ruleset main-history-protection (block deletion + force push, empty bypass, verified active). fleet_review_mode() created = dry_run. First live run 2026-11-17 08:41 ET, supervised. Applied by JARVIS (attended).'
from public.work_items w where w.ticket_code = 'SB-746';;
