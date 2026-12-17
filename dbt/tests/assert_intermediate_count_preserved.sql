WITH staging_count AS (

    SELECT COUNT(*) AS total_records
    FROM {{ ref('stg_retail_transactions') }}

),

intermediate_count AS (

    SELECT COUNT(*) AS total_records
    FROM {{ ref('int_retail_transactions') }}

)

SELECT
    s.total_records AS staging_records,
    i.total_records AS intermediate_records
FROM staging_count s
CROSS JOIN intermediate_count i
WHERE s.total_records <> i.total_records