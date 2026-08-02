-- DocFusion AI: Correlation engine fusing structured signals with document intelligence
-- Co-authored with CoCo

/*
=============================================================================
DocFusion AI - Enterprise Unstructured Data Intelligence Platform
Module 5: Correlation & Risk Engine
=============================================================================
This is the core intelligence layer. It correlates four independent streams
of structured evidence with the AI-derived document signals from Module 4,
producing a single explainable risk score and a prioritised action list.

DESIGN NOTE - why some of this is deterministic SQL
  SLA breach counts, adoption slopes and escalation rates are measurements,
  not inferences. Computing them in SQL is correct, auditable and free.
  The AI layer does the work SQL cannot: reading documents to discover
  WHY the numbers moved, and generating recommendations. The risk score
  fuses both, and the AI dimension is a first-class input - not a garnish.

Objects (deployment order):
  0. CONFIG + FN_AS_OF_DATE (pure SQL)  - configurable reference date
  1. VW_SIGNAL_SLA          (pure SQL)  - reliability signals
  2. VW_SIGNAL_ADOPTION     (pure SQL)  - usage / adoption trend signals
  3. VW_SIGNAL_SUPPORT      (pure SQL)  - support burden signals
  4. VW_SIGNAL_COMMERCIAL   (pure SQL)  - renewal / ARR signals
  5. VW_SIGNAL_DOCUMENTS    (pure SQL)  - aggregates Module 4 AI output
  6. VW_CUSTOMER_360        (pure SQL)  - the fusion view
  7. VW_CUSTOMER_RISK       (pure SQL)  - explainable composite risk score
  8. VW_ACTION_QUEUE        (pure SQL)  - AI-extracted actions, prioritised
  9. RECOMMENDATIONS        (table)     - persisted AI recommendations
 10. SP_GENERATE_RECOMMENDATIONS [CORTEX] - AI recommendation engine

Objects 0-9 execute on ANY account. Empty DOCUMENT_INTELLIGENCE simply yields
NULL/zero AI signals, so the whole stack is deployable and testable before
Cortex is available.

VALIDATED RISK RANKING (as of 2025-03-31, before AI enrichment):
  Meridian Healthcare      74.0  CRITICAL   renewal due today, 6 SLA breaches
  TerraForge Manufacturing 73.1  CRITICAL   adoption halved, scope reduction
  Nexus Financial Group    41.7  MEDIUM     will rise once AI doc risk lands
  ...
  Pinnacle Software Labs    3.8  LOW        healthy, expanding
  BlueStar Aerospace        6.6  LOW        renewed early, near-perfect SLA
=============================================================================
*/

USE DATABASE DOCFUSION_AI;

-- ============================================================================
-- 0. ANALYTICS.CONFIG + FN_AS_OF_DATE  (pure SQL)
--
-- The correlation engine measures renewal proximity from a configurable
-- reference date rather than CURRENT_DATE(). This matters because the sample
-- document corpus is pinned to Q1 2025: incidents in January, a Meridian
-- renewal due 31 March 2025. Evaluating that corpus against a live
-- CURRENT_DATE() makes every renewal look long-lapsed, which inflates
-- commercial risk for healthy accounts and produces false risk drivers.
--
-- Setting AS_OF_DATE keeps the structured data, the documents and the risk
-- score internally consistent. In production, delete the row (or set it to a
-- non-date) and the function falls back to CURRENT_DATE() automatically.
-- ============================================================================
CREATE TABLE IF NOT EXISTS ANALYTICS.CONFIG (
    CONFIG_KEY   VARCHAR(60) PRIMARY KEY,
    CONFIG_VALUE VARCHAR(200),
    DESCRIPTION  VARCHAR(500)
)
COMMENT = 'Runtime configuration for the DocFusion correlation engine';

MERGE INTO ANALYTICS.CONFIG t
USING (SELECT 'AS_OF_DATE' AS K,
              '2025-03-31' AS V,
              'Reference date the correlation engine evaluates the business as of. '
              || 'The sample document corpus and structured data are pinned to Q1 2025, '
              || 'so the demo uses 2025-03-31. Delete this row to use CURRENT_DATE() '
              || 'in production.' AS D) s
ON t.CONFIG_KEY = s.K
WHEN MATCHED THEN UPDATE SET CONFIG_VALUE = s.V, DESCRIPTION = s.D
WHEN NOT MATCHED THEN INSERT (CONFIG_KEY, CONFIG_VALUE, DESCRIPTION)
                      VALUES (s.K, s.V, s.D);

CREATE OR REPLACE FUNCTION ANALYTICS.FN_AS_OF_DATE()
RETURNS DATE
COMMENT = 'Resolves the correlation engine reference date; falls back to CURRENT_DATE()'
AS
$$
    SELECT COALESCE(
        (SELECT TRY_TO_DATE(CONFIG_VALUE)
         FROM ANALYTICS.CONFIG
         WHERE CONFIG_KEY = 'AS_OF_DATE'),
        CURRENT_DATE()
    )
$$;

-- ============================================================================
-- 1. VW_SIGNAL_SLA  (pure SQL)
-- Reliability evidence over the trailing measurement window.
-- ============================================================================
CREATE OR REPLACE VIEW ANALYTICS.VW_SIGNAL_SLA
COMMENT = 'Per-customer SLA reliability signals derived from SLA_METRICS'
AS
WITH ranked AS (
    SELECT
        s.*,
        ROW_NUMBER() OVER (PARTITION BY CUSTOMER_ID ORDER BY METRIC_MONTH)      AS MONTH_IDX,
        ROW_NUMBER() OVER (PARTITION BY CUSTOMER_ID ORDER BY METRIC_MONTH DESC) AS RECENCY_IDX
    FROM RAW.SLA_METRICS s
),
agg AS (
    SELECT
        CUSTOMER_ID,
        COUNT(*)                                            AS MONTHS_MEASURED,
        SUM(IFF(SLA_BREACH, 1, 0))                          AS BREACH_MONTHS,
        ROUND(AVG(UPTIME_PCT), 3)                           AS AVG_UPTIME_PCT,
        MIN(UPTIME_PCT)                                     AS WORST_UPTIME_PCT,
        ROUND(AVG(TARGET_UPTIME_PCT), 3)                    AS TARGET_UPTIME_PCT,
        SUM(INCIDENTS_TOTAL)                                AS TOTAL_INCIDENTS,
        SUM(INCIDENTS_P1)                                   AS TOTAL_P1_INCIDENTS,
        SUM(CREDITS_ISSUED)                                 AS TOTAL_SLA_CREDITS,
        -- Positive slope = uptime improving, negative = degrading
        ROUND(REGR_SLOPE(UPTIME_PCT, MONTH_IDX), 4)         AS UPTIME_TREND_SLOPE,
        SUM(IFF(P1_RESPONSE_AVG_MIN > P1_TARGET_MIN, 1, 0))  AS P1_RESPONSE_MISS_MONTHS
    FROM ranked
    GROUP BY CUSTOMER_ID
)
SELECT
    c.CUSTOMER_ID,
    COALESCE(a.MONTHS_MEASURED, 0)                          AS MONTHS_MEASURED,
    COALESCE(a.BREACH_MONTHS, 0)                            AS BREACH_MONTHS,
    a.AVG_UPTIME_PCT,
    a.WORST_UPTIME_PCT,
    a.TARGET_UPTIME_PCT,
    COALESCE(a.TOTAL_INCIDENTS, 0)                          AS TOTAL_INCIDENTS,
    COALESCE(a.TOTAL_P1_INCIDENTS, 0)                       AS TOTAL_P1_INCIDENTS,
    COALESCE(a.TOTAL_SLA_CREDITS, 0)                        AS TOTAL_SLA_CREDITS,
    a.UPTIME_TREND_SLOPE,
    COALESCE(a.P1_RESPONSE_MISS_MONTHS, 0)                  AS P1_RESPONSE_MISS_MONTHS,
    -- Breach rate as a 0-1 fraction of measured months
    CASE WHEN COALESCE(a.MONTHS_MEASURED, 0) = 0 THEN NULL
         ELSE ROUND(a.BREACH_MONTHS / a.MONTHS_MEASURED, 3)
    END                                                      AS BREACH_RATE
