------------------------------------- EXPLORATORY DATA ANALYSIS ----------------------------------------
--------------------------------------------------------------------------------------------------------
--* I changed the title organization and a few comment wordings, so that the checks are grouped according to purpose, without changing the SQL logic.



------------------------------------------- DATA OVERVIEW -----------------------------------------------
SELECT 'AI_COMPANIES' AS TABLE_NAME, COUNT(*) AS ROW_COUNT -- COUNT(*) counts the rows in a table.
FROM AI_COMPANIES_PROJECT.RAW.AI_COMPANIES

UNION ALL -- combines the results of four queries into a single view.

SELECT 'FUNDING_ROUNDS', COUNT(*)
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS

UNION ALL

SELECT 'REVENUE_REPORTS', COUNT(*)
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS

UNION ALL

SELECT 'STAFF_REPORTS', COUNT(*)
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS;
-------------------------------------------------------------------------------------------------------------------


-- ============================================================
-- SECTION 1: MISSING VALUES
-- ============================================================


-- ✅ EDA 1: Check missing values / Auf fehlende Werte prüfen  ----------------------------------------------------
SELECT
    COUNT(*) AS total_rows,
    COUNT_IF(name IS NULL OR TRIM(name) = '') AS missing_name,  -- COUNT_IF() counts rows that meet a specific condition.
    COUNT_IF(organization IS NULL OR TRIM(organization) = '') AS missing_organization, -- IS NULL checks whether a value is missing.
    COUNT_IF(company_type IS NULL OR TRIM(company_type) = '') AS missing_company_type, -- TRIM() removes spaces from the beginning and end of text.
    COUNT_IF(founding_date IS NULL OR TRIM(founding_date) = '') AS missing_founding_date -- = '' checks whether a value is an empty string.
FROM AI_COMPANIES_PROJECT.RAW.AI_COMPANIES;


-- ✅ EDA 2: Companies without founding date / Unternehmen ohne Gründungsdatum  ------------------------------------------------
SELECT   
    name,
    founding_date
FROM AI_COMPANIES_PROJECT.RAW.AI_COMPANIES
WHERE founding_date IS NULL
   OR TRIM(founding_date) = '';

-- SELECT selects the columns we want to see.
-- FROM specifies the table.
-- WHERE displays only companies that are missing a founding date.





-- ============================================================
-- SECTION 2: DUPLICATE RECORDS AND UNIQUE KEYS
-- ============================================================

-- ✅ EDA 3: Duplicates check / Überprüfung auf Duplikate --------------------------------------------

SELECT
    name,
    COUNT(*) AS number_of_repetitions
FROM AI_COMPANIES_PROJECT.RAW.AI_COMPANIES
GROUP BY name
HAVING COUNT(*) > 1;

-- COUNT(*) counts how many times each company appears.
-- GROUP BY name groups rows by company name.
-- HAVING COUNT(*) > 1 shows only companies that appear more than once.





-- ============================================================
-- SECTION 3: REFERENTIAL INTEGRITY
-- ============================================================

-- ✅ EDA 4: Check missing company references / Checking table connections - FUNDING_ROUNDS --------------------------------------------------
------->  Check referential integrity for the 1:N relationship (AI_COMPANIES with other 3 tables)

SELECT
    f.company,
    COUNT(*) AS number_of_records
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS f
LEFT JOIN AI_COMPANIES_PROJECT.RAW.AI_COMPANIES c -- LEFT JOIN connects investments with companies.
    ON f.company = c.name -- ON determines through which columns we connect the tables.
WHERE c.name IS NULL -- WHERE c.name IS NULL finds investments for which no matching company was found.
GROUP BY f.company; -- GROUP BY groups such records by company name.
-- no results = OK

--> Query produced no results - means that all 60 records from FUNDING_ROUNDS have a corresponding company in the AI_COMPANIES table.
--> No invalid references found and connecting via company = name works.




-- ✅ EDA 5: Check missing company references in REVENUE REPORTS ----------------------------------------------------------------------

