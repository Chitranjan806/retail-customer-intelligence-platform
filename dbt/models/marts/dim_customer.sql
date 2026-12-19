-- Customer dimension
-- Grain: one row per identified customer
-- Includes an unknown customer dimension member

WITH transactions AS (

    SELECT *
    FROM {{ ref('int_retail_transactions') }}

),

customer_attributes AS (

    SELECT
        SHA2(customer_id, 256) AS customer_key,

        customer_id,

        MIN(
            CASE WHEN is_rfm_eligible
            THEN transaction_date END
        ) AS first_purchase_date,

        MAX(
            CASE WHEN is_rfm_eligible
            THEN transaction_date END
        ) AS last_purchase_date

    FROM transactions
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id

),

customer_dimension AS (

    SELECT
        customer_key,
        customer_id,
        first_purchase_date,
        last_purchase_date,

        DATEDIFF(
            'day',
            first_purchase_date,
            last_purchase_date
        ) AS customer_tenure_days,

        first_purchase_date IS NOT NULL AS has_purchased,

        FALSE AS is_unknown_customer

    FROM customer_attributes

)

SELECT *
FROM customer_dimension

UNION ALL

SELECT
    'UNKNOWN' AS customer_key,
    NULL AS customer_id,
    NULL::DATE AS first_purchase_date,
    NULL::DATE AS last_purchase_date,
    NULL::NUMBER AS customer_tenure_days,
    FALSE AS has_purchased,
    TRUE AS is_unknown_customer