# DocFusion AI

**Enterprise Unstructured Data Intelligence Platform**

> Transform enterprise documents into actionable business intelligence.

Built for the **Snowflake CoCo CLI Hackathon 2026** — Challenge 2, Unstructured Data Intelligence System.

---

## The problem

A Customer Success Manager owns 15 enterprise accounts worth $16.8M in ARR. Every quarter they receive QBR reports, support tickets, incident reports, meeting notes, contracts and renewal summaries. In parallel they have structured telemetry: SLA measurements, support case history, product usage, renewal schedules.

Both halves are individually useless.

The numbers tell you Meridian Healthcare's adoption fell from 84% to 49%. They do **not** tell you why. The QBR does: after a four-hour outage on 8 January, two clinical departments built manual workarounds and never came back. *"Teams stopped trusting the data, so they stopped using the data."*

The document tells you there is a problem. It does **not** tell you the problem is worth $200,000 and that the renewal is due in zero days.

**DocFusion AI joins the two and produces a recommendation.**

---

## What it does

| Capability | How |
|---|---|
| Ingest documents | Snowflake stage → `RAW.DOCUMENTS_RAW`, idempotent |
| Understand documents | `AI_CLASSIFY`, `AI_SENTIMENT`, `AI_COMPLETE` with a JSON schema |
| Correlate with enterprise data | Five-dimension signal views → `VW_CUSTOMER_360` |
| Score risk explainably | `VW_CUSTOMER_RISK` — composite plus five sub-scores |
| Recommend actions | `AI_COMPLETE` over a fused evidence package |
| Answer natural language | Cortex Agent over a Semantic View + Cortex Search |
| Executive interface | Streamlit in Snowflake, four pages |

---

## Architecture

```
                    ┌─────────────────────────────────────────┐
   Documents ──────▶│ @RAW.DOCUMENTS  (stage)                 │
   PDF/DOCX/MD      └──────────────────┬──────────────────────┘
                                       │ SP_INGEST_DOCUMENTS
                                       ▼
                    ┌─────────────────────────────────────────┐
                    │ RAW.DOCUMENTS_RAW                       │
                    └──────────────────┬──────────────────────┘
                                       │ SP_ENRICH_DOCUMENTS  [Cortex]
                                       │ AI_CLASSIFY / AI_SENTIMENT / AI_COMPLETE
                                       ▼
                    ┌─────────────────────────────────────────┐
                    │ ENRICHED.DOCUMENT_INTELLIGENCE          │
                    │ risk · signals · sentiment · summaries  │
                    └──────────────────┬──────────────────────┘
                                       │
   Structured data ────────────────┐   │
   customers · products · SLA      │   │
   support · renewals · usage      ▼   ▼
                    ┌─────────────────────────────────────────┐
                    │ CORRELATION ENGINE                      │
                    │ 5 signal views → VW_CUSTOMER_360        │
                    │            → VW_CUSTOMER_RISK           │
                    └──────────────────┬──────────────────────┘
                                       │ SP_GENERATE_RECOMMENDATIONS [Cortex]
                                       ▼
                    ┌─────────────────────────────────────────┐
                    │ ANALYTICS.RECOMMENDATIONS               │
                    └──────────────────┬──────────────────────┘
                                       ▼
              ┌────────────────────────┴────────────────────────┐
              │ SEMANTIC VIEW  +  CORTEX SEARCH                 │
              │            ▼                                    │
              │       CORTEX AGENT                              │
              └────────┬──────────────────────┬─────────────────┘
                       ▼                      ▼
                  CoCo CLI              Streamlit in Snowflake
              (technical users)         (executives / CS teams)
```

Full detail in [`architecture.md`](architecture.md).

---

## Why the risk score is explainable

A single number nobody can interrogate is not decision support. Every score decomposes:

```
Meridian Healthcare Systems — 74.0 CRITICAL

  Reliability   88/100  (25%)  6 SLA breach months, 13 P1 incidents, $40,800 credits
  Adoption      61/100  (25%)  49% current (−35 pts), 255 unused seats
  Support       67/100  (15%)  5 cases, 4 escalated, 2 unresolved, CSAT 2.0/5
  Commercial    78/100  (20%)  AT_RISK, $1,850,000 → $1,650,000 (−10.8%)
  AI documents   —      (15%)  6 documents analysed
```

Weights are renormalised across dimensions that have data. An account with no usage telemetry is **not** treated as zero-risk on adoption — that would understate risk.

---

## Repository layout

