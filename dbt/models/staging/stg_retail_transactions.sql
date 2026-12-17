-- Staging model for retail transactions
-- Preserves source records and introduces analytical attributes

WITH source_data AS (

    SELECT *
    FROM {{ source('retail_raw', 'retail_transactions') }}

),

standardised AS (

    SELECT
        SHA2(
            CONCAT(
                source_file_hash, '|',
                source_sheet, '|',
                source_row_number::VARCHAR
            ),
            256
        ) AS transaction_line_id,

        invoice AS invoice_id,
        stock_code AS product_id,
        description AS product_description,
        quantity,
        invoice_date AS transaction_timestamp,
        CAST(invoice_date AS DATE) AS transaction_date,
        unit_price,
        customer_id,
        country,

        source_file,
        source_sheet,
        source_row_number,
        source_file_hash,
        batch_id,
        ingested_at

    FROM source_data

),

enriched AS (

    SELECT
        *,

        -- Signed transaction value
        quantity * unit_price AS transaction_value,

        -- Data quality flags
        customer_id IS NULL AS is_missing_customer,
        product_description IS NULL AS is_missing_description,

        -- Business classification flags
        UPPER(invoice_id) LIKE 'C%' AS is_cancellation,
        quantity < 0 AS is_negative_quantity,
        unit_price = 0 AS is_zero_price,
        unit_price < 0 AS is_negative_price,

        (
            quantity < 0
            AND UPPER(invoice_id) NOT LIKE 'C%'
        ) AS is_potential_inventory_adjustment,

        (
            UPPER(invoice_id) LIKE 'C%'
            AND quantity > 0
        ) AS is_cancellation_quantity_anomaly

    FROM standardised

)

SELECT *
FROM enriched