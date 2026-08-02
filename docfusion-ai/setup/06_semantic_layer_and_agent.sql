-- DocFusion AI: Cortex Search Service, semantic view and agent deployment
-- Co-authored with CoCo

/*
=============================================================================
DocFusion AI - Enterprise Unstructured Data Intelligence Platform
Module 6: Semantic Layer, Cortex Search & Cortex Agent
=============================================================================
This module delivers the natural language interaction layer:

  1. CORTEX SEARCH SERVICE  [CORTEX]  - document retrieval over the corpus
  2. SEMANTIC VIEW          (SQL)     - structured NL querying via Analyst
  3. CORTEX AGENT           (SQL)     - the unified NL interface
  4. GRANTS                 (SQL)     - access for CoCo CLI and Streamlit

-----------------------------------------------------------------------------
DEPLOYMENT STATUS ON THE BUILD ACCOUNT
-----------------------------------------------------------------------------
Deployed and validated:
  DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE  (semantic view)
    9 logical tables, 8 relationships, 13 metrics, 16 verified queries.
    Verified with live SEMANTIC_VIEW() queries - see the tests at the end.

  DOCFUSION_AI.APP.DOCFUSION_CS_AGENT               (agent, full spec)
    Semantic view tool + document search tool. Saved successfully. The
    DocumentSearch tool will fail at RUNTIME until the Cortex Search Service
    in step 1 exists - agent save does not validate tool resource existence.

  DOCFUSION_AI.APP.DOCFUSION_CS_AGENT_SV_ONLY       (agent, no search tool)
    Fully functional on any Cortex-enabled account without Cortex Search.
    Use this one if you want an agent that works before the search service
    is built. Its orchestration instructions explain the missing capability
    to users rather than hallucinating document quotes.

Blocked on this account (trial):
  Step 1, the Cortex Search Service. CREATE CORTEX SEARCH SERVICE requires
  EMBED_TEXT_768, which trial accounts reject with:
      "AI function EMBED_TEXT_768 is not available for trial accounts"
=============================================================================
*/

USE DATABASE DOCFUSION_AI;

-- ============================================================================
-- 0. PREREQUISITE GRANT  [required for all Cortex features]
-- ============================================================================
-- The executing role needs the Cortex user database role to call any Cortex
-- AI function, build a Cortex Search Service, or run Cortex Analyst.
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE ACCOUNTADMIN;


-- ============================================================================
-- 1. CORTEX SEARCH SERVICE   [CORTEX EXECUTION POINT]
--
-- Indexes the document corpus for semantic retrieval. This is what backs the
-- agent's DocumentSearch tool and answers "what does this document say".
--
-- Design notes:
--   - Indexes RAW_TEXT, the full document body, so retrieval works on the
--     original language rather than on AI summaries.
--   - ATTRIBUTES are filterable at query time, letting the agent scope a
--     search to one customer or one document type.
--   - TARGET_LAG of 1 hour keeps the index fresh as documents land without
--     paying for continuous refresh on a corpus this size.
--   - Joins to VW_DOCUMENT_CUSTOMER_LINK so every indexed chunk carries its
--     resolved CUSTOMER_ID, which makes customer-scoped retrieval possible.
-- ============================================================================
CREATE OR REPLACE CORTEX SEARCH SERVICE APP.DOCUMENT_SEARCH
    ON RAW_TEXT
    ATTRIBUTES DOC_TYPE, CUSTOMER_ID, CUSTOMER_NAME, FILE_NAME
    WAREHOUSE = DOCFUSION_WH
    TARGET_LAG = '1 hour'
    COMMENT = '[CORTEX] Semantic search over the enterprise document corpus'
    AS
    SELECT
        l.DOCUMENT_ID,
        l.FILE_NAME,
        l.DOC_TYPE,
        l.CUSTOMER_ID,
        l.CUSTOMER_NAME,
        l.RAW_TEXT
    FROM ENRICHED.VW_DOCUMENT_CUSTOMER_LINK l;


