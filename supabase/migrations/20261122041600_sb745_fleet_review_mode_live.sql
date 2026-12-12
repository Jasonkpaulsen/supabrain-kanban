-- SB-745 step F: fleet review goes live. Jason, chat 2026-11-21 23:15 ET, verbatim: "Sb745 fleet review should go live now".
-- Body = package fleet_mode_live.sql (md5 ce6133e5), rehearsed on TEST 2026-11-21 ~23:20 ET (parity created, live, rollback all passed).
do $pre$
begin
  if to_regprocedure('public.fleet_review_mode()') is null then raise exception 'SB-745: fleet_review_mode() does not exist (SB-746 creates it). Nothing changed.' ; end if ;
  if (select md5(p.prosrc) from pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure) is distinct from '914ad6772c6dd1ce00e3fa82e29b1fe5'
     or (select md5(pg_get_functiondef(p.oid)) from pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure) is distinct from 'd85f847f74c2e6f42e8077744c0e399f' then
    raise exception 'SB-745: fleet_review_mode() is not the SB-746 build (prosrc 914ad677, def d85f847f). Nothing changed.' ; end if ;
  if public.fleet_review_mode()::text is distinct from 'dry_run' then raise exception 'SB-745: fleet_review_mode() is not dry_run now. Nothing changed.' ; end if ;
end
$pre$ ;
create or replace function public.fleet_review_mode() returns text language sql immutable set search_path = '' as $function$ select 'live'::text $function$ ;
do $post$ begin
  if public.fleet_review_mode() <> 'live' then raise exception 'SB-745: post-check failed (value)' ; end if ;
  if (select md5(pg_get_functiondef(p.oid)) from pg_proc p where p.oid = 'public.fleet_review_mode()'::regprocedure) is distinct from 'd4eba032f042d006971a40f88be114bd' then raise exception 'SB-745: post-check failed (definition)' ; end if ;
end $post$ ;;
