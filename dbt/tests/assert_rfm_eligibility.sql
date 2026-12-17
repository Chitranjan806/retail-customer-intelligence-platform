SELECT *
FROM {{ ref('int_retail_transactions') }}
WHERE is_rfm_eligible IS DISTINCT FROM (
    is_sales_eligible
    AND customer_id IS NOT NULL
)
OR rfm_purchase_value IS DISTINCT FROM (
    CASE
        WHEN is_rfm_eligible
        THEN transaction_value
        ELSE 0
    END
)