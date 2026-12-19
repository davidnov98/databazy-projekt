--Vek jazdca v deň výhri
SELECT  r.race_id, r.season_year, r.race_name, r.race_date, 
        d.full_name AS driver_name,
        (r.race_date - d.birth_date) AS age_diff,
        EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date))::INT AS
        age_at_win,
CASE
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 21
        THEN 1
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 26
        THEN 2
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 31
        THEN 3
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 36
        THEN 4
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 41
        THEN 5
    ELSE
        6
END AS age_group_order,
CASE
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 21
        THEN '<21'
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 26
        THEN '21-25'
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 31
        THEN '26-30'
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 36
        THEN '31-35'
    WHEN EXTRACT(YEAR FROM AGE(r.race_date, d.birth_date)) < 41
        THEN '36-40'
    ELSE 
        '41+'
END AS age_group
FROM {{ref('fact_race_result')}} f
JOIN {{ref('dim_race')}} r ON r.race_id = f.dim_race_race_id
JOIN {{ref('dim_driver')}} d ON d.driver_id = f.dim_driver_driver_id
WHERE f.finish_position = 1