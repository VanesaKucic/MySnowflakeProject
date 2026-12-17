-- Dimension model: DIM_COMPANY
-- One row represents one AI company.
-- Contains descriptive company information.

SELECT
    company_name AS company_key,
    company_name,
    organization,
    company_type,
    product_domain,
    founding_date,
    founding_source

FROM {{ ref('stg_ai_companies') }}


-- SELECT: Selects the columns for the company dimension.
-- AS: Assigns a name to a column.
-- company_key: Identifies each company.
-- ref(): References another dbt model.
-- One row represents one company.

--> 👉 DIM = Dimension - WHOM or WHAT are we analysing? --> AI companies