```
docfusion-ai/
├── README.md
├── architecture.md
├── requirements.txt
├── setup/
│   ├── 01_database_setup.sql            Database, 4 schemas, stage, warehouse
│   ├── 02_structured_tables.sql          7 tables
│   ├── 02_seed_structured_data.sql       168 rows of correlated sample data
│   ├── 03_document_tables.sql            Ingestion + idempotent procedure
│   ├── 04_ai_enrichment_pipeline.sql     [Cortex] AI enrichment
│   ├── 05_correlation_risk_engine.sql    Signal views, risk score, action queue
│   └── 06_semantic_layer_and_agent.sql   [Cortex] Search service, grants
├── sample_data/documents/                19 synthetic enterprise documents
├── demo/
│   ├── demo_script.md                    8-minute walkthrough
│   └── coco_cli_examples.md              CoCo CLI interaction guide
└── tests/test_queries.sql                Validation suite with expected results

docfusion-app/                            Streamlit in Snowflake
├── snowflake.yml
├── streamlit_app.py
├── utils/data.py
└── app_pages/                            4 pages

cortex_project/                           Semantic view + agent specs
├── DOCFUSION_CUSTOMER_INTELLIGENCE.sv.yaml
├── DOCFUSION_CS_AGENT.agent.yaml
└── DOCFUSION_CS_AGENT_SV_ONLY.agent.yaml
```

`docfusion-app/` is a top-level folder because Snowflake Workspace Streamlit apps must be first-level directories — it cannot live inside `docfusion-ai/`.

---

## Deployment

### Prerequisites

- Snowflake account with **Cortex enabled** (see the limitation note below)
- `ACCOUNTADMIN`, or a role with `CREATE DATABASE`, `CREATE AGENT`, `CREATE SEMANTIC VIEW`
- Snowflake CLI (`snow`) for uploading documents

### 1. Foundation and data

```sql
-- Run in order:
!source setup/01_database_setup.sql
!source setup/02_structured_tables.sql
!source setup/02_seed_structured_data.sql
!source setup/03_document_tables.sql
```

### 2. Upload the document corpus

```bash
cd docfusion-ai/sample_data/documents
for d in qbr_reports support_tickets incident_reports meeting_notes contracts renewal_summaries; do
  snow stage copy "$d/" "@DOCFUSION_AI.RAW.DOCUMENTS/$d/" --overwrite
done
```

```sql
CALL DOCFUSION_AI.RAW.SP_INGEST_DOCUMENTS();   -- expect 19 documents
```

### 3. Correlation engine (no Cortex needed)

```sql
!source setup/05_correlation_risk_engine.sql
```

Validate immediately:

```sql
SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND, ARR_EXPOSURE
FROM DOCFUSION_AI.ANALYTICS.VW_CUSTOMER_RISK ORDER BY RISK_SCORE DESC;
```

Expect Meridian 74.0 and TerraForge 73.1 as CRITICAL.

### 4. AI layer (requires Cortex)

```sql
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE ACCOUNTADMIN;

!source setup/04_ai_enrichment_pipeline.sql
CALL DOCFUSION_AI.ENRICHED.SP_ENRICH_DOCUMENTS();          -- expect 19 enriched

!source setup/06_semantic_layer_and_agent.sql              -- builds Cortex Search
CALL DOCFUSION_AI.ANALYTICS.SP_GENERATE_RECOMMENDATIONS(); -- expect 15
```

### 5. Semantic view and agents

Deploy with the `semantic_studio` tooling, not hand-written DDL — it validates the spec shape:

```
semantic_view_deploy  cortex_project/DOCFUSION_CUSTOMER_INTELLIGENCE.sv.yaml
                      → DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE
cortex_agent_save     cortex_project/DOCFUSION_CS_AGENT.agent.yaml
                      → DOCFUSION_AI.APP.DOCFUSION_CS_AGENT
```

### 6. Streamlit

Open `docfusion-app/streamlit_app.py` in a Snowflake Workspace and click **Run**. Consider switching `query_warehouse` to `DOCFUSION_WH` in App Settings.

### 7. Validate

```sql
!source tests/test_queries.sql
```

Sections A–E pass on any account. F–G require Cortex.

---

## Known limitation: trial accounts

This project was built on a Snowflake **trial** account, where every Cortex AI capability is rejected:

| Capability | Error |
|---|---|
| `AI_COMPLETE`, `AI_CLASSIFY`, `AI_SENTIMENT`, `AI_EXTRACT` | `not available for trial accounts` |
| `CORTEX.COMPLETE`, `SUMMARIZE`, `SENTIMENT` | `not available for trial accounts` |
| Cortex Search Service | `EMBED_TEXT_768 is not available for trial accounts` |

Account configuration was **not** the cause — `CORTEX_MODELS_ALLOWLIST = ALL` and `CORTEX_ENABLED_CROSS_REGION = ANY_REGION`. The restriction is the account type.

