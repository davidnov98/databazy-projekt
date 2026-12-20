--Kumulatívne body jazdcov
SELECT  r.season_year, r.round_number, r.race_name,
        d.driver_ref, d.full_name AS driver_name,
        f.season_points_cum, f.standing_position
FROM {{ref('fact_race_result')}} f
JOIN {{ref('dim_race')}} r ON r.race_id = f.dim_race_race_id
JOIN {{ref('dim_driver')}} d ON d.driver_id = f.dim_driver_driver_id