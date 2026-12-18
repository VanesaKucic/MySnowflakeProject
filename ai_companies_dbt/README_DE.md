# AI Companies Analytics Project

## Analyse von Funding, Umsatz und Beschäftigung in KI-Unternehmen

### 1. Projektübersicht
Dieses Projekt analysiert die finanzielle Entwicklung und die Beschäftigungstrends führender Unternehmen im Bereich der künstlichen Intelligenz (KI).

Das Ziel ist es, Rohdaten mithilfe von Snowflake und dbt in ein analytisches Star Schema zu transformieren.




### 2. Geschäftsproblem und Fragestellungen
**Zentrale Geschäftsfrage:**

Wie unterscheiden sich führende KI-Unternehmen in Bezug auf Funding, Umsatzentwicklung und Beschäftigung?

**Analysefragen:**

- Welche KI-Unternehmen erhalten die höchsten Investitionen?
- Wie verändert sich der gemeldete Umsatz im Zeitverlauf?
- Wie verändert sich die Mitarbeiterzahl im Zeitverlauf und wie hoch ist die Mitarbeiterwachstumsrate (%) zwischen aufeinanderfolgenden Berichten?




### 3. Datenquelle
Anbieter: Epoch AI  
Datensatz: Data on AI Companies  
Quelle: https://epoch.ai/data/ai-companies  
Lizenz: Creative Commons Attribution (CC BY)

Es wurden vier CSV-Dateien verwendet:

| Quelltabelle | Datensätze |
|---|---|
| AI_COMPANIES | 11 |
| FUNDING_ROUNDS | 60 |
| REVENUE_REPORTS | 75 |
| STAFF_REPORTS | 51 |
| **Gesamt** | **197** |

Der Datensatz enthält Informationen über ausgewählte KI-Unternehmen, deren Investitionen, Umsatzberichte und Mitarbeiterzahlen.




### 4. Datenladen
Die CSV-Dateien wurden wie folgt in Snowflake importiert:

Create → Table → From File → Load

Datenbank: `AI_COMPANIES_PROJECT`  
Schema: `RAW`  
Warehouse: `COMPUTE_WH`

Die ursprünglichen Datenwerte wurden beibehalten. Die Spaltennamen wurden für die SQL-Verarbeitung standardisiert.

Alle vier RAW-Tabellen wurden erfolgreich geladen.




### 5. Explorative Datenanalyse (EDA)
Die Datenqualität wurde mithilfe von SQL überprüft.

Die Prüfungen umfassten:

- Fehlende Werte
- Doppelte Datensätze
- Primärschlüssel und Beziehungen
- Validierung von Datum und numerischen Werten
- Konsistenz der Kategorien
- Ungewöhnliche numerische Werte

**Wichtigste Erkenntnisse:**

- Es wurden keine doppelten Primärschlüssel gefunden.
- Es wurden keine ungültigen Unternehmensreferenzen gefunden.
- Es wurden keine vollständig doppelten Zeilen erkannt.
- Einige Datums- und numerische Werte fehlen.
- Umsatz- und Mitarbeiterberichte verwenden unterschiedliche Berichtsmethoden.
- Fehlende Werte wurden dokumentiert und in RAW als NULL beibehalten.

Die detaillierten Ergebnisse sind dokumentiert in: `02_CHECK_RAW_DATA.sql`




### 6. ELT-Prozess und dbt-Modelle
Das Projekt folgt diesem Prozess:

`RAW → STAGING → MARTS → ANALYSIS`

**STAGING:** Vier dbt-Modelle bereiten die Quelldaten vor:

- `stg_ai_companies`
- `stg_funding_rounds`
- `stg_revenue_reports`
- `stg_staff_reports`

Sie werden als Views im Schema `RAW_01_STAGING` erstellt.

**INTERMEDIATE:** Nicht verwendet, da die Transformationen relativ einfach sind.

**MARTS:** Enthält das finale analytische Star Schema als Tabellen im Schema `RAW_03_MARTS`.




### 7. Star Schema und Granularität
Das Star Schema enthält zwei Dimensionen und drei Faktentabellen.

**Dimensionstabellen:**

- `dim_company`: Unternehmensinformationen (eine Zeile pro Unternehmen, Schlüssel = `company_key`)
- `dim_date`: Datumsinformationen (eine Zeile pro Datum, Schlüssel = `date_key`)

**Faktentabellen:**

- `fct_funding`: Eine Zeile pro Funding-Runde
- `fct_revenue`: Eine Zeile pro Umsatzbericht
- `fct_staff`: Eine Zeile pro Mitarbeiterbericht

Das folgende dbt DAG zeigt, wie die Staging-, Dimensions-, Fakten- und Snapshot-Modelle aufgebaut sind:

![dbt_DAG](docs/images/dbt_dag.jpeg)

Jede Faktentabelle enthält:

- Einen eindeutigen Berichts- oder Funding-Identifikator
- `company_key`
- `date_key`
- Relevante Kennzahlen

Die Faktentabellen sind über `company_key` und `date_key` mit den Dimensionen verbunden.

Das folgende ERD zeigt das Quell-Entitätsmodell aus der RAW-Schicht, das als Grundlage für das Star Schema in `RAW_03_MARTS` dient:

![Star_Schema_ERD](docs/images/star_schema_erd.jpeg)




### 8. Key Performance Indicators (KPIs)

**KPI 1: Gesamtes Eigenkapital-Funding**

