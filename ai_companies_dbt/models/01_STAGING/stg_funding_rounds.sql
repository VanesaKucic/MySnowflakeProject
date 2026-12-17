-- Staging model: FUNDING_ROUNDS
-- Prepare funding data from the RAW source.

SELECT
    TRIM(id) AS funding_id,
    TRIM(company) AS company_name,
    TRY_TO_DATE(close_date) AS close_date,
    TRIM(status) AS funding_status,
    TRY_TO_DOUBLE(TO_VARCHAR(funding_equity)) AS funding_equity,
    TRY_TO_DOUBLE(TO_VARCHAR(funding_debt)) AS funding_debt

FROM {{ source('raw', 'FUNDING_ROUNDS') }}

/*
TRIM() removes unnecessary spaces.
AS funding_id gives the ID an understandable name.
AS company_name matches the company name with the first Staging model.
TRY_TO_DATE() converts a date to the appropriate type.
TRY_TO_DOUBLE() converts investment amounts into numbers.
source() reads data from the RAW table.
*/

-- Completed successfully✅