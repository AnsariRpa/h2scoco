# DocFusion AI Customer Intelligence page: per-account fused profile, risk explanation, recommendation.
# Co-authored with CoCo
"""Customer Intelligence.

The correlation story for a single account. Structured evidence on the left,
document-derived evidence on the right, and the explainable risk breakdown that
connects them.
"""

import pandas as pd
import streamlit as st

from utils import data

BAND_COLOR = {"CRITICAL": "red", "HIGH": "orange", "MEDIUM": "orange", "LOW": "green"}


def _money(value) -> str:
    if value is None or pd.isna(value):
        return "—"
    return f"${float(value):,.0f}"


def _num(value, suffix: str = "", digits: int = 0) -> str:
    if value is None or pd.isna(value):
        return "—"
    return f"{float(value):,.{digits}f}{suffix}"


# ---------------------------------------------------------------------------
# Account selector
# ---------------------------------------------------------------------------
options = data.load_customer_options()
if options.empty:
    st.error("No customers found. Run the setup scripts in `docfusion-ai/setup/` first.")
    st.stop()

labels = {
    f"{row.CUSTOMER_NAME}  ·  {row.RISK_BAND} {row.RISK_SCORE:.0f}": row.CUSTOMER_ID
    for row in options.itertuples()
}
choice = st.selectbox("Account", list(labels.keys()), label_visibility="collapsed")
customer_id = labels[choice]

profile = data.load_customer_profile(customer_id)
if profile is None:
    st.error("That account could not be loaded.")
    st.stop()

# ---------------------------------------------------------------------------
# Header
# ---------------------------------------------------------------------------
band = profile["RISK_BAND"]
color = BAND_COLOR.get(band, "gray")

st.markdown(
    f"### {profile['CUSTOMER_NAME']} &nbsp; :{color}-badge[{band} · "
    f"{profile['RISK_SCORE']:.1f}/100]"
)
st.caption(
    f"{profile['INDUSTRY']} · {profile['TIER']} tier · {profile['COMPANY_SIZE']} · "
    f"{profile['REGION']} · CSM {profile['CSM_NAME']} · "
    f"Exec sponsor {profile['EXECUTIVE_SPONSOR']}"
)

k1, k2, k3, k4, k5 = st.columns(5)
k1.metric("ARR", _money(profile["ARR"]))
k2.metric("ARR at risk", _money(profile["ARR_EXPOSURE"]))
k3.metric("Health score", _num(profile["HEALTH_SCORE"]))
k4.metric("NPS", _num(profile["NPS_SCORE"]))
days = profile["DAYS_TO_RENEWAL"]
k5.metric(
    "Renewal",
    "—" if pd.isna(days) else f"{int(days)}d",
    help=f"Renewal date {profile['RENEWAL_DATE']} · status {profile['RENEWAL_STATUS']}",
)

st.divider()

# ---------------------------------------------------------------------------
# Why is this account at risk
# ---------------------------------------------------------------------------
st.subheader("Why this risk score")

sub_scores = pd.DataFrame(
    [
        {"Dimension": "Service reliability", "Weight": "25%",
         "Score": profile["RELIABILITY_RISK"],
         "Evidence": f"{int(profile['BREACH_MONTHS'] or 0)} SLA breach months, "
                     f"{int(profile['TOTAL_P1_INCIDENTS'] or 0)} P1 incidents, "
                     f"{_money(profile['TOTAL_SLA_CREDITS'])} credits issued"},
        {"Dimension": "Adoption", "Weight": "25%",
         "Score": profile["ADOPTION_RISK"],
         "Evidence": f"{_num(profile['LATEST_ADOPTION_PCT'], '%', 1)} current "
                     f"({_num(profile['ADOPTION_CHANGE_PCT'], ' pts', 1)} change), "
                     f"{_num(profile['UNUSED_SEATS'])} unused seats"},
        {"Dimension": "Support burden", "Weight": "15%",
         "Score": profile["SUPPORT_RISK"],
         "Evidence": f"{int(profile['TOTAL_CASES'] or 0)} cases, "
                     f"{int(profile['ESCALATED_CASES'] or 0)} escalated, "
                     f"{int(profile['UNRESOLVED_CASES'] or 0)} unresolved, "
                     f"CSAT {_num(profile['AVG_CSAT'], '/5', 2)}"},
        {"Dimension": "Commercial", "Weight": "20%",
         "Score": profile["COMMERCIAL_RISK"],
         "Evidence": f"{profile['RENEWAL_STATUS']}, "
                     f"{_money(profile['ARR_CURRENT'])} → {_money(profile['ARR_PROPOSED'])} "
                     f"({_num(profile['ARR_DELTA_PCT'], '%', 1)})"},
        {"Dimension": "Document signals (AI)", "Weight": "15%",
         "Score": profile["AI_DOCUMENT_RISK"],
         "Evidence": (
             f"{int(profile['DOCS_ANALYSED'] or 0)} docs analysed, "
             f"{int(profile['CHURN_SIGNAL_DOCS'] or 0)} churn, "
             f"{int(profile['COMPLIANCE_SIGNAL_DOCS'] or 0)} compliance, "
             f"{int(profile['NEGATIVE_SENTIMENT_DOCS'] or 0)} negative sentiment"
             if (profile["DOCS_ANALYSED"] or 0) > 0
             else "Not yet computed — AI enrichment has not run"
         )},
    ]
)

st.dataframe(
    sub_scores,
    hide_index=True,
    width="stretch",
    column_config={
        "Score": st.column_config.ProgressColumn(
            "Sub-score", min_value=0, max_value=100, format="%.0f"
        ),
        "Weight": st.column_config.TextColumn(width="small"),
        "Evidence": st.column_config.TextColumn(width="large"),
    },
)

