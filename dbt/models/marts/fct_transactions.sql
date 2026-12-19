-- Fact table: retail transactions
-- Grain: one row per original source transaction line

WITH transactions AS (

    SELECT *
    FROM {{ ref('int_retail_transactions') }}

)

SELECT

    -- Primary key
    transaction_line_id,

    -- Dimension keys
    CASE
        WHEN customer_id IS NULL THEN 'UNKNOWN'
        ELSE SHA2(customer_id, 256)
    END AS customer_key,

    SHA2(product_id, 256) AS product_key,

    TO_NUMBER(
        TO_CHAR(transaction_date, 'YYYYMMDD')
    ) AS date_key,

    -- Business identifiers
    invoice_id,
    customer_id,
    product_id,
    country,

    -- Transaction dates
    transaction_timestamp,
    transaction_date,

    -- Transaction measures
    quantity,
    unit_price,
    transaction_value,

    -- Business classifications
    product_category,
    transaction_category,

    -- Financial measures
    gross_sales_value,
    return_value,
    net_sales_value,
    rfm_purchase_value,

    -- Business eligibility flags
    is_sales_eligible,
    is_return_eligible,
    is_rfm_eligible,

    -- Data quality indicators
    is_duplicate_candidate,
    is_duplicate_group_member,
    duplicate_rank,
    duplicate_group_size,
    is_missing_customer,
    is_missing_description,
    is_cancellation,
    is_cancellation_quantity_anomaly,
    is_potential_inventory_adjustment,
    is_zero_price,
    is_negative_price,
    is_negative_quantity,

    -- Source lineage
    source_file,
    source_sheet,
    source_row_number,
    source_file_hash,
    batch_id,
    ingested_at

FROM transactions