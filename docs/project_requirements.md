# Retail Sales & Customer Intelligence Platform

> **Project requirements and delivery record** | Version 1.0 | Status: In development

| Project detail | Description |
|---|---|
| Project owner | Chitranjan Kumar Gupta |
| Project type | End-to-end analytics engineering and business intelligence |
| Start | December 2026 |
| Repository | [retail-customer-intelligence-platform](https://github.com/Chitranjan806/retail-customer-intelligence-platform) |
| Primary technologies | Python, Snowflake, SQL, dbt Core, Streamlit |
| Dataset | UCI Online Retail II |

## 1. Business context and problem statement

This portfolio project simulates an international online retailer seeking to replace fragmented, manual reporting with a centralised and reproducible analytics platform. Business stakeholders need consistent visibility into sales, customer purchasing behaviour, product performance, geographic markets and returns.

The proposed solution will transform historical transaction records into governed analytical datasets and deliver interactive insights through a business intelligence application. The project is a simulated business engagement using public historical data, not a deployment for an actual client.

## 2. Project objectives

- Establish a reproducible cloud-based data ingestion and transformation pipeline.
- Provide consistent, documented business KPIs through a shared analytical data model.
- Identify valuable customer segments and historical purchasing patterns using RFM analysis.
- Evaluate product, market, seasonal and cancellation trends.
- Establish automated data quality checks and traceable processing outcomes.
- Deliver a usable interactive dashboard, technical documentation and evidence-based recommendations.

## 3. Stakeholders and intended users

| Stakeholder | Information needs |
|---|---|
| Executive management | Revenue trends, growth and overall business performance |
| Sales and marketing | Customer segments, repeat purchases and inactive customers |
| Product and commercial teams | Product demand, geographic performance and returns |
| Analytics and data engineering | Reliable pipelines, data quality, lineage and reproducibility |

## 4. Business requirements

| ID | Requirement | Priority | Acceptance criteria |
|---|---|---|---|
| BR-01 | Sales performance monitoring | High | Display gross and net sales, order count, average order value and monthly trends, with documented definitions. |
| BR-02 | Customer value analysis | High | Identify high-value customers using observed purchase frequency and monetary contribution. |
| BR-03 | RFM customer segmentation | High | Produce reproducible recency, frequency and monetary scores and documented segment assignments for identifiable customers. |
| BR-04 | Customer retention and inactivity | High | Report repeat purchase rates and inactivity relative to a defined historical reference date. |
| BR-05 | Product and market performance | High | Rank products and countries by sales and units, with filters for reporting period and market. |
| BR-06 | Returns and cancellations | Medium | Report cancellation/return indicators and their effect on net sales, without double counting. |
| BR-07 | Seasonal purchasing patterns | Medium | Visualise monthly and seasonal patterns and identify incomplete reporting periods. |
| BR-08 | Data quality and reliability | High | Report missing identifiers, invalid values, duplicate candidates, rejected records and pipeline run outcomes. |

## 5. KPI definitions

Definitions below are proposed and will be validated during data exploration. All monetary values are in GBP unless otherwise stated.

| KPI | Proposed calculation / rule |
|---|---|
| Gross sales | Sum of quantity × unit price for eligible positive, non-cancelled sales lines. |
| Net sales | Gross sales less eligible return/cancellation value; negative adjustments counted once. |
| Total orders | Distinct eligible non-cancelled purchase invoice IDs. |
| Unique customers | Distinct non-null customer IDs associated with eligible purchases. |
| Average order value | Gross sales divided by eligible purchase orders; undefined if denominator is zero. |
| Monthly sales growth | (Current month net sales − previous month net sales) / previous month net sales; undefined when prior sales are zero or unavailable. Flag incomplete months. |
| Repeat purchase rate | Customers with at least two eligible orders divided by identifiable purchasing customers in the selected observation period. |
| Cancellation rate | Distinct cancellation invoice IDs divided by distinct eligible purchase and cancellation invoice IDs; a cancellation-event share, not necessarily a matched order-return rate. |
| Recency | Days from a fixed historical reference date to a customer's last eligible purchase. |
| Frequency | Distinct eligible purchase invoices per customer in the observation window. |
| Monetary value | Customer-level net sales over the observation window, using eligible attributable adjustments. |

Customer-level metrics exclude missing customer identifiers; overall sales metrics retain otherwise valid anonymous transactions. RFM thresholds and inactivity criteria will be documented after profiling. Historical inactivity must not be interpreted as current customer churn.

## 6. Data source and constraints

**Source:** [UCI Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii)

The dataset contains approximately 1.067 million historical transaction lines from a UK-based online retailer, covering December 2009 to December 2011. The source workbook contains two annual sheets. Actual row counts, date coverage and column names will be confirmed during ingestion.

| Source field | Description |
|---|---|
| Invoice | Invoice identifier; may indicate a cancellation |
| StockCode | Product identifier |
| Description | Product description |
| Quantity | Transaction line quantity |
| InvoiceDate | Transaction date and time |
| Price | Unit price in GBP |
| Customer ID | Customer identifier; may be missing |
| Country | Customer country |

**Data handling requirements:** Preserve original files locally; retain raw records and source lineage; distinguish cancellations from invalid records; investigate duplicate candidates rather than automatically deleting them; document missing values, exclusions and reconciliation totals. Do not commit raw datasets or secrets to GitHub. Follow the source dataset's licence and attribution requirements.

**Limitations:** Historical data cannot establish current market conditions. Product costs, marketing spend, delivery details and customer demographics are not available, so profit margins, marketing ROI and delivery performance are outside scope. Customer segmentation is descriptive rather than predictive.

## 7. Project scope

| In scope | Out of scope |
|---|---|
| Batch ingestion and simulated incremental loading | Real-time streaming |
| Snowflake warehouse and analytical schemas | Multi-cloud production infrastructure |
| SQL dimensional modelling and dbt transformations | Deep learning and generative AI |
| Sales, product, geographic and customer analytics | Demand forecasting and recommendation engines |
| RFM segmentation and historical retention analysis | Predictive churn modelling |
| Data quality tests and pipeline monitoring | Profit margin analysis |
| Interactive dashboard and documented findings | Enterprise production SLA or operational support |
| Version control and basic continuous integration | Full enterprise deployment and security certification |

## 8. Technology stack and rationale

| Technology | Role | Rationale |
|---|---|---|
| Python | Source extraction, validation and batch loading | Reusable ingestion scripts and automation |
| Pandas / openpyxl | Excel parsing and exploratory profiling | Inspect the source workbook and data quality |
| Snowflake | Cloud data warehouse and analytical compute | Practise cloud storage, compute management, SQL and access control |
| SQL | Business logic and dimensional modelling | Reproducible, warehouse-native calculations |
| dbt Core / dbt-snowflake | Transformation, testing, lineage and documentation | Modular, version-controlled analytics engineering |
| Streamlit | Interactive analytics application | Deliver insights through a usable Python interface |
| Plotly | Charts and interactive visualisations | Support exploration and business communication |
| Pytest | Python unit tests | Validate ingestion and business logic |
| Git / GitHub | Source control and documentation | Maintain an auditable development history |
| GitHub Actions | Continuous integration | Automate selected tests and code checks |

Snowflake is selected for enterprise analytics engineering practice, not because this dataset exceeds local processing capacity. The historical workbook will be loaded in batches to simulate incremental processing; the project does not claim to consume a live retail feed. Exact package versions and cloud account configuration will be recorded during implementation.

## 9. Proposed system architecture

```mermaid
flowchart TD
    A[UCI Online Retail II workbook] --> B[Python ingestion and validation]
    B --> C[Snowflake RAW schema]
    C --> D[dbt staging models]
    D --> E[dbt analytical marts]
    E --> F[Sales and customer analytics]
    F --> G[Streamlit and Plotly dashboard]
    D --> H[Data quality tests]
    E --> H
    B --> I[Ingestion audit records]
    I --> G
    H --> G
```

The pipeline follows an ELT approach: extract and load source data into Snowflake, then transform it primarily within the warehouse using dbt. Lightweight source validation precedes loading.

### Proposed analytical data model

| Model | Grain / purpose |
|---|---|
| Raw retail transactions | One source workbook row, retaining sheet and row lineage |
| Staging retail transactions | One standardised source transaction line |
| Fact retail transactions | One eligible transaction line, including classified adjustments |
| Dimension customer | One identifiable customer ID |
| Dimension product | One product code, with documented description selection |
| Dimension date | One calendar date |
| Dimension country | One standardised country |
| Mart monthly sales | One month and market (or documented aggregation grain) |
| Mart customer RFM | One identifiable customer per reference date |
| Mart data quality | One run and quality check |

Model names, keys and grains are provisional until source profiling is complete. A source row identifier will be retained because invoice ID and product code alone may not uniquely identify transaction lines.

## 10. Technical requirements

| ID | Requirement | Acceptance criteria |
|---|---|---|
| TR-01 | Automated ingestion | A documented Python command loads both source sheets and records row counts and batch metadata. |
| TR-02 | Centralised storage | Snowflake contains logically separated raw, staging and analytical layers. |
| TR-03 | Dimensional modelling | Models have explicit grains, keys and documented relationships. |
| TR-04 | Modular transformations | dbt builds staging and analytical models with source references and lineage. |
| TR-05 | Data quality testing | Tests cover applicable null, uniqueness, relationship and business-rule checks; exceptions are recorded. |
| TR-06 | Interactive dashboard | Users can navigate analytical sections and apply relevant filters. |
| TR-07 | Continuous integration | GitHub Actions executes selected Python tests and validation checks without exposing credentials. |
| TR-08 | Incremental loading | Re-running an already loaded batch does not introduce additional rows; new batches are tracked and reconciled. |
| TR-09 | Auditability | Ingestion records include batch ID, source identity, timestamp, counts and execution status. |
| TR-10 | Reproducibility | A documented setup procedure and dependency specification enable another developer to run the project with their own credentials. |

## 11. Non-functional requirements

- **Security:** Store credentials outside source control; use scoped warehouse permissions and a read-only dashboard role where practical.
- **Reliability:** Capture failures, preserve source data and support safe reruns.
- **Maintainability:** Separate ingestion, transformations, tests and application code; document non-obvious decisions.
- **Performance:** Measure ingestion, transformation and representative query times; avoid unnecessary warehouse compute.
- **Cost control:** Use an appropriately sized warehouse, auto-suspend and resource monitoring where supported. Do not assume cloud services are free.
- **Usability:** Provide clear metric labels, filters, units and explanations of data limitations.
- **Reproducibility:** Record dependencies, configuration examples, source version and execution instructions.

## 12. Dashboard deliverables

| Page | Planned content |
|---|---|
| Executive overview | Sales KPIs, monthly trends and market filters |
| Customer intelligence | RFM segments, customer value, repeat purchasing and inactivity |
| Product and market analytics | Product rankings, geographic sales, seasonal trends and cancellations |
| Data quality monitoring | Record counts, quality exceptions and pipeline execution history |

## 13. Implementation milestones

| Milestone | Deliverable | Status |
|---|---|---|
| M1 – Initiation | Repository, requirements, local environment and folder structure | In progress |
| M2 – Data exploration | Data profile, dictionary, quality rules and validated KPI definitions | Not started |
| M3 – Snowflake implementation | Warehouse, schemas, ingestion and audit logging | Not started |
| M4 – dbt and modelling | Staging, dimensional models, marts, tests and lineage | Not started |
| M5 – Analytics and application | RFM analysis, business KPIs and dashboard | Not started |
| M6 – Testing and delivery | CI checks, reproducibility guide, findings and demonstration | Not started |

## 14. Definition of done

- [ ] Source ingestion is reproducible and batch reruns do not duplicate records.
- [ ] Source-to-target record counts and monetary reconciliation are documented, including exclusions.
- [ ] Warehouse models, dbt lineage and KPI definitions are documented.
- [ ] Automated tests pass or known exceptions are explicitly recorded and justified.
- [ ] Dashboard metrics reconcile with independently checked analytical queries.
- [ ] RFM methodology and historical reference date are documented.
- [ ] Dashboard runs using documented setup instructions.
- [ ] GitHub repository contains code, tests, configuration examples and documentation without secrets.
- [ ] Results, limitations and recommendations are supported by analytical evidence.

---

## 15. Project results — to be completed

> This section is intentionally reserved for measured outcomes after implementation. No results have been claimed yet.

### 15.1 Data and pipeline outcomes

| Metric | Actual result | Evidence / reference |
|---|---|---|
| Source transaction rows | TBD | |
| Successfully loaded rows | TBD | |
| Eligible analytical rows | TBD | |
| Missing customer IDs | TBD | |
| Duplicate candidates | TBD | |
| Rejected or quarantined rows | TBD | |
| Ingestion runtime | TBD | |
| Transformation runtime | TBD | |
| Data quality tests passed / total | TBD | |
| Batch rerun reconciliation | TBD | |
| Warehouse compute usage / cost | TBD | |

### 15.2 Business results

| KPI | Actual result | Reporting period / evidence |
|---|---|---|
| Gross sales | TBD | |
| Net sales | TBD | |
| Total orders | TBD | |
| Unique customers | TBD | |
| Average order value | TBD | |
| Repeat purchase rate | TBD | |
| Cancellation rate | TBD | |
| RFM customer segment distribution | TBD | |

### 15.3 Key findings and recommendations

| Finding | Supporting evidence | Business implication | Recommended action |
|---|---|---|---|
| TBD | | | |

### 15.4 Technical achievements and lessons learned

- Implementation decisions and trade-offs: TBD
- Technologies and concepts learned: TBD
- Challenges and resolutions: TBD
- Performance and cost observations: TBD
- Remaining limitations and future improvements: TBD

### 15.5 Final deliverable references

- Architecture diagram: TBD
- dbt documentation and lineage: TBD
- Dashboard screenshots or demo: TBD
- Test and reconciliation results: TBD
- Final project article: TBD

## 16. References

- [UCI Online Retail II dataset](https://archive.ics.uci.edu/dataset/502/online+retail+ii)
- [Snowflake documentation](https://docs.snowflake.com/)
- [dbt documentation](https://docs.getdbt.com/)
- [Streamlit documentation](https://docs.streamlit.io/)
- [Plotly Python documentation](https://plotly.com/python/)
- [GitHub Actions documentation](https://docs.github.com/en/actions)

## 17. Document change log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-01 | Initial business and technical requirements, proposed architecture, scope and results template |
