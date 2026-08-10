-- TASK 2b
--
-- Splits the malos of a 55043 process by delivery direction, so the consumption
-- (entnahme) and feed-in (einspeisung) malo can be addressed separately.
-- Grain: one row per utlv_id.
--
-- The direction lives inside the malo_information struct array, which is
-- unnested here and aggregated back per direction. Malos whose direction is
-- missing are kept in a separate list instead of being silently dropped
-- (utlv_id 1002 has one).

with sat as (

    select
        utlv_id
        , malo_information
    from {{ ref('int_wilken__sat_mn_55043') }}
)

, exploded as (

    select
        utlv_id
        , unnest(malo_information) as malo_struct
    from sat
    where malo_information is not null
)

, classified as (

    select
        utlv_id
        , malo_struct.utmad_refmalo as malo
        , malo_struct.utmad_utdeldir_edicode_label as direction
    from exploded
    where malo_struct.utmad_refmalo is not null   -- drops melos that were filled into the malo field
)

, per_direction as (

    select
        utlv_id
        , list_distinct(array_agg(malo) filter (where direction = 'entnahme')) as malo_entnahme_list
        , list_distinct(array_agg(malo) filter (where direction = 'einspeisung')) as malo_einspeisung_list
        , list_distinct(array_agg(malo) filter (where direction is null)) as malo_unknown_direction_list
    from classified
    group by 1
)

select
    sat.utlv_id

    -- the single malo per direction, NULL when the process reports none or more than one
    , case
        when len(coalesce(pd.malo_entnahme_list, []::varchar[])) = 1
            then pd.malo_entnahme_list[1]
    end as malo_entnahme
    , case
        when len(coalesce(pd.malo_einspeisung_list, []::varchar[])) = 1
            then pd.malo_einspeisung_list[1]
    end as malo_einspeisung

    , coalesce(pd.malo_entnahme_list, []::varchar[]) as malo_entnahme_list
    , coalesce(pd.malo_einspeisung_list, []::varchar[]) as malo_einspeisung_list
    , coalesce(pd.malo_unknown_direction_list, []::varchar[]) as malo_unknown_direction_list

    , len(coalesce(pd.malo_entnahme_list, []::varchar[])) as malo_entnahme_len
    , len(coalesce(pd.malo_einspeisung_list, []::varchar[])) as malo_einspeisung_len
    , len(coalesce(pd.malo_unknown_direction_list, []::varchar[])) as malo_unknown_direction_len

from sat
left join per_direction as pd
    on sat.utlv_id = pd.utlv_id
