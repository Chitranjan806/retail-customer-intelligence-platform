# Retail Customer Intelligence Platform

### End-to-End Data Engineering & Analytics Engineering Project

![Status](https://img.shields.io/badge/Status-In_Development-orange?style=flat-square)

![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)
![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?style=flat-square&logo=snowflake&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-336791?style=flat-square)
![Pandas](https://img.shields.io/badge/Pandas-150458?style=flat-square&logo=pandas)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=flat-square&logo=github)


## 1. Project Overview

The Retail Customer Intelligence Platform is an end-to-end data engineering and analytics engineering project designed to transform raw retail transactional data into reliable, actionable business intelligence.

Using over one million real-world retail transaction records, the project demonstrates the implementation of a modern cloud-based data platform, combining automated data ingestion, data quality management, secure cloud infrastructure, analytical data modelling and business intelligence.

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
    G -.-> H["dbt STAGING Layer"]
    H -.-> I["Analytical MARTS Layer"]
    I -.-> J["SQL Analytics & RFM"]
    J -.-> K["Streamlit Dashboard"]

    classDef completed fill:#D1FAE5,stroke:#059669,color:#064E3B
    classDef planned fill:#F1F5F9,stroke:#94A3B8,color:#334155

    class A,B,C,D,E,F,G completed
    class H,I,J,K planned
```

Solid connections represent implemented data flows. Dashed connections represent planned development.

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
| dbt | Data transformation and modelling | Planned |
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
| Negative-price transactions | 5 | <0.01% |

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
| MARTS | Business-ready analytical datasets |

### Security and Governance

The infrastructure incorporates:

- Granular role-based access control (RBAC).
- Dedicated engineering, transformation and analytical roles.
- Least-privilege access principles.
- Encrypted RSA key-pair authentication.
- Environment-based configuration.
- Secure exclusion of credentials and private keys from version control.
- Dedicated compute resources and credit monitoring.

Six RAW-layer access-control integration checks were successfully performed to validate role permissions.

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

## 9. Engineering Results and Performance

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

Performance measurements represent observed execution results rather than controlled benchmarks.

## 10. Repository Structure

```text
retail-customer-intelligence-platform/
├── app/
├── assets/
├── data/
│   ├── raw/
│   └── processed/
├── docs/
│   ├── project_requirements.md
│   ├── snowflake_setup.md
│   └── data_ingestion.md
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
└── README.md
```

## 11. Getting Started

Clone the repository:

```bash
git clone https://github.com/Chitranjan806/retail-customer-intelligence-platform.git
cd retail-customer-intelligence-platform
```

Create a Python virtual environment:

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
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

## 12. Project Roadmap

- [x] Project initiation and development environment
- [x] Exploratory data analysis and data profiling
- [x] Snowflake infrastructure and security
- [x] Automated data ingestion and reconciliation
- [ ] dbt transformation and analytical data modelling
- [ ] SQL analytics and RFM customer segmentation
- [ ] Interactive Streamlit dashboard
- [ ] Automated testing and continuous integration
- [ ] Final documentation and project delivery

**Current status:** Active development — 4 of 9 milestones completed.

## 13. Technical Documentation

Detailed implementation decisions, architectural considerations and validation results are available in the following documents:

| Documentation | Description |
|---|---|
| [Project Requirements](docs/project_requirements.md) | Business context, objectives and technical requirements |
| [Snowflake Infrastructure](docs/snowflake_setup.md) | Cloud infrastructure, security and authentication |
| [Data Ingestion Pipeline](docs/data_ingestion.md) | Ingestion architecture, performance and reconciliation |
| [Data Profiling Notebook](notebooks/01_data_profiling.ipynb) | Exploratory analysis and data quality investigation |
| [Data Quality Reports](reports/data_quality/) | Profiling results and financial impact assessments |

## 14. Current Limitations and Future Enhancements

The platform is currently under active development. Future improvements include:

- Concurrent ingestion protection.
- Optimised repeated execution and incremental processing.
- Automated pipeline monitoring and audit logging.
- Unattended authentication and orchestration.
- Failure recovery and integration testing.
- Automated data quality testing using dbt.

## 15. Project Philosophy

This project is developed as an independent, hands-on engineering initiative focused on solving practical business and technical challenges using modern data technologies.

Rather than treating data analysis as an isolated activity, the project explores the complete data lifecycle — from raw source extraction and secure infrastructure to reliable analytical models and actionable business intelligence.

The emphasis is on understanding architectural decisions, validating implementation outcomes and delivering reproducible engineering solutions.

---

**Author:** Chitranjan Gupta

Part of the Data & AI Project Lab — an independent initiative focused on building practical, end-to-end data and AI solutions.

[GitHub Profile](https://github.com/Chitranjan806)
