# DocFusion AI — CoCo CLI Guide

How to build, operate and interrogate DocFusion AI from the Snowflake CoCo CLI.

CoCo CLI plays two roles in this project: it was the **development environment** the whole system was built in, and it is the **primary interface for technical users** once deployed. Streamlit serves executives; CoCo serves the people who own the data.

---

## 1. Discovery — find the platform

```bash
# Find the semantic view that answers customer questions
cortex search object "customer risk renewal intelligence" --types=semantic-view

# Find the agents
cortex search object "customer success agent" --types=agent

# Inspect the fused view before writing SQL against it
cortex search table-details "DOCFUSION_AI.ANALYTICS.VW_CUSTOMER_RISK"
```

Running `cortex search object --types=semantic-view` **before** writing SQL is the habit worth demonstrating: it finds the governed semantic layer instead of reinventing joins over base tables.

---

## 2. Natural language querying

### Through Cortex Analyst against the semantic view

```bash
cortex analyst query "Show all customers at renewal risk" \
  --view=DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE

cortex analyst query "Why is Meridian Healthcare high risk?" \
  --view=DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE

cortex analyst query "How much ARR is at risk right now?" \
  --view=DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE

cortex analyst query "Which CSM has the riskiest book of business?" \
  --view=DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE

cortex analyst query "Which customers have declining adoption and how many seats are unused?" \
  --view=DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE
```

### Through the Agent (adds document retrieval)

The agent routes between the semantic view and Cortex Search. Use the `semantic_studio` `cortex_agent_query` action:

```json
{"action": "cortex_agent_query",
 "fqn": "DOCFUSION_AI.APP.DOCFUSION_CS_AGENT",
 "prompt": "Why is Meridian Healthcare high risk?"}
```

```json
{"action": "cortex_agent_query",
 "fqn": "DOCFUSION_AI.APP.DOCFUSION_CS_AGENT",
 "prompt": "What do our documents say about the TerraForge outages?"}
```

**This is the question that proves the architecture.** A correct answer to "Why is Meridian Healthcare high risk?" must contain both:

- the measured facts — six consecutive SLA breach months, adoption falling 84% → 49%
- the narrative cause — two clinical departments built manual workarounds after the 8 January outage and never returned

The second fact exists **only** in the QBR document. An answer containing it demonstrates genuine structured/unstructured correlation rather than two tools reporting side by side.

If the search service is unavailable, switch to `DOCFUSION_AI.APP.DOCFUSION_CS_AGENT_SV_ONLY`.

---

## 3. Operating the pipeline

```sql
-- Ingest newly staged documents (idempotent, safe to re-run)
CALL DOCFUSION_AI.RAW.SP_INGEST_DOCUMENTS();

-- Enrich only what is new or changed          [Cortex]
CALL DOCFUSION_AI.ENRICHED.SP_ENRICH_DOCUMENTS();

-- Re-enrich everything after changing a prompt [Cortex]
CALL DOCFUSION_AI.ENRICHED.SP_ENRICH_DOCUMENTS('claude-sonnet-4-5', TRUE);

-- Recommendations for accounts at MEDIUM and above (cheaper) [Cortex]
CALL DOCFUSION_AI.ANALYTICS.SP_GENERATE_RECOMMENDATIONS('claude-sonnet-4-5', 30);

-- Enable scheduled enrichment
ALTER TASK DOCFUSION_AI.ENRICHED.TASK_ENRICH_DOCUMENTS RESUME;
```

Upload new documents:

```bash
snow stage copy ./new_docs/ @DOCFUSION_AI.RAW.DOCUMENTS/qbr_reports/ --overwrite
```

---

## 4. Interrogating the risk model

```sql
-- Portfolio ranking
SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND, ARR_EXPOSURE,
       ARRAY_TO_STRING(PRIMARY_RISK_DRIVERS, ' | ') AS DRIVERS
FROM DOCFUSION_AI.ANALYTICS.VW_CUSTOMER_RISK
ORDER BY RISK_SCORE DESC;

-- "Why?" for one account — the sub-score decomposition
SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND,
       ROUND(RELIABILITY_RISK,0) AS RELIABILITY,
       ROUND(ADOPTION_RISK,0)    AS ADOPTION,
       ROUND(SUPPORT_RISK,0)     AS SUPPORT,
       ROUND(COMMERCIAL_RISK,0)  AS COMMERCIAL,
       ROUND(AI_DOCUMENT_RISK,0) AS AI_DOCUMENTS
FROM DOCFUSION_AI.ANALYTICS.VW_CUSTOMER_RISK
WHERE CUSTOMER_ID = 'CUST-001';

-- The correlation, in one query: telemetry beside the document finding
SELECT r.CUSTOMER_NAME, r.RISK_SCORE,
       r.BREACH_MONTHS, r.LATEST_ADOPTION_PCT, r.ADOPTION_CHANGE_PCT,
       d.DOC_TYPE, d.RISK_LEVEL, d.EXECUTIVE_SUMMARY
FROM DOCFUSION_AI.ANALYTICS.VW_CUSTOMER_RISK r
JOIN DOCFUSION_AI.ENRICHED.DOCUMENT_INTELLIGENCE d
  ON d.CUSTOMER_ID = r.CUSTOMER_ID
WHERE r.RISK_BAND IN ('CRITICAL','HIGH')
ORDER BY r.RISK_SCORE DESC, d.RISK_LEVEL;

-- Prioritised work queue extracted from documents by AI
SELECT CUSTOMER_NAME, PRIORITY, ACTION, OWNER, DUE_DATE, FILE_NAME
FROM DOCFUSION_AI.ANALYTICS.VW_ACTION_QUEUE
ORDER BY PRIORITY_ORDINAL, RISK_SCORE DESC NULLS LAST;
```

