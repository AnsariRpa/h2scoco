-- DocFusion AI: validation test suite for every deployed layer
-- Co-authored with CoCo

/*
=============================================================================
DocFusion AI - Validation Test Suite
=============================================================================
Run top to bottom after deployment. Each test states its EXPECTED result so a
failure is obvious without needing to remember the sample data.

Tests are grouped by whether they need Cortex:
  SECTION A-E  pure SQL, pass on ANY Snowflake account
  SECTION F-G  require a Cortex-enabled account

Expected results below are the ACTUAL values observed on the build account with
the shipped sample data and AS_OF_DATE = 2025-03-31.
=============================================================================
*/

USE DATABASE DOCFUSION_AI;
USE WAREHOUSE DOCFUSION_WH;

-- ============================================================================
-- SECTION A: Foundation
-- ============================================================================

-- A1. All four schemas exist.  EXPECT: ANALYTICS, APP, ENRICHED, RAW (+ PUBLIC, INFORMATION_SCHEMA)
SHOW SCHEMAS IN DATABASE DOCFUSION_AI;

-- A2. Structured tables are populated.
-- EXPECT exactly: CUSTOMERS 15, PRODUCTS 6, CUSTOMER_PRODUCTS 36,
--                 SUPPORT_CASES 30, RENEWALS 15, SLA_METRICS 36, PRODUCT_USAGE 30
SELECT 'CUSTOMERS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM RAW.CUSTOMERS
UNION ALL SELECT 'PRODUCTS',          COUNT(*) FROM RAW.PRODUCTS
UNION ALL SELECT 'CUSTOMER_PRODUCTS', COUNT(*) FROM RAW.CUSTOMER_PRODUCTS
UNION ALL SELECT 'SUPPORT_CASES',     COUNT(*) FROM RAW.SUPPORT_CASES
UNION ALL SELECT 'RENEWALS',          COUNT(*) FROM RAW.RENEWALS
UNION ALL SELECT 'SLA_METRICS',       COUNT(*) FROM RAW.SLA_METRICS
UNION ALL SELECT 'PRODUCT_USAGE',     COUNT(*) FROM RAW.PRODUCT_USAGE
ORDER BY TABLE_NAME;

-- A3. Referential integrity: no orphaned child rows.  EXPECT: 0 for every column
SELECT
    (SELECT COUNT(*) FROM RAW.SUPPORT_CASES s
      LEFT JOIN RAW.CUSTOMERS c ON c.CUSTOMER_ID = s.CUSTOMER_ID
      WHERE c.CUSTOMER_ID IS NULL)                              AS ORPHAN_CASES,
    (SELECT COUNT(*) FROM RAW.SLA_METRICS s
      LEFT JOIN RAW.CUSTOMERS c ON c.CUSTOMER_ID = s.CUSTOMER_ID
      WHERE c.CUSTOMER_ID IS NULL)                              AS ORPHAN_SLA,
    (SELECT COUNT(*) FROM RAW.PRODUCT_USAGE u
      LEFT JOIN RAW.CUSTOMERS c ON c.CUSTOMER_ID = u.CUSTOMER_ID
      WHERE c.CUSTOMER_ID IS NULL)                              AS ORPHAN_USAGE,
    (SELECT COUNT(*) FROM RAW.CUSTOMER_PRODUCTS cp
      LEFT JOIN RAW.PRODUCTS p ON p.PRODUCT_ID = cp.PRODUCT_ID
      WHERE p.PRODUCT_ID IS NULL)                               AS ORPHAN_SUBS;


-- ============================================================================
-- SECTION B: Document ingestion
-- ============================================================================

-- B1. Corpus ingested by type.
-- EXPECT: CONTRACTS 2, INCIDENT_REPORTS 3, MEETING_NOTES 3,
--         QBR_REPORTS 6, RENEWAL_SUMMARIES 2, SUPPORT_TICKETS 3  (19 total)
SELECT DOC_TYPE, COUNT(*) AS DOCUMENTS, SUM(CHAR_COUNT) AS TOTAL_CHARS
FROM RAW.DOCUMENTS_RAW
GROUP BY DOC_TYPE
ORDER BY DOC_TYPE;

