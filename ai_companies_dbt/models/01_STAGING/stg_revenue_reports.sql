-- Staging model: REVENUE_REPORTS
-- Prepare revenue data from the RAW source.

SELECT
    TRIM(id) AS revenue_report_id,
    TRIM(company) AS company_name,
    TRY_TO_DATE(date) AS revenue_date,
    TRY_TO_DOUBLE(TO_VARCHAR(annualized_revenue_usd)) AS annualized_revenue_usd,
    TRIM(annualized_revenue_type) AS revenue_type,
    TRIM(scope) AS revenue_scope,
    TRIM(notes) AS notes

FROM {{ source('raw', 'REVENUE_REPORTS') }}


-- SELECT: Selects the columns needed for analysis.
-- TRIM(): Removes unnecessary spaces from text.
-- AS: Assigns a clear name to a column.
-- TRY_TO_DATE(): Converts text into a DATE value.
-- TO_VARCHAR(): Converts a value into text.
-- TRY_TO_DOUBLE(): Converts a value into a number.
-- source(): References the RAW table defined in sources.yml.



-- Completed successfully✅