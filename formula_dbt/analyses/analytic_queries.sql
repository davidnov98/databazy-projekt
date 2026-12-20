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

--Kumulatívne body jazdcov Max Verstappen a Hamilton season 2021
SELECT  round_number, 
        MAX(season_points_cum) FILTER (WHERE driver_ref = 'max_verstappen')
        AS verstappen,
        MAX(season_points_cum) FILTER (WHERE driver_ref = 'hamilton')
        AS hamilton
FROM dbt_reporting.rpt_points_progress WHERE season_year = 2021
GROUP BY round_number ORDER BY round_number

--Kumulatívny počet bodov jazdcov Max Verstappen a Hamilton
-- v priebehu rokou 2016-2021
WITH season_total AS (
    SELECT  season_year, 
            MAX(season_points_cum) FILTER (WHERE driver_ref = 'max_verstappen')
            AS verstappen,
            MAX(season_points_cum) FILTER (WHERE driver_ref = 'hamilton')
            AS hamilton
    FROM dbt_reporting.rpt_points_progress WHERE season_year BETWEEN 2016 AND 2021
    GROUP BY season_year ORDER BY season_year
)
SELECT  season_year,
        SUM(verstappen) OVER (ORDER BY season_year) AS verstappen_csum,
        SUM(hamilton) OVER (ORDER BY season_year) AS hamilton_csum
FROM season_total ORDER BY season_year