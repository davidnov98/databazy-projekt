--Víťazstvá podľa národnosti
SELECT d.nationality, COUNT(DISTINCT f.dim_race_race_id) AS wins
FROM {{ref('fact_race_result')}} f
JOIN {{ref('dim_driver')}} d ON d.driver_id = f.dim_driver_driver_id
WHERE f.finish_position = 1
GROUP BY d.nationality