-- ============================================================================
-- 2. SEMANTIC VIEW  (deployed via the semantic_studio tooling)
--
-- Not re-declared here as DDL. The canonical definition lives in
--   cortex_project/DOCFUSION_CUSTOMER_INTELLIGENCE.sv.yaml
-- and is deployed with the semantic_studio semantic_view_deploy action, which
-- validates the YAML against Snowflake before creating the object.
--
-- Structure (validated):
--   Logical tables : CUSTOMERS (hub), CUSTOMER_RISK, PRODUCTS, RENEWALS,
--                    SUPPORT_CASES, SLA_METRICS, PRODUCT_USAGE,
--                    DOCUMENT_INTELLIGENCE, RECOMMENDATIONS
--   Relationships  : all 8 fact tables join to CUSTOMERS; PRODUCT_USAGE also
--                    joins to PRODUCTS
--   Metrics        : 13 named metrics including AVG_RISK_SCORE,
--                    TOTAL_ARR_EXPOSURE, CUSTOMERS_AT_RISK, TOTAL_ARR,
--                    BREACH_MONTH_COUNT, CHURN_SIGNAL_COUNT
--   Verified qs    : 16, covering every demo question
--
-- CUSTOMER_RISK is backed by the view ANALYTICS.VW_CUSTOMER_RISK with an
-- explicit primary_key on CUSTOMER_ID. FastGen silently drops views because it
-- cannot infer a key from them, so this table was added to the YAML by hand.
-- It only exposes columns that exist nowhere else in the model, so Cortex
-- Analyst is never given two competing sources for the same measure.
-- ============================================================================


-- ============================================================================
-- 3. CORTEX AGENTS  (deployed via the semantic_studio tooling)
--
-- Canonical definitions:
--   cortex_project/DOCFUSION_CS_AGENT.agent.yaml          (semantic view + search)
--   cortex_project/DOCFUSION_CS_AGENT_SV_ONLY.agent.yaml  (semantic view only)
--
-- Deploy with the semantic_studio cortex_agent_save action. Do not hand-write
-- CREATE AGENT SQL - the tooling validates the spec shape, which matters
-- because the spec is strict. In particular sample_questions must be a list of
-- objects with a question key:
--     sample_questions:
--       - question: 'Show all customers at renewal risk'
-- A list of bare strings is rejected with "agent spec is invalid".
--
-- Both agents set explicit orchestration instructions so that:
--   - metric questions route to the semantic view,
--   - document questions route to Cortex Search,
--   - "why" questions call the semantic view FIRST to establish the numbers,
--     then search for the narrative that explains them, and synthesise both.
-- That last rule is what turns the demo from two disconnected tools into an
-- actual correlation story.
-- ============================================================================


-- ============================================================================
-- 4. GRANTS  (SQL - adjust role names for your environment)
-- ============================================================================
-- Replace DOCFUSION_ANALYST with the role your CS users hold.
-- CREATE ROLE IF NOT EXISTS DOCFUSION_ANALYST;

-- GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER      TO ROLE DOCFUSION_ANALYST;
-- GRANT USAGE ON DATABASE  DOCFUSION_AI          TO ROLE DOCFUSION_ANALYST;
-- GRANT USAGE ON SCHEMA    DOCFUSION_AI.RAW      TO ROLE DOCFUSION_ANALYST;
-- GRANT USAGE ON SCHEMA    DOCFUSION_AI.ENRICHED TO ROLE DOCFUSION_ANALYST;
-- GRANT USAGE ON SCHEMA    DOCFUSION_AI.ANALYTICS TO ROLE DOCFUSION_ANALYST;
-- GRANT USAGE ON SCHEMA    DOCFUSION_AI.APP      TO ROLE DOCFUSION_ANALYST;
-- GRANT USAGE ON WAREHOUSE DOCFUSION_WH          TO ROLE DOCFUSION_ANALYST;

-- SELECT on the objects the semantic view reads
-- GRANT SELECT ON ALL TABLES IN SCHEMA DOCFUSION_AI.RAW       TO ROLE DOCFUSION_ANALYST;
-- GRANT SELECT ON ALL TABLES IN SCHEMA DOCFUSION_AI.ENRICHED  TO ROLE DOCFUSION_ANALYST;
-- GRANT SELECT ON ALL TABLES IN SCHEMA DOCFUSION_AI.ANALYTICS TO ROLE DOCFUSION_ANALYST;
-- GRANT SELECT ON ALL VIEWS  IN SCHEMA DOCFUSION_AI.ENRICHED  TO ROLE DOCFUSION_ANALYST;
-- GRANT SELECT ON ALL VIEWS  IN SCHEMA DOCFUSION_AI.ANALYTICS TO ROLE DOCFUSION_ANALYST;

