# DocFusion AI — Architecture

Design decisions, the scoring model, and the reasoning behind each choice.

---

## 1. Guiding principle

The value of this system is not "AI reads documents." It is **correlation**: joining what documents say to what telemetry measures, so a Customer Success Manager gets a defensible recommendation instead of two disconnected reports.

Every architectural decision follows from that.

---

## 2. Layered design

| Layer | Schema | Purpose | Cortex? |
|---|---|---|---|
| Landing | `RAW` | Stage, document text, structured source tables | No |
| Enrichment | `ENRICHED` | AI document intelligence, entity linkage | Yes |
| Correlation | `ANALYTICS` | Signal views, fused 360, risk score, recommendations | Partly |
| Application | `APP` | Semantic view, Cortex Search, Agents | Yes |

Separating enrichment from correlation matters: the correlation engine reads `DOCUMENT_INTELLIGENCE` through a view that tolerates it being empty. The entire structured stack therefore deploys and validates before Cortex is available, and the AI layer slots in without changing anything downstream.

---

## 3. Where AI is used — and deliberately not used

This is the decision most likely to be questioned, so it is stated explicitly.

**AI is used where language understanding is required:**

| Function | Job | Why AI |
|---|---|---|
| `AI_CLASSIFY` | Document type + 9 multi-label business themes | Requires reading prose and judging what it is about |
| `AI_SENTIMENT` | Overall + 5 aspect sentiments | Requires interpreting tone |
| `AI_COMPLETE` | Summary, risk level, churn/compliance/escalation signals, ARR at risk, entities, actions, blockers | Requires inference from unstructured narrative |
| `AI_COMPLETE` | Root-cause analysis and recommended play | Requires reasoning across two evidence types |
| Cortex Search | Document retrieval | Requires semantic similarity |
| Cortex Analyst | Natural language → SQL | Requires intent understanding |

**AI is deliberately not used for three things:**

1. **Entity resolution.** Matching a customer name in a document to a master customer list is a join, not an inference. `VW_DOCUMENT_CUSTOMER_LINK` does it in SQL with a rank preferring an explicit `CUSTOMER_ID` token over a name match. Deterministic, auditable, free, and it resolved 19/19 documents.
2. **Measurements.** SLA breach counts, adoption regression slopes, escalation rates and renewal proximity are facts in tables. Asking a model to compute them would be slower, more expensive and non-deterministic.
3. **Score arithmetic.** The weighted blend is transparent SQL so a CSM can always ask "why?" and get a decomposition rather than a black box.

The AI document dimension is a **first-class input** to the risk score at 15% weight, not decoration. Nexus Financial demonstrates this: its structured signals put it at 41.7 MEDIUM, but its GDPR residency violation and silent key-rotation failure exist only in documents. Its score should rise materially once enrichment runs — which is the whole thesis of the project, measurable.

---

## 4. The correlation engine

Five independent signal views, each answering one question, all keyed on `CUSTOMER_ID` and all `LEFT JOIN`ed from `CUSTOMERS` so a customer with no data in a stream still appears.

```
VW_SIGNAL_SLA         breach rate, uptime gap, P1 volume, credits, REGR_SLOPE trend
VW_SIGNAL_ADOPTION    latest %, change, REGR_SLOPE, unused seats, API delta
VW_SIGNAL_SUPPORT     escalation rate, unresolved load, CSAT, resolution hours
VW_SIGNAL_COMMERCIAL  renewal proximity, ARR delta %, status, pending subs
VW_SIGNAL_DOCUMENTS   AI churn/compliance/escalation counts, sentiment, max doc risk
                              │
                              ▼
                     VW_CUSTOMER_360   (one row per customer, ~70 columns)
                              │
                              ▼
                     VW_CUSTOMER_RISK  (composite + 5 sub-scores + drivers)
```

`VW_CUSTOMER_360` is the single fusion object. The semantic view, Streamlit app and recommendation engine all read from it or from `VW_CUSTOMER_RISK` — never from the base tables directly. One definition of truth.

---

## 5. The risk model

### Weights

| Dimension | Weight | Rationale |
|---|---|---|
| Reliability | 25% | Root cause of most enterprise churn; directly observable |
| Adoption | 25% | Strongest leading indicator of downsell — unused seats are a finance argument |
| Commercial | 20% | Renewal proximity converts latent risk into imminent revenue loss |
| Support | 15% | Correlated with reliability, so weighting it equally would double-count |
| AI documents | 15% | High signal but lower precision than a measurement |

### Renormalisation

```sql
(Σ subscore × weight) / (Σ weight WHERE subscore IS NOT NULL)
```