--> Are there any company income statements among the 75 that do not exist in the main table.
SELECT
    r.company,
    COUNT(*) AS number_of_records
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS r
LEFT JOIN AI_COMPANIES_PROJECT.RAW.AI_COMPANIES c
    ON r.company = c.name
WHERE c.name IS NULL
GROUP BY r.company;
-- no results = OK



-- ✅ EDA 6: Check missing company references in STAFF REPORTS ----------------------------------------------------------------------

SELECT
    s.company,       -- s = STAFF_REPORTS table.
    COUNT(*) AS number_of_records
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS s
LEFT JOIN AI_COMPANIES_PROJECT.RAW.AI_COMPANIES c     -- LEFT JOIN tries to connect each report with a company.
    ON s.company = c.name     -- c = AI_COMPANIES table.
WHERE c.name IS NULL
GROUP BY s.company; -- WHERE c.name IS NULL finds reports that do not have a matching company.
--> Result: OK





-- ✅ EDA 7: Check duplicate IDs in FUNDING ROUNDS   ----------------------------------------------------------------------
SELECT
    id,
    COUNT(*) AS number_of_repetitions -- COUNT(*) counts how many times each ID appears.
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS
GROUP BY id  -- GROUP BY id groups records by ID.
HAVING COUNT(*) > 1; -- HAVING COUNT(*) > 1 displays only the duplicate IDs.
--> Result: No duplicates found.



-- ✅ EDA 8: Check duplicate IDs in REVENUE REPORTS  ----------------------------------------------------------------------
SELECT
    id,
    COUNT(*) AS number_of_repetitions
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS
GROUP BY id
HAVING COUNT(*) > 1;
--> Result: No duplicates found.



-- ✅ EDA 9: Check duplicate IDs in STAFF REPORTS  ----------------------------------------------------------------------
SELECT
    id,
    COUNT(*) AS number_of_repetitions
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS
GROUP BY id
HAVING COUNT(*) > 1;
--> Result: No duplicates found.



-- -- ✅ EDA 10: Check missing primary key values  ----------------------------------------------------------------------

-->  Check missing IDs in fact source tables (funding, revenue, and staff tables): Our three RAW tables are the source data from which we will later develop FACT tables. FACT = fact; in data modeling, it refers to a table containing measurable business data.

-- FUNDING_ROUNDS → investment amounts.
-- REVENUE_REPORTS → company revenues.
-- STAFF_REPORTS → number of employees.
------>These tables will later be the basis for our Fact Tables in Star Schema.
------------->Against them we have: DIMENSION - which describes who, what or when we analyze. Example: DIM_COMPANY contains names and types of AI companies.

SELECT
    'FUNDING_ROUNDS' AS table_name,
    COUNT(*) AS total_rows,
    COUNT_IF(id IS NULL OR TRIM(id) = '') AS missing_ids
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS

UNION ALL

SELECT
    'REVENUE_REPORTS',
    COUNT(*),
    COUNT_IF(id IS NULL OR TRIM(id) = '')
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS

UNION ALL

SELECT
    'STAFF_REPORTS',
    COUNT(*),
    COUNT_IF(id IS NULL OR TRIM(id) = '')
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS;
--> results: all 3 tables = 0 missing IDs 




-- ✅ EDA 11: Check missing values in FUNDING_ROUNDS ----------------------------------------------------------------------

SELECT
    COUNT(*) AS total_rows,
    COUNT_IF(company IS NULL OR TRIM(company) = '') AS missing_company,
    COUNT_IF(status IS NULL OR TRIM(status) = '') AS missing_status,
    COUNT_IF(close_date IS NULL OR TRIM(close_date) = '') AS missing_close_date,
    COUNT_IF(funding_equity IS NULL OR TRIM(funding_equity) = '') AS missing_funding_equity,
    COUNT_IF(funding_debt IS NULL OR TRIM(funding_debt) = '') AS missing_funding_debt
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS;

