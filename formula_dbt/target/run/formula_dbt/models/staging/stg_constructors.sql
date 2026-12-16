
  create view "formula_dbt"."dbt_silver"."stg_constructors__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY constructorid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."constructors"
)
SELECT  constructorid::INT AS constructor_id,
        TRIM(constructorref) AS constructor_ref,
        TRIM(name) AS constructor_name,
        TRIM(nationality) AS nationality
FROM source WHERE rn = 1 AND constructorid IS NOT NULL
  );