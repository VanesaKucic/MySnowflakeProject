-- Fact model: FCT_FUNDING
-- One row represents one funding round.
-- Contains funding amounts and funding status.

SELECT
    funding_id,
    company_name AS company_key,
    close_date AS date_key,
    funding_status,
    funding_equity,
    funding_debt

FROM {{ ref('stg_funding_rounds') }}



-- funding_id: Unique identifier of a funding round.
-- company_key: Connects the fact table to DIM_COMPANY.
-- date_key: Connects the fact table to DIM_DATE.
-- funding_status: Shows the status of the funding round.
-- funding_equity: Amount of equity financing.
-- funding_debt: Amount of debt financing.
-- ref(): References the staging model.