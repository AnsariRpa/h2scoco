-- DocFusion AI: Structured enterprise tables (Customers, Products, Support, Renewals, SLA, Usage)
-- Co-authored with CoCo

/*
=============================================================================
DocFusion AI - Enterprise Unstructured Data Intelligence Platform
Module 2: Structured Data Tables
=============================================================================
Tables:
  RAW.CUSTOMERS          - Customer master data
  RAW.PRODUCTS           - Product catalog
  RAW.CUSTOMER_PRODUCTS  - Customer-product subscriptions
  RAW.SUPPORT_CASES      - Support ticket history
  RAW.RENEWALS           - Contract renewal schedule
  RAW.SLA_METRICS        - SLA performance measurements
  RAW.PRODUCT_USAGE      - Monthly product usage telemetry
=============================================================================
*/

USE DATABASE DOCFUSION_AI;
USE SCHEMA RAW;

-- ============================================================================
-- CUSTOMERS
-- ============================================================================
CREATE OR REPLACE TABLE CUSTOMERS (
    CUSTOMER_ID         VARCHAR(20)     PRIMARY KEY,
    CUSTOMER_NAME       VARCHAR(200)    NOT NULL,
    INDUSTRY            VARCHAR(100),
    COMPANY_SIZE        VARCHAR(20),     -- SMB, MID_MARKET, ENTERPRISE
    TIER                VARCHAR(20),     -- PLATINUM, GOLD, SILVER, BRONZE
    ARR                 NUMBER(12,2),    -- Annual Recurring Revenue
    CSM_NAME            VARCHAR(100),    -- Customer Success Manager
    CSM_EMAIL           VARCHAR(200),
    REGION              VARCHAR(50),
    COUNTRY             VARCHAR(50),
    ONBOARDED_DATE      DATE,
    HEALTH_SCORE        NUMBER(3,0),     -- 0-100 legacy health score
    NPS_SCORE           NUMBER(3,0),     -- -100 to 100
    EXECUTIVE_SPONSOR   VARCHAR(200),
    PRIMARY_CONTACT     VARCHAR(200),
    CREATED_AT          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================================
-- PRODUCTS
-- ============================================================================
CREATE OR REPLACE TABLE PRODUCTS (
    PRODUCT_ID          VARCHAR(20)     PRIMARY KEY,
    PRODUCT_NAME        VARCHAR(200)    NOT NULL,
    PRODUCT_CATEGORY    VARCHAR(100),
    BASE_PRICE_MONTHLY  NUMBER(10,2),
    DESCRIPTION         VARCHAR(1000),
    TIER_REQUIRED       VARCHAR(20),     -- Minimum customer tier
    CREATED_AT          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ============================================================================
-- CUSTOMER_PRODUCTS (subscriptions)
-- ============================================================================
CREATE OR REPLACE TABLE CUSTOMER_PRODUCTS (
    SUBSCRIPTION_ID     VARCHAR(30)     PRIMARY KEY,
    CUSTOMER_ID         VARCHAR(20)     NOT NULL,
    PRODUCT_ID          VARCHAR(20)     NOT NULL,
    LICENSE_COUNT       NUMBER(6,0),
    START_DATE          DATE,
    END_DATE            DATE,
    STATUS              VARCHAR(20),     -- ACTIVE, EXPIRED, PENDING_RENEWAL
    MONTHLY_COST        NUMBER(10,2),
    CREATED_AT          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS(CUSTOMER_ID),
    FOREIGN KEY (PRODUCT_ID) REFERENCES PRODUCTS(PRODUCT_ID)
);

-- ============================================================================
-- SUPPORT_CASES
-- ============================================================================
CREATE OR REPLACE TABLE SUPPORT_CASES (
    CASE_ID             VARCHAR(20)     PRIMARY KEY,
    CUSTOMER_ID         VARCHAR(20)     NOT NULL,
    SUBJECT             VARCHAR(500),
    DESCRIPTION         VARCHAR(2000),
    SEVERITY            VARCHAR(10),     -- P1, P2, P3, P4
    STATUS              VARCHAR(20),     -- OPEN, IN_PROGRESS, RESOLVED, ESCALATED
    CATEGORY            VARCHAR(100),    -- OUTAGE, BUG, FEATURE_REQUEST, QUESTION, PERFORMANCE
    CREATED_DATE        TIMESTAMP_NTZ,
    RESOLVED_DATE       TIMESTAMP_NTZ,
    RESOLUTION_HOURS    NUMBER(8,2),
    ASSIGNED_TO         VARCHAR(100),
    ESCALATED           BOOLEAN DEFAULT FALSE,
    CSAT_SCORE          NUMBER(1,0),     -- 1-5
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS(CUSTOMER_ID)
);

-- ============================================================================
-- RENEWALS
-- ============================================================================
CREATE OR REPLACE TABLE RENEWALS (
    RENEWAL_ID          VARCHAR(20)     PRIMARY KEY,
    CUSTOMER_ID         VARCHAR(20)     NOT NULL,
    CONTRACT_START      DATE,
    CONTRACT_END        DATE,
    RENEWAL_DATE        DATE,
    ARR_CURRENT         NUMBER(12,2),
    ARR_PROPOSED        NUMBER(12,2),
    STATUS              VARCHAR(30),     -- UPCOMING, IN_NEGOTIATION, AT_RISK, RENEWED, CHURNED
    RISK_LEVEL          VARCHAR(10),     -- LOW, MEDIUM, HIGH, CRITICAL
    MULTI_YEAR          BOOLEAN DEFAULT FALSE,
    NOTES               VARCHAR(1000),
    LAST_UPDATED        TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS(CUSTOMER_ID)
);

-- ============================================================================
-- SLA_METRICS
-- ============================================================================
CREATE OR REPLACE TABLE SLA_METRICS (
    SLA_ID              VARCHAR(20)     PRIMARY KEY,
    CUSTOMER_ID         VARCHAR(20)     NOT NULL,
    METRIC_MONTH        DATE,            -- First of month
    UPTIME_PCT          NUMBER(6,3),     -- e.g., 99.950
    TARGET_UPTIME_PCT   NUMBER(6,3),     -- SLA target
    SLA_BREACH          BOOLEAN DEFAULT FALSE,
    P1_RESPONSE_AVG_MIN NUMBER(6,0),     -- Avg P1 response time in minutes
    P1_TARGET_MIN       NUMBER(6,0),     -- SLA target for P1 response
    P2_RESPONSE_AVG_MIN NUMBER(6,0),
    P2_TARGET_MIN       NUMBER(6,0),
    INCIDENTS_TOTAL     NUMBER(4,0),
    INCIDENTS_P1        NUMBER(4,0),
    CREDITS_ISSUED      NUMBER(10,2),    -- SLA credits issued
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS(CUSTOMER_ID)
);

-- ============================================================================
-- PRODUCT_USAGE
-- ============================================================================
CREATE OR REPLACE TABLE PRODUCT_USAGE (
    USAGE_ID            VARCHAR(30)     PRIMARY KEY,
    CUSTOMER_ID         VARCHAR(20)     NOT NULL,
    PRODUCT_ID          VARCHAR(20)     NOT NULL,
    USAGE_MONTH         DATE,            -- First of month
    ACTIVE_USERS        NUMBER(6,0),
    LICENSED_USERS      NUMBER(6,0),
    API_CALLS           NUMBER(12,0),
    STORAGE_GB          NUMBER(10,2),
    COMPUTE_HOURS       NUMBER(10,2),
    ADOPTION_PCT        NUMBER(5,2),     -- ACTIVE_USERS / LICENSED_USERS * 100
    FEATURE_ADOPTION    VARIANT,         -- JSON of feature usage
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS(CUSTOMER_ID),
    FOREIGN KEY (PRODUCT_ID) REFERENCES PRODUCTS(PRODUCT_ID)
);
