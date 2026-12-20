WITH daily_sales AS (

    SELECT
        date_key,
        transaction_date,
        country,

        COUNT(*) AS total_transaction_lines,

        COUNT(CASE WHEN is_sales_eligible THEN 1 END)
            AS sales_lines,

        COUNT(CASE WHEN is_return_eligible THEN 1 END)
            AS return_lines,

        COUNT(DISTINCT CASE
            WHEN is_sales_eligible THEN invoice_id
        END) AS total_orders,

        COUNT(DISTINCT CASE
            WHEN is_rfm_eligible THEN customer_id
        END) AS purchasing_customers,

        SUM(CASE WHEN is_sales_eligible 
            THEN quantity ELSE 0 END) AS units_sold,

        SUM(CASE WHEN is_return_eligible
            THEN ABS(quantity) ELSE 0 END) AS units_returned,

        SUM(gross_sales_value) AS gross_sales,
        SUM(return_value) AS return_value,
        SUM(net_sales_value) AS net_sales

    FROM {{ ref('fct_transactions') }}

    GROUP BY
        date_key,
        transaction_date,
        country

)

SELECT
    *,
    ROUND(gross_sales / NULLIF(total_orders, 0), 2)
        AS average_order_value,

    ROUND(100 * return_value / NULLIF(gross_sales, 0), 2)
        AS return_value_pct

FROM daily_sales