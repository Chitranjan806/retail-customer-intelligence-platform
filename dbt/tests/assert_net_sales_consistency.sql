SELECT *
FROM {{ ref('int_retail_transactions') }}
WHERE net_sales_value IS DISTINCT FROM
    (gross_sales_value - return_value)