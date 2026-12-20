# Dimensional Data Modelling and Customer Intelligence

## Objective

Transform validated retail transactions into business-ready datasets
for sales performance analysis, customer intelligence and BI reporting.

## Data Models

| Model | Granularity |
|---|---|
| fct_transactions | Transaction line |
| dim_customer | Customer |
| dim_product | Product |
| dim_date | Calendar date |
| mart_daily_sales | Date and country |
| mart_customer_rfm | Purchasing customer |

## Business Logic

- Gross sales, returns and net sales calculations.
- Order frequency and average order value.
- Historical RFM-based customer segmentation.
- Unknown customer handling through a dedicated dimension record.
- Duplicate sensitivity analysis without modifying source records.

## Customer Intelligence Findings

- Customers segmented: 5,852
- Total eligible customer purchase value: £17.43 million
- Champions: 1,341 customers
- Champions contribution to purchase value: 69.0%
- Customers classified as At Risk or Needs Attention: 2,339

## Data Quality and Governance

- 74 automated dbt tests across the transformation pipeline.
- 83 successful end-to-end dbt build operations.
- Financial reconciliation across analytical layers.
- Referential integrity validation.
- Analyst access restricted to the curated MARTS schema.

## Limitations

- Customer segmentation uses historical, rule-based RFM scores.
- Monetary value represents gross eligible purchases before returns.
- Potential duplicate records are not confirmed errors.
- Distinct customer counts and ratio-based KPIs require
  recalculation at the selected reporting granularity.

## Data Lineage

![dbt Lineage](../assets/dbt/day6_lineage.png)