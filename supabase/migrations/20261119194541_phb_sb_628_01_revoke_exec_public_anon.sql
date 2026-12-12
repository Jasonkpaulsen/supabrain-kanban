select set_config('application_name', 'cloud:phb-sb:SB-628', true) ;
revoke execute on function public.can_access_agent(uuid, uuid) from public, anon ;
;
