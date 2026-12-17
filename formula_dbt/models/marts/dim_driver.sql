SELECT  d.driver_id, d.driver_ref, d.driver_number, COALESCE(d.driver_code, 'unknown')
        AS driver_code, d.first_name, d.last_name, d.full_name, d.birth_date,
        COALESCE(d.nationality, 'unknown') AS nationality
FROM {{ref('stg_drivers')}} d