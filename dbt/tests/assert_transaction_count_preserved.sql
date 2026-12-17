WITH source_count AS (

    SELECT COUNT(*) AS total_records
    FROM {{ source('retail_raw', 'retail_transactions') }}

),

staging_count AS (

    SELECT COUNT(*) AS total_records
    FROM {{ ref('stg_retail_transactions') }}

)

SELECT
    s.total_records AS source_records,
    t.total_records AS staging_records
FROM source_count s
CROSS JOIN staging_count t
WHERE s.total_records <> t.total_records