-- bez tohto trva dbt build niekolko minut lebo postgre voli vnorene cykly
-- a window funkcie ich stale prepocitavaju
{{ config(
    pre_hook="SET enable_nestloop = off",
    post_hook="RESET enable_nestloop"
) }}

WITH base AS (
    SELECT  res.result_id, res.race_id, res.driver_id, res.constructor_id,
            ra.circuit_id, ra.season_year, ra.round_number, ra.race_date,
            res.grid_position, res.finish_position, res.position_order,
            res.points, res.laps, res.race_time_ms, res.fastest_lap_number,
            res.fastest_lap_rank, res.fastest_lap_time_ms, res.fastest_lap_speed_kmh,
            st.status_name AS status,
            CASE
                WHEN st.status_name = 'Finished'
                    THEN 'Finished'
                WHEN st.status_name LIKE '+% Lap%'
                    THEN 'Lapped'
                ELSE 'Did not finish'
            END AS status_group 
    FROM {{ref('stg_results')}} res
    JOIN {{ref('stg_races')}}  ra ON ra.race_id  = res.race_id
    JOIN {{ref('stg_status')}} st ON st.status_id = res.status_id
),

pit AS (
    SELECT  race_id, driver_id, COUNT(*)::INT AS pit_stop_count,
            SUM(pit_duration_ms)::BIGINT AS total_pit_duration_ms
    FROM {{ref('stg_pit_stops')}} GROUP BY race_id, driver_id
),

laps AS (
    SELECT  race_id, driver_id, AVG(lap_time_ms)::INT AS avg_lap_time_ms,
            COUNT(*) FILTER (WHERE lap_position = 1)::INT AS laps_led
    FROM {{ref('stg_lap_times')}} GROUP BY race_id, driver_id
),
joined AS (
    SELECT  b.*, q.qualifying_position, LEAST(q.q1_ms, q.q2_ms, q.q3_ms) AS best_qualifying_ms,
            p.pit_stop_count, p.total_pit_duration_ms, l.avg_lap_time_ms, l.laps_led,
            s.points AS standing_points, s.standing_position,
            s.wins AS standing_wins
    FROM base b
    LEFT JOIN {{ref('stg_qualifying')}} q ON q.race_id = b.race_id AND q.driver_id = b.driver_id
    LEFT JOIN pit p ON p.race_id = b.race_id AND p.driver_id = b.driver_id
    LEFT JOIN laps l ON l.race_id = b.race_id AND l.driver_id = b.driver_id
    LEFT JOIN {{ref('stg_driver_standings')}} s ON s.race_id = b.race_id AND s.driver_id = b.driver_id
),
windowed AS (
    SELECT
        j.*,
        -- kumulativne body jazdca v ramci sezony
        SUM(j.points) OVER (
            PARTITION BY j.driver_id, j.season_year
            ORDER BY j.round_number, j.result_id
        )::NUMERIC(8,2) AS season_points_cum,
        -- 2) zmena pozicie v sampionate oproti predchadzajucim pretekom
        LAG(j.standing_position) OVER (
            PARTITION BY j.driver_id, j.season_year
            ORDER BY j.round_number, j.result_id
        )::INT - j.standing_position AS standing_position_change,
        -- poradove cislo pretekov jazdca
        ROW_NUMBER() OVER (
            PARTITION BY j.driver_id
            ORDER BY j.race_date, j.race_id, j.result_id
        )::INT AS driver_race_number
    FROM joined j
)

SELECT  w.result_id, r.race_id AS dim_race_race_id, d.driver_id AS dim_driver_driver_id,
        c.constructor_id AS dim_constructor_constructor_id, 
        ci.circuit_id AS dim_circuit_circuit_id,
        w.grid_position, w.finish_position, w.position_order,
        w.points, w.laps, w.race_time_ms,
        w.fastest_lap_number, w.fastest_lap_rank,
        w.fastest_lap_time_ms, w.fastest_lap_speed_kmh,
        w.qualifying_position, w.best_qualifying_ms,
        w.pit_stop_count, w.total_pit_duration_ms,
        w.avg_lap_time_ms, w.laps_led, w.standing_points,
        w.standing_position, w.standing_wins,
        w.season_points_cum, w.standing_position_change,
        w.driver_race_number, w.status, w.status_group
FROM windowed w
JOIN {{ref('dim_race')}} r ON r.race_id = w.race_id
JOIN {{ref('dim_driver')}} d ON d.driver_id = w.driver_id
JOIN {{ref('dim_constructor')}} c ON c.constructor_id = w.constructor_id
JOIN {{ref('dim_circuit')}} ci ON ci.circuit_id = w.circuit_id