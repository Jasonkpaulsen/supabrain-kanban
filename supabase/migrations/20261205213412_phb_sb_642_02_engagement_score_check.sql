select set_config('application_name', 'cloud:phb-sb:SB-642', true) ;
select public.audit_env_preapply_assert(array['20261205213324'], 'phb_sb_642_02_engagement_score_check') ;
alter table public.articles add constraint phb_sb_642_02_engagement_score_check check (engagement_score is null or engagement_score between 1 and 5) ;
;
