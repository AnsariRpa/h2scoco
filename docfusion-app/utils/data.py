# DocFusion AI shared data access layer: cached, parameterized Snowflake queries.
# Co-authored with CoCo
"""Data access for the DocFusion AI Streamlit application.

Every query here is either a fixed SQL string or uses qmark bound parameters.
No user-supplied text is ever interpolated into SQL. Where the UI selects an
object (a customer, a document type), the widget supplies a *value* that is
bound as a parameter, never an identifier.
"""

from __future__ import annotations

import os
from typing import Optional

import pandas as pd
import streamlit as st

DB = "DOCFUSION_AI"

# Cache TTL for reference data that changes rarely, in seconds.
_TTL_REFERENCE = 600
_TTL_METRICS = 300


def get_connection():
    """Return the embedded Snowflake connection for this app."""
    return st.connection("snowflake", ttl=os.getenv("SNOWFLAKE_CONNECTION_TTL"))


# ---------------------------------------------------------------------------
# Platform status
# ---------------------------------------------------------------------------

@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_pipeline_status() -> dict:
    """Counts that tell the user how far the pipeline has progressed.

    The AI enrichment and recommendation stages require a Cortex-enabled
    account. When they have not run, the corresponding tables are empty and
    every page degrades explicitly rather than silently showing zeros.
    """
    conn = get_connection()
    sql = f"""
        SELECT
            (SELECT COUNT(*) FROM {DB}.RAW.DOCUMENTS_RAW)                  AS DOCUMENTS_INGESTED,
            (SELECT COUNT(*) FROM {DB}.ENRICHED.DOCUMENT_INTELLIGENCE)     AS DOCUMENTS_ENRICHED,
            (SELECT COUNT(*) FROM {DB}.ANALYTICS.RECOMMENDATIONS)          AS RECOMMENDATIONS,
            (SELECT COUNT(*) FROM {DB}.RAW.CUSTOMERS)                      AS CUSTOMERS,
            (SELECT MAX(INGESTED_AT) FROM {DB}.RAW.DOCUMENTS_RAW)          AS LAST_INGEST,
            (SELECT {DB}.ANALYTICS.FN_AS_OF_DATE())                        AS AS_OF_DATE
    """
    row = conn.query(sql, ttl=_TTL_METRICS).iloc[0]
    return {
        "documents_ingested": int(row["DOCUMENTS_INGESTED"]),
        "documents_enriched": int(row["DOCUMENTS_ENRICHED"]),
        "recommendations": int(row["RECOMMENDATIONS"]),
        "customers": int(row["CUSTOMERS"]),
        "last_ingest": row["LAST_INGEST"],
        "as_of_date": row["AS_OF_DATE"],
    }


def ai_enrichment_ready() -> bool:
    """True when the Cortex AI enrichment pipeline has produced output."""
    return load_pipeline_status()["documents_enriched"] > 0


def recommendations_ready() -> bool:
    """True when the AI recommendation engine has produced output."""
    return load_pipeline_status()["recommendations"] > 0


# ---------------------------------------------------------------------------
# Portfolio level
# ---------------------------------------------------------------------------

