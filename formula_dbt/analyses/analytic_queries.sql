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