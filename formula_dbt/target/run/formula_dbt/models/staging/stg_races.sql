
  create view "formula_dbt"."dbt_silver"."stg_races__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY raceid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."races"
)
SELECT  raceid::INT AS race_id,
        year::INT AS season_year,
        round::INT AS round_number,
        circuitid::INT AS circuit_id,
        TRIM(name) AS race_name,
        date::DATE AS race_date,
        time::TIME AS race_time
FROM source WHERE rn = 1 AND raceid IS NOT NULL
                         AND circuitid IS NOT NULL
  );