--What are we checking?
-- total_rows – total number of records (we expect 60). - results: 60
-- missing_company – is the company name missing?  - results: 0
-- missing_status – is the status of the investment missing? - results: 0
-- missing_close_date – is the closing date of the investment missing? - results: 3
-- missing_funding_equity – is the amount of equity financing missing? - results: 4
-- missing_funding_debt – is the amount of debt financing missing? - results: 57
-- = OK


-- ✅Company and Status: All records have values.
-- ⚠️ Close date: Three investment rounds do not have a closing date.
-- ⚠️ Funding equity: Four records do not have the amount of equity financing.
-- ⚠️ Funding debt: 57 out of 60 records (95%) do not have the amount of debt financing. It is possible that most investments simply did not involve debt financing. We will distinguish this from real data quality issues.




-- ✅ EDA 12: Check missing values in REVENUE_REPORTS ----------------------------------------------------------------------

SELECT
    COUNT(*) AS total_rows,
    COUNT_IF(company IS NULL OR TRIM(company) = '') AS missing_company,
    COUNT_IF(date IS NULL OR TRIM(date) = '') AS missing_date,
    COUNT_IF(annualized_revenue_usd IS NULL OR TRIM(annualized_revenue_usd) = '') AS missing_annualized_revenue,
    COUNT_IF(annualized_revenue_type IS NULL OR TRIM(annualized_revenue_type) = '') AS missing_revenue_type,
    COUNT_IF(scope IS NULL OR TRIM(scope) = '') AS missing_scope
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS;


-- What are we checking?
-- total_rows – total number of records (we expect 75). - results: 75
-- missing_company – is the company name missing? - results: 0
-- missing_date – is the revenue report date missing? - results: 2
-- missing_annualized_revenue – is the annualized revenue amount missing? - results: 12
-- missing_revenue_type – is the type of revenue missing? - results: 9
-- missing_scope – is the scope of the revenue report missing? - results: 0
-- = OK (with missing values documented)

-- ✅ Company and Scope: All 75 records have values.
-- ⚠️ Date: 2 out of 75 records (2.7%) have no report date.
-- ⚠️ Annualized revenue: 12 out of 75 records (16%) have no annualized revenue amount.
-- ⚠️ Revenue type: 9 out of 75 records (12%) have no revenue type.

-- Missing values do not automatically indicate data errors.
-- Some reports may not provide annualized revenue or specify a revenue type.
-- These records will be kept in the RAW layer.
-- Missing values will be considered during data transformation and analysis.




-- ✅ EDA 13: Check missing values in STAFF_REPORTS  ----------------------------------------------------------------------

SELECT
    COUNT(*) AS total_rows,
    COUNT_IF(company IS NULL OR TRIM(company) = '') AS missing_company,
    COUNT_IF(date IS NULL OR TRIM(date) = '') AS missing_date,
    COUNT_IF(staff_count IS NULL OR TRIM(staff_count) = '') AS missing_staff_count,
    COUNT_IF(type IS NULL OR TRIM(type) = '') AS missing_type,
    COUNT_IF(division_name IS NULL OR TRIM(division_name) = '') AS missing_division_name
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS;


-- What are we checking?
-- total_rows – total number of records (we expect 51). - results: 51
-- missing_company – is the company name missing? - results: 0
-- missing_date – is the staff report date missing? - results: 0
-- missing_staff_count – is the number of employees missing? - results: 1
-- missing_type – is the staff report type missing? - results: 1
-- missing_division_name – is the division name missing? - results: 35
-- = OK (with missing values documented)

-- ✅ Company and Date: All 51 records have values.
-- ⚠️ Staff count: 1 out of 51 records (2%) has no employee count.
-- ⚠️ Type: 1 out of 51 records (2%) has no staff report type.
-- ⚠️ Division name: 35 out of 51 records (68.6%) have no division name.

-- Missing values do not automatically indicate data errors.
-- A missing division name may indicate that the report refers to the entire company rather than a specific division.
-- This assumption needs to be verified before analysis.
-- Records with missing employee counts cannot be used directly to calculate changes in employee numbers.
-- All original records will be preserved in the RAW layer.
-- Missing values will be considered during dbt transformations.





