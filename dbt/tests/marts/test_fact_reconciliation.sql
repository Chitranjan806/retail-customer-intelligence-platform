WITH source_metrics AS (

    SELECT
        COUNT(*) AS record_count,
        SUM(transaction_value) AS transaction_value,
        SUM(net_sales_value) AS net_sales
    FROM {{ ref('int_retail_transactions') }}

),

fact_metrics AS (

    SELECT
        COUNT(*) AS record_count,
        SUM(transaction_value) AS transaction_value,
        SUM(net_sales_value) AS net_sales
    FROM {{ ref('fct_transactions') }}

)

SELECT *
FROM source_metrics s
CROSS JOIN fact_metrics f
WHERE s.record_count IS DISTINCT FROM f.record_count
   OR s.transaction_value IS DISTINCT FROM f.transaction_value
   OR s.net_sales IS DISTINCT FROM f.net_sales