-- PREPARE THE ACCOUNT
-- Run this first, before AI_SECURITY.sql and QUOTA.sql.
-- Safe to rerun: it only creates what is missing and never replaces anything.
-- If you change a name here, change it in snowflake.yml, config.json, QUOTA.sql and AI_SECURITY.sql too.

--------------------------------------------------
-- DATABASE AND SCHEMAS
use role SYSADMIN;

--UTIL_DB stores all the admin objects. Tweak retention as needed.
create database if not exists UTIL_DB DATA_RETENTION_TIME_IN_DAYS = 1;


--Schemas used
create schema if not exists UTIL_DB.COSTS with managed access;
create schema if not exists UTIL_DB.STREAMLIT with managed access;

--------------------------------------------------
-- WAREHOUSES
-- TWEAK PARAMETERS AS NEEDED.
-- Standard edition: set MAX_CLUSTER_COUNT to 1 and remove ENABLE_QUERY_ACCELERATION (both need Enterprise).
-- The AI_WH warehouse is used by the AI users, and the REPORTS_WH warehouse is used by the Streamlit report.

create warehouse if not exists REPORTS_WH
    WAREHOUSE_SIZE = XSMALL
    AUTO_SUSPEND = 60
    AUTO_RESUME = true
    INITIALLY_SUSPENDED = true
    WAREHOUSE_TYPE = 'STANDARD'
    GENERATION = '2'
    ENABLE_QUERY_ACCELERATION = false
    MIN_CLUSTER_COUNT = 1
    MAX_CLUSTER_COUNT = 5
    SCALING_POLICY = 'STANDARD'
    STATEMENT_TIMEOUT_IN_SECONDS = 7200;

create warehouse if not exists AI_WH
    WAREHOUSE_SIZE = XSMALL
    AUTO_SUSPEND = 60
    AUTO_RESUME = true
    INITIALLY_SUSPENDED = true
    WAREHOUSE_TYPE = 'STANDARD'
    GENERATION = '2'
    ENABLE_QUERY_ACCELERATION = false
    MIN_CLUSTER_COUNT = 1
    MAX_CLUSTER_COUNT = 5
    SCALING_POLICY = 'STANDARD'
    STATEMENT_TIMEOUT_IN_SECONDS = 7200;

--------------------------------------------------
-- SYSADMIN ACCESS
-- SYSADMIN owns the app and the quota.
use role ACCOUNTADMIN;

grant imported privileges on database SNOWFLAKE to role SYSADMIN;

-- Snowflake's built-in compute pool is granted to PUBLIC by default
-- Granted here if it was removed from PUBLIC.
grant usage on compute pool SYSTEM_COMPUTE_POOL_CPU to role SYSADMIN;

--------------------------------------------------
-- CHECK
use role SYSADMIN;
use warehouse REPORTS_WH;

show schemas in database UTIL_DB; -- COSTS and STREAMLIT: options column shows MANAGED ACCESS
show warehouses like '%_WH'; -- REPORTS_WH and AI_WH
select max(USAGE_DATE) as LATEST_USAGE from SNOWFLAKE.ACCOUNT_USAGE.METERING_DAILY_HISTORY; -- runs without an error
show parameters like 'CORTEX_ENABLED_CROSS_REGION' in account; -- sets the AI Credit price: global or regional