-- ✅ EDA 14: Check date ranges in all tables ----------------------------------------------------------------------
 
SELECT
    'AI_COMPANIES' AS table_name,
    MIN(TRY_TO_DATE(founding_date)) AS earliest_date,  -- tries to convert (VARCHAR) to (DATE).
    MAX(TRY_TO_DATE(founding_date)) AS latest_date
FROM AI_COMPANIES_PROJECT.RAW.AI_COMPANIES

UNION ALL  -- connects all results from all 4 tables

SELECT
    'FUNDING_ROUNDS',
    MIN(TRY_TO_DATE(close_date)),
    MAX(TRY_TO_DATE(close_date))
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS

UNION ALL

SELECT
    'REVENUE_REPORTS',
    MIN(TRY_TO_DATE(date)), 
    MAX(TRY_TO_DATE(date))
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS

UNION ALL

SELECT
    'STAFF_REPORTS',
    MIN(TRY_TO_DATE(date)), 
    MAX(TRY_TO_DATE(date))
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS;


-- What are we checking?
-- table_name – name of the source table.
-- earliest_date – the earliest available date.
-- latest_date – the latest available date.

-- AI_COMPANIES: Founding dates of companies.
-- earliest_date: 1998-09-04
-- latest_date: 2023-07-17

-- FUNDING_ROUNDS: Closing dates of funding rounds.
-- earliest_date: 2019-03-11
-- latest_date: 2026-11-19

-- REVENUE_REPORTS: Dates of revenue reports.
-- earliest_date: 2022-07-01
-- latest_date: 2026-11-30

-- STAFF_REPORTS: Dates of employee reports.
-- earliest_date: 2013-12-31
-- latest_date: 2026-09-30

-- = OK (date ranges identified)

-- ✅ AI_COMPANIES: Founding dates range from 1998 to 2023.
-- ✅ FUNDING_ROUNDS: Funding records cover the period from 2019 to 2026.
-- ✅ REVENUE_REPORTS: Revenue records cover the period from 2022 to 2026.
-- ✅ STAFF_REPORTS: Employee records cover the period from 2013 to 2026.

-- ⚠️ The tables cover different time periods. - This must be considered when comparing funding, revenue, and employment.
-- ⚠️ TRY_TO_DATE returns NULL for invalid date values. - Therefore, this check does not confirm that all dates are valid.
-- The original date values will remain unchanged in the RAW layer.
-- Date conversions will be handled during dbt transformations.




-- ✅ EDA 15: Check negative and invalid numeric values ----------------------------------------------------------------------

SELECT
    'FUNDING_ROUNDS' AS table_name,
    'funding_equity' AS column_name,
    COUNT_IF(TRY_TO_DOUBLE(TO_VARCHAR(funding_equity)) < 0) AS negative_values,
    COUNT_IF(
        funding_equity IS NOT NULL
        AND TRIM(TO_VARCHAR(funding_equity)) <> ''
        AND TRY_TO_DOUBLE(TO_VARCHAR(funding_equity)) IS NULL
    ) AS invalid_numeric_values
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS

UNION ALL

SELECT
    'FUNDING_ROUNDS',
    'funding_debt',
    COUNT_IF(TRY_TO_DOUBLE(TO_VARCHAR(funding_debt)) < 0),
    COUNT_IF(
        funding_debt IS NOT NULL
        AND TRIM(TO_VARCHAR(funding_debt)) <> ''
        AND TRY_TO_DOUBLE(TO_VARCHAR(funding_debt)) IS NULL
    )
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS

UNION ALL

SELECT
    'REVENUE_REPORTS',
    'annualized_revenue_usd',
    COUNT_IF(TRY_TO_DOUBLE(TO_VARCHAR(annualized_revenue_usd)) < 0),
    COUNT_IF(
        annualized_revenue_usd IS NOT NULL
        AND TRIM(TO_VARCHAR(annualized_revenue_usd)) <> ''
        AND TRY_TO_DOUBLE(TO_VARCHAR(annualized_revenue_usd)) IS NULL
    )
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS

