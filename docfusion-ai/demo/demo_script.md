# DocFusion AI — Demo Script

**Eight minutes.** One narrative: the numbers and the documents each tell half a story, and only together do they produce a decision.

---

## Before you start

```sql
-- Confirm the reference date is pinned. Must return 2025-03-31.
SELECT DOCFUSION_AI.ANALYTICS.FN_AS_OF_DATE();

-- Confirm which stages have run.
SELECT
  (SELECT COUNT(*) FROM DOCFUSION_AI.RAW.DOCUMENTS_RAW)              AS INGESTED,
  (SELECT COUNT(*) FROM DOCFUSION_AI.ENRICHED.DOCUMENT_INTELLIGENCE) AS ENRICHED,
  (SELECT COUNT(*) FROM DOCFUSION_AI.ANALYTICS.RECOMMENDATIONS)      AS RECOMMENDATIONS;
```

Warm the warehouse and open the Streamlit app on **Executive Overview** so the first page paints instantly.

If `ENRICHED` is 0, run the demo anyway — the app states which stage has not run, and Acts 1, 2 and 4 work fully. Only Act 3 depends on Cortex.

---

## Act 1 — The problem (90 seconds)

**Open: Streamlit → Executive Overview**

> "A Customer Success Manager owns 15 enterprise accounts worth $16.8 million. Two are in critical trouble and half a million dollars of ARR is exposed. The system found that by reading documents nobody had time to read, and joining them to telemetry nobody had time to correlate."

Point at the four KPIs: **$16.77M ARR · $510K at risk · 2 of 15 critical · 3 renewals in 90 days**.

> "Meridian Healthcare, 74 out of 100. But a score on its own is not decision support — anyone can produce a number. The question is whether you can interrogate it."

Point at the **What is driving risk** panel.

> "Five independent dimensions, scored separately. Reliability and adoption dominate this portfolio."

---

## Act 2 — The correlation (3 minutes) ← *the core of the demo*

**Open: Streamlit → Customer Intelligence → Meridian Healthcare Systems**

### The decomposition

Point at the sub-score table.

> "This is why it is 74. Reliability 88: six consecutive months of SLA breaches, thirteen P1 incidents, forty thousand dollars of credits already issued. Adoption 61: forty-nine percent of licensed seats actually in use, down thirty-five points, two hundred and fifty-five seats paid for and idle. Commercial 78: renewal due today, and the customer is asking to cut ARR from 1.85 million to 1.65."

> "Every one of those is a measurement. No AI needed — they are facts in tables. Here is what the facts do **not** tell you."

### The pivot

Scroll to the two-column evidence layout.

> "Left column: structured telemetry. Watch adoption fall — eighty-four percent in October, forty-nine in March. Six data points, straight down."

> "That chart tells you *that* it happened. It cannot tell you *why*. And without why, you cannot act."

Open the **QBR_REPORTS** document on the right.

> "Right column: what the AI extracted from the quarterly business review. Same account, same period."

Read the extracted finding aloud:

> "*After the January outage, two clinical departments independently built manual workarounds and have not returned. Teams stopped trusting the data, so they stopped using the data.*"

Pause.

> "That is the causal chain. A four-hour outage on the eighth of January destroyed trust, two departments left, adoption collapsed, and now two hundred and fifty-five idle seats give their finance team a clean argument to cut two hundred thousand dollars at a renewal that is due today."

> "The telemetry gave us the magnitude. The document gave us the mechanism. Neither is actionable alone."

### The consequence

> "Which changes the play entirely. If you read only the numbers, you discount to save the renewal. If you read the document, you know a discount is the wrong move — the objection is reliability, and cutting price without a remediation plan reads as an admission that you cannot fix the platform."

Scroll to **Recommended action** (or note it is pending if enrichment has not run).

> "The recommendation engine reasons across both evidence types and produces a play, a root-cause narrative and talking points — with a confidence rating, because a system that cannot say 'I am not sure' should not be trusted."

---

## Act 3 — Natural language (2 minutes)

**Open: Streamlit → AI Assistant**, or CoCo CLI.

Ask the question that requires both tools:

```
Why is Meridian Healthcare high risk?
```

