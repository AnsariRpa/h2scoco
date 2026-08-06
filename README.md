# DocFusion AI

Built for the Snowflake Cortex Code CLI Hackathon 2026 – Challenge 2: Unstructured Data Intelligence System

> Transform enterprise documents into actionable business intelligence.

---

## Start here

📖 **[`docfusion-ai/README.md`](docfusion-ai/README.md)** — the full project README: problem statement, architecture, deployment steps, validated results and known limitations.

---

## Architecture

<img width="1271" height="658" alt="image" src="https://github.com/user-attachments/assets/2628207e-2aaa-4458-a244-ca8c64d85c1b" />

---

## Why this repository has three top-level folders

Snowflake Workspaces require a Streamlit application to live in a **first-level directory**. It cannot be nested inside another project folder. The repository root is therefore the Workspace root, and the three folders below are siblings by platform constraint rather than by preference.

| Folder | Contents |
|---|---|
| **[`docfusion-ai/`](docfusion-ai/)** | The core project — SQL modules, sample data, documentation, tests |
| **[`docfusion-app/`](docfusion-app/)** | Streamlit in Snowflake application (4 pages) |
| **[`cortex_project/`](cortex_project/)** | Semantic View and Cortex Agent specifications |

---

## What it does

A Customer Success Manager owns 15 enterprise accounts worth $16.8M in ARR. They receive QBRs, support tickets, incident reports, meeting notes, contracts and renewal summaries. Separately they have SLA telemetry, support history, product usage and renewal schedules.

Each half is individually insufficient.

The numbers say Meridian Healthcare's adoption fell 84% → 49%. They don't say **why**. The QBR does: after a four-hour outage on 8 January, two clinical departments built manual workarounds and never returned — *"teams stopped trusting the data, so they stopped using the data."*

The document says there's a problem. It doesn't say the problem is worth **$200,000** and the renewal is due in **zero days**.

DocFusion AI joins the two and produces a recommendation.

---

## Repository map

```

Simple View

setup/
├── Database
├── Structured Data
├── Documents
├── AI Enrichment
├── Correlation Engine
└── Semantic Layer

Detailed View
.
├── README.md                          ← you are here
├── .gitignore
│
├── docfusion-ai/                      Core project
│   ├── README.md                      ← full documentation
│   ├── architecture.md                Design decisions, scoring model
│   ├── requirements.txt
│   ├── setup/                         7 SQL modules, deploy in order
│   │   ├── 01_database_setup.sql
│   │   ├── 02_structured_tables.sql
│   │   ├── 02_seed_structured_data.sql
│   │   ├── 03_document_tables.sql
│   │   ├── 04_ai_enrichment_pipeline.sql       [Cortex]
│   │   ├── 05_correlation_risk_engine.sql
│   │   └── 06_semantic_layer_and_agent.sql     [Cortex]
│   ├── sample_data/documents/         19 synthetic enterprise documents
│   ├── demo/
│   │   ├── demo_script.md             8-minute walkthrough
│   │   └── coco_cli_examples.md       CoCo CLI usage guide
│   └── tests/test_queries.sql         Validation suite with expected values
│
├── docfusion-app/                     Streamlit in Snowflake
│   ├── snowflake.yml
│   ├── streamlit_app.py               Entry point
│   ├── pyproject.toml
│   ├── utils/data.py                  Cached, parameterized query layer
│   └── app_pages/
│       ├── executive_overview.py
│       ├── customer_intelligence.py
│       ├── document_explorer.py
│       └── ai_assistant.py
│
└── cortex_project/                    Deployed via semantic_studio tooling
    ├── DOCFUSION_CUSTOMER_INTELLIGENCE.sv.yaml
    ├── DOCFUSION_CS_AGENT.agent.yaml
    ├── DOCFUSION_CS_AGENT_SV_ONLY.agent.yaml
    └── cortex-project.yaml
```

---

## How the app looks

<img width="1911" height="982" alt="Snowflake Final App - Executive Overview" src="https://github.com/user-attachments/assets/7fe1e7f0-2ad8-44bd-a0e4-1c25eaa09ad1" />

<img width="1849" height="858" alt="Snowflake Final App - Customer Intelligence" src="https://github.com/user-attachments/assets/e7fb51cd-1a14-42a4-ba39-2cb3f8be925c" />

<img width="1852" height="868" alt="Snowflake Final App - Document Explorer" src="https://github.com/user-attachments/assets/8c02da06-3b25-437a-8b73-7bc188c152b0" />

---

## Validated results

Deployed and verified against live Snowflake:

| Metric | Value |
|---|---|
| Total ARR under management | $16,770,000 |
| ARR at risk | $510,000 |
| Accounts critical / total | 2 of 15 |
| Renewals within 90 days | 3 ($5,900,000) |
| Documents ingested → linked to customers | 19 → 19 |
| Semantic view | 9 tables, 8 relationships, 13 metrics, 16 verified queries |

Top risk: **Meridian Healthcare 74.0 CRITICAL** — reliability 88, adoption 61, support 67, commercial 78. Six consecutive SLA breach months, adoption 49% (−35 pts), 255 unused seats, renewal due in 0 days.

---

## Honest status

This was built on a Snowflake **trial** account, where every Cortex AI capability is blocked — including Cortex Search, which requires `EMBED_TEXT_768`. Account configuration was not the cause (`CORTEX_MODELS_ALLOWLIST = ALL`); the restriction is the account type.

**Deployed and validated:** all structured tables, document ingestion, the full correlation engine and risk model, the semantic view, both Cortex Agents, and all four Streamlit pages.

**Written but unexecuted:** `SP_ENRICH_DOCUMENTS`, `SP_GENERATE_RECOMMENDATIONS`, and the Cortex Search Service. AI function signatures were verified against Snowflake documentation rather than memory, but prompt quality and model output shapes remain unverified until run on a Cortex-enabled account.

The application degrades **explicitly** rather than silently — with `DOCUMENT_INTELLIGENCE` empty, the risk score renormalises across four dimensions and every page states which stage has not run. Full detail in [`docfusion-ai/README.md`](docfusion-ai/README.md).

---

## Snowflake features used

Cortex AI functions (`AI_CLASSIFY`, `AI_SENTIMENT`, `AI_COMPLETE` with structured outputs, `AI_PARSE_DOCUMENT`) · Cortex Search · Cortex Analyst · Semantic Views · Cortex Agents · Streamlit in Snowflake · Stages with directory tables · Stored procedures · Tasks · CoCo CLI

Everything runs inside Snowflake. No external services.

---

## Deployment Status

✅ GitHub Repository

✅ Streamlit Application Deployed

✅ Semantic View

✅ Cortex Agents

⚠ Cortex AI Runtime (Trial Account Restriction)

---

*All customer names, people and events in the sample data are fictional. No confidential or copyrighted material is included.*

*Co-authored with CoCo.*