---

## 5. Querying the semantic view directly

Named metrics require no aggregation; bare facts do.

```sql
-- Named metrics
SELECT * FROM SEMANTIC_VIEW(
    DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE
    METRICS CUSTOMER_RISK.CUSTOMERS_AT_RISK,
            CUSTOMER_RISK.TOTAL_ARR_EXPOSURE,
            CUSTOMERS.TOTAL_ARR
);
-- → 2 | 510000.00 | 16770000.00

-- Cross-table: CSM book of business
SELECT * FROM SEMANTIC_VIEW(
    DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE
    DIMENSIONS CUSTOMERS.CSM_NAME
    METRICS CUSTOMERS.CUSTOMER_COUNT, CUSTOMERS.TOTAL_ARR,
            CUSTOMER_RISK.AVG_RISK_SCORE, CUSTOMER_RISK.TOTAL_ARR_EXPOSURE
) ORDER BY AVG_RISK_SCORE DESC;

-- Facts must be aggregated. This FAILS with "Invalid metric expression":
--   METRICS CUSTOMER_RISK.RISK_SCORE
-- This works:
--   METRICS AVG(CUSTOMER_RISK.RISK_SCORE) AS RISK
```

---

## 6. Managing the semantic view and agents

Always use the `semantic_studio` tooling rather than hand-written DDL — it validates spec shape, which matters because the agent spec is strict.

```json
{"action": "semantic_view_read", "source": "snowflake",
 "fqn": "DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE"}

{"action": "semantic_view_deploy",
 "file_path": "cortex_project/DOCFUSION_CUSTOMER_INTELLIGENCE.sv.yaml",
 "fqn": "DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE"}

{"action": "cortex_agent_save",
 "file_path": "cortex_project/DOCFUSION_CS_AGENT.agent.yaml",
 "fqn": "DOCFUSION_AI.APP.DOCFUSION_CS_AGENT"}
```

Add a metric:

```json
{"action": "backend", "tool": "semantic_model_edit",
 "file_path": "cortex_project/DOCFUSION_CUSTOMER_INTELLIGENCE.sv.yaml",
 "parameters": {"operations": [
   {"operation": "add_metric", "params": {
      "table": "CUSTOMER_RISK", "name": "MAX_RISK_SCORE",
      "expression": "MAX(RISK_SCORE)",
      "description": "Highest composite risk score in the selection."}}]}}
```

Two gotchas learned the hard way:

- `add_metric` takes **`expression`**, not `expr`.
- Agent `sample_questions` must be a list of **objects with a `question` key**. Bare strings fail with `agent spec is invalid`.

---

## 7. Health check

```sql
-- Which pipeline stages have run?
SELECT
  (SELECT COUNT(*) FROM DOCFUSION_AI.RAW.DOCUMENTS_RAW)              AS INGESTED,
  (SELECT COUNT(*) FROM DOCFUSION_AI.ENRICHED.DOCUMENT_INTELLIGENCE) AS ENRICHED,
  (SELECT COUNT(*) FROM DOCFUSION_AI.ANALYTICS.RECOMMENDATIONS)      AS RECOMMENDATIONS,
  (SELECT DOCFUSION_AI.ANALYTICS.FN_AS_OF_DATE())                    AS AS_OF_DATE;
```

If `AS_OF_DATE` returns today rather than `2025-03-31`, the config row is missing and every renewal will read as lapsed — see `architecture.md` §6.

Full suite with expected values: `tests/test_queries.sql`.

---

## 8. Docs, not memory

```bash
cortex search docs "AI_COMPLETE response_format structured output"
cortex search docs "CREATE CORTEX SEARCH SERVICE attributes target lag"
cortex search docs "semantic view metrics facts dimensions"
```

Worth doing every time. During this build, `cortex search docs` corrected two things memory got wrong: `AI_PARSE_DOCUMENT` does **not** accept Markdown (it is the output format), and `AI_CLASSIFY` returns `:labels` while `AI_SENTIMENT` returns `:categories`.

---

*Co-authored with CoCo.*
