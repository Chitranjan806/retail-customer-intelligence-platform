# Data Ingestion Pipeline

## 1. Overview

The ingestion pipeline extracts, validates and loads the Online Retail II dataset into the Snowflake RAW layer using a modular Python-based ELT approach.

The pipeline preserves original transaction records while introducing source lineage, batch tracking, schema standardisation and sequential idempotency.

## 2. Ingestion Architecture

| Module | Responsibility |
|---|---|
| `extract_data.py` | Excel extraction, source schema validation and row-level lineage |
| `prepare_data.py` | Data type standardisation, financial precision validation and ingestion metadata |
| `load_data.py` | Bulk loading, transactional MERGE, idempotency and reconciliation |
| `snowflake_connection.py` | Secure Snowflake connectivity |

**Data flow:**

Excel → Pandas → Data Validation → Parquet → Temporary Snowflake Table → MERGE → RAW Table

## 3. Source Lineage and Metadata

The following metadata attributes support ingestion traceability:

| Attribute | Purpose |
|---|---|
| SOURCE_FILE | Original source filename |
| SOURCE_SHEET | Source worksheet |
| SOURCE_ROW_NUMBER | Original worksheet row position |
| SOURCE_FILE_HASH | SHA-256 source file fingerprint |
| BATCH_ID | Unique ingestion batch identifier |
| INGESTED_AT | UTC batch preparation timestamp |

## 4. Idempotency Strategy

The pipeline uses a transactional MERGE operation based on three source identity attributes:

- SOURCE_FILE_HASH
- SOURCE_SHEET
- SOURCE_ROW_NUMBER

Repeated sequential execution of the same source file does not insert additional records. Original business-level duplicate candidates are deliberately preserved.

## 5. Technical Challenges and Resolutions

A PyArrow compatibility issue was identified due to mixed integer and string values within the DESCRIPTION column.

Column-level validation isolated the issue. Explicit nullable string conversion resolved the incompatibility while preserving missing values.

Monetary values were standardised using Python Decimal and Snowflake NUMBER(18,6) to prevent silent rounding during preparation.

## 6. Ingestion Performance

| Metric | Result |
|---|---:|
| Source worksheets | 2 |
| Records loaded | 1,067,371 |
| Target table columns | 14 |
| Bulk loading chunks | 11 |
| Extraction time | 88.34 seconds |
| Bulk loading time | 22.75 seconds |
| Total execution time | 126.00 seconds |
| Bulk loading throughput | Approx. 46,900 records/second |
| Repeat execution time | 117.26 seconds |
| Additional records on repeat execution | 0 |

These measurements represent observed execution results rather than controlled performance benchmarks.

## 7. Data Reconciliation

Post-ingestion validation confirmed agreement across all 17 compared profiling and financial metrics.

| Validation | Result |
|---|---:|
| Total records | 1,067,371 |
| Missing customer IDs | 243,007 |
| Missing descriptions | 4,382 |
| Duplicate candidates | 34,335 |
| Duplicate transaction value | £431,716.87 |
| Total raw transaction value | £19,287,250.57 |
| Financial discrepancy | £0.00 |
| Baseline reconciliation | 17/17 passed |
| Sequential idempotency | PASSED |

The raw transaction value does not represent final business revenue.

## 8. Pipeline Execution

From the project root, activate the Python virtual environment and execute:

```powershell
python src/load_data.py
```

The pipeline requires configured Snowflake credentials, the encrypted RSA private key, its passphrase and the source Excel dataset.

## 9. Current Limitations and Future Enhancements

- Concurrent ingestion protection is not implemented.
- Failure recovery through deliberate fault injection remains untested.
- Repeat execution performs unnecessary extraction and temporary loading.
- RSA passphrase entry currently requires manual interaction.
- Automated ingestion monitoring and audit logging remain future enhancements.

## 10. Outcome

Successfully implemented a reproducible, traceable and sequentially idempotent Python-to-Snowflake ingestion pipeline, preserving over one million source transactions and reconciling all measured data quality and financial indicators against the original profiling baseline.