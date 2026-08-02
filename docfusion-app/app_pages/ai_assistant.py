# DocFusion AI Assistant page: natural language chat backed by the Cortex Agent.
# Co-authored with CoCo
"""AI Assistant.

Natural language interface over the DocFusion Cortex Agent. The agent decides
whether to query the semantic view, search the document corpus, or both, and
returns a synthesised answer.
"""

import json

import pandas as pd
import streamlit as st

from utils import data

AGENT_FQN = "DOCFUSION_AI.APP.DOCFUSION_CS_AGENT"
AGENT_FALLBACK_FQN = "DOCFUSION_AI.APP.DOCFUSION_CS_AGENT_SV_ONLY"

SUGGESTIONS = {
    ":red[:material/warning:] Accounts at risk": "Show all customers at renewal risk",
    ":orange[:material/help:] Why is Meridian high risk?": "Why is Meridian Healthcare high risk?",
    ":blue[:material/payments:] ARR at risk": "How much ARR is at risk right now?",
    ":violet[:material/trending_down:] Declining adoption": "Which customers have declining adoption and how many seats are unused?",
    ":green[:material/person:] Riskiest CSM book": "Which CSM has the riskiest book of business?",
}


def run_agent(fqn: str, prompt: str) -> str:
    """Send one question to a Cortex Agent and return its text response.

    The prompt is passed as a bound parameter, never interpolated into SQL.
    """
    conn = data.get_connection()
    session = conn.session()
    body = {"messages": [{"role": "user", "content": [{"type": "text", "text": prompt}]}]}
    rows = session.sql(
        "SELECT SNOWFLAKE.CORTEX.DATA_AGENT_RUN(:fqn, PARSE_JSON(:body)) AS RESPONSE",
        params={"fqn": fqn, "body": json.dumps(body)},
    ).collect()
    if not rows:
        return "The agent returned no response."
    return _extract_text(rows[0]["RESPONSE"])


def _extract_text(raw) -> str:
    """Pull the assistant text out of a DATA_AGENT_RUN payload."""
    if raw is None:
        return "The agent returned an empty response."
    payload = json.loads(raw) if isinstance(raw, str) else raw

    chunks: list[str] = []

    def walk(node):
        if isinstance(node, dict):
            if node.get("type") == "text" and isinstance(node.get("text"), str):
                chunks.append(node["text"])
            for value in node.values():
                walk(value)
        elif isinstance(node, list):
            for item in node:
                walk(item)

    walk(payload)
    if chunks:
        # Preserve order, drop duplicates the payload repeats across events.
        seen, ordered = set(), []
        for chunk in chunks:
            if chunk not in seen:
                seen.add(chunk)
                ordered.append(chunk)
        return "\n\n".join(ordered)
    return f"```json\n{json.dumps(payload, indent=2)[:4000]}\n```"


# ---------------------------------------------------------------------------
# Header and configuration
# ---------------------------------------------------------------------------
status = data.load_pipeline_status()

agent_choice = st.radio(
    "Agent",
    [AGENT_FQN, AGENT_FALLBACK_FQN],
    format_func=lambda fqn: (
        "Full agent (semantic view + document search)"
        if fqn == AGENT_FQN
        else "Semantic view only (no document search)"
    ),
    horizontal=True,
    label_visibility="collapsed",
)

if agent_choice == AGENT_FQN:
    st.caption(
        "Routes metric questions to the semantic view and document questions to "
        "Cortex Search. Requires the `APP.DOCUMENT_SEARCH` service to exist."
    )
else:
    st.caption(
        "Uses only the semantic view. Works without Cortex Search, but cannot quote "
        "document text verbatim."
    )

if status["documents_enriched"] == 0:
    st.info(
        "AI document enrichment has not run, so questions about document risk levels, "
        "sentiment or churn signals will correctly return empty results. Questions "
        "about SLA history, adoption, support volume, renewals and risk scores are "
        "fully answerable now.",
        icon=":material/info:",
    )

# ---------------------------------------------------------------------------
# Chat
# ---------------------------------------------------------------------------
if "assistant_messages" not in st.session_state:
    st.session_state.assistant_messages = []

for message in st.session_state.assistant_messages:
    with st.chat_message(message["role"]):
        st.markdown(message["content"])

pending: str | None = None

if not st.session_state.assistant_messages:
    picked = st.pills(
        "Try asking:", list(SUGGESTIONS.keys()), label_visibility="collapsed"
    )
    if picked:
        pending = SUGGESTIONS[picked]

typed = st.chat_input("Ask about customer risk, renewals, adoption or documents")
if typed:
    pending = typed

if pending:
    st.session_state.assistant_messages.append({"role": "user", "content": pending})
    with st.chat_message("user"):
        st.markdown(pending)

    with st.chat_message("assistant"):
        with st.spinner("Consulting the agent…"):
            try:
                answer = run_agent(agent_choice, pending)
            except Exception as exc:  # surfaced to the user, not swallowed
                answer = (
                    "**The agent could not be reached.**\n\n"
                    f"```\n{exc}\n```\n\n"
                    "Common causes:\n"
                    "- The account is not Cortex-enabled. Cortex Analyst and the AI "
                    "functions are unavailable on trial accounts.\n"
                    "- The executing role lacks `SNOWFLAKE.CORTEX_USER`.\n"
                    "- The full agent was selected but `APP.DOCUMENT_SEARCH` does not "
                    "exist. Switch to the semantic-view-only agent above.\n\n"
                    "Every other page in this app reads Snowflake directly and works "
                    "without Cortex."
                )
        st.markdown(answer)

    st.session_state.assistant_messages.append(
        {"role": "assistant", "content": answer}
    )
    st.rerun()

# ---------------------------------------------------------------------------
# Recommendations digest
# ---------------------------------------------------------------------------
st.divider()
st.subheader("AI recommendations across the portfolio")

recs = data.load_all_recommendations()
if recs.empty:
    st.caption(
        "No recommendations generated yet. Run "
        "`ANALYTICS.SP_GENERATE_RECOMMENDATIONS()` to populate this section."
    )
else:
    st.dataframe(
        recs.rename(
            columns={
                "CUSTOMER_NAME": "Account",
                "RISK_BAND": "Band",
                "RISK_SCORE": "Risk",
                "ARR_EXPOSURE": "At risk",
                "RECOMMENDED_PLAY": "Play",
                "CONFIDENCE": "Confidence",
                "SITUATION_SUMMARY": "Situation",
            }
        )[["Account", "Band", "Risk", "At risk", "Play", "Confidence", "Situation"]],
        hide_index=True,
        width="stretch",
        column_config={
            "At risk": st.column_config.NumberColumn(format="$%d"),
            "Situation": st.column_config.TextColumn(width="large"),
        },
    )

actions = data.load_action_queue()
if not actions.empty:
    with st.expander(f"Action queue extracted from documents ({len(actions)})"):
        st.dataframe(
            actions.rename(
                columns={
                    "CUSTOMER_NAME": "Account",
                    "ACTION": "Action",
                    "OWNER": "Owner",
                    "DUE_DATE": "Due",
                    "PRIORITY": "Priority",
                    "FILE_NAME": "Source",
                }
            )[["Account", "Action", "Owner", "Due", "Priority", "Source"]],
            hide_index=True,
            width="stretch",
        )