-- The NL layer itself
-- GRANT USAGE ON SEMANTIC VIEW        DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE TO ROLE DOCFUSION_ANALYST;
-- GRANT USAGE ON CORTEX SEARCH SERVICE DOCFUSION_AI.APP.DOCUMENT_SEARCH                TO ROLE DOCFUSION_ANALYST;
-- GRANT USAGE ON AGENT                DOCFUSION_AI.APP.DOCFUSION_CS_AGENT              TO ROLE DOCFUSION_ANALYST;


/*
=============================================================================
VALIDATION TESTS  (pure SQL - these all pass on the build account)
=============================================================================

-- Structure check
SHOW SEMANTIC VIEWS IN SCHEMA DOCFUSION_AI.APP;
DESCRIBE SEMANTIC VIEW DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE;
SHOW AGENTS IN SCHEMA DOCFUSION_AI.APP;

-- Named metrics resolve. Returned 2 / $510,000 / $16,770,000 on the sample data.
SELECT * FROM SEMANTIC_VIEW(
    DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE
    METRICS CUSTOMER_RISK.CUSTOMERS_AT_RISK,
            CUSTOMER_RISK.TOTAL_ARR_EXPOSURE,
            CUSTOMERS.TOTAL_ARR
);

-- Cross-table join through the CUSTOMER_RISK -> CUSTOMERS relationship.
-- "Which CSM has the riskiest book of business?"
SELECT * FROM SEMANTIC_VIEW(
    DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE
    DIMENSIONS CUSTOMERS.CSM_NAME
    METRICS CUSTOMERS.CUSTOMER_COUNT, CUSTOMERS.TOTAL_ARR,
            CUSTOMER_RISK.AVG_RISK_SCORE, CUSTOMER_RISK.TOTAL_ARR_EXPOSURE
) ORDER BY AVG_RISK_SCORE DESC;

-- Per-customer risk ranking. Facts require aggregation in SEMANTIC_VIEW();
-- referencing a bare fact raises "Invalid metric expression".
SELECT * FROM SEMANTIC_VIEW(
    DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE
    DIMENSIONS CUSTOMERS.CUSTOMER_NAME, CUSTOMER_RISK.RISK_BAND
    METRICS AVG(CUSTOMER_RISK.RISK_SCORE) AS RISK,
            SUM(CUSTOMER_RISK.ARR_EXPOSURE) AS EXPOSURE
) ORDER BY RISK DESC;

=============================================================================
CORTEX SEARCH SERVICE TESTS  [CORTEX - run once step 1 succeeds]
=============================================================================

SHOW CORTEX SEARCH SERVICES IN SCHEMA DOCFUSION_AI.APP;

-- Retrieval smoke test
SELECT PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'DOCFUSION_AI.APP.DOCUMENT_SEARCH',
    '{
       "query": "recurring outages and reliability concerns",
       "columns": ["FILE_NAME", "DOC_TYPE", "CUSTOMER_NAME"],
       "limit": 5
     }'
))['results'] AS results;

-- Customer-scoped retrieval, exercising the ATTRIBUTES filter
SELECT PARSE_JSON(SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
    'DOCFUSION_AI.APP.DOCUMENT_SEARCH',
    '{
       "query": "why did adoption decline",
       "columns": ["FILE_NAME", "DOC_TYPE"],
       "filter": {"@eq": {"CUSTOMER_ID": "CUST-001"}},
       "limit": 5
     }'
))['results'] AS results;

=============================================================================
AGENT TESTS  [CORTEX - requires Cortex Analyst]
=============================================================================
Test with the semantic_studio cortex_agent_query action rather than raw SQL:

  {"action": "cortex_agent_query",
   "fqn": "DOCFUSION_AI.APP.DOCFUSION_CS_AGENT",
   "prompt": "Why is Meridian Healthcare high risk?"}

Questions worth testing, in order of increasing difficulty:
  1. "Show all customers at renewal risk"                  - single table
  2. "How much ARR is at risk right now?"                  - named metric
  3. "Which CSM has the riskiest book of business?"         - cross-table join
  4. "Why is Meridian Healthcare high risk?"                - sub-score reasoning
  5. "What do our documents say about the TerraForge outages?" - search tool
  6. "What actions should customer success take this week?"  - recommendations

Question 5 is the one that proves structured/unstructured correlation, because
it forces the agent to use both tools and reconcile them.
=============================================================================
*/
