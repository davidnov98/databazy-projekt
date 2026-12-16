
  create view "formula_dbt"."dbt_silver"."stg_driver_ratings__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY driverstandingsid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."driver_standings"
)
SELECT  driverstandingsid::INT AS driver_standing_id,
        raceid::INT AS race_id,
        driverid::INT AS driver_id,
        points::NUMERIC(8,2) AS points,
        position::INT AS standing_position,
        UPPER(TRIM(positiontext)) AS position_text,
        wins::INT AS wins
FROM source WHERE rn = 1 AND driverstandingsid IS NOT NULL
                         AND raceid IS NOT NULL
                         AND driverid IS NOT NULL
  );