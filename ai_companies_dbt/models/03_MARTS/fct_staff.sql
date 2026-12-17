-- Fact model: FCT_STAFF
-- One row represents one staff report.
-- Contains employee counts and reporting scope.

SELECT
    staff_report_id,
    company_name AS company_key,
    report_date AS date_key,
    staff_count,
    staff_type,
    division_name

FROM {{ ref('stg_staff_reports') }}


-- staff_report_id: Unique identifier of a staff report.
-- company_key: Connects the fact table to DIM_COMPANY.
-- date_key: Connects the fact table to DIM_DATE.
-- staff_count: Reported number of employees.
-- staff_type: Type of staff report.
-- division_name: Name of the reported division.
-- ref(): References the staging model.