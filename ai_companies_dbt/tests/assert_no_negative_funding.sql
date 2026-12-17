SELECT *
FROM {{ ref('fct_funding') }}
WHERE funding_equity < 0
   OR funding_debt < 0