UNION ALL

SELECT
    'STAFF_REPORTS',
    'staff_count',
    COUNT_IF(TRY_TO_DOUBLE(TO_VARCHAR(staff_count)) < 0),
    COUNT_IF(
        staff_count IS NOT NULL
        AND TRIM(TO_VARCHAR(staff_count)) <> ''
        AND TRY_TO_DOUBLE(TO_VARCHAR(staff_count)) IS NULL
    )
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS;


-- What are we checking?
-- table_name – name of the source table.
-- column_name – name of the numeric column being checked.
-- negative_values – number of values below zero.    --> results 0 in all tables
-- invalid_numeric_values – number of non-empty values that cannot be converted into numbers. --> results 0 in all tables

-- = OK (no negative or invalid numeric values found)

-- ✅ Funding equity: No negative or invalid numeric values found.
-- ✅ Funding debt: No negative or invalid numeric values found.
-- ✅ Annualized revenue: No negative or invalid numeric values found.
-- ✅ Staff count: No negative or invalid numeric values found.

-- All non-empty values in the four checked columns can be converted into numeric values.

-- ⚠️ This check does not identify unusually high positive values.
-- ⚠️ Missing values were documented in previous EDA checks.
-- ⚠️ Zero values may still require business validation.

-- The original values will remain unchanged in the RAW layer.
-- Numeric conversions will be handled during dbt transformations.






-- ✅ EDA 16: Check fully duplicated records  ----------------------------------------------------------------------

SELECT
    'AI_COMPANIES' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT HASH(*)) AS distinct_rows,
    COUNT(*) - COUNT(DISTINCT HASH(*)) AS duplicate_rows
FROM AI_COMPANIES_PROJECT.RAW.AI_COMPANIES

UNION ALL

SELECT
    'FUNDING_ROUNDS',
    COUNT(*),
    COUNT(DISTINCT HASH(*)),
    COUNT(*) - COUNT(DISTINCT HASH(*))
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS

UNION ALL

SELECT
    'REVENUE_REPORTS',
    COUNT(*),
    COUNT(DISTINCT HASH(*)),
    COUNT(*) - COUNT(DISTINCT HASH(*))
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS

UNION ALL

SELECT
    'STAFF_REPORTS',
    COUNT(*),
    COUNT(DISTINCT HASH(*)), -- The HASH(*) function generates a hash value based on all columns.
    COUNT(*) - COUNT(DISTINCT HASH(*))  -- COUNT(DISTINCT HASH(*)) estimates the number of unique rows.
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS;


-- What are we checking?
-- table_name – name of the source table.
-- total_rows – total number of records.
-- distinct_rows – estimated number of unique rows.
-- duplicate_rows – number of potentially duplicated rows.

-- AI_COMPANIES:
-- total_rows: 11
-- distinct_rows: 11
-- duplicate_rows: 0

-- FUNDING_ROUNDS:
-- total_rows: 60
-- distinct_rows: 60
-- duplicate_rows: 0

-- REVENUE_REPORTS:
-- total_rows: 75
-- distinct_rows: 75
-- duplicate_rows: 0

-- STAFF_REPORTS:
-- total_rows: 51
-- distinct_rows: 51
-- duplicate_rows: 0

-- = OK (no fully duplicated records detected)

-- ✅ AI_COMPANIES: No duplicate rows detected.
-- ✅ FUNDING_ROUNDS: No duplicate rows detected.
-- ✅ REVENUE_REPORTS: No duplicate rows detected.
-- ✅ STAFF_REPORTS: No duplicate rows detected.

-- All 197 records were checked across the four RAW tables.
-- ⚠️ Hash collisions are theoretically possible. Therefore, this check does not provide absolute proof that all rows are unique.
-- No duplicate removal is required


