WITH customer_metrics AS (

    SELECT
        customer_key,
        COUNT(DISTINCT invoice_id) AS frequency,
        SUM(rfm_purchase_value) AS monetary_value,
        MAX(transaction_date) AS last_purchase_date
    FROM {{ ref('fct_transactions') }}
    WHERE is_rfm_eligible
    GROUP BY customer_key

)

SELECT
    f.customer_key AS fact_customer_key,
    m.customer_key AS mart_customer_key
FROM customer_metrics f
FULL OUTER JOIN {{ ref('mart_customer_rfm') }} m
    ON f.customer_key = m.customer_key
WHERE f.customer_key IS NULL
   OR m.customer_key IS NULL
   OR f.frequency IS DISTINCT FROM m.frequency
   OR f.monetary_value IS DISTINCT FROM m.monetary_value
   OR f.last_purchase_date IS DISTINCT FROM m.last_purchase_date
   OR m.recency_days < 1