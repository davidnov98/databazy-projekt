
  create view "formula_dbt"."dbt_silver"."stg_drivers__dbt_tmp"
    
    
  as (
    WITH source AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY driverid ORDER BY _loaded_at DESC) AS rn
    FROM  "formula_dbt"."bronze"."drivers"
)

SELECT  driverid::INT as driver_id,
        TRIM(driverref) AS driver_ref,
        number::INT AS driver_number,
        UPPER(TRIM(code)) AS driver_code,
        TRIM(forename) AS first_name,
        TRIM(surname) AS last_name,
        TRIM(forename) || ' ' || TRIM(surname) AS full_name,
        dob::DATE AS birth_date,
        TRIM(nationality) AS nationality
FROM source WHERE rn = 1 AND driverid IS NOT NULL
  );