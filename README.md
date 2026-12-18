# AI Companies Analytics Project

## Analysis of Funding, Revenue and Employment in AI Companies

### 1. Project Overview
This project analyzes the financial development and employment trends of leading artificial intelligence (AI) companies.

The goal is to transform raw data into an analytical Star Schema using Snowflake and dbt.




### 2. Business Problem and Questions
**Main Business Question:**

How do leading AI companies differ in terms of funding, revenue development, and employment?

**Analysis Questions:**

- Which AI companies receive the highest investments?
- How does reported revenue change over time?
- How do employee numbers change over time, and how large is the employee growth rate (%) between consecutive reports?




### 3. Data Source
Provider: Epoch AI  
Dataset: Data on AI Companies  
Source: https://epoch.ai/data/ai-companies  
License: Creative Commons Attribution (CC BY)

Four CSV files were used:

| Source Table | Records |
|---|---|
| AI_COMPANIES | 11 |
| FUNDING_ROUNDS | 60 |
| REVENUE_REPORTS | 75 |
| STAFF_REPORTS | 51 |
| **Total** | **197** |

The dataset contains information about selected AI companies, their investments, revenue reports and employee numbers.




### 4. Data Loading
The CSV files were imported into Snowflake using:

Create → Table → From File → Load

Database: `AI_COMPANIES_PROJECT`  
Schema: `RAW`  
Warehouse: `COMPUTE_WH`

The original data values were preserved. Column names were standardized for SQL processing.

All four RAW tables were successfully loaded.




### 5. Exploratory Data Analysis (EDA)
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
- Missing values were documented and kept as NULL in RAW.

The detailed results are documented in: `02_CHECK_RAW_DATA.sql`




### 6. ELT Process and dbt Models
The project follows this process:

`RAW → STAGING → MARTS → ANALYSIS`

**STAGING:** Four dbt models prepare the source data:

- `stg_ai_companies`
- `stg_funding_rounds`
- `stg_revenue_reports`
- `stg_staff_reports`

They are created as views in schema `RAW_01_STAGING`.

**INTERMEDIATE:** Not used because the transformations are relatively simple.

**MARTS:** Contains the final analytical Star Schema as tables in schema `RAW_03_MARTS`.




### 7. Star Schema and Granularity
The Star Schema contains two dimensions and three fact tables.

**Dimension Tables:**

- `dim_company`: Company information (one row per company, key = `company_key`)
- `dim_date`: Date information (one row per date, key = `date_key`)

**Fact Tables:**

- `fct_funding`: One row per funding round
- `fct_revenue`: One row per revenue report
- `fct_staff`: One row per employee report

The dbt DAG below shows how the staging, dimension, fact and snapshot models are built:

![dbt_DAG](docs/images/dbt_dag.jpeg)

Each fact table contains:

- A unique report or funding identifier
- `company_key`
- `date_key`
- Relevant measures

The fact tables connect to the dimensions through `company_key` and `date_key`.

The ERD below shows the source entity model from the RAW layer, which serves as the basis for the Star Schema in `RAW_03_MARTS`:

![Star_Schema_ERD](docs/images/star_schema_erd.jpeg)




### 8. Key Performance Indicators (KPIs)

**KPI 1: Total Equity Funding**

Total equity funding from completed funding rounds.

Calculation: `SUM(funding_equity)`  
Filter: `funding_status = 'Closed'`

**KPI 2: Reported Annualized Revenue**

Reported annualized revenue by company and date.

Different reporting methods are considered separately to avoid misleading comparisons (filtered on `revenue_scope = 'Full company'`).

**KPI 3: Employee Growth Rate (%)**

Percentage change in employee numbers between consecutive reports over time.

Formula: `((Current Staff - Previous Staff) / Previous Staff) * 100`

Only comparable full-company reports (`staff_type = 'Full company'`) with non-null `staff_count` are included. The previous headcount is calculated using the SQL `LAG()` window function partitioned by company and ordered by report date.





### 9. Data Quality Tests
Implemented dbt tests:

- `unique`
- `not_null`
- `relationships`
- `accepted_values`
- Business rule validation

In total, there are 21 dbt tests (schema/data tests plus the singular business-rule test `assert_no_negative_funding.sql`).

**Main checks:**

- Primary keys in `dim_company`, `dim_date` and all fact tables are unique and not null.
- Every `company_key` in `fct_funding`, `fct_revenue` and `fct_staff` exists in `dim_company`.
- `funding_status` only contains allowed values: Closed, Cancelled, Late discussions.
- No negative values in `funding_equity` or `funding_debt`.

**Status:** Completed. `dbt build` and `dbt test` run successfully.




