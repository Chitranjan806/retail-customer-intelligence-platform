WITH fact_metrics AS (

    SELECT
        date_key,
        country,
        COUNT(*) AS transaction_lines,
        SUM(gross_sales_value) AS gross_sales,
        SUM(return_value) AS return_value,
        SUM(net_sales_value) AS net_sales
    FROM {{ ref('fct_transactions') }}
    GROUP BY date_key, country

)

SELECT
    f.date_key AS fact_date_key,
    m.date_key AS mart_date_key,
    f.country AS fact_country,
    m.country AS mart_country
FROM fact_metrics f
FULL OUTER JOIN {{ ref('mart_daily_sales') }} m
    ON f.date_key = m.date_key
    AND f.country = m.country
WHERE f.date_key IS NULL
   OR m.date_key IS NULL
   OR f.transaction_lines IS DISTINCT FROM m.total_transaction_lines
   OR f.gross_sales IS DISTINCT FROM m.gross_sales
   OR f.return_value IS DISTINCT FROM m.return_value
   OR f.net_sales IS DISTINCT FROM m.net_sales