-- B2. Ingestion is idempotent. Run twice; the second run must change nothing.
-- EXPECT: "Rows inserted/updated: 0. Total documents: 19"
CALL RAW.SP_INGEST_DOCUMENTS();

-- B3. No document body is empty or truncated.  EXPECT: 0 rows
SELECT DOCUMENT_ID, FILE_NAME, CHAR_COUNT
FROM RAW.DOCUMENTS_RAW
WHERE RAW_TEXT IS NULL OR CHAR_COUNT < 500;

-- B4. Every document resolves to exactly one customer.  EXPECT: 19 linked, 0 unlinked
SELECT
    (SELECT COUNT(*) FROM ENRICHED.VW_DOCUMENT_CUSTOMER_LINK)                AS LINKED,
    (SELECT COUNT(*) FROM RAW.DOCUMENTS_RAW)                                 AS TOTAL,
    (SELECT COUNT(*) FROM RAW.DOCUMENTS_RAW d
      WHERE NOT EXISTS (SELECT 1 FROM ENRICHED.VW_DOCUMENT_CUSTOMER_LINK l
                        WHERE l.DOCUMENT_ID = d.DOCUMENT_ID))                AS UNLINKED;

-- B5. Linkage distribution.
-- EXPECT: CUST-001 6 docs (all six types), CUST-002 4, CUST-003 4,
--         CUST-012 3, CUST-005 1, CUST-006 1
SELECT CUSTOMER_ID, CUSTOMER_NAME, COUNT(*) AS DOCS,
       LISTAGG(DISTINCT DOC_TYPE, ', ') WITHIN GROUP (ORDER BY DOC_TYPE) AS TYPES
FROM ENRICHED.VW_DOCUMENT_CUSTOMER_LINK
GROUP BY CUSTOMER_ID, CUSTOMER_NAME
ORDER BY DOCS DESC, CUSTOMER_ID;


-- ============================================================================
-- SECTION C: Correlation engine configuration
-- ============================================================================

-- C1. The reference date is pinned.  EXPECT: 2025-03-31
-- If this returns today's date, the AS_OF_DATE config row is missing and every
-- renewal will read as long-lapsed, inflating commercial risk.
SELECT ANALYTICS.FN_AS_OF_DATE() AS AS_OF_DATE;

-- C2. Renewal proximity is sane.  EXPECT: CUST-001 = 0 days (renewal due that day)
SELECT CUSTOMER_ID, RENEWAL_DATE, RENEWAL_STATUS, DAYS_TO_RENEWAL
FROM ANALYTICS.VW_SIGNAL_COMMERCIAL
ORDER BY DAYS_TO_RENEWAL
LIMIT 5;

-- C3. Regression slopes computed.  EXPECT: CUST-001 and CUST-002 both negative
SELECT CUSTOMER_ID, LATEST_ADOPTION_PCT, ADOPTION_CHANGE_PCT, ADOPTION_TREND_SLOPE
FROM ANALYTICS.VW_SIGNAL_ADOPTION
WHERE MONTHS_MEASURED > 0
ORDER BY ADOPTION_TREND_SLOPE;


-- ============================================================================
-- SECTION D: Risk scoring
-- ============================================================================

-- D1. Full risk ranking.
-- EXPECT (before AI enrichment):
--   Meridian Healthcare Systems  74.0  CRITICAL
--   TerraForge Manufacturing     73.1  CRITICAL
--   Nexus Financial Group        41.7  MEDIUM
--   Velocity Logistics Corp      30.6  MEDIUM
--   ... healthy accounts 3.3 - 6.6 LOW
SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND,
       ROUND(RELIABILITY_RISK, 0) AS REL,
       ROUND(ADOPTION_RISK, 0)    AS ADOPT,
       ROUND(SUPPORT_RISK, 0)     AS SUPP,
       ROUND(COMMERCIAL_RISK, 0)  AS COMM,
       ROUND(AI_DOCUMENT_RISK, 0) AS AI_DOC,
       ARR_EXPOSURE,
       ARRAY_TO_STRING(PRIMARY_RISK_DRIVERS, ' | ') AS DRIVERS
FROM ANALYTICS.VW_CUSTOMER_RISK
ORDER BY RISK_SCORE DESC;

