# Retail Sales & Customer Intelligence Platform

## 1. Business Context

An online retail company wants to replace fragmented, manual reporting with a centralised analytics platform. The platform will transform raw transaction data into reliable business insights, helping decision-makers understand sales performance, customer behaviour and growth opportunities.

This project demonstrates an end-to-end analytics engineering workflow, from data ingestion to an interactive dashboard.

## 2. Business Requirements

| ID | Requirement |
|---|---|
| BR-01 | Monitor revenue, order volume, average order value and sales trends. |
| BR-02 | Identify high-value customers and repeat purchasing behaviour. |
| BR-03 | Segment customers using Recency, Frequency and Monetary (RFM) analysis. |
| BR-04 | Identify inactive customers and customer retention patterns. |
| BR-05 | Analyse product performance, geographical markets and seasonality. |
| BR-06 | Understand returns and cancellations. |
| BR-07 | Monitor data quality and pipeline reliability. |

## 3. Dataset

**Source:** [UCI Online Retail II](https://archive.ics.uci.edu/dataset/502/online+retail+ii)

- **Period:** December 2009 – December 2011
- **Records:** 1,067,371 retail transaction lines
- **Format:** Excel
- **Currency:** GBP
- **Description:** Historical transactions from a UK-based online retailer serving domestic and international customers.

| Field | Description |
|---|---|
| Invoice | Invoice identifier |
| StockCode | Product identifier |
| Description | Product description |
| Quantity | Number of units |
| InvoiceDate | Transaction date and time |
| Price | Unit price in GBP |
| Customer ID | Customer identifier |
| Country | Customer's country |

The dataset includes missing customer IDs, cancellations and returns. It does not contain product costs, so profit margins cannot be calculated reliably.

## 4. Project Scope

**In scope**

- Automated data ingestion and simulated incremental batch loading.
- Cloud data warehousing, SQL transformations and dimensional modelling.
- Data quality checks and automated testing.
- Sales, product, market and customer analytics, including RFM segmentation.
- Interactive dashboard and actionable business insights.

**Out of scope**

- Real-time streaming, demand forecasting and recommendation systems.
- Deep learning and generative AI.
- Profit margin analysis.

## 5. Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data ingestion, profiling and validation |
| Snowflake | Cloud data storage and analytical processing |
| SQL | Data modelling and business metric calculations |
| dbt Core | Data transformation, testing and lineage |
| Streamlit | Interactive analytics dashboard |
| Plotly | Charts and visualisations |
| Pytest | Automated Python tests |
| Git & GitHub | Version control and documentation |
| GitHub Actions | Continuous integration and automated checks |

Snowflake and dbt are used to demonstrate enterprise analytics engineering practices, rather than because the dataset requires cloud-scale processing.

## 6. Architecture

The project follows an ELT (Extract, Load, Transform) architecture. Python loads the source data into Snowflake, dbt transforms it into analytics-ready tables, and Streamlit presents the resulting insights.

```mermaid
flowchart TD
    A[UCI Online Retail II] --> B[Python ingestion]
    B --> C[Snowflake: Raw data]
    C --> D[Snowflake: Staging models]
    D --> E[Snowflake: Analytical marts]
    E --> F[Streamlit and Plotly dashboard]
    G[dbt transformations and tests] -.-> D
    G -.-> E
    H[GitHub Actions] -.-> G
    H -.-> B
```

## 7. Data Modelling

A proposed star schema will organise transactional data for efficient analysis.

| Model | Description |
|---|---|
| `fact_sales` | One row per transaction line, including quantity, unit price, sales amount and cancellation indicators |
| `dim_customer` | Customer identifiers and available customer attributes |
| `dim_product` | Product identifiers and standardised descriptions |
| `dim_date` | Calendar dates, months, quarters and years |
| `dim_country` | Country identifiers and names |
| `mart_customer_rfm` | Customer-level recency, frequency, monetary value and segment |
| `mart_sales_summary` | Aggregated sales metrics for dashboard reporting |

The final model and key definitions will be validated during data exploration. Returns and cancellations will be handled explicitly, and records without customer IDs will be retained for applicable sales analyses.

## 8. Project Results

## 9. References

- [UCI Online Retail II dataset](https://archive.ics.uci.edu/dataset/502/online+retail+ii)
- [Python documentation](https://docs.python.org/3/)
- [Snowflake documentation](https://docs.snowflake.com/)
- [dbt documentation](https://docs.getdbt.com/)
- [Streamlit documentation](https://docs.streamlit.io/)
- [Plotly documentation](https://plotly.com/python/)
- [Pytest documentation](https://docs.pytest.org/)
- [GitHub Actions documentation](https://docs.github.com/en/actions)
