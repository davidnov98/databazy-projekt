WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY statusid ORDER BY _loaded_at DESC) AS rn
    FROM  {{source('bronze', 'status')}}
)

SELECT  statusid::INT AS status_id,
        TRIM(status) AS status_name
FROM source WHERE rn = 1 AND statusid IS NOT NULL