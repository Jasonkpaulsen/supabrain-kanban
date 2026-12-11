select set_config('application_name', 'cloud:phb-sb:SB-642', true) ;
select public.audit_env_preapply_assert(array['20261205213322'], 'phb_sb_642_01_imgreq_pending_unique') ;
create unique index phb_sb_642_01_imgreq_pending_unique on public.image_requests (article_id) where status = 'pending' ;
;