-- D2. Score is bounded and banded consistently.  EXPECT: 0 rows
SELECT CUSTOMER_ID, RISK_SCORE, RISK_BAND
FROM ANALYTICS.VW_CUSTOMER_RISK
WHERE RISK_SCORE < 0 OR RISK_SCORE > 100
   OR RISK_BAND <> CASE
        WHEN RISK_SCORE >= 70 THEN 'CRITICAL'
        WHEN RISK_SCORE >= 50 THEN 'HIGH'
        WHEN RISK_SCORE >= 30 THEN 'MEDIUM'
        ELSE 'LOW' END;

-- D3. REGRESSION TEST for the stale-date bug.
--
-- Original defect: the corpus is pinned to Q1 2025, but the engine measured
-- renewal proximity from CURRENT_DATE(). Every renewal therefore read as
-- lapsed (-489 to -306 days), which pushed COMMERCIAL_RISK to 45-50 on four
-- healthy accounts (Cascade BioTech, Summit Education, Evergreen Capital,
-- NovaTech Dynamics) and falsely flagged them with "Commercial pressure".
--
-- The correct assertion is that no renewal is in the past relative to the
-- engine's reference date. A negative value here means AS_OF_DATE is
-- misconfigured for the loaded data, and every commercial sub-score is
-- overstated.  EXPECT: 0 rows
SELECT CUSTOMER_NAME, RENEWAL_DATE, DAYS_TO_RENEWAL,
       ROUND(COMMERCIAL_RISK, 0) AS COMM, RISK_BAND
FROM ANALYTICS.VW_CUSTOMER_RISK
WHERE DAYS_TO_RENEWAL < 0;

-- D3b. Healthy accounts with distant renewals carry no commercial pressure.
-- EXPECT: Cascade BioTech, Summit Education, Evergreen Capital, NovaTech and
--         Horizon Media all COMM <= 10 with an empty driver list.
--
-- Note deliberately NOT asserted: that every LOW account has zero drivers.
-- Prism Retail (support 56) and Atlas Energy (commercial 55, renewal 30 days
-- away, IN_NEGOTIATION) legitimately score LOW overall while carrying one
-- elevated dimension. That is the renormalised score working as designed, not
-- a defect -- one bad dimension out of five should not make an account HIGH.
SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND, DAYS_TO_RENEWAL,
       ROUND(COMMERCIAL_RISK, 0) AS COMM,
       ARRAY_TO_STRING(PRIMARY_RISK_DRIVERS, ' | ') AS DRIVERS
FROM ANALYTICS.VW_CUSTOMER_RISK
WHERE DAYS_TO_RENEWAL > 300
ORDER BY COMMERCIAL_RISK DESC;

-- D4. Portfolio KPIs.
-- EXPECT: 15 customers, $16,770,000 ARR, $510,000 exposure,
--         2 at risk, 2 critical, avg 20.6, 3 renewals in 90d, $5,900,000
SELECT COUNT(*) AS TOTAL_CUSTOMERS, SUM(ARR) AS TOTAL_ARR,
       SUM(ARR_EXPOSURE) AS TOTAL_EXPOSURE,
       COUNT_IF(RISK_BAND IN ('CRITICAL','HIGH')) AS AT_RISK,
       COUNT_IF(RISK_BAND = 'CRITICAL')           AS CRITICAL,
       ROUND(AVG(RISK_SCORE), 1)                  AS AVG_RISK,
       COUNT_IF(DAYS_TO_RENEWAL BETWEEN 0 AND 90) AS RENEWALS_90D,
       SUM(IFF(DAYS_TO_RENEWAL BETWEEN 0 AND 90, ARR, 0)) AS ARR_RENEWING_90D
FROM ANALYTICS.VW_CUSTOMER_RISK;

-- D5. The narrative holds: Meridian's decline is visible in the raw telemetry.
-- EXPECT: adoption falling 84% -> 49%, six consecutive SLA breaches
SELECT u.USAGE_MONTH, u.ADOPTION_PCT, u.ACTIVE_USERS, u.LICENSED_USERS,
       s.UPTIME_PCT, s.TARGET_UPTIME_PCT, s.SLA_BREACH, s.CREDITS_ISSUED
