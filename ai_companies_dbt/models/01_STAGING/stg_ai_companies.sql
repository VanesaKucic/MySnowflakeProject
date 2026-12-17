-- Staging model: AI_COMPANIES
-- Prepare company data from the RAW source.

SELECT
    TRIM(name) AS company_name,
    TRIM(organization) AS organization,
    TRIM(company_type) AS company_type,
    TRIM(product_domain) AS product_domain,
    TRY_TO_DATE(founding_date) AS founding_date,
    founding_source

FROM {{ source('raw', 'AI_COMPANIES') }}

/*
SELECT selects the columns we need.
TRIM() removes unnecessary spaces from the beginning and end of the text.
AS assigns a name to a column that we want to use.
TRY_TO_DATE() converts a date from text format into the DATE data type.
source() tells dbt to use our RAW table defined in sources.yml.
*/



-- ⚠️⚠️ 2 errors corrected: 
-- 1. name product_domains = product_domain
-- 2. founding_source_notes = founding_source

