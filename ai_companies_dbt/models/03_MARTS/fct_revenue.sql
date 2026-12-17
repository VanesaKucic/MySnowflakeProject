-- Fact model: FCT_REVENUE
-- One row represents one revenue report.
-- Contains annualized revenue information.

SELECT
    revenue_report_id,
    company_name AS company_key,
    revenue_date AS date_key,
    annualized_revenue_usd,
    revenue_type,
    revenue_scope

FROM {{ ref('stg_revenue_reports') }}


-- revenue_report_id: Unique identifier of a revenue report.
-- company_key: Connects the fact table to DIM_COMPANY.
-- date_key: Connects the fact table to DIM_DATE.
-- annualized_revenue_usd: Reported annualized revenue in USD.
-- revenue_type: Type of revenue reporting.
-- revenue_scope: Scope of the reported revenue.
-- ref(): References the staging model.