@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_portfolio_kpis() -> dict:
    """Headline numbers for the executive overview."""
    conn = get_connection()
    sql = f"""
        SELECT
            COUNT(*)                                              AS TOTAL_CUSTOMERS,
            SUM(ARR)                                              AS TOTAL_ARR,
            SUM(ARR_EXPOSURE)                                     AS TOTAL_ARR_EXPOSURE,
            COUNT_IF(RISK_BAND IN ('CRITICAL', 'HIGH'))           AS AT_RISK_CUSTOMERS,
            COUNT_IF(RISK_BAND = 'CRITICAL')                      AS CRITICAL_CUSTOMERS,
            ROUND(AVG(RISK_SCORE), 1)                             AS AVG_RISK_SCORE,
            COUNT_IF(DAYS_TO_RENEWAL BETWEEN 0 AND 90)            AS RENEWALS_90D,
            SUM(IFF(DAYS_TO_RENEWAL BETWEEN 0 AND 90, ARR, 0))    AS ARR_RENEWING_90D
        FROM {DB}.ANALYTICS.VW_CUSTOMER_RISK
    """
    row = conn.query(sql, ttl=_TTL_METRICS).iloc[0]
    return {k.lower(): row[k] for k in row.index}


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_risk_register() -> pd.DataFrame:
    """One row per customer with the composite score and its five sub-scores."""
    conn = get_connection()
    sql = f"""
        SELECT
            CUSTOMER_ID, CUSTOMER_NAME, INDUSTRY, TIER, CSM_NAME,
            ARR, ARR_EXPOSURE, RISK_SCORE, RISK_BAND,
            ROUND(RELIABILITY_RISK, 0) AS RELIABILITY_RISK,
            ROUND(ADOPTION_RISK, 0)    AS ADOPTION_RISK,
            ROUND(SUPPORT_RISK, 0)     AS SUPPORT_RISK,
            ROUND(COMMERCIAL_RISK, 0)  AS COMMERCIAL_RISK,
            ROUND(AI_DOCUMENT_RISK, 0) AS AI_DOCUMENT_RISK,
            BREACH_MONTHS, LATEST_ADOPTION_PCT, ADOPTION_CHANGE_PCT,
            UNUSED_SEATS, UNRESOLVED_CASES, DAYS_TO_RENEWAL,
            RENEWAL_STATUS, RENEWAL_DATE,
            DOCS_ANALYSED, CHURN_SIGNAL_DOCS, COMPLIANCE_SIGNAL_DOCS,
            ARRAY_TO_STRING(PRIMARY_RISK_DRIVERS, ' | ') AS RISK_DRIVERS
        FROM {DB}.ANALYTICS.VW_CUSTOMER_RISK
        ORDER BY RISK_SCORE DESC
    """
    return conn.query(sql, ttl=_TTL_METRICS)


@st.cache_data(ttl=_TTL_REFERENCE, show_spinner=False)
def load_customer_options() -> pd.DataFrame:
    """Customer id / name pairs for selector widgets, ordered by risk."""
    conn = get_connection()
    sql = f"""
        SELECT CUSTOMER_ID, CUSTOMER_NAME, RISK_BAND, RISK_SCORE
        FROM {DB}.ANALYTICS.VW_CUSTOMER_RISK
        ORDER BY RISK_SCORE DESC
    """
    return conn.query(sql, ttl=_TTL_REFERENCE)


# ---------------------------------------------------------------------------
# Single customer
# ---------------------------------------------------------------------------

