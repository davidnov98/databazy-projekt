(
    SELECT result_id FROM {{ref('stg_results')}}
    EXCEPT
    SELECT result_id FROM {{ref('fact_race_result')}}
)
UNION ALL
(
    SELECT result_id FROM {{ref('fact_race_result')}}
    GROUP BY result_id HAVING COUNT(*) > 1
)