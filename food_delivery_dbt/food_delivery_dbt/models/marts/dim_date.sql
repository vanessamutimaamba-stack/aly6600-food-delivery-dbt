WITH date_spine AS (
    SELECT DISTINCT CAST(order_datetime AS DATE) AS full_date
    FROM {{ ref('stg_orders') }}
)

SELECT
    TO_NUMBER(TO_CHAR(full_date, 'YYYYMMDD'))       AS date_key,
    full_date,
    DAYOFWEEK(full_date)                            AS day_of_week,
    DAYNAME(full_date)                              AS day_name,
    MONTH(full_date)                                AS month_number,
    MONTHNAME(full_date)                            AS month_name,
    QUARTER(full_date)                              AS quarter,
    YEAR(full_date)                                 AS year,
    CASE WHEN DAYOFWEEK(full_date) IN (0, 6) THEN TRUE ELSE FALSE END AS is_weekend
FROM date_spine