@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_customer_profile(customer_id: str) -> Optional[pd.Series]:
    """Full fused record for one customer, or None if not found."""
    conn = get_connection()
    sql = f"SELECT * FROM {DB}.ANALYTICS.VW_CUSTOMER_RISK WHERE CUSTOMER_ID = ?"
    df = conn.query(sql, params=[customer_id], ttl=_TTL_METRICS)
    return None if df.empty else df.iloc[0]


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_sla_history(customer_id: str) -> pd.DataFrame:
    """Monthly SLA performance for one customer."""
    conn = get_connection()
    sql = f"""
        SELECT METRIC_MONTH, UPTIME_PCT, TARGET_UPTIME_PCT, SLA_BREACH,
               INCIDENTS_TOTAL, INCIDENTS_P1, CREDITS_ISSUED,
               P1_RESPONSE_AVG_MIN, P1_TARGET_MIN
        FROM {DB}.RAW.SLA_METRICS
        WHERE CUSTOMER_ID = ?
        ORDER BY METRIC_MONTH
    """
    return conn.query(sql, params=[customer_id], ttl=_TTL_METRICS)


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_adoption_history(customer_id: str) -> pd.DataFrame:
    """Monthly adoption telemetry for one customer."""
    conn = get_connection()
    sql = f"""
        SELECT u.USAGE_MONTH, p.PRODUCT_NAME, u.ACTIVE_USERS, u.LICENSED_USERS,
               u.ADOPTION_PCT, u.API_CALLS
        FROM {DB}.RAW.PRODUCT_USAGE u
        JOIN {DB}.RAW.PRODUCTS p ON p.PRODUCT_ID = u.PRODUCT_ID
        WHERE u.CUSTOMER_ID = ?
        ORDER BY u.USAGE_MONTH
    """
    return conn.query(sql, params=[customer_id], ttl=_TTL_METRICS)


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_support_cases(customer_id: str) -> pd.DataFrame:
    """Support case history for one customer, most recent first."""
    conn = get_connection()
    sql = f"""
        SELECT CASE_ID, SUBJECT, SEVERITY, STATUS, CATEGORY,
               CREATED_DATE, RESOLUTION_HOURS, ESCALATED, CSAT_SCORE
        FROM {DB}.RAW.SUPPORT_CASES
        WHERE CUSTOMER_ID = ?
        ORDER BY CREATED_DATE DESC
    """
    return conn.query(sql, params=[customer_id], ttl=_TTL_METRICS)


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_subscriptions(customer_id: str) -> pd.DataFrame:
    """Product subscriptions for one customer."""
    conn = get_connection()
    sql = f"""
        SELECT p.PRODUCT_NAME, p.PRODUCT_CATEGORY, cp.LICENSE_COUNT,
               cp.MONTHLY_COST, cp.STATUS, cp.START_DATE, cp.END_DATE
        FROM {DB}.RAW.CUSTOMER_PRODUCTS cp
        JOIN {DB}.RAW.PRODUCTS p ON p.PRODUCT_ID = cp.PRODUCT_ID
        WHERE cp.CUSTOMER_ID = ?
        ORDER BY cp.MONTHLY_COST DESC
    """
    return conn.query(sql, params=[customer_id], ttl=_TTL_METRICS)


# ---------------------------------------------------------------------------
# Documents
# ---------------------------------------------------------------------------

@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_document_catalog() -> pd.DataFrame:
    """Every ingested document, left joined to its AI enrichment.

    A LEFT JOIN is deliberate: documents appear as soon as they are ingested,
    with AI columns null until enrichment runs. That makes the ingestion stage
    demonstrable independently of Cortex availability.
    """
    conn = get_connection()
    sql = f"""
        SELECT
            l.DOCUMENT_ID, l.FILE_NAME, l.DOC_TYPE, l.CHAR_COUNT,
            l.CUSTOMER_ID, l.CUSTOMER_NAME,
            i.DOC_CLASSIFICATION, i.SENTIMENT_OVERALL, i.RISK_LEVEL,
            i.EXECUTIVE_SUMMARY, i.RISK_RATIONALE,
            i.CHURN_SIGNAL, i.EXPANSION_SIGNAL, i.COMPLIANCE_SIGNAL,
            i.ESCALATION_REQUIRED, i.ARR_AT_RISK, i.ENRICHED_AT
        FROM {DB}.ENRICHED.VW_DOCUMENT_CUSTOMER_LINK l
        LEFT JOIN {DB}.ENRICHED.DOCUMENT_INTELLIGENCE i
               ON i.DOCUMENT_ID = l.DOCUMENT_ID
        ORDER BY l.CUSTOMER_NAME, l.DOC_TYPE, l.FILE_NAME
    """
    return conn.query(sql, ttl=_TTL_METRICS)


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_document_text(document_id: str) -> Optional[str]:
    """Raw text of one document."""
    conn = get_connection()
    sql = f"SELECT RAW_TEXT FROM {DB}.RAW.DOCUMENTS_RAW WHERE DOCUMENT_ID = ?"
    df = conn.query(sql, params=[document_id], ttl=_TTL_METRICS)
    return None if df.empty else df.iloc[0]["RAW_TEXT"]


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_customer_documents(customer_id: str) -> pd.DataFrame:
    """Documents belonging to one customer, with any AI enrichment."""
    conn = get_connection()
    sql = f"""
        SELECT
            l.DOCUMENT_ID, l.FILE_NAME, l.DOC_TYPE, l.CHAR_COUNT,
            i.RISK_LEVEL, i.SENTIMENT_OVERALL, i.EXECUTIVE_SUMMARY,
            i.CHURN_SIGNAL, i.COMPLIANCE_SIGNAL, i.ESCALATION_REQUIRED
        FROM {DB}.ENRICHED.VW_DOCUMENT_CUSTOMER_LINK l
        LEFT JOIN {DB}.ENRICHED.DOCUMENT_INTELLIGENCE i
               ON i.DOCUMENT_ID = l.DOCUMENT_ID
        WHERE l.CUSTOMER_ID = ?
        ORDER BY l.DOC_TYPE, l.FILE_NAME
    """
    return conn.query(sql, params=[customer_id], ttl=_TTL_METRICS)


