--Percento jazdcov ktoré nedokončili závod za dekádu
SELECT  r.season_decade, COUNT(*) AS starts,
        COUNT(*) FILTER (WHERE f.status_group = 'Did not finish') AS dnf,
        ROUND(100.0 * COUNT(*) FILTER (WHERE f.status_group = 'Did not finish')
        / COUNT(*), 1) AS dnf_percentage
FROM {{ref('fact_race_result')}} f
JOIN {{ref('dim_race')}} r ON r.race_id = f.dim_race_race_id
WHERE f.status NOT IN ('Did not qualify', 'Did not prequalify', 'Withdrew')
GROUP BY r.season_decade