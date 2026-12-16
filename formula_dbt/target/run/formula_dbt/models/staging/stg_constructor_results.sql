
  create view "formula_dbt"."dbt_silver"."stg_constructor_results__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY constructorresultsid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."constructor_results"
)
SELECT  constructorresultsid::INT   AS constructor_result_id,
        raceid::INT                 AS race_id,
        constructorid::INT          AS constructor_id,
        points::NUMERIC(8,2)        AS points,
        UPPER(TRIM(status))         AS status

FROM source WHERE rn = 1 AND constructorresultsid IS NOT NULL
                         AND raceid IS NOT NULL
                         AND constructorid IS NOT NULL
  );