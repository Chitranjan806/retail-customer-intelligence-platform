# Snowflake Infrastructure & Security

## Overview

Snowflake serves as the central cloud data warehouse for the Retail Customer Intelligence Platform. The infrastructure is designed to support scalable data ingestion, business-driven transformations and analytical reporting while maintaining security, reproducibility and cost efficiency.

## Infrastructure Configuration

| Component | Configuration |
|---|---|
| Cloud Provider | AWS |
| Region | EU Central (Frankfurt) |
| Database | RETAIL_INTELLIGENCE_DB |
| Virtual Warehouse | RETAIL_WH |
| Warehouse Size | X-Small |
| Auto-Suspend | 60 seconds |
| Auto-Resume | Enabled |
| Resource Monitor | RETAIL_MONITOR |
| Monthly Credit Quota | 20 credits |

## Data Architecture

The platform follows a three-layer data architecture.

```mermaid
flowchart TD
    A["Source Data"] --> B["Python Ingestion"]
    B --> C["RAW"]
    C --> D["STAGING"]
    D --> E["MARTS"]
    E --> F["Streamlit Dashboard"]
```

- **RAW:** Original source records and ingestion metadata.
- **STAGING:** Standardised, validated and classified transactions using dbt.
- **MARTS:** Business-ready fact tables, dimensions and analytical models.

The infrastructure is established. Data ingestion and downstream transformations are planned for subsequent implementation phases.

## Role-Based Access Control

Three custom roles enforce the principle of least privilege and separation of responsibilities.

| Role | Responsibility |
|---|---|
| RETAIL_ENGINEER | Raw data ingestion and management |
| RETAIL_TRANSFORMER | Data transformation and analytical modelling |
| RETAIL_ANALYST | Read-only access to analytical models |

## Secure Authentication

Python-to-Snowflake connectivity uses encrypted 2048-bit RSA key-pair authentication instead of password-based authentication.

- The public key is registered with the Snowflake user.
- The encrypted private key is stored locally.
- The passphrase is collected securely at runtime.
- Environment variables manage account-specific configurations.
- Authentication files are excluded from version control.

## Reproducing the Infrastructure

1. Install the project dependencies from `requirements.txt`.
2. Execute the infrastructure and permission scripts in `sql/infrastructure/` in numerical order, following the included instructions.
3. Generate an RSA key pair using `src/generate_keys.py`.
4. Register the public key with the Snowflake user.
5. Configure a local `.env` file using `.env.example`.
6. Test connectivity using `src/snowflake_connection.py`.

## Implementation Results

| Validation | Status |
|---|---|
| Dedicated compute infrastructure | Passed |
| Resource monitor configuration | Passed |
| Three-layer database architecture | Passed |
| RSA key-pair authentication | Passed |
| Python-to-Snowflake connectivity | Passed |
| Engineer RAW table creation | Passed |
| Engineer RAW read and write access | Passed |
| Transformer RAW read access | Passed |
| Transformer RAW write restriction | Passed |
| Analyst RAW access restriction | Passed |
| RBAC test table cleanup | Passed |

STAGING and MARTS table-level permissions will be validated during the transformation phase.

## References

- [Snowflake Documentation](https://docs.snowflake.com/)
- [Key-Pair Authentication](https://docs.snowflake.com/en/user-guide/key-pair-auth)
- [Access Control Overview](https://docs.snowflake.com/en/user-guide/security-access-control-overview)
- [Resource Monitors](https://docs.snowflake.com/en/user-guide/resource-monitors)
- [Python Connector](https://docs.snowflake.com/en/developer-guide/python-connector/python-connector)