-- Staging model: STAFF_REPORTS
-- Prepare employee data from the RAW source.

SELECT
    TRIM(id) AS staff_report_id,
    TRIM(company) AS company_name,
    TRY_TO_DATE(date) AS report_date,
    TRY_TO_NUMBER(TO_VARCHAR(staff_count)) AS staff_count,
    TRIM(type) AS staff_type,
    TRIM(division_name) AS division_name,
    TRIM(notes) AS notes

FROM {{ source('raw', 'STAFF_REPORTS') }}


-- SELECT: Selects the columns needed for analysis.
-- TRIM(): Removes unnecessary spaces from text.
-- AS: Renames columns for better readability.
-- TRY_TO_DATE(): Converts text into a DATE value.
-- TO_VARCHAR(): Converts a value into text.
-- TRY_TO_NUMBER(): Converts a value into a number.
-- source(): References the RAW table defined in sources.yml.



-- Completed successfully✅