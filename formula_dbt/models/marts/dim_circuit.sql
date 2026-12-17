SELECT  c.circuit_id, c.circuit_ref, c.circuit_name, c.city, c.country,
        c.latitude, c.logitude, c.altitude_m FROM {{ref('stg_circuits')}} c