-- 01 | Infrastructure provisioning
-- Run first with an administrative user. IF NOT EXISTS does not change existing objects.

-- Inspect the current Snowflake session

SELECT
    CURRENT_VERSION() AS snowflake_version,
    CURRENT_REGION() AS cloud_region,
    CURRENT_ROLE() AS active_role,
    CURRENT_WAREHOUSE() AS active_warehouse,
    CURRENT_DATABASE() AS active_database,
    CURRENT_SCHEMA() AS active_schema;


-- Inspect existing virtual warehouses
SHOW WAREHOUSES;


-- ============================================
-- Resource Monitor Configuration
-- ============================================

USE ROLE ACCOUNTADMIN;

CREATE RESOURCE MONITOR IF NOT EXISTS RETAIL_MONITOR
    WITH CREDIT_QUOTA = 20
    FREQUENCY = MONTHLY
    START_TIMESTAMP = IMMEDIATELY
    TRIGGERS
        ON 75 PERCENT DO NOTIFY
        ON 90 PERCENT DO SUSPEND
        ON 100 PERCENT DO SUSPEND_IMMEDIATE;

-- Inspect existing resource monitors
SHOW RESOURCE MONITORS;


-- ============================================
-- Virtual Warehouse Configuration
-- ============================================

USE ROLE ACCOUNTADMIN;

CREATE WAREHOUSE IF NOT EXISTS RETAIL_WH
    WITH
    WAREHOUSE_TYPE = 'STANDARD'
    WAREHOUSE_SIZE = 'X-SMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    RESOURCE_MONITOR = RETAIL_MONITOR
    COMMENT = 'Compute warehouse for Retail Customer Intelligence Platform';


SHOW WAREHOUSES LIKE 'RETAIL_WH';

USE WAREHOUSE RETAIL_WH;

SELECT CURRENT_WAREHOUSE() AS active_warehouse;


-- ============================================
-- Database Configuration
-- ============================================

USE ROLE SYSADMIN;

CREATE DATABASE IF NOT EXISTS RETAIL_INTELLIGENCE_DB
    COMMENT = 'Central data warehouse for retail sales and customer intelligence';

USE DATABASE RETAIL_INTELLIGENCE_DB;


-- ============================================
-- Schema Configuration
-- ============================================

CREATE SCHEMA IF NOT EXISTS RAW
    COMMENT = 'Original source data and ingestion metadata';

CREATE SCHEMA IF NOT EXISTS STAGING
    COMMENT = 'Standardised, validated and classified transactional data';

CREATE SCHEMA IF NOT EXISTS MARTS
    COMMENT = 'Business-ready fact tables, dimensions and analytical models';


SHOW SCHEMAS IN DATABASE RETAIL_INTELLIGENCE_DB;