> "The agent queried the semantic view for the metrics, searched the document corpus for the narrative, and synthesised one answer. That routing is explicit in its orchestration instructions: establish the numbers first, then find the story that explains them."

Then the portfolio question:

```
Which CSM has the riskiest book of business?
```

> "Sarah Chen — highest average risk across four accounts, two hundred thousand dollars exposed. That is a cross-table join over a nine-table semantic model, from one English sentence."

Same thing from the CLI, for the technical audience:

```bash
cortex analyst query "How much ARR is at risk right now?" \
  --view=DOCFUSION_AI.APP.DOCFUSION_CUSTOMER_INTELLIGENCE
```

> "Executives get Streamlit. Data teams get the CLI. Same governed semantic layer, one definition of risk."

---

## Act 4 — Engineering credibility (90 seconds)

**Open: Streamlit → Document Explorer**

> "Nineteen documents, six types, all linked to customers automatically — and that linkage is deliberately *not* AI. Matching a customer name against a master list is a join, not an inference. Using a model for it would cost money and introduce non-determinism for no benefit. AI is reserved for what genuinely needs language understanding."

Filter by **Churn risk**.

> "The AI read every document and flagged churn signals, compliance exposure and escalation needs as structured booleans. Which means they are queryable, joinable, and feed the risk score."

**Switch to the terminal** and show the honest part:

```sql
SELECT CUSTOMER_NAME, RISK_SCORE, RISK_BAND, ROUND(AI_DOCUMENT_RISK,0) AS AI_DOC
FROM DOCFUSION_AI.ANALYTICS.VW_CUSTOMER_RISK ORDER BY RISK_SCORE DESC;
```

> "Nexus Financial sits at forty-two, medium. Its structured signals look survivable. But its documents contain a GDPR data-residency violation and a silent encryption-key-rotation failure — regulatory exposure that appears nowhere in the telemetry. Once the AI dimension lands, that score should rise materially."

> "That is the measurable thesis of the project: the document layer contributes signal the structured data cannot see. Nexus is the proof."

---

## Closing (30 seconds)

> "Snowflake-native end to end. Documents on a stage, Cortex AI functions for enrichment, a correlation engine in SQL, Cortex Search for retrieval, a Semantic View for governed metrics, a Cortex Agent as the interface, Streamlit for executives, CoCo CLI for engineers. Nothing leaves the account."

> "And the risk score is fully decomposable. When a CSM asks 'why is this account at risk', the answer is five sub-scores and the documents behind them — not a black box."

---

## If asked: what is not validated?

Answer directly.

> "This was built on a trial account, where every Cortex AI function is blocked — including Cortex Search, which needs EMBED_TEXT_768. Account configuration was not the cause; the models allowlist was set to ALL. It is the account type."

> "So: the structured stack, semantic view, both agents and all four Streamlit pages are deployed and validated against live Snowflake. The three AI procedures are written to production standard with signatures verified against Snowflake docs rather than memory — but prompt quality and model output shapes are unverified until they run on a Cortex-enabled account. That is the honest residual risk, and it is why the app degrades explicitly instead of showing zeros."

---

## Backup questions

| Question | Answer |
|---|---|
| "Why are the weights those numbers?" | Judgement encoding CS priorities, documented in `architecture.md` §5. With historical churn outcomes they should be fitted, not asserted. Stated as a limitation. |
| "What if a dimension has no data?" | Excluded from the denominator, not zero-filled. Zero-filling would make an account with no telemetry look safer than one with measured healthy adoption. |
| "Does it scale?" | Enrichment is incremental on content hash; a task refreshes every four hours. Documents here are 7–13K characters and fit in context — a 100-page contract corpus would need chunking. |
| "Why is a LOW account flagged with a driver?" | Prism is LOW overall with support at 56. One elevated dimension out of five should not escalate a healthy account. That is the renormalised blend working correctly, and there is a regression test asserting it. |
| "How do you know the AI is right?" | Full model responses persist to `EXTRACTION_RAW` for audit; every recommendation carries a confidence rating; test section F6 checks AI output against ground truth deliberately planted in the sample data. |

---

*Co-authored with CoCo.*