# ---------------------------------------------------------------------------
# AI outputs
# ---------------------------------------------------------------------------

@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_recommendation(customer_id: str) -> Optional[pd.Series]:
    """AI recommendation for one customer, if the engine has run."""
    conn = get_connection()
    sql = f"""
        SELECT CUSTOMER_NAME, RISK_BAND, RISK_SCORE, ARR_EXPOSURE,
               SITUATION_SUMMARY, ROOT_CAUSE_ANALYSIS, RECOMMENDED_PLAY,
               PLAY_RATIONALE, RECOMMENDED_ACTIONS, TALKING_POINTS,
               CONFIDENCE, MODEL_USED, GENERATED_AT
        FROM {DB}.ANALYTICS.RECOMMENDATIONS
        WHERE CUSTOMER_ID = ?
    """
    df = conn.query(sql, params=[customer_id], ttl=_TTL_METRICS)
    return None if df.empty else df.iloc[0]


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_all_recommendations() -> pd.DataFrame:
    """Every AI recommendation, highest risk first."""
    conn = get_connection()
    sql = f"""
        SELECT CUSTOMER_NAME, RISK_BAND, RISK_SCORE, ARR_EXPOSURE,
               RECOMMENDED_PLAY, CONFIDENCE, SITUATION_SUMMARY, GENERATED_AT
        FROM {DB}.ANALYTICS.RECOMMENDATIONS
        ORDER BY RISK_SCORE DESC
    """
    return conn.query(sql, ttl=_TTL_METRICS)


@st.cache_data(ttl=_TTL_METRICS, show_spinner=False)
def load_action_queue() -> pd.DataFrame:
    """AI-extracted actions across all documents, most urgent first."""
    conn = get_connection()
    sql = f"""
        SELECT CUSTOMER_NAME, RISK_BAND, ACTION, OWNER, DUE_DATE, PRIORITY,
               FILE_NAME, DOC_TYPE
        FROM {DB}.ANALYTICS.VW_ACTION_QUEUE
        ORDER BY PRIORITY_ORDINAL, RISK_SCORE DESC NULLS LAST
    """
    return conn.query(sql, ttl=_TTL_METRICS)


# ---------------------------------------------------------------------------
# Cache management
# ---------------------------------------------------------------------------

_CACHED_LOADERS = (
    load_pipeline_status,
    load_portfolio_kpis,
    load_risk_register,
    load_customer_options,
    load_customer_profile,
    load_sla_history,
    load_adoption_history,
    load_support_cases,
    load_subscriptions,
    load_document_catalog,
    load_document_text,
    load_customer_documents,
    load_recommendation,
    load_all_recommendations,
    load_action_queue,
)


def clear_all_caches() -> None:
    """Drop every cached query result so the next read hits Snowflake."""
    for loader in _CACHED_LOADERS:
        loader.clear()
