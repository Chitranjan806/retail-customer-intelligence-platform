SELECT
    date_key,
    country,
    COUNT(*) AS record_count
FROM {{ ref('mart_daily_sales') }}
GROUP BY date_key, country
HAVING COUNT(*) > 1