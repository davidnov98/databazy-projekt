
  create view "formula_dbt"."dbt_silver"."stg_lap_times__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY raceid, driverid, lap ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."lap_times"
)
SELECT  raceid::INT AS race_id,
        driverid::INT AS driver_id,
        lap::INT AS lap_number,
        position::INT AS lap_position,
        milliseconds::INT AS lap_time_ms
FROM source WHERE rn = 1 AND raceid IS NOT NULL
                         AND driverid IS NOT NULL
                         AND lap IS NOT NULL
  );