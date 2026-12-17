# dbt Transformation and Data Modelling

## 1. Overview

The analytics engineering layer transforms raw retail transactions into structured, validated and business-enriched datasets using dbt Core and Snowflake.

The transformation framework preserves original transaction records while introducing deterministic identifiers, business classifications, financial metrics and customer analytics eligibility rules.

## 2. Technology and Environment

| Component | Configuration |
|---|---|
| Python | 3.12.4 |
| dbt Core | 1.10.23 |
| dbt Snowflake | 1.10.8 |
| Virtual environment | `.venv-dbt` |
| Snowflake role | RETAIL_TRANSFORMER |
| Target schema | STAGING |
| Authentication | Encrypted RSA key pair |
| Concurrent threads | 4 |

An isolated Python environment was introduced to prevent dependency conflicts with the existing data ingestion pipeline.

## 3. Transformation Architecture

The transformation framework consists of three logical stages:

| Layer | Resource | Responsibility |
|---|---|---|
| Source | retail_transactions | Original transactional data |
| Staging | stg_retail_transactions | Standardisation, technical identifiers and quality flags |
| Intermediate | int_retail_transactions | Business classification, duplicate identification and financial metrics |

The staging and intermediate models are materialised as Snowflake views within the STAGING schema.

The analytical MARTS layer will be implemented in the subsequent project phase.

## 4. Business Transformation Rules

The transformation logic incorporates findings from the initial data profiling investigation.

| Data quality challenge | Implemented treatment |
|---|---|
| Missing customer IDs | Preserve records and exclude from RFM eligibility |
| Missing descriptions | Preserve and flag |
| Duplicate candidates | Identify using window functions without removing records |
| Cancellation transactions | Classify separately |
| Negative quantities | Identify potential inventory adjustments |
| Positive-quantity cancellations | Flag as cancellation anomalies |
| Zero prices | Classify separately |
| Negative prices | Identify potential accounting adjustments |
| Special stock codes | Classify through reference mappings and pattern-based rules |
| Financial precision | Preserve fixed-precision monetary values |

Business-level duplicate candidates remain included in baseline analytical metrics to support subsequent sensitivity analysis.

## 5. Reference Data Management

A version-controlled dbt seed containing 14 special stock-code mappings supports product classification.

The reference dataset distinguishes shipping charges, discounts, manual adjustments, banking charges, marketplace fees, accounting adjustments and other special transaction categories.

Reference data is maintained separately from transformation SQL to improve transparency, maintainability and reproducibility.

## 6. Business Metric Definitions

| Metric | Definition |
|---|---|
| Gross Sales | Positive eligible merchandise transaction value |
| Return Value | Absolute value of eligible merchandise cancellations |
| Net Sales | Gross sales minus return value |
| RFM Purchase Value | Eligible purchase value attributable to identified customers |

These metrics represent merchandise-focused analytical definitions rather than formal accounting revenue recognition.

Potential merchandise and unclassified stock codes are excluded from sales metrics pending further review.

## 7. Automated Data Quality Testing

The framework implements generic and singular dbt tests covering completeness, uniqueness, financial integrity, reference data integrity and business logic consistency.

| Test category | Tests passed |
|---|---:|
| RAW source tests | 9 |
| Staging generic tests | 10 |
| Staging singular tests | 3 |
| Reference seed tests | 3 |
| Intermediate generic tests | 12 |
| Intermediate singular tests | 5 |
| **Total** | **42** |

Custom SQL tests dynamically validate record preservation, financial reconciliation, duplicate classification, net sales consistency and RFM eligibility.

## 8. Execution Results

| Performance indicator | Observed result |
|---|---:|
| Source dataset records | 1,067,371 |
| Transformation models | 2 |
| Reference seeds | 1 |
| Reference mapping records | 14 |
| Automated data quality tests | 42 |
| Total executable resources | 45 |
| Successful resources | 45 |
| Failed resources | 0 |
| Skipped resources | 0 |
| Test success rate | 100% |
| Build execution time | 8.57 seconds |

The execution duration represents an observed dbt build result rather than a controlled performance benchmark.

## 9. Technical Challenges and Resolutions

| Challenge | Resolution |
|---|---|
| SSL certificate verification failure during installation | Selected an alternative dbt release series without disabling SSL verification |
| Snowflake Connector dependency conflict | Created an isolated dbt virtual environment |
| Windows Python interpreter discovery | Used the existing virtual environment interpreter |
| Secure database authentication | Reused encrypted RSA key-pair authentication |
| Default dbt example model test failure | Removed generated example resources |
| Unused model configuration | Aligned project configuration with implemented resources |

## 10. Pipeline Execution

Activate the analytics engineering environment:

```powershell
.\.venv-dbt\Scripts\Activate.ps1
```

After configuring the required authentication environment variables, validate connectivity:

```powershell
dbt debug --project-dir dbt
```

Execute the complete transformation and testing workflow:

```powershell
dbt build --project-dir dbt
```

Generate and serve interactive documentation:

```powershell
dbt docs generate --project-dir dbt
dbt docs serve --project-dir dbt --port 8080
```

## 11. Current Limitations and Future Enhancements

- dbt Core 1.10 is deprecated and requires migration to a supported release.
- Business classifications remain provisional.
- Duplicate candidates require analytical sensitivity assessment.
- Aggregate business KPI baselines require explicit recording and review.
- Automated tests validate selected integrity characteristics rather than exhaustive correctness.
- Analytical marts, dimensional modelling and RFM segmentation remain subsequent deliverables.
- Continuous integration and unattended authentication remain future enhancements.

## 12. Outcome

Successfully implemented a modular analytics engineering framework using dbt and Snowflake, incorporating business-driven transformations, reference data management, deterministic transaction identifiers and 42 automated data quality controls.

The framework establishes a validated transformation foundation for subsequent retail sales analytics and customer intelligence.