WITH source_value AS (

    SELECT SUM(quantity * unit_price) AS total_value
    FROM {{ source('retail_raw', 'retail_transactions') }}

),

staging_value AS (

    SELECT SUM(transaction_value) AS total_value
    FROM {{ ref('stg_retail_transactions') }}

)

SELECT
    s.total_value AS source_value,
    t.total_value AS staging_value
FROM source_value s
CROSS JOIN staging_value t
WHERE s.total_value IS DISTINCT FROM t.total_value