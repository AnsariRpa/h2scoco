-- DocFusion AI: Document ingestion tables and stage-to-table loading
-- Co-authored with CoCo

/*
=============================================================================
DocFusion AI - Enterprise Unstructured Data Intelligence Platform
Module 3: Document Tables & Stage Ingestion
=============================================================================
Objects:
  RAW.FF_WHOLE_FILE              - File format reading a text file as one field
  RAW.DOCUMENTS_RAW              - Landed document text
  ENRICHED.DOCUMENT_INTELLIGENCE - AI enrichment output (populated by Module 4)
  RAW.SP_INGEST_DOCUMENTS        - Idempotent stage -> table ingestion procedure

NOTE ON FILE FORMATS
  AI_PARSE_DOCUMENT supports .pdf, .docx and .pptx only; Markdown is its OUTPUT
  format, not an accepted input. The sample corpus is Markdown, so it is read
  directly from the stage via FF_WHOLE_FILE. Module 4 contains a commented
  AI_PARSE_DOCUMENT branch for binary documents (see SP_INGEST_BINARY_DOCUMENTS).

  Everything in this file is pure SQL and runs on any Snowflake account.
=============================================================================
*/

USE DATABASE DOCFUSION_AI;

-- ============================================================================
-- FILE FORMAT: read an entire text file into a single field
-- ============================================================================
CREATE OR REPLACE FILE FORMAT RAW.FF_WHOLE_FILE
    TYPE = CSV
    FIELD_DELIMITER = NONE
    RECORD_DELIMITER = NONE
    FIELD_OPTIONALLY_ENCLOSED_BY = NONE
    SKIP_HEADER = 0
    ESCAPE_UNENCLOSED_FIELD = NONE
    COMMENT = 'Reads a whole text/markdown file into a single column ($1)';

-- ============================================================================
-- RAW.DOCUMENTS_RAW - landed document text
-- ============================================================================
CREATE TABLE IF NOT EXISTS RAW.DOCUMENTS_RAW (
    DOCUMENT_ID     VARCHAR(64)   PRIMARY KEY,   -- SHA2 of stage-relative path
    FILE_PATH       VARCHAR(500)  NOT NULL,
    FILE_NAME       VARCHAR(300),
    DOC_TYPE        VARCHAR(50),                 -- Derived from stage folder
    RAW_TEXT        VARCHAR,
    CHAR_COUNT      NUMBER(10,0),
    INGESTED_AT     TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Raw document text landed from @RAW.DOCUMENTS';

-- ============================================================================
-- ENRICHED.DOCUMENT_INTELLIGENCE - AI enrichment output
-- Populated by Module 4. Requires a Cortex-enabled account.
-- ============================================================================
CREATE TABLE IF NOT EXISTS ENRICHED.DOCUMENT_INTELLIGENCE (
    DOCUMENT_ID         VARCHAR(64)   PRIMARY KEY,
    FILE_NAME           VARCHAR(300),
    DOC_TYPE            VARCHAR(50),

    -- Resolved linkage to structured data (deterministic name match)
    CUSTOMER_ID         VARCHAR(20),
    CUSTOMER_NAME       VARCHAR(200),

    -- AI_CLASSIFY output
    DOC_CLASSIFICATION  VARCHAR(60),
    BUSINESS_THEMES     ARRAY,

    -- AI_SENTIMENT output
    SENTIMENT_OVERALL   VARCHAR(20),
    SENTIMENT_DETAIL    VARIANT,

    -- AI_COMPLETE structured extraction
    EXECUTIVE_SUMMARY   VARCHAR,
    RISK_LEVEL          VARCHAR(10),   -- LOW | MEDIUM | HIGH | CRITICAL
    RISK_RATIONALE      VARCHAR,
    CHURN_SIGNAL        BOOLEAN,
    EXPANSION_SIGNAL    BOOLEAN,
    COMPLIANCE_SIGNAL   BOOLEAN,
    ESCALATION_REQUIRED BOOLEAN,
    ARR_AT_RISK         NUMBER(12,2),
    KEY_ENTITIES        VARIANT,       -- people, products, systems, dates
    KEY_ACTIONS         VARIANT,       -- extracted commitments / next steps
    BLOCKERS            VARIANT,
    EXTRACTION_RAW      VARIANT,       -- Full model response, for auditability

    -- Lineage
    MODEL_USED          VARCHAR(60),
    ENRICHED_AT         TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
)
COMMENT = 'Per-document AI enrichment: classification, sentiment, risk, entities, actions';

-- ============================================================================
-- RAW.SP_INGEST_DOCUMENTS
-- Idempotent stage -> table ingestion. Safe to re-run; existing documents are
-- refreshed in place so re-uploaded files pick up new content.
-- Pure SQL - runs on any account.
-- ============================================================================
CREATE OR REPLACE PROCEDURE RAW.SP_INGEST_DOCUMENTS()
RETURNS VARCHAR
LANGUAGE SQL
COMMENT = 'Loads all text documents from @RAW.DOCUMENTS into RAW.DOCUMENTS_RAW'
AS
$$
DECLARE
    rows_affected INTEGER DEFAULT 0;
BEGIN
    ALTER STAGE RAW.DOCUMENTS REFRESH;

    MERGE INTO RAW.DOCUMENTS_RAW AS tgt
    USING (
        SELECT
            SHA2(METADATA$FILENAME, 256)                  AS DOCUMENT_ID,
            METADATA$FILENAME                             AS FILE_PATH,
            REGEXP_SUBSTR(METADATA$FILENAME, '[^/]+$')    AS FILE_NAME,
            UPPER(SPLIT_PART(METADATA$FILENAME, '/', 1))  AS DOC_TYPE,
            $1                                            AS RAW_TEXT,
            LENGTH($1)                                    AS CHAR_COUNT
        FROM @RAW.DOCUMENTS (FILE_FORMAT => 'RAW.FF_WHOLE_FILE')
    ) AS src
    ON tgt.DOCUMENT_ID = src.DOCUMENT_ID
    WHEN MATCHED AND tgt.CHAR_COUNT <> src.CHAR_COUNT THEN UPDATE SET
        tgt.RAW_TEXT    = src.RAW_TEXT,
        tgt.CHAR_COUNT  = src.CHAR_COUNT,
        tgt.INGESTED_AT = CURRENT_TIMESTAMP()
    WHEN NOT MATCHED THEN INSERT
        (DOCUMENT_ID, FILE_PATH, FILE_NAME, DOC_TYPE, RAW_TEXT, CHAR_COUNT, INGESTED_AT)
        VALUES
        (src.DOCUMENT_ID, src.FILE_PATH, src.FILE_NAME, src.DOC_TYPE,
         src.RAW_TEXT, src.CHAR_COUNT, CURRENT_TIMESTAMP());

    rows_affected := SQLROWCOUNT;

    RETURN 'Ingestion complete. Rows inserted/updated: ' || rows_affected
           || '. Total documents: '
           || (SELECT COUNT(*) FROM RAW.DOCUMENTS_RAW);
END;
$$;

-- ============================================================================
-- RUN INGESTION
-- ============================================================================
CALL RAW.SP_INGEST_DOCUMENTS();

-- ============================================================================
-- VERIFICATION
-- ============================================================================
SELECT DOC_TYPE, COUNT(*) AS DOCUMENTS, SUM(CHAR_COUNT) AS TOTAL_CHARS
FROM RAW.DOCUMENTS_RAW
GROUP BY DOC_TYPE
ORDER BY DOC_TYPE;