-- ✅ EDA 17: Check invalid date values  ------------------------------------------------------------------

SELECT
    'AI_COMPANIES' AS table_name,
    COUNT_IF(
        founding_date IS NOT NULL
        AND TRIM(TO_VARCHAR(founding_date)) <> ''
        AND TRY_TO_DATE(TO_VARCHAR(founding_date)) IS NULL
    ) AS invalid_dates
FROM AI_COMPANIES_PROJECT.RAW.AI_COMPANIES

UNION ALL

SELECT
    'FUNDING_ROUNDS',
    COUNT_IF(
        close_date IS NOT NULL
        AND TRIM(TO_VARCHAR(close_date)) <> ''
        AND TRY_TO_DATE(TO_VARCHAR(close_date)) IS NULL
    )
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS

UNION ALL

SELECT
    'REVENUE_REPORTS',
    COUNT_IF(
        date IS NOT NULL
        AND TRIM(TO_VARCHAR(date)) <> ''
        AND TRY_TO_DATE(TO_VARCHAR(date)) IS NULL
    )
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS

UNION ALL

SELECT
    'STAFF_REPORTS',
    COUNT_IF(
        date IS NOT NULL
        AND TRIM(TO_VARCHAR(date)) <> ''
        AND TRY_TO_DATE(TO_VARCHAR(date)) IS NULL
    )
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS;


-- What are we checking?
-- table_name – name of the source table.
-- invalid_dates – number of non-empty values that cannot be converted into dates.
-- all results: 0 = OK (no invalid date values found) in all 4 tables

-- All non-empty values in the four checked date columns can be converted into valid DATE values.

-- ⚠️ Missing dates were already documented in previous EDA checks.
-- ⚠️ This check does not identify logically unrealistic dates, such as future dates or incorrect reporting periods.

-- The original date values will remain unchanged in the RAW layer.
-- Date conversions will be handled during dbt transformations.




-- ✅ EDA 18: Check spelling and category consistency ---------------------------------------------------

SELECT
    'AI_COMPANIES' AS table_name,
    'company_type' AS column_name,
    company_type AS category_value,
    COUNT(*) AS number_of_records
FROM AI_COMPANIES_PROJECT.RAW.AI_COMPANIES
GROUP BY company_type

UNION ALL

SELECT
    'FUNDING_ROUNDS',
    'status',
    status,
    COUNT(*)
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS
GROUP BY status

UNION ALL

SELECT
    'REVENUE_REPORTS',
    'annualized_revenue_type',
    annualized_revenue_type,
    COUNT(*)
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS
GROUP BY annualized_revenue_type

UNION ALL

SELECT
    'STAFF_REPORTS',
    'type',
    type,
    COUNT(*)
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS
GROUP BY type

ORDER BY table_name, category_value;


-- What are we checking?
-- table_name – name of the source table.
-- column_name – name of the categorical column.
-- category_value – existing category or status.
-- number_of_records – number of records in each category.

-- AI_COMPANIES: company_type
-- Foundation: 11

-- FUNDING_ROUNDS: status
-- Closed: 57
-- Cancelled: 1
-- Late discussions: 2

-- REVENUE_REPORTS: annualized_revenue_type
-- Annual recurring revenue (ARR): 15
-- Annualized run rate: 41
-- Period interpolation: 10
-- NULL: 9

-- STAFF_REPORTS: type
-- Full company: 34
-- Full AI division: 4
-- Division/role: 11
-- Contractors: 1
-- NULL: 1

-- = OK (categories identified and missing values documented)

-- ✅ No obvious spelling inconsistencies were found among the displayed category values.

-- ⚠️ FUNDING_ROUNDS:
-- Only 57 funding rounds have the status "Closed".
-- Cancelled and Late discussions must be treated separately when calculating completed investments.

-- ⚠️ REVENUE_REPORTS:
-- 9 records have no revenue type.
-- ARR, annualized run rate, and period interpolation represent different revenue reporting methods.
-- Their comparability must be considered during analysis.