FROM RAW.CUSTOMERS c
LEFT JOIN agg a ON a.CUSTOMER_ID = c.CUSTOMER_ID;


-- ============================================================================
-- 2. VW_SIGNAL_ADOPTION  (pure SQL)
-- Usage trend evidence. Declining adoption is the strongest leading
-- indicator of downsell at renewal.
-- ============================================================================
CREATE OR REPLACE VIEW ANALYTICS.VW_SIGNAL_ADOPTION
COMMENT = 'Per-customer adoption level and trend derived from PRODUCT_USAGE'
AS
WITH ranked AS (
    SELECT
        u.*,
        ROW_NUMBER() OVER (PARTITION BY CUSTOMER_ID ORDER BY USAGE_MONTH)      AS MONTH_IDX,
        ROW_NUMBER() OVER (PARTITION BY CUSTOMER_ID ORDER BY USAGE_MONTH DESC) AS RECENCY_IDX
    FROM RAW.PRODUCT_USAGE u
),
agg AS (
    SELECT
        CUSTOMER_ID,
        COUNT(*)                                                AS MONTHS_MEASURED,
        MAX(IFF(RECENCY_IDX = 1, ADOPTION_PCT, NULL))           AS LATEST_ADOPTION_PCT,
        MAX(IFF(MONTH_IDX  = 1, ADOPTION_PCT, NULL))            AS EARLIEST_ADOPTION_PCT,
        MAX(IFF(RECENCY_IDX = 1, ACTIVE_USERS, NULL))           AS LATEST_ACTIVE_USERS,
        MAX(IFF(RECENCY_IDX = 1, LICENSED_USERS, NULL))         AS LICENSED_USERS,
        MAX(IFF(RECENCY_IDX = 1, API_CALLS, NULL))              AS LATEST_API_CALLS,
        MAX(IFF(MONTH_IDX  = 1, API_CALLS, NULL))               AS EARLIEST_API_CALLS,
        -- Negative slope = adoption eroding
        ROUND(REGR_SLOPE(ADOPTION_PCT, MONTH_IDX), 3)           AS ADOPTION_TREND_SLOPE
    FROM ranked
    GROUP BY CUSTOMER_ID
)
SELECT
    c.CUSTOMER_ID,
    COALESCE(a.MONTHS_MEASURED, 0)                              AS MONTHS_MEASURED,
    a.LATEST_ADOPTION_PCT,
    a.EARLIEST_ADOPTION_PCT,
    ROUND(a.LATEST_ADOPTION_PCT - a.EARLIEST_ADOPTION_PCT, 2)   AS ADOPTION_CHANGE_PCT,
    a.ADOPTION_TREND_SLOPE,
    a.LATEST_ACTIVE_USERS,
    a.LICENSED_USERS,
    a.LICENSED_USERS - a.LATEST_ACTIVE_USERS                    AS UNUSED_SEATS,
    a.LATEST_API_CALLS,
    a.EARLIEST_API_CALLS,
    CASE WHEN a.EARLIEST_API_CALLS > 0
         THEN ROUND((a.LATEST_API_CALLS - a.EARLIEST_API_CALLS)
                    / a.EARLIEST_API_CALLS * 100, 1)
    END                                                          AS API_CALL_CHANGE_PCT
FROM RAW.CUSTOMERS c
LEFT JOIN agg a ON a.CUSTOMER_ID = c.CUSTOMER_ID;


-- ============================================================================
-- 3. VW_SIGNAL_SUPPORT  (pure SQL)
-- Support burden evidence: volume, severity, escalation and satisfaction.
-- ============================================================================
CREATE OR REPLACE VIEW ANALYTICS.VW_SIGNAL_SUPPORT
COMMENT = 'Per-customer support burden signals derived from SUPPORT_CASES'
AS
WITH agg AS (
    SELECT
        CUSTOMER_ID,
        COUNT(*)                                                    AS TOTAL_CASES,
        SUM(IFF(SEVERITY = 'P1', 1, 0))                             AS P1_CASES,
        SUM(IFF(SEVERITY = 'P2', 1, 0))                             AS P2_CASES,
        SUM(IFF(ESCALATED, 1, 0))                                   AS ESCALATED_CASES,
        SUM(IFF(STATUS IN ('OPEN','IN_PROGRESS','ESCALATED'), 1, 0)) AS UNRESOLVED_CASES,
        SUM(IFF(CATEGORY = 'OUTAGE', 1, 0))                         AS OUTAGE_CASES,
        ROUND(AVG(RESOLUTION_HOURS), 1)                             AS AVG_RESOLUTION_HOURS,
        MAX(RESOLUTION_HOURS)                                       AS MAX_RESOLUTION_HOURS,
        ROUND(AVG(CSAT_SCORE), 2)                                   AS AVG_CSAT,
        MIN(CSAT_SCORE)                                             AS WORST_CSAT,
        MAX(CREATED_DATE)                                           AS LAST_CASE_DATE
    FROM RAW.SUPPORT_CASES
    GROUP BY CUSTOMER_ID
)
SELECT
    c.CUSTOMER_ID,
    COALESCE(a.TOTAL_CASES, 0)              AS TOTAL_CASES,
    COALESCE(a.P1_CASES, 0)                 AS P1_CASES,
    COALESCE(a.P2_CASES, 0)                 AS P2_CASES,
    COALESCE(a.ESCALATED_CASES, 0)          AS ESCALATED_CASES,
    COALESCE(a.UNRESOLVED_CASES, 0)         AS UNRESOLVED_CASES,
    COALESCE(a.OUTAGE_CASES, 0)             AS OUTAGE_CASES,
    a.AVG_RESOLUTION_HOURS,
    a.MAX_RESOLUTION_HOURS,
    a.AVG_CSAT,
    a.WORST_CSAT,
    a.LAST_CASE_DATE,
    CASE WHEN COALESCE(a.TOTAL_CASES, 0) = 0 THEN NULL
         ELSE ROUND(a.ESCALATED_CASES / a.TOTAL_CASES, 3)
    END                                     AS ESCALATION_RATE,
    CASE WHEN COALESCE(a.TOTAL_CASES, 0) = 0 THEN NULL
         ELSE ROUND(a.P1_CASES / a.TOTAL_CASES, 3)
    END                                     AS P1_RATE