### 10. Seeds and Historical Data
A small reference table was added as a dbt Seed:

- `funding_status.csv` → table `RAW.FUNDING_STATUS` with 3 rows: Closed, Cancelled, Late discussions (plus flag `is_completed`).

Historical data concept was implemented with a dbt Snapshot:

- `snap_companies` in schema `SNAPSHOTS` tracks changes in company attributes (`organization`, `company_type`, `product_domain`) using the check strategy.

**Status:** Completed.




### 11. Snowflake Notebook
Notebook name: `04_ANALYSIS_AI_COMPANIES`

The Notebook includes:

- Funding analysis
- Revenue analysis
- Employee development analysis (headcount over time and KPI 3 employee growth rate %)
- Final Python summary visualization

Each SQL analysis contains a query, a Snowflake native chart and a short interpretation in English and German. In addition, a final Python section processes the results with `pandas` and creates a combined 3-subplot visualization using `seaborn` and `matplotlib`, accompanied by a short interpretation in English and German.

**Status:** Completed in Snowflake Notebook (`04_ANALYSIS_AI_COMPANIES`).

![Python_KPI_Summary](docs/images/python_kpi_summary.png)

The Python charts show the three main KPIs together:

First, Anthropic (about $230 billion) and OpenAI (about $198 billion) have the most funding by far. xAI and DeepSeek come next, but with much less money.

Second, reported revenue grows very fast for Anthropic (up to about $80 billion) and OpenAI (about $50 billion), especially after 2024. Other companies stay very low on this scale.

Third, Mistral AI has the highest average employee growth (about 900%), followed by xAI (about 260%). DeepSeek, Anthropic, and OpenAI show moderate growth between 65% and 85%.

Most companies in this analysis focus mainly on artificial intelligence. In contrast, Google offers many different products and services. The dataset (Epoch AI) only contains employee numbers for Google DeepMind, which is Google's AI division. Unlike the original Epoch AI analysis, from which the data was obtained, in this analysis Google was not included in the main comparison. Only employee numbers for entire companies (full company) were used. However, Google DeepMind reported 6,000 employees in August 2025.

Limitation: The analysis is based on reported annualized revenue values, completed funding rounds and only full-company staff reports from the Epoch AI dataset. These values may include estimates and different reporting methods. They do not necessarily represent audited annual revenue and all investments in the global AI industry.







### 12. Known Limitations
- The dataset contains only selected AI companies.
- Some dates and numeric values are missing.
- Revenue reports use different reporting methods.
- Employee reports may refer to entire companies or divisions.
- Reporting periods differ between tables.
- Some future records are projected/reported estimates.
- A small initial headcount can inflate percentage growth rates due to the base effect, as observed with Mistral AI.
- The analysis identifies correlations and trends only; it does not establish cause-and-effect relationships (e.g., between funding and hiring, where the relationship may run in either direction or be driven by a third underlying factor).




### 13. Project Structure

```text
.
├── README.md
├── LICENSE
├── Git_Setup.sql
├── 01_SETUP_DATABASE.sql
├── 02_CHECK_RAW_DATA.sql
├── 03_TEST_DBT.sql
├── 04_ANALYSIS_AI_COMPANIES.ipynb
├── docs/
│   └── images/
│       ├── dbt_dag.jpeg
│       ├── star_schema_erd.jpeg
│       └── python_kpi_summary.png
└── ai_companies_dbt/
    ├── dbt_project.yml
    ├── dbt_projects_profiles.yml
    ├── packages.yml
    ├── .sqlfluff
    ├── models/
    │   ├── 01_STAGING/
    │   ├── 02_INTERMEDIATE/ (not used)
    │   └── 03_MARTS/
    ├── seeds/
    │   └── funding_status.csv
    ├── snapshots/
    │   └── snap_companies.sql
    ├── tests/
    │   └── assert_no_negative_funding.sql
    ├── macros/
    └── analyses/
```




### 14. Reproducibility and Version Control

The project is fully reproducible and version-controlled, ensuring consistent results from raw data to final analysis.

The project uses Snowflake and dbt.

Source database: AI_COMPANIES_PROJECT
Source schema: RAW

The dbt project is version-controlled with Git in the Snowflake workspace `MySnowflakeProject`.

Final validation:
dbt build

Status: Completed. Models, seeds, snapshots and tests build successfully.





### 15. Tools


- Data Warehouse / Platform: Snowflake, Snowflake Notebook
- Transformation: dbt (1.9.4)
- Languages / Libraries: SQL, Python (pandas, seaborn, matplotlib, Snowpark)
- Modeling / Documentation: dbdiagram.io
- Version Control: Git / GitHub