
  create view "formula_dbt"."dbt_silver"."stg_pit_stops__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY raceid, driverid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."pit_stops"
)
SELECT  raceid::INT AS race_id,
        driverid::INT AS driver_id,
        stop::INT AS stop_number,
        lap::INT AS lap_number,
        time::TIME AS pit_time,
        milliseconds::INT AS pit_duration_ms
FROM source WHERE rn = 1 AND raceid IS NOT NULL
                         AND driverid IS NOT NULL
                         AND stop IS NOT NULL
  );