
      
        
        
        delete from "postgres"."public_pipedrive_mart"."fact_deal_stage" as DBT_INTERNAL_DEST
        where (deal_change_id) in (
            select distinct deal_change_id
            from "fact_deal_stage__dbt_tmp160118906016" as DBT_INTERNAL_SOURCE
        );

    

    insert into "postgres"."public_pipedrive_mart"."fact_deal_stage" ("deal_change_id", "stage_id", "deal_id", "change_time", "stage_name", "loaded_at")
    (
        select "deal_change_id", "stage_id", "deal_id", "change_time", "stage_name", "loaded_at"
        from "fact_deal_stage__dbt_tmp160118906016"
    )
  