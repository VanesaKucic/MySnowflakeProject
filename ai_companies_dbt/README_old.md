# AI Companies Analytics Project
### Analysis of Funding, Revenue and Employment in AI Companies

## 1. Project Overview

This project analyzes the financial development and employment
trends of leading artificial intelligence (AI) companies.

The goal is to transform raw data into an analytical Star Schema
using Snowflake and dbt.

## 2. Business Problem and Questions

**Main Business Question:**

How do leading AI companies differ in terms of funding,
revenue development, and employment?

**Analysis Questions:**

1. Which AI companies receive the highest investments?
2. How does reported revenue change over time?
3. How do employee numbers change over time,
   and what is the percentage change?

## 3. Data Source

**Provider:** Epoch AI
**Dataset:** Data on AI Companies
**Source:** https://epoch.ai/data/ai-companies
**License:** Creative Commons Attribution (CC BY)

Four CSV files were used:

| Source Table | Records |
|---|---:|
| AI_COMPANIES | 11 |
| FUNDING_ROUNDS | 60 |
| REVENUE_REPORTS | 75 |
| STAFF_REPORTS | 51 |
| **Total** | **197** |

The dataset contains information about selected AI companies,
their investments, revenue reports and employee numbers.

## 4. Data Loading

The CSV files were imported into Snowflake using:

Create → Table → From File → Load

**Database:** AI_COMPANIES_PROJECT
**Schema:** RAW
**Warehouse:** COMPUTE_WH

The original data values were preserved.
Column names were standardized for SQL processing.

All four RAW tables were successfully loaded.

## 5. Exploratory Data Analysis (EDA)

Data quality was checked using SQL.

The checks included:
- Missing values
- Duplicate records
- Primary keys and relationships
- Date and numeric validation
- Category consistency
- Unusual numeric values

**Main Findings:**

- No duplicate primary keys were found.
- No invalid company references were found.
- No fully duplicated rows were detected.
- Some dates and numeric values are missing.
- Revenue and employee reports use different reporting methods.

The detailed results are documented in:
`02_CHECK_RAW_DATA.sql`

## 6. ELT Process and dbt Models

The project follows this process:

RAW → STAGING → MARTS → ANALYSIS

**STAGING:**
Four dbt models prepare the source data:

- stg_ai_companies
- stg_funding_rounds
- stg_revenue_reports
- stg_staff_reports

**INTERMEDIATE:**
Not used because the transformations are relatively simple.

**MARTS:**
Contains the final analytical Star Schema.

## 7. Star Schema and Granularity

The Star Schema contains two dimensions and three fact tables.

**Dimension Tables:**
- dim_company: Company information
- dim_date: Date information

**Fact Tables:**
- fct_funding: One row per funding round
- fct_revenue: One row per revenue report
- fct_staff: One row per employee report

Each fact table contains:
- A unique report or funding identifier
- company_key
- date_key
- Relevant measures

The fact tables connect to the dimensions through
company_key and date_key.

## 8. Key Performance Indicators (KPIs)

**KPI 1: Total Equity Funding**

Total equity funding from completed funding rounds.

Calculation: SUM(funding_equity)
Filter: funding_status = 'Closed'

**KPI 2: Reported Annualized Revenue**

Reported annualized revenue by company and date.

Different reporting methods are considered separately
to avoid misleading comparisons.

**KPI 3: Employee Growth Rate (%)**

Percentage change in employee numbers over time.

Formula:
((Current Staff - Previous Staff) / Previous Staff) * 100

Only comparable employee reports are used,
preferably records with staff_type = 'Full company'.

## 9. Data Quality Tests

Planned dbt tests:
- unique
- not_null
- relationships
- accepted_values
- Business rule validation

Status: To be completed.

## 10. Seeds and Historical Data

A small reference table may be added as a dbt Seed.

A historical data concept will be documented
for company attributes that may change over time.

Status: To be completed.

## 11. Snowflake Notebook

The Notebook will include:

1. Funding analysis
2. Revenue analysis
3. Employee growth analysis

Each analysis will contain a SQL query,
a visualization and a short interpretation.

Status: To be completed.

## 12. Known Limitations

- The dataset contains only selected AI companies.
- Some dates and numeric values are missing.
- Revenue reports use different reporting methods.
- Employee reports may refer to entire companies or divisions.
- Reporting periods differ between tables.
- Observed relationships do not prove causation.

## 13. Project Structure

ai_companies_dbt/
- dbt_project.yml
- README.md
- models/
  - 01_STAGING/
  - 02_INTERMEDIATE/
  - 03_MARTS/
- seeds/
- snapshots/
- tests/
- analyses/

## 14. Reproducibility and Version Control

The project uses Snowflake and dbt.

Source database: AI_COMPANIES_PROJECT
Source schema: RAW

The dbt project will be version-controlled with Git.

Final validation:
dbt build

Status: Final validation and Git setup pending.

## 15. Tools

- Snowflake
- SQL
- dbt
- Git / GitHub
- Snowflake Notebook
- Python (pandas and matplotlib)