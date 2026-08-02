# DocFusion AI Document Explorer page: corpus browser with AI enrichment and source text.
# Co-authored with CoCo
"""Document Explorer.

Browse the ingested corpus, filter by type, customer or AI signal, and read the
extracted intelligence next to the source text it came from.
"""

import pandas as pd
import streamlit as st

from utils import data

RISK_ICON = {"CRITICAL": "🔴", "HIGH": "🟠", "MEDIUM": "🟡", "LOW": "🟢"}

catalog = data.load_document_catalog()

if catalog.empty:
    st.error(
        "No documents found. Upload the sample corpus to `@DOCFUSION_AI.RAW.DOCUMENTS` "
        "and run `RAW.SP_INGEST_DOCUMENTS()`."
    )
    st.stop()

enriched_count = int(catalog["EXECUTIVE_SUMMARY"].notna().sum())

# ---------------------------------------------------------------------------
# Corpus summary
# ---------------------------------------------------------------------------
c1, c2, c3, c4 = st.columns(4)
c1.metric("Documents", len(catalog))
c2.metric("AI enriched", enriched_count)
c3.metric("Document types", catalog["DOC_TYPE"].nunique())
c4.metric("Total characters", f"{int(catalog['CHAR_COUNT'].sum()):,}")

if enriched_count == 0:
    st.warning(
        "**AI enrichment has not run**, so classification, sentiment, risk level "
        "and executive summaries are empty. Ingestion, customer linkage and source "
        "text are fully available below. Run `ENRICHED.SP_ENRICH_DOCUMENTS()` on a "
        "Cortex-enabled account to populate the AI columns.",
        icon=":material/psychology_alt:",
    )

st.divider()

# ---------------------------------------------------------------------------
# Filters
# ---------------------------------------------------------------------------
f1, f2, f3 = st.columns([2, 2, 2])

with f1:
    doc_types = st.multiselect(
        "Document type",
        sorted(catalog["DOC_TYPE"].dropna().unique().tolist()),
        default=[],
        placeholder="All types",
    )
with f2:
    customers = st.multiselect(
        "Customer",
        sorted(catalog["CUSTOMER_NAME"].dropna().unique().tolist()),
        default=[],
        placeholder="All customers",
    )
with f3:
    signal = st.selectbox(
        "AI signal",
        ["Any", "Churn risk", "Compliance exposure", "Escalation required",
         "Expansion opportunity", "Not yet enriched"],
    )

view = catalog.copy()
if doc_types:
    view = view[view["DOC_TYPE"].isin(doc_types)]
if customers:
    view = view[view["CUSTOMER_NAME"].isin(customers)]

if signal == "Churn risk":
    view = view[view["CHURN_SIGNAL"] == True]  # noqa: E712
elif signal == "Compliance exposure":
    view = view[view["COMPLIANCE_SIGNAL"] == True]  # noqa: E712
elif signal == "Escalation required":
    view = view[view["ESCALATION_REQUIRED"] == True]  # noqa: E712
elif signal == "Expansion opportunity":
    view = view[view["EXPANSION_SIGNAL"] == True]  # noqa: E712
elif signal == "Not yet enriched":
    view = view[view["EXECUTIVE_SUMMARY"].isna()]

st.caption(f"Showing {len(view)} of {len(catalog)} documents")

if view.empty:
    if signal != "Any" and enriched_count == 0:
        st.info(
            f"No documents match **{signal}** because AI enrichment has not run yet. "
            "Clear the AI signal filter to browse the ingested corpus."
        )
    else:
        st.info("No documents match the current filters.")
    st.stop()

# ---------------------------------------------------------------------------
# Document table
# ---------------------------------------------------------------------------
table = pd.DataFrame(
    {
        "": view["RISK_LEVEL"].map(RISK_ICON).fillna("⚪"),
        "File": view["FILE_NAME"],
        "Type": view["DOC_TYPE"],
        "Customer": view["CUSTOMER_NAME"],
        "AI class": view["DOC_CLASSIFICATION"].fillna("—"),
        "Sentiment": view["SENTIMENT_OVERALL"].fillna("—"),
        "Risk": view["RISK_LEVEL"].fillna("—"),
        "Chars": view["CHAR_COUNT"],
    }
)
st.dataframe(
    table,
    hide_index=True,
    width="stretch",
    column_config={"": st.column_config.TextColumn(width="small")},
)

st.divider()

# ---------------------------------------------------------------------------
# Document detail
# ---------------------------------------------------------------------------
st.subheader("Document detail")

doc_labels = {
    f"{row.DOC_TYPE} · {row.FILE_NAME}": row.DOCUMENT_ID for row in view.itertuples()
}
selected_label = st.selectbox(
    "Document", list(doc_labels.keys()), label_visibility="collapsed"
)
document_id = doc_labels[selected_label]
doc = view[view["DOCUMENT_ID"] == document_id].iloc[0]

meta_col, ai_col = st.columns([1, 2], gap="large")

with meta_col:
    st.caption("**Metadata**")
    st.markdown(
        f"""
- **File** · {doc['FILE_NAME']}
- **Folder type** · {doc['DOC_TYPE']}
- **Customer** · {doc['CUSTOMER_NAME']} ({doc['CUSTOMER_ID']})
- **Length** · {int(doc['CHAR_COUNT']):,} characters
"""
    )
    if pd.notna(doc["ENRICHED_AT"]):
        st.caption(f"Enriched {str(doc['ENRICHED_AT'])[:16]}")

with ai_col:
    st.caption("**AI intelligence**")
    if pd.isna(doc["EXECUTIVE_SUMMARY"]):
        st.info(
            "This document has not been AI-enriched. Its source text is available "
            "below — the AI fields populate once the enrichment pipeline runs.",
            icon=":material/hourglass_empty:",
        )
    else:
        badges = []
        if doc["CHURN_SIGNAL"]:
            badges.append(":red-badge[churn signal]")
        if doc["COMPLIANCE_SIGNAL"]:
            badges.append(":orange-badge[compliance exposure]")
        if doc["ESCALATION_REQUIRED"]:
            badges.append(":red-badge[escalation required]")
        if doc["EXPANSION_SIGNAL"]:
            badges.append(":green-badge[expansion opportunity]")
        if badges:
            st.markdown(" ".join(badges))

        st.markdown(
            f"**Classification** {doc['DOC_CLASSIFICATION']} · "
            f"**Sentiment** {doc['SENTIMENT_OVERALL']} · "
            f"**Risk** {doc['RISK_LEVEL']}"
        )
        st.write(doc["EXECUTIVE_SUMMARY"])

        if pd.notna(doc["RISK_RATIONALE"]):
            st.caption(f"**Risk rationale** — {doc['RISK_RATIONALE']}")
        if pd.notna(doc["ARR_AT_RISK"]) and float(doc["ARR_AT_RISK"]) > 0:
            st.metric("ARR at risk in this document", f"${float(doc['ARR_AT_RISK']):,.0f}")

with st.expander("Source document text"):
    text = data.load_document_text(document_id)
    if text:
        st.markdown(text)
    else:
        st.caption("Source text could not be loaded.")