Missing dimensions are excluded from the denominator rather than treated as zero. Treating a null as zero would make a customer with no usage telemetry look *safer* than one with measured healthy adoption — precisely backwards.

### Sub-score construction

Each is clamped to 0–100 with `LEAST(100, GREATEST(0, ...))` so no single component can dominate:

- **Reliability** = breach rate × 60 + uptime gap (capped 25) + P1 count × 1.5 (capped 15)
- **Adoption** = shortfall below 85% × 0.9 + negative slope × 4 (capped 40)
- **Support** = escalation rate × 45 + unresolved × 8 (capped 25) + CSAT shortfall × 12
- **Commercial** = renewal proximity step function + downsell % × 1.2 (capped 30) + status
- **AI documents** = max doc risk × 18 + signal ratios, **minus** expansion signal × 10

The expansion subtraction is intentional: a document describing growth should *reduce* risk, otherwise any document activity looks like danger.

### Bands

`CRITICAL ≥ 70 · HIGH ≥ 50 · MEDIUM ≥ 30 · LOW < 30`

A `PRIMARY_RISK_DRIVERS` array flags any dimension ≥ 50, which is what makes "why is this account at risk?" answerable in one query.

**A LOW account may legitimately carry one elevated driver.** Prism Retail scores 23.8 LOW with support at 56; Atlas Energy 23.3 LOW with commercial at 55 (renewal in 30 days, in negotiation). One bad dimension out of five should not escalate an otherwise healthy account — that is the renormalised blend working as designed.

---

## 6. The as-of date

The correlation engine measures renewal proximity from `ANALYTICS.FN_AS_OF_DATE()`, not `CURRENT_DATE()`.

This exists because of a real bug. The sample corpus is pinned to Q1 2025 — incidents in January, Meridian's renewal due 31 March 2025. Evaluated against a live `CURRENT_DATE()` sixteen months later, every renewal read as lapsed (−489 to −306 days), which pushed `COMMERCIAL_RISK` to 45–50 on four healthy accounts and falsely flagged them with "Commercial pressure."

`FN_AS_OF_DATE()` reads `AS_OF_DATE` from `ANALYTICS.CONFIG` and falls back to `CURRENT_DATE()` when the row is absent or unparseable. Demo fixtures stay internally consistent; production behaves normally with no code change.

---

## 7. Document ingestion

`AI_PARSE_DOCUMENT` accepts `.pdf`, `.docx` and `.pptx` only — Markdown is its *output* format, not an accepted input. The sample corpus is Markdown, so:

- **Text documents** are read directly from the stage via `FF_WHOLE_FILE` (`FIELD_DELIMITER = NONE`, `RECORD_DELIMITER = NONE`), which lands an entire file in `$1`.
- **Binary documents** go through `SP_INGEST_BINARY_DOCUMENTS`, which calls `AI_PARSE_DOCUMENT` in `LAYOUT` mode.

Both write to `RAW.DOCUMENTS_RAW.RAW_TEXT`, so everything downstream is format-agnostic.

`DOCUMENT_ID` is `SHA2(stage_relative_path)`, making ingestion idempotent: re-running updates in place only when `CHAR_COUNT` changed. Verified — a second run reports 0 rows affected.

---

## 8. Incremental AI processing

Cortex calls cost money, so both AI procedures are incremental.

**Enrichment** processes documents where no row exists in `DOCUMENT_INTELLIGENCE`, or where `ENRICHED_AT < INGESTED_AT` (the document changed). `FORCE_ALL => TRUE` re-processes everything after a prompt change.

**Recommendations** accept a `MIN_RISK_SCORE` threshold so a nightly job can skip healthy accounts.

`TASK_ENRICH_DOCUMENTS` chains ingestion and enrichment every four hours and ships **suspended** — nobody should discover an AI pipeline running by accident.

---

## 9. Structured output over prose parsing

Both AI procedures use `AI_COMPLETE` with `response_format => {'type':'json','schema':{...}}` and `required` on every field, rather than asking for prose and regex-parsing it.

This matters because the output feeds SQL. `RISK_LEVEL` is constrained to a 4-value enum, `arr_at_risk` to a number, `key_actions` to an array of objects with `action`/`owner`/`due_date`/`priority`. `VW_ACTION_QUEUE` can then `LATERAL FLATTEN` it into a prioritised work queue.

The full model response is also persisted to `EXTRACTION_RAW` / `RECOMMENDATION_RAW` for auditability — when a CSM disputes a risk level, the exact model output is recoverable.

