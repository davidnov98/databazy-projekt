
  create view "formula_dbt"."dbt_silver"."stg_constructor_standings__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY constructorstandingsid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."constructor_standings"
)
SELECT  constructorstandingsid::INT AS constructor_standing_id,
        raceid::INT AS race_id,
        constructorid::INT AS constructor_id,
        points::NUMERIC(8,2) AS points,
        position::INT AS standing_position,
        UPPER(TRIM(positiontext)) AS position_text,
        wins::INT AS wins
FROM source WHERE rn = 1 AND constructorstandingsid IS NOT NULL
                         AND raceid IS NOT NULL
                         AND constructorid IS NOT NULL
  );