-- ⚠️ STAFF_REPORTS:
-- 1 record has no staff report type.
-- Full company, Full AI division, Division/role, and Contractors represent different reporting scopes.
-- These categories must not be mixed when comparing employee counts across companies.

-- Missing category values will remain unchanged in RAW.
-- Category handling will be defined during dbt transformations.





-- ✅ EDA 19: Check outliers in numeric values  -----------------------------------------------------------------

SELECT
    'FUNDING_ROUNDS' AS table_name,
    'funding_equity' AS column_name,
    MIN(TRY_TO_DOUBLE(TO_VARCHAR(funding_equity))) AS min_value,
    MAX(TRY_TO_DOUBLE(TO_VARCHAR(funding_equity))) AS max_value,
    ROUND(AVG(TRY_TO_DOUBLE(TO_VARCHAR(funding_equity))), 2) AS avg_value
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_ROUNDS

UNION ALL

SELECT
    'REVENUE_REPORTS',
    'annualized_revenue_usd',
    MIN(TRY_TO_DOUBLE(TO_VARCHAR(annualized_revenue_usd))),
    MAX(TRY_TO_DOUBLE(TO_VARCHAR(annualized_revenue_usd))),
    ROUND(AVG(TRY_TO_DOUBLE(TO_VARCHAR(annualized_revenue_usd))), 2)
FROM AI_COMPANIES_PROJECT.RAW.REVENUE_REPORTS

UNION ALL

SELECT
    'STAFF_REPORTS',
    'staff_count',
    MIN(TRY_TO_DOUBLE(TO_VARCHAR(staff_count))),
    MAX(TRY_TO_DOUBLE(TO_VARCHAR(staff_count))),
    ROUND(AVG(TRY_TO_DOUBLE(TO_VARCHAR(staff_count))), 2)
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS;


-- What are we checking?
-- table_name – name of the source table.
-- column_name – name of the numeric column.
-- min_value – the smallest recorded value.
-- max_value – the largest recorded value.
-- avg_value – the average of all available numeric values.

-- FUNDING_ROUNDS: funding_equity (USD)
-- min_value: 0
-- max_value: 110000000000 (110 billion USD)
-- avg_value: 11101847542.54 (11.10 billion USD)

-- REVENUE_REPORTS: annualized_revenue_usd (USD)
-- min_value: 8600000 (8.6 million USD)
-- max_value: 81000000000 (81 billion USD)
-- avg_value: 9868006349.21 (9.87 billion USD)

-- STAFF_REPORTS: staff_count
-- min_value: 12
-- max_value: 6000
-- avg_value: 1182.66

-- = OK (numeric ranges identified)

-- ✅ No negative values were found in the previous EDA check.

-- ⚠️ FUNDING_ROUNDS:
-- The maximum equity funding amount is 110 billion USD.
-- This is significantly higher than the average of 11.10 billion USD.
-- The value should be reviewed before drawing conclusions.

-- ⚠️ REVENUE_REPORTS:
-- The maximum annualized revenue is 81 billion USD.
-- This is significantly higher than the average of 9.87 billion USD.
-- Different revenue reporting methods must be considered.

-- ⚠️ STAFF_REPORTS:
-- Employee counts range from 12 to 6000.
-- Different reporting scopes may explain some differences.
-- Full company and division-level counts should not be compared directly without checking their reporting type.

-- This is an initial range check, not a statistical outlier test.
-- Unusually high values are not automatically data errors.
-- No records will be removed from the RAW tables.









-- ============================================================
-- EDA 20: DATA QUALITY SUMMARY
-- ============================================================


-- What are we documenting?
-- Summary of data quality checks performed on four RAW tables.
-- Identified issues, their impact, and planned treatment.

-- ============================================================
-- 1. DATA OVERVIEW
-- ============================================================

-- AI_COMPANIES: 11 records
-- FUNDING_ROUNDS: 60 records
-- REVENUE_REPORTS: 75 records
-- STAFF_REPORTS: 51 records
-- TOTAL: 197 records

