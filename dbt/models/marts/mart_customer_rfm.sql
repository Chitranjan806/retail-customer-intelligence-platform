WITH eligible_purchases AS (

    SELECT *
    FROM {{ ref('fct_transactions') }}
    WHERE is_rfm_eligible

),

reference_date AS (

    SELECT
        DATEADD(day, 1, MAX(transaction_date)) AS analysis_date
    FROM eligible_purchases

),

customer_metrics AS (

    SELECT
        customer_key,
        customer_id,
        MIN(transaction_date) AS first_purchase_date,
        MAX(transaction_date) AS last_purchase_date,
        COUNT(DISTINCT invoice_id) AS frequency,
        SUM(rfm_purchase_value) AS monetary_value
    FROM eligible_purchases
    GROUP BY customer_key, customer_id

),

rfm_metrics AS (

    SELECT
        c.*,
        r.analysis_date,
        DATEDIFF(day, c.last_purchase_date, r.analysis_date)
            AS recency_days
    FROM customer_metrics c
    CROSS JOIN reference_date r

),

rfm_scores AS (

    SELECT
        *,
        CEIL(5 * CUME_DIST() OVER (
            ORDER BY recency_days DESC
        ))::INTEGER AS r_score,

        CEIL(5 * CUME_DIST() OVER (
            ORDER BY frequency ASC
        ))::INTEGER AS f_score,

        CEIL(5 * CUME_DIST() OVER (
            ORDER BY monetary_value ASC
        ))::INTEGER AS m_score

    FROM rfm_metrics

)

SELECT
    *,
    CONCAT(r_score, f_score, m_score) AS rfm_score,

    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4
            THEN 'Champions'
        WHEN r_score <= 2 AND f_score >= 4
            THEN 'At Risk'
        WHEN r_score >= 3 AND f_score >= 4
            THEN 'Loyal Customers'
        WHEN r_score >= 4 AND frequency = 1
            THEN 'Recent Single-order Customers'
        WHEN r_score <= 2
            THEN 'Needs Attention'
        ELSE 'Other Customers'
    END AS customer_segment

FROM rfm_scores