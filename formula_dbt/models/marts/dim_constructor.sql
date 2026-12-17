SELECT  c.constructor_id, c.constructor_ref, c.constructor_name,
        COALESCE(c.nationality, 'unknown') AS nationality
FROM {{ref('stg_constructors')}} c