**What this means for the code.** Every object is written to production standard and marked `[CORTEX EXECUTION POINT]` where it needs Cortex. The following are **deployed and validated** on the build account:

- All 7 structured tables, 168 rows, zero orphans
- 19 documents ingested, idempotency verified, 19/19 linked to customers
- All 5 signal views, `VW_CUSTOMER_360`, `VW_CUSTOMER_RISK`, `VW_ACTION_QUEUE`
- Semantic view: 9 tables, 8 relationships, 13 metrics, 16 verified queries — validated with live `SEMANTIC_VIEW()` queries
- Both Cortex Agents saved successfully
- All four Streamlit pages, every SQL statement executed against Snowflake

The following are **written but unexecuted**: `SP_ENRICH_DOCUMENTS`, `SP_GENERATE_RECOMMENDATIONS`, `CORTEX SEARCH SERVICE DOCUMENT_SEARCH`. Their SQL syntax and AI function signatures were verified against Snowflake documentation rather than memory, but **prompt quality and model output shapes remain unvalidated** until run on a Cortex-enabled account. That is the honest residual risk.

The application degrades explicitly rather than silently: with `DOCUMENT_INTELLIGENCE` empty, the risk score renormalises across four dimensions and every page states which stage has not run.

---

## Sample data

15 fictional customers, deliberately correlated so the AI can discover real insight rather than paraphrase documents:

| Account | Risk | The planted story |
|---|---|---|
| Meridian Healthcare | 74.0 CRITICAL | 6 straight SLA breaches → outage → departments abandon platform → adoption 84%→49% → 255 unused seats → $200K downsell demand, renewal due today, sponsor disengaged, competitor evaluation booked |
| TerraForge Manufacturing | 73.1 CRITICAL | Uptime degrading monthly, permanent telemetry data loss, adoption halved, formally requesting 26% scope reduction |
| Nexus Financial | 41.7 MEDIUM | GDPR residency violation, silent key-rotation failure, FCA audit pressure — risk lives mostly in documents, so this score should **rise** once enrichment runs |
| Pinnacle Software | 3.8 LOW | Clean SLA, adoption 87%→98%, expanding — the advocate |
| BlueStar Aerospace | 6.6 LOW | Largest account, renewed early on 3 years, near-perfect metrics |

Nexus is the most interesting case: it demonstrates that the AI document dimension adds signal the structured data misses.

All names, people and events are fictional. No confidential or copyrighted material.

---

## Bugs found and fixed during the build

Documented because they show the engineering, not just the output.

1. **Stale reference date.** The corpus is pinned to Q1 2025 but the engine measured renewal proximity from `CURRENT_DATE()`. Every renewal read as lapsed (−489 to −306 days), inflating commercial risk to 45–50 on four healthy accounts. Fixed with `ANALYTICS.FN_AS_OF_DATE()` reading from a config table, falling back to `CURRENT_DATE()` in production.
2. **`AI_PARSE_DOCUMENT` cannot read Markdown.** It accepts `.pdf/.docx/.pptx` only; Markdown is its *output* format. Added `FF_WHOLE_FILE` for text ingestion and kept an `AI_PARSE_DOCUMENT` branch for binaries.
3. **FastGen silently dropped `VW_CUSTOMER_RISK`.** Views have no inferrable primary key, so the most important object vanished — taking 7 of 10 verified queries with it. Added by hand with an explicit `primary_key`.
4. **`DOCUMENT_INTELLIGENCE` had no relationship to `CUSTOMERS`.** Document-to-customer-attribute questions would have failed.
5. **Zero metrics in the generated semantic model.** Bare facts raise `Invalid metric expression`. Added 13 named metrics.
6. **Agent `sample_questions` must be objects with a `question` key.** Bare strings fail with `agent spec is invalid`.
7. **`LATERAL FLATTEN` cannot sit left of a `LEFT JOIN`.** Restructured `VW_ACTION_QUEUE` into a CTE.
8. **A wrong test assertion.** Test D3 originally asserted no LOW account may carry any risk driver. It failed on Prism (support 56) and Atlas (commercial 55, renewal in 30 days) — both legitimate. The assertion was wrong, not the data; corrected to test the actual stale-date defect.

---

## Documentation

- [`architecture.md`](architecture.md) — design decisions and scoring model
- [`demo/demo_script.md`](demo/demo_script.md) — 8-minute walkthrough
- [`demo/coco_cli_examples.md`](demo/coco_cli_examples.md) — CoCo CLI usage
- [`tests/test_queries.sql`](tests/test_queries.sql) — validation with expected values

---

*Built with Snowflake Cortex, Cortex Analyst, Cortex Search, Cortex Agents and Streamlit in Snowflake.*
*Co-authored with CoCo.*
