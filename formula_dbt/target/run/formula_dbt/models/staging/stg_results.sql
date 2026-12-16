
  create view "formula_dbt"."dbt_silver"."stg_results__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY resultid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."results"
)

SELECT  resultid::INT AS result_id,
        raceid::INT AS race_id,
        driverid::INT AS driver_id,
        constructorid::INT AS constructor_id,
        number::INT AS car_number,
        grid::INT AS grid_position,
        position::INT AS finish_position,
        UPPER(TRIM(positiontext)) AS position_text,
        positionorder::INT AS position_order,
        points::NUMERIC(6,2) AS points,
        laps::INT AS laps,
        TRIM(time) AS finish_time_text,
        milliseconds::BIGINT AS race_time_ms,
        fastestlap::INT AS fastest_lap_number,
        rank::INT AS fastest_lap_rank,
        TRIM(fastestlaptime) AS fastest_lap_time,
        fastestlapspeed::NUMERIC(8,3) AS fastest_lap_speed_kmh,
        statusid::INT AS status_id
FROM source WHERE rn = 1 AND resultid IS NOT NULL
                         AND raceid IS NOT NULL
                         AND driverid IS NOT NULL
                         AND constructorid IS NOT NULL
  );