if pd.isna(profile["AI_DOCUMENT_RISK"]):
    st.caption(
        ":material/info: The AI document dimension is null for this account, so the "
        "composite score is renormalised across the four structured dimensions. "
        "It is not treated as zero — that would understate risk."
    )

st.divider()

# ---------------------------------------------------------------------------
# Structured and unstructured evidence side by side
# ---------------------------------------------------------------------------
struct_col, doc_col = st.columns(2, gap="large")

with struct_col:
    st.subheader("Structured evidence")

    sla = data.load_sla_history(customer_id)
    if sla.empty:
        st.caption("No SLA measurements recorded for this account.")
    else:
        st.caption("**Monthly uptime vs contracted target**")
        chart = sla.set_index("METRIC_MONTH")[["UPTIME_PCT", "TARGET_UPTIME_PCT"]]
        st.line_chart(chart, height=200)

    adoption = data.load_adoption_history(customer_id)
    if adoption.empty:
        st.caption("No usage telemetry recorded for this account.")
    else:
        st.caption("**Adoption trend**")
        st.line_chart(
            adoption.set_index("USAGE_MONTH")[["ADOPTION_PCT"]], height=200
        )

    subs = data.load_subscriptions(customer_id)
    if not subs.empty:
        st.caption("**Subscriptions**")
        st.dataframe(
            subs.rename(
                columns={
                    "PRODUCT_NAME": "Product",
                    "LICENSE_COUNT": "Seats",
                    "MONTHLY_COST": "Monthly",
                    "STATUS": "Status",
                }
            )[["Product", "Seats", "Monthly", "Status"]],
            hide_index=True,
            width="stretch",
            column_config={"Monthly": st.column_config.NumberColumn(format="$%d")},
        )

    cases = data.load_support_cases(customer_id)
    if not cases.empty:
        with st.expander(f"Support cases ({len(cases)})"):
            st.dataframe(
                cases.rename(
                    columns={
                        "SUBJECT": "Subject",
                        "SEVERITY": "Sev",
                        "STATUS": "Status",
                        "ESCALATED": "Esc",
                        "CSAT_SCORE": "CSAT",
                    }
                )[["Subject", "Sev", "Status", "Esc", "CSAT"]],
                hide_index=True,
                width="stretch",
            )

with doc_col:
    st.subheader("Document evidence")

    docs = data.load_customer_documents(customer_id)
    if docs.empty:
        st.caption("No documents are linked to this account.")
    else:
        enriched = docs["EXECUTIVE_SUMMARY"].notna().sum()
        st.caption(
            f"{len(docs)} documents linked · {enriched} AI-enriched"
        )

        for row in docs.itertuples():
            flags = []
            if row.CHURN_SIGNAL:
                flags.append(":red-badge[churn]")
            if row.COMPLIANCE_SIGNAL:
                flags.append(":orange-badge[compliance]")
            if row.ESCALATION_REQUIRED:
                flags.append(":red-badge[escalate]")
            risk = row.RISK_LEVEL or "not analysed"

            with st.expander(f"**{row.DOC_TYPE}** · {row.FILE_NAME} — {risk}"):
                if flags:
                    st.markdown(" ".join(flags))
                if row.EXECUTIVE_SUMMARY:
                    st.write(row.EXECUTIVE_SUMMARY)
                else:
                    st.caption(
                        "AI summary pending. The document is ingested "
                        f"({row.CHAR_COUNT:,} characters) but has not been enriched."
                    )
                if st.toggle("Show source text", key=f"src_{row.DOCUMENT_ID}"):
                    text = data.load_document_text(row.DOCUMENT_ID)
                    st.text_area(
                        "Source",
                        value=text or "",
                        height=300,
                        label_visibility="collapsed",
                        key=f"txt_{row.DOCUMENT_ID}",
                    )

st.divider()

# ---------------------------------------------------------------------------
# AI recommendation
# ---------------------------------------------------------------------------
st.subheader("Recommended action")

rec = data.load_recommendation(customer_id)
if rec is None:
    st.info(
        "No AI recommendation has been generated for this account yet. Run "
        "`ANALYTICS.SP_GENERATE_RECOMMENDATIONS()` on a Cortex-enabled account to "
        "produce a recommended play, root-cause analysis and talking points from "
        "the evidence above.",
        icon=":material/lightbulb:",
    )
else:
    head, meta = st.columns([3, 1])
    with head:
        st.markdown(f"#### {str(rec['RECOMMENDED_PLAY']).replace('_', ' ').title()}")
    with meta:
        st.metric("Confidence", str(rec["CONFIDENCE"]).title())

    st.write(rec["SITUATION_SUMMARY"])

    with st.expander("Root cause analysis", expanded=True):
        st.write(rec["ROOT_CAUSE_ANALYSIS"])
        st.caption(f"Why this play: {rec['PLAY_RATIONALE']}")

    actions = rec["RECOMMENDED_ACTIONS"]
    if actions is not None and not isinstance(actions, float):
        try:
            action_df = pd.DataFrame(list(actions))
            if not action_df.empty:
                st.caption("**Next actions**")
                st.dataframe(action_df, hide_index=True, width="stretch")
        except (TypeError, ValueError):
            st.write(actions)

    points = rec["TALKING_POINTS"]
    if points is not None and not isinstance(points, float):
        try:
            with st.expander("Talking points for the next conversation"):
                for point in list(points):
                    st.markdown(f"- {point}")
        except TypeError:
            pass

    st.caption(f"Generated by {rec['MODEL_USED']} at {rec['GENERATED_AT']}")
