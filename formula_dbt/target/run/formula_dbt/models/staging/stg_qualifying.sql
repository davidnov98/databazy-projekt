
  create view "formula_dbt"."dbt_silver"."stg_qualifying__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY qualifyid ORDER BY _loaded_at DESC) AS rn
    FROM "formula_dbt"."bronze"."qualifying"
)

SELECT
    qualifyid::INT          AS qualify_id,
    raceid::INT             AS race_id,
    driverid::INT           AS driver_id,
    constructorid::INT      AS constructor_id,
    number::INT             AS car_number,
    position::INT           AS qualifying_position,
    CASE
        WHEN TRIM(q1) ~ '^[0-9]+:[0-9]{2}\.[0-9]{3}$'
        THEN ROUND((SPLIT_PART(TRIM(q1), ':', 1)::NUMERIC * 60
                  + SPLIT_PART(TRIM(q1), ':', 2)::NUMERIC) * 1000)::INT
        ELSE NULL
    END                     AS q1_ms,
    CASE
        WHEN TRIM(q2) ~ '^[0-9]+:[0-9]{2}\.[0-9]{3}$'
        THEN ROUND((SPLIT_PART(TRIM(q2), ':', 1)::NUMERIC * 60
                  + SPLIT_PART(TRIM(q2), ':', 2)::NUMERIC) * 1000)::INT
        ELSE NULL
    END                     AS q2_ms,
    CASE
        WHEN TRIM(q3) ~ '^[0-9]+:[0-9]{2}\.[0-9]{3}$'
        THEN ROUND((SPLIT_PART(TRIM(q3), ':', 1)::NUMERIC * 60
                  + SPLIT_PART(TRIM(q3), ':', 2)::NUMERIC) * 1000)::INT
        ELSE NULL
    END                     AS q3_ms
FROM source WHERE rn = 1 AND qualifyid IS NOT NULL AND raceid IS NOT NULL
            AND driverid IS NOT NULL AND constructorid IS NOT NULL
  );