Gesamtes Eigenkapital-Funding aus abgeschlossenen Funding-Runden.

Berechnung: `SUM(funding_equity)`  
Filter: `funding_status = 'Closed'`

**KPI 2: Gemeldeter annualisierter Umsatz**

Gemeldeter annualisierter Umsatz pro Unternehmen und Datum.

Unterschiedliche Berichtsmethoden werden getrennt betrachtet, um irreführende Vergleiche zu vermeiden (gefiltert nach `revenue_scope = 'Full company'`).

**KPI 3: Mitarbeiterwachstumsrate (%)**

Prozentuale Veränderung der Mitarbeiterzahlen zwischen aufeinanderfolgenden Berichten im Zeitverlauf.

Formel: `((Current Staff - Previous Staff) / Previous Staff) * 100`

Es werden nur vergleichbare Berichte für das gesamte Unternehmen (`staff_type = 'Full company'`) mit nicht-null `staff_count` einbezogen. Die vorherige Mitarbeiterzahl wird mithilfe der SQL-Fensterfunktion `LAG()` berechnet, partitioniert nach Unternehmen und sortiert nach Berichtsdatum.





### 9. Datenqualitätstests
Implementierte dbt-Tests:

- `unique`
- `not_null`
- `relationships`
- `accepted_values`
- Validierung von Geschäftsregeln

Insgesamt gibt es 21 dbt-Tests (Schema-/Datentests sowie den einzelnen geschäftsregelbasierten Test `assert_no_negative_funding.sql`).

**Wichtigste Prüfungen:**

- Primärschlüssel in `dim_company`, `dim_date` und allen Faktentabellen sind eindeutig und nicht null.
- Jeder `company_key` in `fct_funding`, `fct_revenue` und `fct_staff` existiert in `dim_company`.
- `funding_status` enthält nur erlaubte Werte: Closed, Cancelled, Late discussions.
- Keine negativen Werte in `funding_equity` oder `funding_debt`.

**Status:** Abgeschlossen. `dbt build` und `dbt test` laufen erfolgreich durch.




### 10. Seeds und historische Daten
Eine kleine Referenztabelle wurde als dbt-Seed hinzugefügt:

- `funding_status.csv` → Tabelle `RAW.FUNDING_STATUS` mit 3 Zeilen: Closed, Cancelled, Late discussions (plus Flag `is_completed`).

Das Konzept für historische Daten wurde mit einem dbt-Snapshot implementiert:

- `snap_companies` im Schema `SNAPSHOTS` verfolgt Änderungen an Unternehmensattributen (`organization`, `company_type`, `product_domain`) unter Verwendung der Check-Strategie.

**Status:** Abgeschlossen.




### 11. Snowflake Notebook
Notebook-Name: `04_ANALYSIS_AI_COMPANIES`

Das Notebook enthält:

- Funding-Analyse
- Umsatzanalyse
- Analyse der Mitarbeiterentwicklung (Mitarbeiterzahl im Zeitverlauf und KPI 3 Mitarbeiterwachstumsrate %)
- Finale Python-Zusammenfassungsvisualisierung

Jede SQL-Analyse enthält eine Abfrage, ein natives Snowflake-Diagramm und eine kurze Interpretation auf Englisch und Deutsch. Zusätzlich verarbeitet ein abschließender Python-Abschnitt die Ergebnisse mit `pandas` und erstellt eine kombinierte 3-Subplot-Visualisierung mit `seaborn` und `matplotlib`, begleitet von einer kurzen Interpretation auf Englisch und Deutsch.

**Status:** Abgeschlossen im Snowflake Notebook (`04_ANALYSIS_AI_COMPANIES`).

![Python_KPI_Summary](docs/images/python_kpi_summary.png)





### 12. Bekannte Einschränkungen
- Der Datensatz enthält nur ausgewählte KI-Unternehmen.
- Einige Datums- und numerische Werte fehlen.
- Umsatzberichte verwenden unterschiedliche Berichtsmethoden.
- Mitarbeiterberichte können sich auf gesamte Unternehmen oder Unternehmensbereiche beziehen.
- Die Berichtszeiträume unterscheiden sich zwischen den Tabellen.
- Einige zukünftige Datensätze sind prognostizierte/gemeldete Schätzwerte.
- Eine geringe anfängliche Mitarbeiterzahl kann prozentuale Wachstumsraten aufgrund des Basiseffekts überproportional hoch erscheinen lassen, wie am Beispiel von Mistral AI zu beobachten ist.
- Die Analyse identifiziert lediglich Korrelationen und Trends; sie stellt keine Ursache-Wirkungs-Beziehungen her (z. B. zwischen Funding und Einstellungen, wobei die Beziehung in beide Richtungen verlaufen oder durch einen dritten zugrunde liegenden Faktor getrieben sein kann).




### 13. Projektstruktur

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




### 14. Reproduzierbarkeit und Versionskontrolle

Das Projekt verwendet Snowflake und dbt.

Quelldatenbank: AI_COMPANIES_PROJECT
Quellschema: RAW

Das dbt-Projekt wird mit Git im Snowflake-Workspace `MySnowflakeProject` versioniert.

Finale Validierung:
dbt build

Status: Abgeschlossen. Modelle, Seeds, Snapshots und Tests bauen erfolgreich.





### 15. Tools

- Snowflake
- SQL
- dbt (1.9.4)
- Git / GitHub
- Snowflake Notebook
- Python (pandas, seaborn, matplotlib)