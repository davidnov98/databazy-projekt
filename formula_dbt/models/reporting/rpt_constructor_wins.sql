--Víťazstvá konštruktérov
SELECT  c.constructor_name, c.nationality,
        COUNT(DISTINCT f.dim_race_race_id) AS races_started, 
        COUNT(DISTINCT f.dim_race_race_id) FILTER (WHERE f.finish_position = 1)
        AS wins,
        ROUND(100.0 * COUNT(DISTINCT f.dim_race_race_id) FILTER (
            WHERE f.finish_position = 1
        ) / COUNT(DISTINCT f.dim_race_race_id), 1) AS win_percentage
FROM {{ref('fact_race_result')}} f
JOIN {{ref('dim_constructor')}} c ON c.constructor_id = f.dim_constructor_constructor_id
WHERE f.status NOT IN ('Did not qualify', 'Did not prequalify', 'Withdrew')
GROUP BY c.constructor_id, c.constructor_name, c.nationality