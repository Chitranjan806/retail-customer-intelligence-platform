-- Product dimension
-- Grain: one row per distinct product ID

WITH transactions AS (

    SELECT *
    FROM {{ ref('int_retail_transactions') }}

),

description_frequency AS (

    SELECT
        product_id,
        product_description,
        COUNT(*) AS description_count

    FROM transactions
    WHERE product_description IS NOT NULL
      AND TRIM(product_description) <> ''

    GROUP BY
        product_id,
        product_description

),

ranked_descriptions AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY product_id
            ORDER BY
                description_count DESC,
                product_description ASC
        ) AS description_rank

    FROM description_frequency

),

product_attributes AS (

    SELECT
        product_id,
        product_category,

        MIN(transaction_date) AS first_transaction_date,
        MAX(transaction_date) AS last_transaction_date,

        COUNT(DISTINCT product_description)
            AS description_variants

    FROM transactions

    GROUP BY
        product_id,
        product_category

)

SELECT
    SHA2(p.product_id, 256) AS product_key,

    p.product_id,

    COALESCE(
        d.product_description,
        'Unknown Description'
    ) AS product_description,

    p.product_category,
    p.first_transaction_date,
    p.last_transaction_date,
    p.description_variants,

    p.description_variants > 1
        AS has_description_inconsistency

FROM product_attributes p

LEFT JOIN ranked_descriptions d
    ON p.product_id = d.product_id
    AND d.description_rank = 1