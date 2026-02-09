WITH S AS (SELECT * FROM {{ ref('base_users') }})

SELECT
    user_id,
    user_name,
    user_email,
    modified_at,
    CAST(modified_at AS date) modified_key,
    uid,
    now() AS updated_at
FROM {{ ref('base_users') }}