-- ============================================================
-- 2. COMPLETED DATA QUALITY CHECKS
-- ============================================================

-- ✅ Missing values: Checked in selected important columns.
-- ✅ Primary keys: No duplicate or missing key values found.
-- ✅ Referential integrity: No invalid company references found.
-- ✅ Duplicate records: No fully duplicated rows detected.
-- ✅ Date validation: No invalid non-empty date values found.
-- ✅ Numeric validation: No negative or invalid numeric values
--    found in the four selected numeric columns.
-- ✅ Category consistency: No obvious spelling inconsistencies
--    found in the selected categorical columns.
-- ✅ Numeric ranges: Minimum, maximum, and average values checked.

-- ============================================================
-- 3. IDENTIFIED DATA QUALITY ISSUES
-- ============================================================

-- ⚠️ AI_COMPANIES:
-- 4 companies have missing founding dates.
-- Impact: Incomplete analysis of company founding years.
-- Treatment: Preserve NULL values and exclude missing dates from analyses requiring a founding date.

-- ⚠️ FUNDING_ROUNDS:
-- 3 records have missing closing dates.
-- 4 records have missing equity funding amounts.
-- 57 records have missing debt funding amounts.
-- Impact: Some funding records cannot be included in date-based or amount-based calculations.
-- Treatment: Preserve missing values and document exclusions.
-- Only completed funding rounds should be used when calculating completed investments.

-- ⚠️ REVENUE_REPORTS:
-- 2 records have missing dates.
-- 12 records have missing annualized revenue amounts.
-- 9 records have missing revenue types.
-- Impact: Revenue analysis may have incomplete coverage.
-- Treatment: Exclude missing amounts from numeric calculations.
-- Consider different revenue reporting methods separately.

-- ⚠️ STAFF_REPORTS:
-- 1 record has a missing staff count.
-- 1 record has a missing report type.
-- 35 records have missing division names.
-- Impact: Employee comparisons may be misleading when different reporting scopes are combined.
-- Treatment: Use comparable reporting categories.
-- Prefer "Full company" records for company-level analysis.
-- Do not assume missing division names are data errors.

-- ============================================================
-- 4. OUTLIERS AND BUSINESS VALIDATION
-- ============================================================

-- ⚠️ FUNDING_ROUNDS:
-- Maximum equity funding: 110 billion USD.

-- ⚠️ REVENUE_REPORTS:
-- Maximum annualized revenue: 81 billion USD.

-- ⚠️ STAFF_REPORTS:
-- Employee counts range from 12 to 6000.

-- Large values are not automatically data errors.
-- Extreme values should be interpreted in business context.
-- The range check does not statistically confirm outliers.

-- ============================================================
-- 5. PLANNED DATA TRANSFORMATIONS
-- ============================================================

-- Preserve original data in RAW tables.
-- Convert date columns to DATE in dbt staging models.
-- Convert numeric columns to appropriate numeric data types.
-- Standardize column names.
-- Handle missing values according to business requirements.
-- Apply appropriate filters for comparable business metrics.
-- Create dimension and fact tables for analytical reporting.

-- ============================================================
-- 6. FINAL CONCLUSION
-- ===========================================================

-- ✅ Initial exploratory data analysis completed.
-- ✅ No duplicate primary keys or invalid company references found.
-- ✅ No invalid numeric or date values found in checked columns.
-- ⚠️ Missing values and reporting differences were identified.
-- ⚠️ Some data quality checks covered selected columns only.
-- ⚠️ Unusually high values require business interpretation.

-- The dataset is suitable for proceeding to dbt modeling, provided the documented limitations are considered.

-- Original RAW data will remain unchanged.



-- **********
-- Befund - Finding Missing values and data differences found
-- Beispiel – Example Four companies do not have a date of establishment
-- Auswirkung – Impact Some analyzes will not cover all records
-- Geplante Behandlung – Planned solution Processing in dbt, without changing RAW data

-- DBT -- data build tool