FROM RAW.CUSTOMERS c
LEFT JOIN agg a ON a.CUSTOMER_ID = c.CUSTOMER_ID;


-- ============================================================================
-- 4. VW_SIGNAL_COMMERCIAL  (pure SQL)
-- Renewal proximity and proposed ARR movement.
-- ============================================================================
CREATE OR REPLACE VIEW ANALYTICS.VW_SIGNAL_COMMERCIAL
COMMENT = 'Per-customer renewal and ARR signals derived from RENEWALS'
AS
SELECT
    c.CUSTOMER_ID,
    r.RENEWAL_ID,
    r.RENEWAL_DATE,
    r.STATUS                                            AS RENEWAL_STATUS,
    r.RISK_LEVEL                                        AS RENEWAL_RISK_LEVEL,
    r.MULTI_YEAR,
    r.ARR_CURRENT,
    r.ARR_PROPOSED,
    r.ARR_PROPOSED - r.ARR_CURRENT                      AS ARR_DELTA,
    CASE WHEN r.ARR_CURRENT > 0
         THEN ROUND((r.ARR_PROPOSED - r.ARR_CURRENT) / r.ARR_CURRENT * 100, 1)
    END                                                 AS ARR_DELTA_PCT,
    DATEDIFF('day', ANALYTICS.FN_AS_OF_DATE(), r.RENEWAL_DATE)     AS DAYS_TO_RENEWAL,
    r.NOTES                                             AS RENEWAL_NOTES,
    -- Count of subscriptions not yet committed for the next term
    (SELECT COUNT(*) FROM RAW.CUSTOMER_PRODUCTS cp
     WHERE cp.CUSTOMER_ID = c.CUSTOMER_ID
       AND cp.STATUS = 'PENDING_RENEWAL')               AS PENDING_SUBSCRIPTIONS
FROM RAW.CUSTOMERS c
LEFT JOIN RAW.RENEWALS r ON r.CUSTOMER_ID = c.CUSTOMER_ID;


-- ============================================================================
-- 5. VW_SIGNAL_DOCUMENTS  (pure SQL over Module 4 AI output)
-- Aggregates the AI-derived document signals to customer grain.
-- Returns zeros/NULLs until SP_ENRICH_DOCUMENTS has run.
-- ============================================================================
CREATE OR REPLACE VIEW ANALYTICS.VW_SIGNAL_DOCUMENTS
COMMENT = 'Per-customer aggregation of AI document intelligence from Module 4'
AS
WITH agg AS (
    SELECT
        CUSTOMER_ID,
        COUNT(*)                                                AS DOCS_ANALYSED,
        SUM(IFF(CHURN_SIGNAL, 1, 0))                            AS CHURN_SIGNAL_DOCS,
        SUM(IFF(EXPANSION_SIGNAL, 1, 0))                        AS EXPANSION_SIGNAL_DOCS,
        SUM(IFF(COMPLIANCE_SIGNAL, 1, 0))                       AS COMPLIANCE_SIGNAL_DOCS,
        SUM(IFF(ESCALATION_REQUIRED, 1, 0))                     AS ESCALATION_SIGNAL_DOCS,
        MAX(ARR_AT_RISK)                                        AS MAX_ARR_AT_RISK,
        SUM(IFF(SENTIMENT_OVERALL = 'negative', 1, 0))          AS NEGATIVE_SENTIMENT_DOCS,
        SUM(IFF(SENTIMENT_OVERALL = 'positive', 1, 0))          AS POSITIVE_SENTIMENT_DOCS,
        -- Highest document-level risk the AI assigned, as an ordinal
        MAX(DECODE(RISK_LEVEL, 'CRITICAL', 4, 'HIGH', 3,
                               'MEDIUM', 2, 'LOW', 1, 0))       AS MAX_DOC_RISK_ORDINAL,
        MAX(ENRICHED_AT)                                        AS LAST_ENRICHED_AT
    FROM ENRICHED.DOCUMENT_INTELLIGENCE
    WHERE CUSTOMER_ID IS NOT NULL
    GROUP BY CUSTOMER_ID
),
themes AS (
    -- Distinct business themes the AI surfaced across all of a customer's docs
    SELECT
        d.CUSTOMER_ID,
        ARRAY_AGG(DISTINCT t.value::VARCHAR) AS BUSINESS_THEMES
    FROM ENRICHED.DOCUMENT_INTELLIGENCE d,
         LATERAL FLATTEN(input => d.BUSINESS_THEMES) t
    WHERE d.CUSTOMER_ID IS NOT NULL
    GROUP BY d.CUSTOMER_ID
)
SELECT
    c.CUSTOMER_ID,
    COALESCE(a.DOCS_ANALYSED, 0)                AS DOCS_ANALYSED,
    COALESCE(a.CHURN_SIGNAL_DOCS, 0)            AS CHURN_SIGNAL_DOCS,
    COALESCE(a.EXPANSION_SIGNAL_DOCS, 0)        AS EXPANSION_SIGNAL_DOCS,
    COALESCE(a.COMPLIANCE_SIGNAL_DOCS, 0)       AS COMPLIANCE_SIGNAL_DOCS,
    COALESCE(a.ESCALATION_SIGNAL_DOCS, 0)       AS ESCALATION_SIGNAL_DOCS,
    a.MAX_ARR_AT_RISK,
    COALESCE(a.NEGATIVE_SENTIMENT_DOCS, 0)      AS NEGATIVE_SENTIMENT_DOCS,
    COALESCE(a.POSITIVE_SENTIMENT_DOCS, 0)      AS POSITIVE_SENTIMENT_DOCS,
    COALESCE(a.MAX_DOC_RISK_ORDINAL, 0)         AS MAX_DOC_RISK_ORDINAL,
    DECODE(COALESCE(a.MAX_DOC_RISK_ORDINAL, 0),
           4, 'CRITICAL', 3, 'HIGH', 2, 'MEDIUM', 1, 'LOW', NULL) AS MAX_DOC_RISK_LEVEL,
    t.BUSINESS_THEMES,
    a.LAST_ENRICHED_AT
