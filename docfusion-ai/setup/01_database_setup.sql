-- DocFusion AI: Database, schemas, stages, and file formats setup
-- Co-authored with CoCo

/*
=============================================================================
DocFusion AI - Enterprise Unstructured Data Intelligence Platform
Module 1: Database & Schema Setup
=============================================================================
Creates the foundational Snowflake objects:
  - Database: DOCFUSION_AI
  - Schemas: RAW, ENRICHED, ANALYTICS, APP
  - Stages: For document ingestion
  - File formats: For various document types
=============================================================================
*/

-- ============================================================================
-- DATABASE
-- ============================================================================
CREATE DATABASE IF NOT EXISTS DOCFUSION_AI
    COMMENT = 'DocFusion AI - Enterprise Unstructured Data Intelligence Platform';

USE DATABASE DOCFUSION_AI;

-- ============================================================================
-- SCHEMAS
-- ============================================================================

-- RAW: Landing zone for ingested documents and raw structured data
CREATE SCHEMA IF NOT EXISTS RAW
    COMMENT = 'Raw ingested documents and source structured data';

-- ENRICHED: AI-processed and enriched data
CREATE SCHEMA IF NOT EXISTS ENRICHED
    COMMENT = 'AI-enriched document content and extracted entities';

-- ANALYTICS: Correlation engine outputs, risk scores, recommendations
CREATE SCHEMA IF NOT EXISTS ANALYTICS
    COMMENT = 'Business intelligence, risk scores, and recommendations';

-- APP: Application objects (Cortex Agent, Search Service, Semantic View, Streamlit)
CREATE SCHEMA IF NOT EXISTS APP
    COMMENT = 'Application layer: Cortex Agent, Search, Semantic View, Streamlit';

-- ============================================================================
-- STAGES (in RAW schema for document ingestion)
-- ============================================================================
USE SCHEMA RAW;

-- Internal stage for document uploads
CREATE STAGE IF NOT EXISTS DOCUMENTS
    DIRECTORY = (ENABLE = TRUE)
    COMMENT = 'Internal stage for enterprise document ingestion';

-- ============================================================================
-- FILE FORMATS
-- ============================================================================

CREATE FILE FORMAT IF NOT EXISTS FF_CSV
    TYPE = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    SKIP_HEADER = 1
    NULL_IF = ('NULL', 'null', '')
    COMMENT = 'Standard CSV format for structured data loads';

CREATE FILE FORMAT IF NOT EXISTS FF_JSON
    TYPE = 'JSON'
    STRIP_OUTER_ARRAY = TRUE
    COMMENT = 'JSON format for semi-structured data';

-- ============================================================================
-- WAREHOUSE (ensure compute is available)
-- ============================================================================
CREATE WAREHOUSE IF NOT EXISTS DOCFUSION_WH
    WAREHOUSE_SIZE = 'MEDIUM'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    COMMENT = 'Compute warehouse for DocFusion AI processing';

-- ============================================================================
-- GRANTS (for multi-role access if needed)
-- ============================================================================
GRANT USAGE ON DATABASE DOCFUSION_AI TO ROLE SYSADMIN;
GRANT USAGE ON ALL SCHEMAS IN DATABASE DOCFUSION_AI TO ROLE SYSADMIN;
GRANT ALL PRIVILEGES ON DATABASE DOCFUSION_AI TO ROLE ACCOUNTADMIN;

-- ============================================================================
-- VERIFICATION
-- ============================================================================
SHOW SCHEMAS IN DATABASE DOCFUSION_AI;
SELECT CURRENT_DATABASE(), CURRENT_SCHEMA();