Prompts instruct the model to be conservative and to lower confidence rather than invent certainty, and the recommendation schema includes an explicit `confidence` field. An AI system that cannot say "I am not sure" is not trustworthy.

---

## 10. Natural language layer

Three components, each doing what it is best at:

```
                    CORTEX AGENT
                    ├── CustomerIntelligence → Semantic View → SQL
                    └── DocumentSearch       → Cortex Search → excerpts
```

**Semantic view** — 9 logical tables in a star schema around `CUSTOMERS`, 8 relationships, 13 named metrics, 16 verified queries. `CUSTOMER_RISK` is backed by `VW_CUSTOMER_RISK` with an explicit `primary_key`, and exposes **only** columns that exist nowhere else in the model so Cortex Analyst is never handed two competing sources for one measure.

**Cortex Search** indexes `RAW_TEXT` (not AI summaries, so retrieval works on original language) with `DOC_TYPE`, `CUSTOMER_ID`, `CUSTOMER_NAME`, `FILE_NAME` as filterable attributes, enabling customer-scoped retrieval.

**Agent orchestration** is where correlation becomes a product feature. The instructions require: metric questions → semantic view; document questions → search; **"why" questions → semantic view first to establish the numbers, then search for the narrative that explains them, then synthesise.** Without that last rule the agent is two tools in a trench coat.

Two agents ship. `DOCFUSION_CS_AGENT` is the full design. `DOCFUSION_CS_AGENT_SV_ONLY` drops the search tool and its instructions tell users that document text search is unavailable rather than hallucinating quotes — necessary because agent save does **not** validate that tool resources exist, so the full agent saves cleanly but fails at runtime without the search service.

---

## 11. Streamlit design

Four pages, each with one job:

| Page | Question it answers |
|---|---|
| Executive Overview | How much revenue is at risk and which accounts drive it? |
| Customer Intelligence | Why is *this* account at risk, and what should I do? |
| Document Explorer | What does the corpus contain and what did the AI find? |
| AI Assistant | Anything, in natural language |

Customer Intelligence is the demo centrepiece: structured evidence in the left column, document evidence in the right, and the five-dimension breakdown above both showing how they combine.

**Engineering choices:** every loader is `@st.cache_data` with an explicit TTL; the cache-clear button uses `st.button(on_click=...)` calling `.clear()`; all values from widgets are bound with qmark parameters (never f-string SQL); the document catalog uses a deliberate `LEFT JOIN` so documents appear the moment they are ingested, with AI columns null until enrichment runs.

Failure states are explicit. When `DOCUMENT_INTELLIGENCE` is empty the app states that enrichment has not run and that the score is *renormalised, not zero-filled*. A dashboard that shows zeros for missing data teaches people to distrust it.

---

## 12. Security

- No credentials in source. Streamlit uses embedded identity via `st.connection("snowflake", ttl=os.getenv("SNOWFLAKE_CONNECTION_TTL"))`.
- No f-string SQL anywhere. Values bind as parameters; no user input ever reaches an identifier position.
- Filter widgets constrain to values already present in a loaded DataFrame — an allowlist by construction.
- Sample data is entirely fictional.
- `SNOWFLAKE.CORTEX_USER` is the only privileged grant required for the AI layer.

---

## 13. Known limitations

1. **Unvalidated AI output.** The build account is a trial, so no Cortex function executed. Syntax and signatures were verified against Snowflake documentation, but prompt quality and model output shapes are unverified. This is the largest residual risk.
2. **Single-model dependency.** Defaults to `claude-sonnet-4-5`; both procedures accept a model parameter but no ensembling or fallback exists.
3. **No chunking.** Documents are 7–13K characters and fit comfortably in context. A corpus with 100-page contracts would need chunking before enrichment.
4. **Search service refresh.** `TARGET_LAG = '1 hour'` is a cost/freshness compromise, not a real-time guarantee.
5. **Weights are judgement, not learned.** They encode plausible CS priorities. With outcome data (which accounts actually churned) they should be fitted rather than asserted.
6. **English only.** No `AI_TRANSLATE` step.
7. **Cortex Search is not customer-partitioned.** Filtering is by attribute at query time; a true multi-tenant deployment would need row access policies.

---

## 14. Production hardening beyond the hackathon

- Fit risk weights against historical churn outcomes
- Row access policies so a CSM sees only their own book
- Alerting when an account crosses a band boundary
- Snapshot risk scores over time to make trend a first-class signal
- Cortex Search partitioning for multi-tenancy
- Cost monitoring on `AI_COMPLETE` token spend per run
- Human feedback capture on recommendation quality to close the evaluation loop

---

*Co-authored with CoCo.*
