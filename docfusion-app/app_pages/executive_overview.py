# DocFusion AI Executive Overview page: portfolio KPIs, risk register, pipeline status.
# Co-authored with CoCo
"""Executive Overview.

Answers one question for a CS leader in the first ten seconds: how much revenue
is at risk, and which accounts are driving it.
"""

import pandas as pd
import streamlit as st

from utils import data

BAND_ICON = {"CRITICAL": "🔴", "HIGH": "🟠", "MEDIUM": "🟡", "LOW": "🟢"}


def _money(value) -> str:
    if value is None or pd.isna(value):
        return "—"
    return f"${float(value):,.0f}"


status = data.load_pipeline_status()

st.caption(
    f"Portfolio of {status['customers']} accounts · evaluated as of "
    f"**{status['as_of_date']}** · {status['documents_ingested']} documents ingested"
)

# ---------------------------------------------------------------------------
# Headline KPIs
# ---------------------------------------------------------------------------
kpis = data.load_portfolio_kpis()

c1, c2, c3, c4 = st.columns(4)
c1.metric("Total ARR", _money(kpis["total_arr"]))
c2.metric(
    "ARR at risk",
    _money(kpis["total_arr_exposure"]),
    help="Greater of proposed renewal downsell and the largest ARR-at-risk figure "
         "found in the customer's documents.",
)
c3.metric(
    "Accounts at risk",
    f"{int(kpis['at_risk_customers'])} of {int(kpis['total_customers'])}",
    delta=f"{int(kpis['critical_customers'])} critical",
    delta_color="inverse",
)
c4.metric(
    "Renewing in 90 days",
    f"{int(kpis['renewals_90d'])}",
    help=f"{_money(kpis['arr_renewing_90d'])} of ARR up for renewal within 90 days.",
)

st.divider()

# ---------------------------------------------------------------------------
# Risk register
# ---------------------------------------------------------------------------
register = data.load_risk_register()

left, right = st.columns([3, 2], gap="large")

with left:
    st.subheader("Accounts by risk")

    bands = st.multiselect(
        "Risk band",
        options=["CRITICAL", "HIGH", "MEDIUM", "LOW"],
        default=["CRITICAL", "HIGH", "MEDIUM", "LOW"],
        label_visibility="collapsed",
    )
    view = register[register["RISK_BAND"].isin(bands)] if bands else register.iloc[0:0]

    if view.empty:
        st.info("No accounts match the selected risk bands.")
    else:
        display = pd.DataFrame(
            {
                "": view["RISK_BAND"].map(BAND_ICON).fillna("⚪"),
                "Account": view["CUSTOMER_NAME"],
                "Risk": view["RISK_SCORE"],
                "ARR": view["ARR"],
                "At risk": view["ARR_EXPOSURE"],
                "CSM": view["CSM_NAME"],
                "Drivers": view["RISK_DRIVERS"].replace("", "—"),
            }
        )
        st.dataframe(
            display,
            hide_index=True,
            width="stretch",
            column_config={
                "": st.column_config.TextColumn(width="small"),
                "Risk": st.column_config.ProgressColumn(
                    "Risk", min_value=0, max_value=100, format="%.1f"
                ),
                "ARR": st.column_config.NumberColumn("ARR", format="$%d"),
                "At risk": st.column_config.NumberColumn("At risk", format="$%d"),
            },
        )

with right:
    st.subheader("What is driving risk")

    drivers = {
        "Service reliability": register["RELIABILITY_RISK"],
        "Adoption decline": register["ADOPTION_RISK"],
        "Support burden": register["SUPPORT_RISK"],
        "Commercial pressure": register["COMMERCIAL_RISK"],
        "Document signals (AI)": register["AI_DOCUMENT_RISK"],
    }
    summary = pd.DataFrame(
        {
            "Dimension": list(drivers.keys()),
            "Avg sub-score": [round(s.mean(), 1) if s.notna().any() else None
                              for s in drivers.values()],
            "Accounts above 50": [int((s >= 50).sum()) for s in drivers.values()],
        }
    )
    st.dataframe(
        summary,
        hide_index=True,
        width="stretch",
        column_config={
            "Avg sub-score": st.column_config.ProgressColumn(
                "Avg sub-score", min_value=0, max_value=100, format="%.1f"
            )
        },
    )
    st.caption(
        "Each dimension is scored 0-100 independently, then blended into the "
        "composite score. Reliability and adoption carry 25% each, commercial "
        "20%, support and AI document signals 15% each."
    )

    st.subheader("Top exposure")
    top = register.nlargest(5, "ARR_EXPOSURE")[["CUSTOMER_NAME", "ARR_EXPOSURE"]]
    top = top[top["ARR_EXPOSURE"] > 0]
    if top.empty:
        st.caption("No quantified ARR exposure in the portfolio.")
    else:
        st.dataframe(
            top.rename(columns={"CUSTOMER_NAME": "Account", "ARR_EXPOSURE": "At risk"}),
            hide_index=True,
            width="stretch",
            column_config={"At risk": st.column_config.NumberColumn(format="$%d")},
        )

st.divider()

# ---------------------------------------------------------------------------
# Pipeline status
# ---------------------------------------------------------------------------
st.subheader("Processing pipeline")

p1, p2, p3, p4 = st.columns(4)
p1.metric("Documents ingested", status["documents_ingested"])
p2.metric("AI enriched", status["documents_enriched"])
p3.metric("Recommendations", status["recommendations"])
p4.metric(
    "Last ingest",
    "—" if status["last_ingest"] is None else str(status["last_ingest"])[:16],
)

if status["documents_enriched"] == 0:
    st.warning(
        "**AI enrichment has not run.** The documents are ingested and linked to "
        "customers, and the four structured risk dimensions are live. The AI "
        "document dimension is null, so composite scores are currently computed "
        "from reliability, adoption, support and commercial evidence only.\n\n"
        "To populate it, run `ENRICHED.SP_ENRICH_DOCUMENTS()` on a "
        "Cortex-enabled account.",
        icon=":material/psychology_alt:",
    )
elif status["recommendations"] == 0:
    st.info(
        "Documents are enriched, but the recommendation engine has not run yet. "
        "Run `ANALYTICS.SP_GENERATE_RECOMMENDATIONS()` to populate recommended "
        "plays and root-cause analysis.",
        icon=":material/lightbulb:",
    )
else:
    st.success(
        "All pipeline stages have run: documents ingested, AI enriched, and "
        "recommendations generated.",
        icon=":material/check_circle:",
    )
