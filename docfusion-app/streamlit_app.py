# DocFusion AI Streamlit entry point: navigation and shared app chrome.
# Co-authored with CoCo
"""DocFusion AI — Enterprise Unstructured Data Intelligence Platform.

Entry point for the Streamlit in Snowflake application. Defines navigation and
the shared header; each page owns its own content.
"""

import os

import streamlit as st

st.set_page_config(
    page_title="DocFusion AI",
    page_icon=":material/hub:",
    layout="wide",
)

# Establish the embedded Snowflake connection once, before any page runs, so the
# page modules can reuse it through utils.data.get_connection().
if "connection_ready" not in st.session_state:
    st.connection("snowflake", ttl=os.getenv("SNOWFLAKE_CONNECTION_TTL"))
    st.session_state.connection_ready = True

page = st.navigation(
    [
        st.Page(
            "app_pages/executive_overview.py",
            title="Executive Overview",
            icon=":material/insights:",
            default=True,
        ),
        st.Page(
            "app_pages/customer_intelligence.py",
            title="Customer Intelligence",
            icon=":material/account_circle:",
        ),
        st.Page(
            "app_pages/document_explorer.py",
            title="Document Explorer",
            icon=":material/description:",
        ),
        st.Page(
            "app_pages/ai_assistant.py",
            title="AI Assistant",
            icon=":material/auto_awesome:",
        ),
    ],
    position="top",
)

st.title(f"{page.icon} {page.title}")
st.caption(
    "DocFusion AI — transforming enterprise documents into actionable business "
    "intelligence."
)


def _refresh() -> None:
    """Drop cached query results so the next read hits Snowflake."""
    from utils import data

    data.clear_all_caches()


with st.sidebar:
    st.markdown("### DocFusion AI")
    st.caption(
        "Correlates unstructured enterprise documents with structured customer "
        "data to surface renewal risk and recommend next actions."
    )
    st.button(
        "Refresh data",
        icon=":material/refresh:",
        on_click=_refresh,
        width="stretch",
        help="Clears the query cache and reloads from Snowflake.",
    )
    st.divider()
    st.caption(
        "**Pipeline**\n\n"
        "1. Documents land on a stage\n"
        "2. Ingested to `RAW.DOCUMENTS_RAW`\n"
        "3. Enriched by Cortex AI\n"
        "4. Correlated with SLA, adoption, support and renewal data\n"
        "5. Scored and turned into recommendations"
    )

page.run()