FROM RAW.CUSTOMERS c
LEFT JOIN agg    a ON a.CUSTOMER_ID = c.CUSTOMER_ID
LEFT JOIN themes t ON t.CUSTOMER_ID = c.CUSTOMER_ID;


-- ============================================================================
-- 6. VW_CUSTOMER_360  (pure SQL)
-- The fusion view: every structured and unstructured signal, one row per
-- customer. This is the single object the Semantic View, Streamlit app and
-- recommendation engine all read from.
-- ============================================================================
CREATE OR REPLACE VIEW ANALYTICS.VW_CUSTOMER_360
COMMENT = 'Unified customer view fusing structured enterprise data with AI document intelligence'
AS
SELECT
    -- Customer profile
    c.CUSTOMER_ID, c.CUSTOMER_NAME, c.INDUSTRY, c.COMPANY_SIZE, c.TIER,
    c.ARR, c.CSM_NAME, c.CSM_EMAIL, c.REGION, c.COUNTRY, c.ONBOARDED_DATE,
    c.HEALTH_SCORE, c.NPS_SCORE, c.EXECUTIVE_SPONSOR, c.PRIMARY_CONTACT,

    -- Reliability
    sla.MONTHS_MEASURED            AS SLA_MONTHS_MEASURED,
    sla.BREACH_MONTHS, sla.BREACH_RATE, sla.AVG_UPTIME_PCT,
    sla.WORST_UPTIME_PCT, sla.TARGET_UPTIME_PCT, sla.UPTIME_TREND_SLOPE,
    sla.TOTAL_INCIDENTS, sla.TOTAL_P1_INCIDENTS, sla.TOTAL_SLA_CREDITS,
    sla.P1_RESPONSE_MISS_MONTHS,

    -- Adoption
    ad.LATEST_ADOPTION_PCT, ad.EARLIEST_ADOPTION_PCT, ad.ADOPTION_CHANGE_PCT,
    ad.ADOPTION_TREND_SLOPE, ad.LATEST_ACTIVE_USERS, ad.LICENSED_USERS,
    ad.UNUSED_SEATS, ad.API_CALL_CHANGE_PCT,

    -- Support
    sup.TOTAL_CASES, sup.P1_CASES, sup.P2_CASES, sup.ESCALATED_CASES,
    sup.UNRESOLVED_CASES, sup.OUTAGE_CASES, sup.AVG_RESOLUTION_HOURS,
    sup.MAX_RESOLUTION_HOURS, sup.AVG_CSAT, sup.WORST_CSAT,
    sup.ESCALATION_RATE, sup.P1_RATE,

    -- Commercial
    com.RENEWAL_ID, com.RENEWAL_DATE, com.RENEWAL_STATUS, com.RENEWAL_RISK_LEVEL,
    com.MULTI_YEAR, com.ARR_CURRENT, com.ARR_PROPOSED, com.ARR_DELTA,
    com.ARR_DELTA_PCT, com.DAYS_TO_RENEWAL, com.RENEWAL_NOTES,
    com.PENDING_SUBSCRIPTIONS,

    -- AI document intelligence
    doc.DOCS_ANALYSED, doc.CHURN_SIGNAL_DOCS, doc.EXPANSION_SIGNAL_DOCS,
    doc.COMPLIANCE_SIGNAL_DOCS, doc.ESCALATION_SIGNAL_DOCS,
    doc.MAX_ARR_AT_RISK, doc.NEGATIVE_SENTIMENT_DOCS, doc.POSITIVE_SENTIMENT_DOCS,
    doc.MAX_DOC_RISK_ORDINAL, doc.MAX_DOC_RISK_LEVEL, doc.BUSINESS_THEMES,
    doc.LAST_ENRICHED_AT

FROM RAW.CUSTOMERS c
LEFT JOIN ANALYTICS.VW_SIGNAL_SLA        sla ON sla.CUSTOMER_ID = c.CUSTOMER_ID
LEFT JOIN ANALYTICS.VW_SIGNAL_ADOPTION   ad  ON ad.CUSTOMER_ID  = c.CUSTOMER_ID
LEFT JOIN ANALYTICS.VW_SIGNAL_SUPPORT    sup ON sup.CUSTOMER_ID = c.CUSTOMER_ID
LEFT JOIN ANALYTICS.VW_SIGNAL_COMMERCIAL com ON com.CUSTOMER_ID = c.CUSTOMER_ID
LEFT JOIN ANALYTICS.VW_SIGNAL_DOCUMENTS  doc ON doc.CUSTOMER_ID = c.CUSTOMER_ID;