FROM RAW.PRODUCT_USAGE u
JOIN RAW.SLA_METRICS s
  ON s.CUSTOMER_ID = u.CUSTOMER_ID AND s.METRIC_MONTH = u.USAGE_MONTH
WHERE u.CUSTOMER_ID = 'CUST-001'
ORDER BY u.USAGE_MONTH;


-- ============================================================================
-- SECTION E: Semantic layer  (pure SQL)
-- ============================================================================

-- E1. Semantic view exists with CA and AI extensions.  EXPECT: 1 row
SHOW SEMANTIC VIEWS IN SCHEMA APP;

-- E2. Structure.  EXPECT: 9 TABLE, 8 RELATIONSHIP, 16 AI_VERIFIED_QUERY entries
DESCRIBE SEMANTIC VIEW APP.DOCFUSION_CUSTOMER_INTELLIGENCE;

-- E3. Named metrics resolve.  EXPECT: 2 | 510000.00 | 16770000.00
SELECT * FROM SEMANTIC_VIEW(
    APP.DOCFUSION_CUSTOMER_INTELLIGENCE
    METRICS CUSTOMER_RISK.CUSTOMERS_AT_RISK,
            CUSTOMER_RISK.TOTAL_ARR_EXPOSURE,
            CUSTOMERS.TOTAL_ARR
);

-- E4. Cross-table join through CUSTOMER_RISK -> CUSTOMERS.
-- EXPECT: Sarah Chen highest avg risk (30.95), Michael Torres highest exposure ($240K)
SELECT * FROM SEMANTIC_VIEW(
    APP.DOCFUSION_CUSTOMER_INTELLIGENCE
    DIMENSIONS CUSTOMERS.CSM_NAME
    METRICS CUSTOMERS.CUSTOMER_COUNT, CUSTOMERS.TOTAL_ARR,
            CUSTOMER_RISK.AVG_RISK_SCORE, CUSTOMER_RISK.TOTAL_ARR_EXPOSURE
) ORDER BY AVG_RISK_SCORE DESC;

-- E5. Facts require aggregation. Referencing a bare fact must FAIL with
-- "Invalid metric expression". This is expected behaviour, not a defect.
SELECT * FROM SEMANTIC_VIEW(
    APP.DOCFUSION_CUSTOMER_INTELLIGENCE
    DIMENSIONS CUSTOMERS.CUSTOMER_NAME, CUSTOMER_RISK.RISK_BAND
    METRICS AVG(CUSTOMER_RISK.RISK_SCORE) AS RISK,
            SUM(CUSTOMER_RISK.ARR_EXPOSURE) AS EXPOSURE
) ORDER BY RISK DESC;

-- E6. Agents deployed.  EXPECT: DOCFUSION_CS_AGENT, DOCFUSION_CS_AGENT_SV_ONLY
SHOW AGENTS IN SCHEMA APP;


-- ============================================================================
-- SECTION F: AI enrichment  [CORTEX REQUIRED]
-- ============================================================================

-- F1. Prerequisite grant.
-- GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE ACCOUNTADMIN;

-- F2. Enrich the corpus.  EXPECT: "Documents enriched: 19"
-- CALL ENRICHED.SP_ENRICH_DOCUMENTS();

-- F3. Every document enriched, no null critical fields.  EXPECT: 19 / 0 / 0
-- SELECT COUNT(*) AS ENRICHED,
--        COUNT_IF(EXECUTIVE_SUMMARY IS NULL) AS NULL_SUMMARY,
--        COUNT_IF(RISK_LEVEL IS NULL)        AS NULL_RISK
-- FROM ENRICHED.DOCUMENT_INTELLIGENCE;

-- F4. Risk levels are from the allowed enum.  EXPECT: 0 rows
-- SELECT DOCUMENT_ID, RISK_LEVEL FROM ENRICHED.DOCUMENT_INTELLIGENCE
-- WHERE RISK_LEVEL NOT IN ('LOW','MEDIUM','HIGH','CRITICAL');

-- F5. Structured extraction produced usable arrays.  EXPECT: > 0 actions
-- SELECT COUNT(*) AS EXTRACTED_ACTIONS FROM ANALYTICS.VW_ACTION_QUEUE;

