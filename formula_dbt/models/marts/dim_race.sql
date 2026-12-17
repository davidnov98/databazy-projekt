SELECT  r.race_id, r.season_year, (r.season_year / 10 * 10)::INT AS season_decade,
        r.round_number, r.race_name, r.race_date, EXTRACT(MONTH FROM r.race_date)::INTO
        AS race_month, r.race_time
FROM {{ref('stg_races')}} r
JOIN {{ref('stg_seasons')}} s ON s.season_year = r.season_year