-- Dimension model: DIM_DATE
-- One row represents one calendar date.
-- Combines dates from funding, revenue, and staff reports.

WITH all_dates AS (

    SELECT close_date AS report_date
    FROM {{ ref('stg_funding_rounds') }}

    UNION

    SELECT revenue_date AS report_date
    FROM {{ ref('stg_revenue_reports') }}

    UNION

    SELECT report_date
    FROM {{ ref('stg_staff_reports') }}

)

SELECT
    report_date AS date_key,
    report_date AS full_date,
    YEAR(report_date) AS year,
    MONTH(report_date) AS month,
    QUARTER(report_date) AS quarter

FROM all_dates
WHERE report_date IS NOT NULL


-- WITH: Creates a temporary result used within the query.
-- UNION: Combines dates and removes duplicates.
-- ref(): References existing dbt staging models.
-- YEAR(): Extracts the year from a date.
-- MONTH(): Extracts the month from a date.
-- QUARTER(): Extracts the quarter from a date.
-- WHERE: Excludes missing dates.
-- date_key: Unique identifier for each date.


-- 👉 DIM_DATE answers the question: WHEN did something happen?
--> Now we can analyze investments, revenue, and employment by year, by month or quarter.

