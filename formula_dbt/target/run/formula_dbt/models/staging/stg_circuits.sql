
  create view "formula_dbt"."dbt_silver"."stg_circuits__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY circuitid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."circuits"
)
SELECT  circuitid::INT as circuit_id,
        TRIM(circuitref) AS circuit_ref,
        TRIM(name) AS circuit_name,
        TRIM(location) AS city,
        TRIM(country) AS country,
        lat::NUMERIC(10,5) AS latitude,
        lng::NUMERIC(10,5) AS longitude,
        alt::INT AS altitude_m
FROM source WHERE rn = 1 AND circuitid IS NOT NULL
  );