-- ============================================================================
-- 7. VW_CUSTOMER_RISK  (pure SQL)
-- Explainable composite risk score, 0-100 (higher = more risk).
--
-- Five weighted dimensions. Every sub-score is exposed alongside the total
-- so a CSM can always answer "why is this customer high risk?" without
-- guessing. Weights are stated once here and documented in architecture.md.
--
--   Reliability  25%   SLA breach rate, uptime gap, P1 volume
--   Adoption     25%   Current adoption level and trend direction
--   Support      15%   Escalation rate, unresolved load, CSAT
--   Commercial   20%   Renewal proximity, proposed ARR movement, status
--   AI Documents 15%   Churn/compliance/escalation signals, sentiment, doc risk
-- ============================================================================
CREATE OR REPLACE VIEW ANALYTICS.VW_CUSTOMER_RISK
COMMENT = 'Explainable composite customer risk score fusing structured and AI signals'
AS
WITH scored AS (
    SELECT
        v.*,

        -- ---- Reliability sub-score (0-100) --------------------------------
        LEAST(100, GREATEST(0,
            COALESCE(v.BREACH_RATE, 0) * 60
          + LEAST(25, GREATEST(0,
                (COALESCE(v.TARGET_UPTIME_PCT, 0) - COALESCE(v.AVG_UPTIME_PCT, 0)) * 100))
          + LEAST(15, COALESCE(v.TOTAL_P1_INCIDENTS, 0) * 1.5)
        ))                                                      AS RELIABILITY_RISK,

        -- ---- Adoption sub-score (0-100) ----------------------------------
        CASE WHEN v.LATEST_ADOPTION_PCT IS NULL THEN NULL
        ELSE LEAST(100, GREATEST(0,
            -- Low absolute adoption
            GREATEST(0, 85 - v.LATEST_ADOPTION_PCT) * 0.9
            -- Negative trend amplifies risk
          + IFF(COALESCE(v.ADOPTION_TREND_SLOPE, 0) < 0,
                LEAST(40, ABS(v.ADOPTION_TREND_SLOPE) * 4), 0)
        )) END                                                  AS ADOPTION_RISK,

        -- ---- Support sub-score (0-100) -----------------------------------
        CASE WHEN COALESCE(v.TOTAL_CASES, 0) = 0 THEN 0
        ELSE LEAST(100, GREATEST(0,
            COALESCE(v.ESCALATION_RATE, 0) * 45
          + LEAST(25, COALESCE(v.UNRESOLVED_CASES, 0) * 8)
          + IFF(v.AVG_CSAT IS NULL, 0, GREATEST(0, (4 - v.AVG_CSAT) * 12))
        )) END                                                  AS SUPPORT_RISK,

        -- ---- Commercial sub-score (0-100) --------------------------------
        LEAST(100, GREATEST(0,
            -- Renewal proximity: inside 90 days ramps sharply
            CASE
                WHEN v.DAYS_TO_RENEWAL IS NULL      THEN 0
                WHEN v.DAYS_TO_RENEWAL < 0          THEN 45   -- already lapsed/unsigned
                WHEN v.DAYS_TO_RENEWAL <= 30        THEN 40
                WHEN v.DAYS_TO_RENEWAL <= 90        THEN 28
                WHEN v.DAYS_TO_RENEWAL <= 180       THEN 15
                ELSE 5
            END
            -- Proposed downsell
          + IFF(COALESCE(v.ARR_DELTA_PCT, 0) < 0,
                LEAST(30, ABS(v.ARR_DELTA_PCT) * 1.2), 0)
            -- Declared renewal posture
          + DECODE(v.RENEWAL_STATUS,
                   'AT_RISK', 25, 'IN_NEGOTIATION', 15,
                   'CHURNED', 30, 'UPCOMING', 5, 'RENEWED', 0, 0)
        ))                                                      AS COMMERCIAL_RISK,

        -- ---- AI document sub-score (0-100) -------------------------------
        CASE WHEN COALESCE(v.DOCS_ANALYSED, 0) = 0 THEN NULL
        ELSE LEAST(100, GREATEST(0,
            v.MAX_DOC_RISK_ORDINAL * 18
          + (v.CHURN_SIGNAL_DOCS      / v.DOCS_ANALYSED) * 30
          + (v.COMPLIANCE_SIGNAL_DOCS / v.DOCS_ANALYSED) * 15
          + (v.ESCALATION_SIGNAL_DOCS / v.DOCS_ANALYSED) * 15
          + (v.NEGATIVE_SENTIMENT_DOCS/ v.DOCS_ANALYSED) * 12
          - (v.EXPANSION_SIGNAL_DOCS  / v.DOCS_ANALYSED) * 10
        )) END                                                  AS AI_DOCUMENT_RISK
    FROM ANALYTICS.VW_CUSTOMER_360 v
),
weighted AS (
    SELECT
        s.*,
        -- Re-normalise weights across only the dimensions that have data, so
        -- a customer with no usage telemetry is not artificially low-risk.
        (  COALESCE(RELIABILITY_RISK, 0) * 0.25
         + COALESCE(ADOPTION_RISK,    0) * 0.25
         + COALESCE(SUPPORT_RISK,     0) * 0.15
         + COALESCE(COMMERCIAL_RISK,  0) * 0.20
         + COALESCE(AI_DOCUMENT_RISK, 0) * 0.15
        ) /
        NULLIF(
           IFF(RELIABILITY_RISK  IS NULL, 0, 0.25)
         + IFF(ADOPTION_RISK     IS NULL, 0, 0.25)
         + IFF(SUPPORT_RISK      IS NULL, 0, 0.15)
         + IFF(COMMERCIAL_RISK   IS NULL, 0, 0.20)
         + IFF(AI_DOCUMENT_RISK  IS NULL, 0, 0.15)
        , 0)                                                    AS RISK_SCORE_RAW
    FROM scored s
)
SELECT
    w.*,
    ROUND(w.RISK_SCORE_RAW, 1)                                  AS RISK_SCORE,
    CASE
        WHEN w.RISK_SCORE_RAW >= 70 THEN 'CRITICAL'
        WHEN w.RISK_SCORE_RAW >= 50 THEN 'HIGH'
        WHEN w.RISK_SCORE_RAW >= 30 THEN 'MEDIUM'
        ELSE 'LOW'
    END                                                         AS RISK_BAND,
    -- ARR exposed to risk: the greater of proposed downsell and AI-detected figure
    GREATEST(
        COALESCE(ABS(LEAST(w.ARR_DELTA, 0)), 0),
        COALESCE(w.MAX_ARR_AT_RISK, 0)
    )                                                           AS ARR_EXPOSURE,
    -- Human-readable driver ranking, for the "why?" question
    ARRAY_CONSTRUCT_COMPACT(
        IFF(w.RELIABILITY_RISK  >= 50, 'Service reliability',   NULL),
        IFF(w.ADOPTION_RISK     >= 50, 'Adoption decline',      NULL),
        IFF(w.SUPPORT_RISK      >= 50, 'Support burden',        NULL),
        IFF(w.COMMERCIAL_RISK   >= 50, 'Commercial pressure',   NULL),
        IFF(w.AI_DOCUMENT_RISK  >= 50, 'Document risk signals', NULL)
    )                                                           AS PRIMARY_RISK_DRIVERS
FROM weighted w;


