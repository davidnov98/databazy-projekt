WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY year  ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."seasons"
)
SELECT year::INT AS season_year FROM source WHERE rn = 1 AND year IS NOT NULL