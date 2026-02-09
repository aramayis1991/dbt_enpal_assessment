
  
    

  create  table "postgres"."public_publication"."dim_stage__dbt_tmp"
  
  
    as
  
  (
    

select
    stage_id,
    stage_name,
    case stage_id
        when 1 then 'Lead Generation'
        when 2 then 'Qualified Lead'
        when 3 then 'Needs Assessment'
        when 4 then 'Proposal/Quote Preparation'
        when 5 then 'Negotiation'
        when 6 then 'Closing'
        when 7 then 'Implementation/Onboarding'
        when 8 then 'Follow-up/Customer Success'
        when 9 then 'Renewal/Expansion'
    end as funnel_step
from "postgres"."public_base"."base_stages"
  );
  