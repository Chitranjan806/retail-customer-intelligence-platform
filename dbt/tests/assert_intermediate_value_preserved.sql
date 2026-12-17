WITH staging_value AS (

    SELECT SUM(transaction_value) AS total_value
    FROM {{ ref('stg_retail_transactions') }}

),

intermediate_value AS (

    SELECT SUM(transaction_value) AS total_value
    FROM {{ ref('int_retail_transactions') }}

)

SELECT
    s.total_value AS staging_value,
    i.total_value AS intermediate_value
FROM staging_value s
CROSS JOIN intermediate_value i
WHERE s.total_value IS DISTINCT FROM i.total_value