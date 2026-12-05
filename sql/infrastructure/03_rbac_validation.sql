-- 03 | RBAC validation
-- Run sequentially, one section at a time, after assigning the roles.
-- Expected-failure statements are commented out; execute them individually
-- under the indicated role, then continue with the next section.
-- Use a dedicated test table. If it already exists, stop and inspect it.

-- Schema access: engineer
USE ROLE RETAIL_ENGINEER;
USE SECONDARY ROLES NONE;

USE WAREHOUSE RETAIL_WH;
USE DATABASE RETAIL_INTELLIGENCE_DB;
USE SCHEMA RAW;

SELECT
    CURRENT_ROLE(),
    CURRENT_WAREHOUSE(),
    CURRENT_DATABASE(),
    CURRENT_SCHEMA();

-- Schema access: transformer
USE ROLE RETAIL_TRANSFORMER;

USE SCHEMA RETAIL_INTELLIGENCE_DB.STAGING;

SELECT CURRENT_ROLE(), CURRENT_SCHEMA();

USE SCHEMA RETAIL_INTELLIGENCE_DB.MARTS;

SELECT CURRENT_ROLE(), CURRENT_SCHEMA();

-- Schema access: analyst
USE ROLE RETAIL_ANALYST;

USE SCHEMA RETAIL_INTELLIGENCE_DB.MARTS;

SELECT CURRENT_ROLE(), CURRENT_SCHEMA();

-- Negative test (as RETAIL_ANALYST): expected access denial.
-- USE SCHEMA RETAIL_INTELLIGENCE_DB.RAW;

-- Table access: engineer (expected success)
USE ROLE RETAIL_ENGINEER;
USE SECONDARY ROLES NONE;
USE WAREHOUSE RETAIL_WH;
USE SCHEMA RETAIL_INTELLIGENCE_DB.RAW;

CREATE TABLE RBAC_TEST (
    ID INTEGER,
    DESCRIPTION VARCHAR(100)
);

INSERT INTO RBAC_TEST
VALUES (1, 'Access validation test');

SELECT * FROM RBAC_TEST;

-- Table access: transformer (expected read success)
USE ROLE RETAIL_TRANSFORMER;
USE SECONDARY ROLES NONE;

SELECT *
FROM RETAIL_INTELLIGENCE_DB.RAW.RBAC_TEST;

-- Negative test (as RETAIL_TRANSFORMER): expected write denial.
-- INSERT INTO RETAIL_INTELLIGENCE_DB.RAW.RBAC_TEST
-- VALUES (2, 'Unauthorised write test');

-- Negative test (as RETAIL_ANALYST): expected read denial.
USE ROLE RETAIL_ANALYST;
USE SECONDARY ROLES NONE;
-- SELECT *
-- FROM RETAIL_INTELLIGENCE_DB.RAW.RBAC_TEST;

-- Cleanup: run only after successful creation of the dedicated test table.
USE ROLE RETAIL_ENGINEER;

DROP TABLE IF EXISTS
    RETAIL_INTELLIGENCE_DB.RAW.RBAC_TEST;
