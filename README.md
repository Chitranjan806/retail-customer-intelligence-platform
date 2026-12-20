# Retail Customer Intelligence Platform

[![Retail Analytics CI](https://github.com/Chitranjan806/retail-customer-intelligence-platform/actions/workflows/dbt_ci.yml/badge.svg?branch=master)](https://github.com/Chitranjan806/retail-customer-intelligence-platform/actions/workflows/dbt_ci.yml)

### End-to-End Data Engineering & Analytics Engineering Project

![Status](https://img.shields.io/badge/Status-In_Development-orange?style=flat-square)

![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)
![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?style=flat-square&logo=snowflake&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-336791?style=flat-square)
![Pandas](https://img.shields.io/badge/Pandas-150458?style=flat-square&logo=pandas)
![dbt](https://img.shields.io/badge/dbt-FF694B?style=flat-square&logo=dbt&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github)


**Project highlights:** 1,067,371 records ingested · 17/17 ingestion reconciliation metrics matched · 42/42 dbt tests passed · 45/45 build resources successful.

## 1. Project Overview

The Retail Customer Intelligence Platform is an end-to-end data engineering and analytics engineering project designed to transform raw retail transactional data into reliable, actionable business intelligence.

Using over one million real-world retail transaction records, the project demonstrates the implementation of a modern cloud-based data platform, combining automated data ingestion, data quality management, secure cloud infrastructure and dbt-based transformations, with analytical marts and business intelligence planned for subsequent phases.

The project adopts industry-aligned engineering principles with a focus on scalability, reproducibility, security, data integrity and maintainability.

## 2. Business Context

Retail organisations generate substantial volumes of transactional data. However, converting this data into meaningful business insights requires addressing challenges such as missing customer information, duplicate transactions, cancellations, inconsistent product identifiers and financial anomalies.

This project aims to establish a reliable analytical foundation to support:

- Revenue and sales performance monitoring.
- Customer purchasing behaviour analysis.
- Customer segmentation using RFM methodology.
- Customer retention and repeat purchase analysis.
- Product and geographical sales analysis.
- Data-driven business decision-making.

The objective extends beyond traditional exploratory data analysis by developing a structured data platform that connects source data ingestion with business-facing analytical solutions.

## 3. Dataset

The project uses the Online Retail II dataset from the UCI Machine Learning Repository, containing historical transactions from a UK-based online retailer.

| Attribute | Description |
|---|---|
| Dataset | Online Retail II |
| Source | UCI Machine Learning Repository |
| Period | December 2009 – December 2011 |
| Total transaction records | 1,067,371 |
| Distinct invoice identifiers | 53,628 |
| Distinct product identifiers | 5,305 |
| Identified customers | 5,942 |
| Countries | 43 |
| Original attributes | 8 |
| Source worksheets | 2 |

**Dataset source:** [UCI Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii)

The original dataset is maintained separately from the version-controlled repository.

## 4. Solution Architecture

The platform follows an Extract, Load and Transform (ELT) architecture, separating data ingestion from business transformations.

```mermaid
flowchart TD
    A["Online Retail II Dataset"] --> B["Python Extraction"]
    B --> C["Schema Validation & Metadata"]
    C --> D["PyArrow / Parquet"]
    D --> E["Snowflake Temporary Table"]
    E --> F["Transactional MERGE"]
    F --> G["RAW Layer"]
    G --> H["dbt Staging Model"]
    H --> L["dbt Intermediate Model"]
    M["Stock-Code Mapping Seed"] --> L
    L -.-> I["Analytical MARTS Layer"]
    I -.-> J["SQL Analytics & RFM"]
    J -.-> K["Streamlit Dashboard"]

    classDef completed fill:#D1FAE5,stroke:#059669,color:#064E3B
    classDef planned fill:#F1F5F9,stroke:#94A3B8,color:#334155

    class A,B,C,D,E,F,G,H,L,M completed
    class I,J,K planned
```

Solid connections represent implemented data flows. Dashed connections represent planned development. Both dbt transformation views and the reference seed reside in the Snowflake STAGING schema; the intermediate layer is a logical modelling layer, not a separate physical schema.

### Architectural Principles

- Separation of ingestion, transformation and consumption layers.
- Preservation of source transaction records.
- Modular and reusable Python components.
- Role-based access control and secure authentication.
- Idempotent sequential data processing.
- Business-driven data quality management.
- Traceable and reproducible analytical workflows.

## 5. Technology Stack

| Technology | Purpose | Status |
|---|---|---|
| Python | Data engineering and pipeline development | Implemented |
| Pandas | Data extraction and profiling | Implemented |
| NumPy | Numerical data analysis | Implemented |
| PyArrow | Schema validation and columnar representation | Implemented |
| Apache Parquet | Efficient intermediate data transfer | Implemented |
| Snowflake | Cloud data warehouse | Implemented |
| SQL | Database operations and reconciliation | Implemented |
| Git & GitHub | Version control | Implemented |
| dbt Core / dbt Snowflake | SQL transformations, testing and lineage | Implemented |
| Streamlit | Interactive analytical dashboard | Planned |
| Plotly | Business data visualisation | Planned |
| GitHub Actions | Continuous integration | Planned |

## 6. Key Data Quality Findings

Initial profiling of over one million transactions identified several challenges requiring business-driven transformation rules.

| Data quality indicator | Records | Percentage |
|---|---:|---:|
| Missing customer identifiers | 243,007 | 22.77% |
| Missing product descriptions | 4,382 | 0.41% |
| Duplicate candidates | 34,335 | 3.22% |
| Negative quantities | 22,950 | 2.15% |
| Cancellation lines | 19,494 | 1.83% |
| Zero-price transactions | 6,202 | 0.58% |
| Negative-price transactions | 5 | &lt;0.01% |

Further financial investigation identified:

- £431,716.87 in signed transaction value associated with duplicate candidates.
- £158,676.14 in negative-price accounting adjustments.
- £1,526,667.86 in net negative cancellation value.

These findings demonstrate why generic data cleaning approaches can introduce misleading business conclusions.

Duplicate candidates, cancellations, accounting adjustments and unidentified customers require context-specific treatment rather than unconditional removal.

Ten preliminary business-driven data quality rules were established to guide subsequent data transformations.

## 7. Cloud Data Warehouse

The Snowflake environment implements a three-layer data architecture.

| Layer | Responsibility |
|---|---|
| RAW | Original transactions and ingestion metadata |
| STAGING | Data standardisation and business transformations |
| MARTS | Business-ready analytical datasets (planned models; schema provisioned) |

### Security and Governance

The infrastructure incorporates:

- Granular role-based access control (RBAC).
- Dedicated engineering, transformation and analytical roles.
- Least-privilege access principles.
- Encrypted RSA key-pair authentication.
- Environment-based configuration.
- Secure exclusion of credentials and private keys from version control.
- Dedicated compute resources and credit monitoring.

Six RAW-layer access-control integration checks were successfully performed to validate role permissions. Transformation-role permissions were subsequently validated for selected RAW, STAGING and MARTS operations; dbt connectivity was verified using the dedicated RETAIL_TRANSFORMER role and RSA key-pair authentication.

## 8. Automated Data Ingestion

A modular Python-to-Snowflake ingestion pipeline processes the complete source dataset using Parquet-based bulk loading and transactional MERGE operations.

The pipeline incorporates:

- Source schema validation.
- SHA-256 file fingerprinting.
- Row-level source lineage.
- UUID-based ingestion batch tracking.
- Fixed-precision monetary representation.
- Temporary loading tables.
- Transactional MERGE and rollback logic.
- Sequential duplicate-load prevention.
- Post-ingestion data reconciliation.

### Source Lineage

Each transaction is traceable using a combination of source file fingerprint, worksheet name and original worksheet row number.

This approach distinguishes repeated source ingestion from legitimate business-level duplicate candidates.

### Technical Challenge

A mixed-data-type compatibility issue was identified within the product description column during PyArrow validation.

Column-level diagnostics isolated the problem, which was resolved through explicit nullable string standardisation.

Subsequent Snowflake reconciliation confirmed that all measured missing-value counts and duplicate indicators were preserved.

## 9. Analytics Engineering with dbt

The analytics engineering layer implements modular SQL-based transformations directly within Snowflake. An isolated `.venv-dbt` environment protects the existing ingestion pipeline from dependency changes.

| Component | Configuration |
|---|---|
| dbt Core | 1.10.23 |
| Snowflake adapter | 1.10.8 |
| Authentication | Encrypted RSA key pair |
| Transformation role | `RETAIL_TRANSFORMER` |
| Target schema | `STAGING` |
| Concurrent threads | 4 |

### Transformation Models and Reference Data

| Resource | Materialisation | Responsibility |
|---|---|---|
| `stg_retail_transactions` | View | Standardisation, deterministic SHA-256 transaction-line identifiers, signed transaction values and data quality flags |
| `int_retail_transactions` | View | Duplicate identification, product and transaction classification, sales and customer analytics eligibility |
| `stock_code_mapping` | Seed table | Version-controlled reference mapping of 14 special stock codes |

The transformation models preserve source records rather than silently deleting duplicate candidates or anomalous transactions. Business-level duplicates are identified using window functions, while a reference seed and pattern-based rules classify merchandise candidates, shipping, discounts and other special stock codes.

### Business Metric Definitions

| Metric | Definition |
|---|---|
| Gross Sales | Positive eligible merchandise transaction value |
| Return Value | Absolute value of eligible merchandise cancellations |
| Net Sales | Gross sales minus return value |
| RFM Purchase Value | Eligible purchase value attributable to identified customers, before returns |

These are provisional merchandise-focused analytical definitions, not formal accounting revenue recognition. Duplicate candidates remain included in baseline metrics; potential merchandise and unclassified codes are excluded pending review. Aggregate KPI baselines and duplicate sensitivity analysis remain to be recorded.

### Automated Data Quality Testing

| Test category | Passed |
|---|---:|
| RAW source tests | 9 |
| Staging generic tests | 10 |
| Staging singular tests | 3 |
| Reference seed tests | 3 |
| Intermediate generic tests | 12 |
| Intermediate singular tests | 5 |
| **Total** | **42/42** |

Generic and custom SQL tests validate required-field completeness, transaction-line uniqueness, reference mapping integrity, cross-layer record and financial preservation, duplicate flag consistency, net sales consistency and RFM eligibility.

### dbt Data Lineage

```mermaid
flowchart LR
    R["RAW: retail_transactions"] --> S["stg_retail_transactions"]
    S --> T["int_retail_transactions"]
    M["Seed: stock_code_mapping"] --> T
    T -.-> A["Analytical MARTS (planned)"]
```

The diagram represents model dependencies defined through dbt `source()` and `ref()` references. Interactive documentation can be generated locally using the commands in Getting Started.

## 10. Engineering Results and Performance

### Data Ingestion

| Performance indicator | Observed result |
|---|---:|
| Successfully ingested records | 1,067,371 |
| Source data extraction time | 88.34 seconds |
| Snowflake bulk loading time | 22.75 seconds |
| End-to-end ingestion execution | 126 seconds |
| Bulk loading throughput | Approx. 46,900 records/second |
| Bulk loading chunks | 11 |
| Repeat execution time | 117.26 seconds |
| Additional records on repeat execution | 0 |
| Baseline reconciliation checks | 17/17 passed |
| Financial reconciliation discrepancy | £0.00 |

The ingestion pipeline successfully preserved all measured source data quality and financial characteristics while preventing unintended duplicate insertion during sequential re-execution.

### Analytics Engineering

| Performance indicator | Observed result |
|---|---:|
| Transformation views | 2 |
| Reference seed | 1 (14 records) |
| Automated data quality tests | 42/42 passed |
| Integrated dbt build | 45/45 resources passed |
| Failed or skipped resources | 0 |
| Build execution time | 8.57 seconds |

The integrated build successfully executed the reference seed, both transformation views and all 42 data quality tests using four threads. The reported duration is the resource execution time, not total CLI startup and parsing time.

Performance measurements represent observed execution results rather than controlled benchmarks.

## 11. Repository Structure

```text
retail-customer-intelligence-platform/
├── app/
├── assets/
├── data/
│   ├── raw/
│   └── processed/
├── dbt/
│   ├── dbt_project.yml
│   ├── models/
│   │   ├── staging/
│   │   │   ├── sources.yml
│   │   │   ├── staging.yml
│   │   │   └── stg_retail_transactions.sql
│   │   └── intermediate/
│   │       ├── intermediate.yml
│   │       └── int_retail_transactions.sql
│   ├── seeds/
│   │   ├── stock_code_mapping.csv
│   │   └── seeds.yml
│   ├── tests/
│   ├── macros/
│   ├── analyses/
│   └── snapshots/
├── docs/
│   ├── project_requirements.md
│   ├── snowflake_setup.md
│   ├── data_ingestion.md
│   └── dbt_transformation.md
├── notebooks/
│   └── 01_data_profiling.ipynb
├── reports/
│   └── data_quality/
├── sql/
│   ├── infrastructure/
│   └── ingestion/
├── src/
│   ├── extract_data.py
│   ├── prepare_data.py
│   ├── load_data.py
│   ├── generate_keys.py
│   └── snowflake_connection.py
├── tests/
├── .env.example
├── .gitignore
├── requirements.txt
├── requirements-dbt.txt
└── README.md
```

## 12. Getting Started

Clone the repository:

```bash
git clone https://github.com/Chitranjan806/retail-customer-intelligence-platform.git
cd retail-customer-intelligence-platform
```

### Data Engineering Environment

Create a Python virtual environment (Windows PowerShell):

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

Download the Online Retail II dataset and place the Excel workbook in:

```text
data/raw/online_retail_II.xlsx
```

Configure the Snowflake environment by following the infrastructure documentation and using `.env.example` as the configuration template.

After provisioning the Snowflake infrastructure and RAW table, validate the source preparation:

```powershell
python src/prepare_data.py
```

Execute the ingestion pipeline:

```powershell
python src/load_data.py
```

The pipeline requires valid Snowflake configuration and an encrypted RSA private key. Credentials and private keys must not be committed to the repository.

### Analytics Engineering Environment

From the repository root, create a separate environment using the existing Python interpreter and install the recorded dbt dependencies:

```powershell
# Deactivate the ingestion environment if active.
deactivate
.\.venv\Scripts\python.exe -m venv .venv-dbt
.\.venv-dbt\Scripts\Activate.ps1
python -m pip install -r requirements-dbt.txt
python -m pip check
```

Configure the local dbt profile (`$HOME/.dbt/profiles.yml`) named `retail_analytics`, using the encrypted RSA private key and the `RETAIL_TRANSFORMER` role. Set the required connection environment variables (`SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_PRIVATE_KEY_PATH` and `DBT_ENV_SECRET_KEY_PASSPHRASE`) for the current session. Enter the passphrase through a masked prompt; do not hardcode it or commit it. The profile uses `RETAIL_WH`, `RETAIL_INTELLIGENCE_DB` and `STAGING`.

Validate connectivity and execute the full transformation workflow:

```powershell
dbt debug --project-dir dbt
dbt build --project-dir dbt
```

Generate and serve interactive dbt documentation locally:

```powershell
dbt docs generate --project-dir dbt
dbt docs serve --project-dir dbt --port 8080
```

Open `http://localhost:8080` to explore documentation and lineage. Stop the server with Ctrl+C. When finished with dbt, clear the passphrase from the current PowerShell session:

```powershell
Remove-Item Env:DBT_ENV_SECRET_KEY_PASSPHRASE -ErrorAction SilentlyContinue
```

Keep virtual environments, generated dbt artifacts, local profiles, credentials and private keys outside version control.

## 13. Project Roadmap

- [x] Project initiation and development environment
- [x] Exploratory data analysis and data profiling
- [x] Snowflake infrastructure and security
- [x] Automated data ingestion and reconciliation
- [x] dbt transformation and foundational data modelling
- [ ] Analytical marts, SQL analytics and RFM customer segmentation
- [ ] Interactive Streamlit dashboard
- [ ] Expanded integration testing and continuous integration
- [ ] Final documentation and project delivery

**Current status:** 
### Day 7 — Continuous Integration and Pipeline Automation

- Automated the dbt pipeline using GitHub Actions.
- Implemented secure service account authentication.
- Established isolated Snowflake CI environments.
- Automated execution of 74 data quality tests.
- Successfully validated cloud-based pipeline execution.

[CI Automation Documentation](docs/ci/ci_automation.md)

## 14. Technical Documentation

Detailed implementation decisions, architectural considerations and validation results are available in the following documents:

| Documentation | Description |
|---|---|
| [Project Requirements](docs/project_requirements.md) | Business context, objectives and technical requirements |
| [Snowflake Infrastructure](docs/snowflake_setup.md) | Cloud infrastructure, security and authentication |
| [Data Ingestion Pipeline](docs/data_ingestion.md) | Ingestion architecture, performance and reconciliation |
| [dbt Transformation and Data Modelling](docs/dbt_transformation.md) | Transformation rules, tests, reference data and execution results |
| [Data Profiling Notebook](notebooks/01_data_profiling.ipynb) | Exploratory analysis and data quality investigation |
| [Data Quality Reports](reports/data_quality/) | Profiling results and financial impact assessments |

## 15. Current Limitations and Future Enhancements

The platform is currently under active development. Future improvements include:

- Concurrent ingestion protection.
- Optimised repeated execution and incremental processing.
- Automated pipeline monitoring and audit logging.
- Unattended authentication and orchestration.
- Failure recovery and integration testing.
- Migration from deprecated dbt Core 1.10 to a supported release after resolving the installation certificate issue; TLS verification was not disabled.
- Further business validation of provisional stock-code classifications, aggregate KPI baselines and duplicate sensitivity analysis.
- Expanded data quality and integration testing beyond the existing 42 dbt tests.
- Analytical marts, RFM segmentation, dashboards and CI/CD.

## 16. Project Philosophy

This project is developed as an independent, hands-on engineering initiative focused on solving practical business and technical challenges using modern data technologies.

Rather than treating data analysis as an isolated activity, the project explores the complete data lifecycle — from raw source extraction and secure infrastructure to reliable analytical models and actionable business intelligence.

The emphasis is on understanding architectural decisions, validating implementation outcomes and delivering reproducible engineering solutions.

---

**Author:** Chitranjan Gupta

Part of the Data & AI Project Lab — an independent initiative focused on building practical, end-to-end data and AI solutions.

[GitHub Profile](https://github.com/Chitranjan806)
