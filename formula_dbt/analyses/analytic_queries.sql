--Víťazstvá konštruktérov
SELECT constructor_name, wins FROM dbt_reporting.rpt_constructor_wins
ORDER BY wins DESC LIMIT 10;

--Víťazstvá podľa národnosti
WITH ranked AS (
    SELECT nationality AS nat, wins, RANK() OVER (ORDER BY wins DESC) AS rnk
    FROM dbt_reporting.rpt_wins_nationality
)
SELECT  
    CASE WHEN rnk <= 6
        THEN nat 
    ELSE 
        'Other' 
    END AS nationality,
    SUM(wins) AS wins
FROM ranked
GROUP BY nationality
ORDER BY wins DESC;

--Vek jazdca v deň výhri
SELECT age_group, COUNT(DISTINCT race_id) AS wins
FROM dbt_reporting.rpt_winner_age
GROUP BY age_group, age_group_order
ORDER BY age_group_order;


--Percento jazdcov ktoré nedokončili závod za dekádu
SELECT season_decade, dnf_percentage
FROM dbt_reporting.rpt_race_not_finished_decade
ORDER BY season_decade;