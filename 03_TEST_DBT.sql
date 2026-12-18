-- Check actual column names in AI_COMPANIES
DESCRIBE TABLE AI_COMPANIES_PROJECT.RAW.AI_COMPANIES;




-- Check row counts in FACT tables
SELECT
    'FCT_FUNDING' AS table_name,
    COUNT(*) AS total_rows
FROM AI_COMPANIES_PROJECT.RAW_03_MARTS.FCT_FUNDING

UNION ALL

SELECT
    'FCT_REVENUE',
    COUNT(*)
FROM AI_COMPANIES_PROJECT.RAW_03_MARTS.FCT_REVENUE

UNION ALL

SELECT
    'FCT_STAFF',
    COUNT(*)
FROM AI_COMPANIES_PROJECT.RAW_03_MARTS.FCT_STAFF;




-- Run dbt seed from Snowflake Workspace
EXECUTE DBT PROJECT
FROM WORKSPACE user$.public."Abschlussprojekt_Snowflake"
PROJECT_ROOT = 'ai_companies_dbt'
ARGS = 'seed';

SELECT *
FROM AI_COMPANIES_PROJECT.RAW.FUNDING_STATUS;


-- Full dbt build (seeds, models, snapshots, tests)
USE DATABASE AI_COMPANIES_PROJECT;

EXECUTE DBT PROJECT
FROM WORKSPACE user$.public."MySnowflakeProject"
PROJECT_ROOT = 'ai_companies_dbt'
ARGS = 'build';



-- Run all dbt tests
EXECUTE DBT PROJECT
FROM WORKSPACE user$.public."MySnowflakeProject"
PROJECT_ROOT = 'ai_companies_dbt'
ARGS = 'test';


SELECT * FROM AI_COMPANIES_PROJECT.RAW_SNAPSHOTS.SNAP_COMPANIES;
SHOW TABLES IN SCHEMA AI_COMPANIES_PROJECT.RAW;

SHOW SCHEMAS IN DATABASE AI_COMPANIES_PROJECT;

SELECT *
FROM AI_COMPANIES_PROJECT.SNAPSHOTS.SNAP_COMPANIES;



-- Check Google staff records in RAW data
SELECT
    company,
    date,
    staff_count,
    type,
    division_name
FROM AI_COMPANIES_PROJECT.RAW.STAFF_REPORTS
WHERE company ILIKE '%Google%'
   OR company ILIKE '%DeepMind%'
ORDER BY date;


-- Check Google staff records in the fact table
SELECT
    c.company_name,
    d.full_date AS report_date,
    s.staff_count,
    s.staff_type,
    s.division_name
FROM AI_COMPANIES_PROJECT.RAW_03_MARTS.FCT_STAFF s
JOIN AI_COMPANIES_PROJECT.RAW_03_MARTS.DIM_COMPANY c
    ON s.company_key = c.company_key
JOIN AI_COMPANIES_PROJECT.RAW_03_MARTS.DIM_DATE d
    ON s.date_key = d.date_key
WHERE c.company_name = 'Google'
ORDER BY d.full_date;

/*
✅ Verification Results
RAW.STAFF_REPORTS: 11 Google staff reports
FCT_STAFF: 11 Google staff reports
Lost records: 0

All Google staff records were successfully preserved during the dbt transformation process.
*/