-- ============================================================================
-- 8. VW_ACTION_QUEUE  (pure SQL over Module 4 AI output)
-- Flattens the AI-extracted actions from every document into one prioritised
-- queue, joined to customer risk so the highest-value work surfaces first.
--
-- NOTE: the LATERAL FLATTEN is isolated in a CTE. Snowflake rejects a lateral
-- view on the left side of an outer join ("Lateral View cannot be on the left
-- side of join"), so it cannot be inlined alongside the LEFT JOIN below.
-- ============================================================================
CREATE OR REPLACE VIEW ANALYTICS.VW_ACTION_QUEUE
COMMENT = 'Prioritised queue of AI-extracted actions across all documents'
AS
WITH flat AS (
    SELECT
        d.DOCUMENT_ID, d.FILE_NAME, d.DOC_TYPE,
        d.CUSTOMER_ID, d.CUSTOMER_NAME, d.ENRICHED_AT,
        a.value:action::VARCHAR   AS ACTION,
        a.value:owner::VARCHAR    AS OWNER,
        a.value:due_date::VARCHAR AS DUE_DATE,
        a.value:priority::VARCHAR AS PRIORITY
    FROM ENRICHED.DOCUMENT_INTELLIGENCE d,
         LATERAL FLATTEN(input => d.KEY_ACTIONS) a
)
SELECT
    f.DOCUMENT_ID,
    f.FILE_NAME,
    f.DOC_TYPE,
    f.CUSTOMER_ID,
    f.CUSTOMER_NAME,
    r.RISK_BAND,
    r.RISK_SCORE,
    r.ARR_EXPOSURE,
    f.ACTION,
    f.OWNER,
    f.DUE_DATE,
    f.PRIORITY,
    DECODE(f.PRIORITY,
           'URGENT', 1, 'HIGH', 2, 'MEDIUM', 3, 'LOW', 4, 5) AS PRIORITY_ORDINAL,
    f.ENRICHED_AT
FROM flat f
LEFT JOIN ANALYTICS.VW_CUSTOMER_RISK r ON r.CUSTOMER_ID = f.CUSTOMER_ID;


-- ============================================================================
-- 9. ANALYTICS.RECOMMENDATIONS  (table)
-- Persisted output of the AI recommendation engine.
-- ============================================================================
CREATE TABLE IF NOT EXISTS ANALYTICS.RECOMMENDATIONS (
    RECOMMENDATION_ID   VARCHAR(64)   PRIMARY KEY,
    CUSTOMER_ID         VARCHAR(20)   NOT NULL,
    CUSTOMER_NAME       VARCHAR(200),
    RISK_BAND           VARCHAR(10),
    RISK_SCORE          NUMBER(5,1),
    ARR_EXPOSURE        NUMBER(12,2),

    -- AI-generated narrative and plan
    SITUATION_SUMMARY   VARCHAR,
    ROOT_CAUSE_ANALYSIS VARCHAR,
    RECOMMENDED_PLAY    VARCHAR(60),   -- ESCALATE | EXEC_REVIEW | PREMIUM_SUPPORT | ...
    PLAY_RATIONALE      VARCHAR,
    RECOMMENDED_ACTIONS VARIANT,       -- Ordered array of {action, owner, timeframe, priority}
    TALKING_POINTS      VARIANT,
    CONFIDENCE          VARCHAR(10),   -- LOW | MEDIUM | HIGH
    RECOMMENDATION_RAW  VARIANT,

    MODEL_USED          VARCHAR(60),
    GENERATED_AT        TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    FOREIGN KEY (CUSTOMER_ID) REFERENCES RAW.CUSTOMERS(CUSTOMER_ID)
)
COMMENT = 'AI-generated per-customer recommendations and action plans';


-- ============================================================================
-- 10. SP_GENERATE_RECOMMENDATIONS   [CORTEX EXECUTION POINT]
--
-- The recommendation engine. Assembles the full correlated evidence package
-- for a customer - structured metrics AND AI document findings - and asks the
-- model to reason across both to produce a specific, defensible play.
--
-- This is where structured/unstructured correlation becomes business value:
-- the model sees that adoption fell 35 points AND that a QBR explains users
-- abandoned the platform after a specific outage, and recommends accordingly.
-- ============================================================================
CREATE OR REPLACE PROCEDURE ANALYTICS.SP_GENERATE_RECOMMENDATIONS(
    MODEL_NAME      VARCHAR DEFAULT 'claude-sonnet-4-5',
    MIN_RISK_SCORE  NUMBER  DEFAULT 0
)
RETURNS VARCHAR
LANGUAGE SQL
COMMENT = '[CORTEX] Generates AI recommendations for customers above a risk threshold'
AS
$$
DECLARE
    generated INTEGER DEFAULT 0;
BEGIN

    MERGE INTO ANALYTICS.RECOMMENDATIONS AS tgt
    USING (
        WITH evidence AS (
            SELECT
                r.CUSTOMER_ID,
                r.CUSTOMER_NAME,
                r.RISK_BAND,
                r.RISK_SCORE,
                r.ARR_EXPOSURE,
                -- Assemble a compact, high-signal evidence package.
                CONCAT(
                  'CUSTOMER PROFILE\n',
                  '  Name: ', r.CUSTOMER_NAME, ' (', r.CUSTOMER_ID, ')\n',
                  '  Industry: ', COALESCE(r.INDUSTRY,'n/a'),
                  ' | Tier: ',    COALESCE(r.TIER,'n/a'),
                  ' | ARR: $',    TO_VARCHAR(COALESCE(r.ARR,0), '999,999,999'), '\n',
                  '  CSM: ', COALESCE(r.CSM_NAME,'n/a'),
                  ' | Executive sponsor: ', COALESCE(r.EXECUTIVE_SPONSOR,'n/a'), '\n',
                  '  Health score: ', COALESCE(TO_VARCHAR(r.HEALTH_SCORE),'n/a'),
                  ' | NPS: ',         COALESCE(TO_VARCHAR(r.NPS_SCORE),'n/a'), '\n\n',

                  'COMPOSITE RISK (computed)\n',
                  '  Overall: ', TO_VARCHAR(r.RISK_SCORE), '/100 (', r.RISK_BAND, ')\n',
                  '  Reliability sub-score: ', COALESCE(TO_VARCHAR(ROUND(r.RELIABILITY_RISK,1)),'n/a'), '\n',
                  '  Adoption sub-score: ',    COALESCE(TO_VARCHAR(ROUND(r.ADOPTION_RISK,1)),'n/a'), '\n',
                  '  Support sub-score: ',     COALESCE(TO_VARCHAR(ROUND(r.SUPPORT_RISK,1)),'n/a'), '\n',
                  '  Commercial sub-score: ',  COALESCE(TO_VARCHAR(ROUND(r.COMMERCIAL_RISK,1)),'n/a'), '\n',
                  '  AI document sub-score: ', COALESCE(TO_VARCHAR(ROUND(r.AI_DOCUMENT_RISK,1)),'n/a'), '\n\n',

                  'RELIABILITY EVIDENCE\n',
                  '  SLA breach months: ', TO_VARCHAR(COALESCE(r.BREACH_MONTHS,0)),
                  ' of ', TO_VARCHAR(COALESCE(r.SLA_MONTHS_MEASURED,0)), '\n',
                  '  Avg uptime: ', COALESCE(TO_VARCHAR(r.AVG_UPTIME_PCT),'n/a'),
                  '% vs target ',   COALESCE(TO_VARCHAR(r.TARGET_UPTIME_PCT),'n/a'), '%\n',
                  '  Worst month uptime: ', COALESCE(TO_VARCHAR(r.WORST_UPTIME_PCT),'n/a'), '%\n',
                  '  P1 incidents: ', TO_VARCHAR(COALESCE(r.TOTAL_P1_INCIDENTS,0)),
                  ' | SLA credits issued: $', TO_VARCHAR(COALESCE(r.TOTAL_SLA_CREDITS,0), '999,999,999'), '\n\n',

                  'ADOPTION EVIDENCE\n',
                  '  Current adoption: ', COALESCE(TO_VARCHAR(r.LATEST_ADOPTION_PCT),'n/a'), '%',
                  ' (was ', COALESCE(TO_VARCHAR(r.EARLIEST_ADOPTION_PCT),'n/a'), '%)\n',
                  '  Change: ', COALESCE(TO_VARCHAR(r.ADOPTION_CHANGE_PCT),'n/a'), ' points\n',
                  '  Active users: ', COALESCE(TO_VARCHAR(r.LATEST_ACTIVE_USERS),'n/a'),
                  ' of ', COALESCE(TO_VARCHAR(r.LICENSED_USERS),'n/a'), ' licensed',
                  ' | Unused seats: ', COALESCE(TO_VARCHAR(r.UNUSED_SEATS),'n/a'), '\n',
                  '  API call change: ', COALESCE(TO_VARCHAR(r.API_CALL_CHANGE_PCT),'n/a'), '%\n\n',

                  'SUPPORT EVIDENCE\n',
                  '  Total cases: ', TO_VARCHAR(COALESCE(r.TOTAL_CASES,0)),
                  ' | P1: ', TO_VARCHAR(COALESCE(r.P1_CASES,0)),
                  ' | Escalated: ', TO_VARCHAR(COALESCE(r.ESCALATED_CASES,0)),
                  ' | Unresolved: ', TO_VARCHAR(COALESCE(r.UNRESOLVED_CASES,0)), '\n',
                  '  Avg CSAT: ', COALESCE(TO_VARCHAR(r.AVG_CSAT),'n/a'), '/5',
                  ' | Avg resolution: ', COALESCE(TO_VARCHAR(r.AVG_RESOLUTION_HOURS),'n/a'), ' hours\n\n',

                  'COMMERCIAL EVIDENCE\n',
                  '  Renewal date: ', COALESCE(TO_VARCHAR(r.RENEWAL_DATE),'n/a'),
                  ' (', COALESCE(TO_VARCHAR(r.DAYS_TO_RENEWAL),'n/a'), ' days away)\n',
                  '  Status: ', COALESCE(r.RENEWAL_STATUS,'n/a'),
                  ' | Declared risk: ', COALESCE(r.RENEWAL_RISK_LEVEL,'n/a'), '\n',
                  '  ARR current: $', TO_VARCHAR(COALESCE(r.ARR_CURRENT,0), '999,999,999'),
                  ' -> proposed: $', TO_VARCHAR(COALESCE(r.ARR_PROPOSED,0), '999,999,999'),
                  ' (', COALESCE(TO_VARCHAR(r.ARR_DELTA_PCT),'0'), '%)\n',
                  '  Pending subscriptions: ', TO_VARCHAR(COALESCE(r.PENDING_SUBSCRIPTIONS,0)), '\n',
                  '  Renewal notes: ', COALESCE(r.RENEWAL_NOTES,'none'), '\n\n',

                  'AI DOCUMENT FINDINGS (', TO_VARCHAR(COALESCE(r.DOCS_ANALYSED,0)), ' documents analysed)\n',
                  '  Business themes: ', COALESCE(ARRAY_TO_STRING(r.BUSINESS_THEMES, '; '), 'none'), '\n',
                  '  Documents flagging churn risk: ',      TO_VARCHAR(COALESCE(r.CHURN_SIGNAL_DOCS,0)), '\n',
                  '  Documents flagging compliance risk: ', TO_VARCHAR(COALESCE(r.COMPLIANCE_SIGNAL_DOCS,0)), '\n',
                  '  Documents requiring escalation: ',     TO_VARCHAR(COALESCE(r.ESCALATION_SIGNAL_DOCS,0)), '\n',
                  '  Documents flagging expansion: ',       TO_VARCHAR(COALESCE(r.EXPANSION_SIGNAL_DOCS,0)), '\n',
                  '  Negative-sentiment documents: ',       TO_VARCHAR(COALESCE(r.NEGATIVE_SENTIMENT_DOCS,0)), '\n',
                  '  Highest document risk level: ', COALESCE(r.MAX_DOC_RISK_LEVEL,'n/a'), '\n\n',

                  'DOCUMENT EXECUTIVE SUMMARIES\n',
                  COALESCE(
                    (SELECT LISTAGG(
                              '  [' || di.DOC_TYPE || ' | ' || COALESCE(di.RISK_LEVEL,'n/a') || '] '
                              || di.EXECUTIVE_SUMMARY, '\n')
                            WITHIN GROUP (ORDER BY
                              DECODE(di.RISK_LEVEL,'CRITICAL',1,'HIGH',2,'MEDIUM',3,'LOW',4,5))
                     FROM ENRICHED.DOCUMENT_INTELLIGENCE di
                     WHERE di.CUSTOMER_ID = r.CUSTOMER_ID),
                    '  (no documents enriched yet)')
                )                                       AS EVIDENCE_PACKAGE
            FROM ANALYTICS.VW_CUSTOMER_RISK r
            WHERE r.RISK_SCORE >= :MIN_RISK_SCORE
        )
        SELECT
            e.CUSTOMER_ID, e.CUSTOMER_NAME, e.RISK_BAND, e.RISK_SCORE, e.ARR_EXPOSURE,
            AI_COMPLETE(
                model  => :MODEL_NAME,
                prompt => CONCAT(
                    'You are a VP of Customer Success advising the account team. ',
                    'Below is a complete evidence package for one customer, combining ',
                    'quantitative telemetry with findings extracted from their documents.\n\n',
                    'Reason across BOTH sources. The structured metrics tell you WHAT ',
                    'happened; the document findings tell you WHY. Your value is connecting ',
                    'them into a specific, defensible plan. Cite concrete figures. Do not ',
                    'give generic advice. If the evidence is thin, say so and lower your ',
                    'confidence rather than inventing certainty.\n\n',
                    '=== EVIDENCE PACKAGE ===\n',
                    e.EVIDENCE_PACKAGE,
                    '\n=== END EVIDENCE PACKAGE ==='
                ),
                response_format => {
                    'type': 'json',
                    'schema': {
                        'type': 'object',
                        'properties': {
                            'situation_summary': {
                                'type': 'string',
                                'description': 'Three to four sentences a VP can read cold. State the commercial stakes.'
                            },
                            'root_cause_analysis': {
                                'type': 'string',
                                'description': 'Explicitly connect the structured metrics to the document findings. Explain the causal chain, citing figures.'
                            },
                            'recommended_play': {
                                'type': 'string',
                                'enum': ['ESCALATE_IMMEDIATELY','EXECUTIVE_REVIEW','RELIABILITY_REMEDIATION',
                                         'OFFER_PREMIUM_SUPPORT','RENEWAL_OUTREACH','ADOPTION_CAMPAIGN',
                                         'COMPLIANCE_RESPONSE','EXPANSION_MOTION','REFERENCE_REQUEST','MONITOR'],
                                'description': 'The single highest-leverage play for this account right now.'
                            },
                            'play_rationale': {
                                'type': 'string',
                                'description': 'Two to three sentences on why this play beats the alternatives for this specific account.'
                            },
                            'recommended_actions': {
                                'type': 'array',
                                'description': 'Three to six ordered, concrete actions. Most urgent first.',
                                'items': {
                                    'type': 'object',
                                    'properties': {
                                        'action':    {'type': 'string'},
                                        'owner':     {'type': 'string'},
                                        'timeframe': {'type': 'string'},
                                        'priority':  {'type': 'string', 'enum': ['LOW','MEDIUM','HIGH','URGENT']}
                                    },
                                    'required': ['action','owner','timeframe','priority']
                                }
                            },
                            'talking_points': {
                                'type': 'array',
                                'description': 'Three to five points for the next customer conversation, grounded in the evidence.',
                                'items': {'type': 'string'}
                            },
                            'confidence': {
                                'type': 'string',
                                'enum': ['LOW','MEDIUM','HIGH'],
                                'description': 'Your confidence given the completeness of the evidence.'
                            }
                        },
                        'required': ['situation_summary','root_cause_analysis','recommended_play',
                                     'play_rationale','recommended_actions','talking_points','confidence']
                    }
                }
            ) AS REC_RAW
        FROM evidence e
    ) AS src
    ON tgt.CUSTOMER_ID = src.CUSTOMER_ID
    WHEN MATCHED THEN UPDATE SET
        tgt.RISK_BAND           = src.RISK_BAND,
        tgt.RISK_SCORE          = src.RISK_SCORE,
        tgt.ARR_EXPOSURE        = src.ARR_EXPOSURE,
        tgt.SITUATION_SUMMARY   = TRY_PARSE_JSON(src.REC_RAW):situation_summary::VARCHAR,
        tgt.ROOT_CAUSE_ANALYSIS = TRY_PARSE_JSON(src.REC_RAW):root_cause_analysis::VARCHAR,
        tgt.RECOMMENDED_PLAY    = TRY_PARSE_JSON(src.REC_RAW):recommended_play::VARCHAR,
        tgt.PLAY_RATIONALE      = TRY_PARSE_JSON(src.REC_RAW):play_rationale::VARCHAR,
        tgt.RECOMMENDED_ACTIONS = TRY_PARSE_JSON(src.REC_RAW):recommended_actions,
        tgt.TALKING_POINTS      = TRY_PARSE_JSON(src.REC_RAW):talking_points,
        tgt.CONFIDENCE          = TRY_PARSE_JSON(src.REC_RAW):confidence::VARCHAR,
        tgt.RECOMMENDATION_RAW  = src.REC_RAW,
        tgt.MODEL_USED          = :MODEL_NAME,
        tgt.GENERATED_AT        = CURRENT_TIMESTAMP()
    WHEN NOT MATCHED THEN INSERT (
        RECOMMENDATION_ID, CUSTOMER_ID, CUSTOMER_NAME, RISK_BAND, RISK_SCORE, ARR_EXPOSURE,
        SITUATION_SUMMARY, ROOT_CAUSE_ANALYSIS, RECOMMENDED_PLAY, PLAY_RATIONALE,
        RECOMMENDED_ACTIONS, TALKING_POINTS, CONFIDENCE, RECOMMENDATION_RAW,
        MODEL_USED, GENERATED_AT
    ) VALUES (
        SHA2(src.CUSTOMER_ID, 256), src.CUSTOMER_ID, src.CUSTOMER_NAME,
        src.RISK_BAND, src.RISK_SCORE, src.ARR_EXPOSURE,
        TRY_PARSE_JSON(src.REC_RAW):situation_summary::VARCHAR,
        TRY_PARSE_JSON(src.REC_RAW):root_cause_analysis::VARCHAR,
        TRY_PARSE_JSON(src.REC_RAW):recommended_play::VARCHAR,
        TRY_PARSE_JSON(src.REC_RAW):play_rationale::VARCHAR,
        TRY_PARSE_JSON(src.REC_RAW):recommended_actions,
        TRY_PARSE_JSON(src.REC_RAW):talking_points,
        TRY_PARSE_JSON(src.REC_RAW):confidence::VARCHAR,
        src.REC_RAW, :MODEL_NAME, CURRENT_TIMESTAMP()
    );

    generated := SQLROWCOUNT;

    RETURN 'Recommendations generated: ' || generated
           || '. Model: ' || MODEL_NAME
           || '. Min risk score: ' || MIN_RISK_SCORE;
END;
$$;


/*
=============================================================================
MANUAL EXECUTION
=============================================================================

-- Pure SQL - validate the whole correlation stack on any account:
SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND, ARR_EXPOSURE, PRIMARY_RISK_DRIVERS
FROM ANALYTICS.VW_CUSTOMER_RISK
ORDER BY RISK_SCORE DESC;

-- Inspect the sub-score breakdown for one account ("why is this high risk?"):
SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND,
       ROUND(RELIABILITY_RISK,1) AS RELIABILITY,
       ROUND(ADOPTION_RISK,1)    AS ADOPTION,
       ROUND(SUPPORT_RISK,1)     AS SUPPORT,
       ROUND(COMMERCIAL_RISK,1)  AS COMMERCIAL,
       ROUND(AI_DOCUMENT_RISK,1) AS AI_DOCS
FROM ANALYTICS.VW_CUSTOMER_RISK
WHERE CUSTOMER_ID = 'CUST-001';

-- [CORTEX] Generate recommendations for every customer:
CALL ANALYTICS.SP_GENERATE_RECOMMENDATIONS();

-- [CORTEX] Only for accounts at MEDIUM risk and above (cheaper):
CALL ANALYTICS.SP_GENERATE_RECOMMENDATIONS('claude-sonnet-4-5', 30);

-- Review the output:
SELECT CUSTOMER_NAME, RISK_BAND, RECOMMENDED_PLAY, CONFIDENCE, SITUATION_SUMMARY
FROM ANALYTICS.RECOMMENDATIONS
ORDER BY RISK_SCORE DESC;

=============================================================================
*/
