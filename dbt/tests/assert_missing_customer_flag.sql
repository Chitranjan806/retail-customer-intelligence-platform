SELECT *
FROM {{ ref('stg_retail_transactions') }}
WHERE is_missing_customer
    IS DISTINCT FROM (customer_id IS NULL)