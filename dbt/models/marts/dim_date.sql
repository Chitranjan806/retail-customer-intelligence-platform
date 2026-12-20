WITH date_bounds AS (

    SELECT
        MIN(transaction_date) AS min_date,
        MAX(transaction_date) AS max_date
    FROM {{ ref('int_retail_transactions') }}

),

calendar AS (

    SELECT
        DATEADD(day, d.value::INTEGER, b.min_date)::DATE AS date_day
    FROM date_bounds b,
    LATERAL FLATTEN(
        INPUT => ARRAY_GENERATE_RANGE(
            0, DATEDIFF(day, b.min_date, b.max_date) + 1
        )
    ) d

)

SELECT
    TO_NUMBER(TO_CHAR(date_day, 'YYYYMMDD')) AS date_key,
    date_day,
    YEAR(date_day) AS year,
    QUARTER(date_day) AS quarter,
    MONTH(date_day) AS month,
    MONTHNAME(date_day) AS month_name,
    TO_CHAR(date_day, 'YYYY-MM') AS year_month,
    DAY(date_day) AS day_of_month,
    DAYNAME(date_day) AS day_name,
    DAYOFWEEKISO(date_day) AS day_of_week,
    WEEKISO(date_day) AS week_of_year,
    YEAROFWEEKISO(date_day) AS iso_week_year,
    DATE_TRUNC('MONTH', date_day) AS month_start_date,
    DAYOFWEEKISO(date_day) IN (6, 7) AS is_weekend

FROM calendar