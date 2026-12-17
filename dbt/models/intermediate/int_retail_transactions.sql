-- Intermediate retail transaction model
-- Business-level duplicate identification

WITH staging AS (

    SELECT *
    FROM {{ ref('stg_retail_transactions') }}

),

duplicate_analysis AS (

    SELECT
        *,

        COUNT(*) OVER (
            PARTITION BY
                invoice_id,
                product_id,
                product_description,
                quantity,
                transaction_timestamp,
                unit_price,
                customer_id,
                country
        ) AS duplicate_group_size,

        ROW_NUMBER() OVER (
            PARTITION BY
                invoice_id,
                product_id,
                product_description,
                quantity,
                transaction_timestamp,
                unit_price,
                customer_id,
                country
            ORDER BY
                source_sheet,
                source_row_number,
                source_file_hash
        ) AS duplicate_rank

    FROM staging

),

enriched AS (

    SELECT
        *,
        duplicate_group_size > 1 AS is_duplicate_group_member,
        duplicate_rank > 1 AS is_duplicate_candidate

    FROM duplicate_analysis

)

,

stock_code_mapping AS (

    SELECT
        stock_code,
        product_category
    FROM {{ ref('stock_code_mapping') }}

),

product_classification AS (

    SELECT
        e.*,

        CASE
            WHEN m.product_category IS NOT NULL
                THEN m.product_category

            WHEN STARTSWITH(
                UPPER(TRIM(e.product_id)), 'GIFT_'
            )
                THEN 'gift_voucher'

            WHEN STARTSWITH(
                UPPER(TRIM(e.product_id)), 'DCGS'
            )
                THEN 'potential_merchandise'

            WHEN REGEXP_LIKE(
                TRIM(e.product_id), '^[0-9].*'
            )
                THEN 'merchandise'

            ELSE 'unclassified'

        END AS product_category

    FROM enriched e

    LEFT JOIN stock_code_mapping m
        ON UPPER(TRIM(e.product_id)) = m.stock_code

),

transaction_classification AS (

    SELECT
        *,

        CASE
            WHEN product_category = 'test_transaction'
                THEN 'test_transaction'

            WHEN is_negative_price
                THEN 'negative_price_adjustment'

            WHEN is_cancellation_quantity_anomaly
                THEN 'cancellation_anomaly'

            WHEN is_cancellation
                THEN 'cancellation'

            WHEN is_potential_inventory_adjustment
                THEN 'potential_inventory_adjustment'

            WHEN is_zero_price
                THEN 'zero_price_transaction'

            WHEN quantity > 0 AND unit_price > 0
                THEN 'positive_transaction'

            ELSE 'unclassified'

        END AS transaction_category

    FROM product_classification

)

,

business_eligibility AS (

    SELECT
        *,

        -- Eligible merchandise purchases
        (
            product_category = 'merchandise'
            AND transaction_category = 'positive_transaction'
        ) AS is_sales_eligible,

        -- Eligible merchandise cancellation adjustments
        (
            product_category = 'merchandise'
            AND transaction_category = 'cancellation'
            AND quantity < 0
            AND unit_price > 0
        ) AS is_return_eligible,

        -- Eligible purchases for customer segmentation
        (
            product_category = 'merchandise'
            AND transaction_category = 'positive_transaction'
            AND customer_id IS NOT NULL
        ) AS is_rfm_eligible

    FROM transaction_classification

),

financial_metrics AS (

    SELECT
        *,

        CASE
            WHEN is_sales_eligible
            THEN transaction_value
            ELSE 0
        END AS gross_sales_value,

        CASE
            WHEN is_return_eligible
            THEN ABS(transaction_value)
            ELSE 0
        END AS return_value,

        CASE
            WHEN is_sales_eligible OR is_return_eligible
            THEN transaction_value
            ELSE 0
        END AS net_sales_value,

        CASE
            WHEN is_rfm_eligible
            THEN transaction_value
            ELSE 0
        END AS rfm_purchase_value

    FROM business_eligibility

)

SELECT *
FROM financial_metrics