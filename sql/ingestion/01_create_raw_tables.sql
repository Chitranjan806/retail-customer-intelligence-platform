-- ============================================
-- Retail Customer Intelligence Platform
-- RAW Layer: Transaction Table
-- ============================================

USE ROLE RETAIL_ENGINEER;
USE SECONDARY ROLES NONE;
USE WAREHOUSE RETAIL_WH;
USE DATABASE RETAIL_INTELLIGENCE_DB;
USE SCHEMA RAW;

CREATE TABLE IF NOT EXISTS RETAIL_TRANSACTIONS (

    -- Original source attributes
    INVOICE             VARCHAR NOT NULL,
    STOCK_CODE          VARCHAR NOT NULL,
    DESCRIPTION         VARCHAR,
    QUANTITY            NUMBER(38,0) NOT NULL,
    INVOICE_DATE        TIMESTAMP_NTZ NOT NULL,
    UNIT_PRICE          NUMBER(18,6) NOT NULL,
    CUSTOMER_ID         VARCHAR,
    COUNTRY             VARCHAR NOT NULL,

    -- Ingestion metadata
    SOURCE_FILE         VARCHAR NOT NULL,
    SOURCE_SHEET        VARCHAR NOT NULL,
    SOURCE_ROW_NUMBER   NUMBER(38,0) NOT NULL,
    SOURCE_FILE_HASH    VARCHAR(64) NOT NULL,
    BATCH_ID            VARCHAR(36) NOT NULL,
    INGESTED_AT         TIMESTAMP_NTZ NOT NULL
                        DEFAULT CURRENT_TIMESTAMP()

)
COMMENT = 'Raw Online Retail II transactions with source lineage and ingestion metadata';