-- F6. Sanity check the AI against the ground truth we planted.
-- EXPECT: Meridian and TerraForge documents flagged CHURN_SIGNAL = TRUE;
--         Nexus GDPR incident flagged COMPLIANCE_SIGNAL = TRUE;
--         Pinnacle documents flagged EXPANSION_SIGNAL = TRUE and positive sentiment
-- SELECT CUSTOMER_NAME, DOC_TYPE, RISK_LEVEL, SENTIMENT_OVERALL,
--        CHURN_SIGNAL, COMPLIANCE_SIGNAL, EXPANSION_SIGNAL, ARR_AT_RISK
-- FROM ENRICHED.DOCUMENT_INTELLIGENCE
-- ORDER BY DECODE(RISK_LEVEL,'CRITICAL',1,'HIGH',2,'MEDIUM',3,'LOW',4), CUSTOMER_NAME;

-- F7. Enrichment is incremental. Re-running must enrich 0 documents.
-- EXPECT: "Documents enriched: 0"
-- CALL ENRICHED.SP_ENRICH_DOCUMENTS();

-- F8. The AI dimension now contributes to the composite score.
-- EXPECT: AI_DOCUMENT_RISK non-null; Nexus should rise above 41.7 given its
--         GDPR violation and key-rotation failure
-- SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND, ROUND(AI_DOCUMENT_RISK,0) AS AI_DOC
-- FROM ANALYTICS.VW_CUSTOMER_RISK ORDER BY RISK_SCORE DESC;


-- ============================================================================
-- SECTION G: Search, recommendations and agent  [CORTEX REQUIRED]
-- ============================================================================

-- G1. Build the search service, then confirm retrieval.  EXPECT: 5 results
-- SHOW CORTEX SEARCH SERVICES IN SCHEMA APP;
-- SELECT PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
--     'DOCFUSION_AI.APP.DOCUMENT_SEARCH',
--     '{"query": "recurring outages and reliability concerns",
--        "columns": ["FILE_NAME","DOC_TYPE","CUSTOMER_NAME"], "limit": 5}'
-- ))['results'] AS results;

-- G2. Generate recommendations.  EXPECT: "Recommendations generated: 15"
-- CALL ANALYTICS.SP_GENERATE_RECOMMENDATIONS();

-- G3. Recommended plays are from the allowed enum.  EXPECT: 0 rows
-- SELECT CUSTOMER_NAME, RECOMMENDED_PLAY FROM ANALYTICS.RECOMMENDATIONS
-- WHERE RECOMMENDED_PLAY NOT IN (
--   'ESCALATE_IMMEDIATELY','EXECUTIVE_REVIEW','RELIABILITY_REMEDIATION',
--   'OFFER_PREMIUM_SUPPORT','RENEWAL_OUTREACH','ADOPTION_CAMPAIGN',
--   'COMPLIANCE_RESPONSE','EXPANSION_MOTION','REFERENCE_REQUEST','MONITOR');

-- G4. Recommendations are plausible for the planted narrative.
-- EXPECT: Meridian and TerraForge get an escalation or executive play;
--         Pinnacle gets EXPANSION_MOTION or REFERENCE_REQUEST
-- SELECT CUSTOMER_NAME, RISK_BAND, RECOMMENDED_PLAY, CONFIDENCE
-- FROM ANALYTICS.RECOMMENDATIONS ORDER BY RISK_SCORE DESC;

-- G5. Root-cause analysis actually correlates the two data types.
-- Read these and confirm each cites BOTH a metric and a document finding.
-- SELECT CUSTOMER_NAME, ROOT_CAUSE_ANALYSIS
-- FROM ANALYTICS.RECOMMENDATIONS
-- WHERE RISK_BAND IN ('CRITICAL','HIGH') ORDER BY RISK_SCORE DESC;

-- G6. Agent test. Use the semantic_studio cortex_agent_query action:
--   {"action": "cortex_agent_query",
--    "fqn": "DOCFUSION_AI.APP.DOCFUSION_CS_AGENT",
--    "prompt": "Why is Meridian Healthcare high risk?"}
--
-- A passing answer must cite the six SLA breach months AND the adoption fall
-- from 84% to 49%, and explain that users abandoned the platform after the
-- January outage. That last point exists only in the QBR document, so an answer
-- containing it proves the structured/unstructured correlation is working.
