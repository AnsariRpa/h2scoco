-- DocFusion AI: Cortex AI enrichment pipeline for document intelligence
-- Co-authored with CoCo

/*
=============================================================================
DocFusion AI - Enterprise Unstructured Data Intelligence Platform
Module 4: AI Enrichment Pipeline
=============================================================================
Turns raw document text into structured business intelligence using
Snowflake Cortex AI functions:

  AI_CLASSIFY  -> document classification + multi-label business themes
  AI_SENTIMENT -> overall and per-aspect sentiment
  AI_COMPLETE  -> structured extraction (summary, risk, signals, entities,
                  actions, blockers) via a JSON schema response_format

-----------------------------------------------------------------------------
!! CORTEX EXECUTION POINT !!
-----------------------------------------------------------------------------
Objects marked [CORTEX] below invoke Snowflake Cortex AI functions and
require a Cortex-enabled Snowflake account. They are NOT available on trial
accounts, which reject them with:
    "AI function <NAME> is not available for trial accounts"

The role executing them needs the SNOWFLAKE.CORTEX_USER database role:
    GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE <your_role>;

Objects NOT marked [CORTEX] are pure SQL and run on any account.
-----------------------------------------------------------------------------

Deployment order:
  1. VW_DOCUMENT_CUSTOMER_LINK   (pure SQL)   - deterministic entity linkage
  2. SP_ENRICH_DOCUMENTS         [CORTEX]     - the AI enrichment pipeline
  3. TASK_ENRICH_DOCUMENTS       [CORTEX]     - scheduled incremental refresh
=============================================================================
*/

USE DATABASE DOCFUSION_AI;

-- ============================================================================
-- 1. ENRICHED.VW_DOCUMENT_CUSTOMER_LINK   (pure SQL - no Cortex)
--
-- Resolves each document to a customer deterministically by matching the
-- customer name or customer ID inside the document text. Deterministic
-- linkage is intentional here: entity resolution against a known master
-- list is a join, not an inference problem, and using AI for it would add
-- cost and non-determinism for no benefit. The AI functions in step 2
-- handle the parts that genuinely require language understanding.
-- ============================================================================
CREATE OR REPLACE VIEW ENRICHED.VW_DOCUMENT_CUSTOMER_LINK
COMMENT = 'Deterministic document-to-customer resolution by name/ID match'
AS
WITH matches AS (
    SELECT
        d.DOCUMENT_ID,
        d.FILE_NAME,
        d.DOC_TYPE,
        d.RAW_TEXT,
        d.CHAR_COUNT,
        c.CUSTOMER_ID,
        c.CUSTOMER_NAME,
        -- Prefer an explicit CUSTOMER_ID token over a name match
        CASE
            WHEN POSITION(c.CUSTOMER_ID IN d.RAW_TEXT) > 0 THEN 1
            WHEN POSITION(c.CUSTOMER_NAME IN d.RAW_TEXT) > 0 THEN 2
            ELSE 99
        END AS MATCH_RANK
    FROM RAW.DOCUMENTS_RAW d
    JOIN RAW.CUSTOMERS c
      ON POSITION(c.CUSTOMER_ID   IN d.RAW_TEXT) > 0
      OR POSITION(c.CUSTOMER_NAME IN d.RAW_TEXT) > 0
)
SELECT
    DOCUMENT_ID, FILE_NAME, DOC_TYPE, RAW_TEXT, CHAR_COUNT,
    CUSTOMER_ID, CUSTOMER_NAME
FROM matches
QUALIFY ROW_NUMBER() OVER (PARTITION BY DOCUMENT_ID ORDER BY MATCH_RANK) = 1;


-- ============================================================================
-- 2. ENRICHED.SP_ENRICH_DOCUMENTS   [CORTEX EXECUTION POINT]
--
-- Incremental: only enriches documents that are new, or whose text changed
-- since the last enrichment run. Re-running is safe and cheap.
--
-- Cost control: each document costs 3 AI calls (classify, sentiment,
-- complete). The 19-document sample corpus is ~90K tokens of input.
-- ============================================================================
CREATE OR REPLACE PROCEDURE ENRICHED.SP_ENRICH_DOCUMENTS(
    MODEL_NAME  VARCHAR DEFAULT 'claude-sonnet-4-5',
    FORCE_ALL   BOOLEAN DEFAULT FALSE
)
RETURNS VARCHAR
LANGUAGE SQL
COMMENT = '[CORTEX] Enriches documents with classification, sentiment and structured extraction'
AS
$$
DECLARE
    enriched_count INTEGER DEFAULT 0;
BEGIN

    -- Optionally re-enrich the whole corpus (e.g. after a prompt change)
    IF (FORCE_ALL) THEN
        DELETE FROM ENRICHED.DOCUMENT_INTELLIGENCE;
    END IF;

    MERGE INTO ENRICHED.DOCUMENT_INTELLIGENCE AS tgt
    USING (
        WITH pending AS (
            -- Only documents needing work: never enriched, or text changed
            SELECT l.*
            FROM ENRICHED.VW_DOCUMENT_CUSTOMER_LINK l
            LEFT JOIN ENRICHED.DOCUMENT_INTELLIGENCE i
                   ON i.DOCUMENT_ID = l.DOCUMENT_ID
            JOIN RAW.DOCUMENTS_RAW r
                   ON r.DOCUMENT_ID = l.DOCUMENT_ID
            WHERE i.DOCUMENT_ID IS NULL
               OR i.ENRICHED_AT < r.INGESTED_AT
        ),
        classified AS (
            SELECT
                p.*,
                -- --- AI_CLASSIFY: document type -------------------------
                AI_CLASSIFY(
                    p.RAW_TEXT,
                    [
                        {'label': 'Quarterly Business Review',
                         'description': 'Periodic account review covering performance, adoption and commercials'},
                        {'label': 'Support Ticket',
                         'description': 'A single customer-reported technical issue and its handling'},
                        {'label': 'Incident Report',
                         'description': 'Post-incident analysis of an outage or service failure'},
                        {'label': 'Meeting Notes',
                         'description': 'Record of a discussion, attendees and agreed next steps'},
                        {'label': 'Contract',
                         'description': 'Contractual or legal terms such as an MSA or service level schedule'},
                        {'label': 'Renewal Summary',
                         'description': 'Assessment of an upcoming contract renewal and its commercial risk'}
                    ],
                    {'task_description':
                        'Classify this enterprise customer success document by its type.'}
                ):labels[0]::VARCHAR AS DOC_CLASSIFICATION,

                -- --- AI_CLASSIFY: multi-label business themes -----------
                AI_CLASSIFY(
                    p.RAW_TEXT,
                    [
                        {'label': 'Service Reliability',
                         'description': 'Outages, downtime, SLA breaches or availability problems'},
                        {'label': 'Adoption Decline',
                         'description': 'Falling usage, unused licences or users abandoning the platform'},
                        {'label': 'Compliance Exposure',
                         'description': 'Regulatory, audit, data residency or privacy obligations at risk'},
                        {'label': 'Commercial Pressure',
                         'description': 'Price negotiation, budget cuts or requests to reduce contract scope'},
                        {'label': 'Competitive Threat',
                         'description': 'Customer evaluating or comparing an alternative vendor'},
                        {'label': 'Expansion Opportunity',
                         'description': 'Potential to grow seats, products or spend'},
                        {'label': 'Executive Disengagement',
                         'description': 'Loss of sponsor attention or absent executive stakeholders'},
                        {'label': 'Product Gap',
                         'description': 'Missing capability blocking the customer from achieving an outcome'},
                        {'label': 'Customer Advocacy',
                         'description': 'Willingness to act as a reference, speak publicly or advise'}
                    ],
                    {'output_mode': 'multi',
                     'task_description':
                        'Identify every business theme materially present in this document.'}
                ):labels::ARRAY AS BUSINESS_THEMES,

                -- --- AI_SENTIMENT: overall + per-aspect ------------------
                AI_SENTIMENT(
                    p.RAW_TEXT,
                    ['service reliability', 'product quality', 'support responsiveness',
                     'commercial value', 'relationship health']
                ) AS SENTIMENT_DETAIL
            FROM pending p
        ),
        extracted AS (
            SELECT
                c.*,
                -- --- AI_COMPLETE: structured business extraction --------
                AI_COMPLETE(
                    model  => :MODEL_NAME,
                    prompt => CONCAT(
                        'You are a senior Customer Success analyst. Analyse the following ',
                        'enterprise document and extract structured business intelligence. ',
                        'Be precise and conservative: only report a signal if the document ',
                        'genuinely supports it. Quote figures exactly as they appear.',
                        '\n\n--- DOCUMENT START ---\n',
                        c.RAW_TEXT,
                        '\n--- DOCUMENT END ---'
                    ),
                    response_format => {
                        'type': 'json',
                        'schema': {
                            'type': 'object',
                            'properties': {
                                'executive_summary': {
                                    'type': 'string',
                                    'description':
                                        'A 3-4 sentence executive summary for a VP of Customer Success. State the situation and why it matters commercially.'
                                },
                                'risk_level': {
                                    'type': 'string',
                                    'enum': ['LOW', 'MEDIUM', 'HIGH', 'CRITICAL'],
                                    'description': 'Overall business risk this document evidences.'
                                },
                                'risk_rationale': {
                                    'type': 'string',
                                    'description': 'Two sentences justifying the risk level, citing specific evidence.'
                                },
                                'churn_signal': {
                                    'type': 'boolean',
                                    'description': 'True if the document indicates risk of cancellation, non-renewal or contract reduction.'
                                },
                                'expansion_signal': {
                                    'type': 'boolean',
                                    'description': 'True if the document indicates an opportunity to grow the account.'
                                },
                                'compliance_signal': {
                                    'type': 'boolean',
                                    'description': 'True if the document raises a regulatory, audit or data-residency exposure.'
                                },
                                'escalation_required': {
                                    'type': 'boolean',
                                    'description': 'True if this situation requires executive or management escalation.'
                                },
                                'arr_at_risk': {
                                    'type': 'number',
                                    'description': 'Annual recurring revenue at risk in USD. Use 0 if the document states no figure.'
                                },
                                'key_entities': {
                                    'type': 'object',
                                    'properties': {
                                        'people':   {'type': 'array', 'items': {'type': 'string'}},
                                        'products': {'type': 'array', 'items': {'type': 'string'}},
                                        'systems':  {'type': 'array', 'items': {'type': 'string'}},
                                        'dates':    {'type': 'array', 'items': {'type': 'string'}}
                                    },
                                    'required': ['people', 'products', 'systems', 'dates']
                                },
                                'key_actions': {
                                    'type': 'array',
                                    'description': 'Concrete actions, commitments or next steps stated in the document.',
                                    'items': {
                                        'type': 'object',
                                        'properties': {
                                            'action':   {'type': 'string'},
                                            'owner':    {'type': 'string'},
                                            'due_date': {'type': 'string'},
                                            'priority': {'type': 'string', 'enum': ['LOW','MEDIUM','HIGH','URGENT']}
                                        },
                                        'required': ['action', 'owner', 'due_date', 'priority']
                                    }
                                },
                                'blockers': {
                                    'type': 'array',
                                    'description': 'Issues preventing progress or resolution.',
                                    'items': {'type': 'string'}
                                }
                            },
                            'required': [
                                'executive_summary', 'risk_level', 'risk_rationale',
                                'churn_signal', 'expansion_signal', 'compliance_signal',
                                'escalation_required', 'arr_at_risk', 'key_entities',
                                'key_actions', 'blockers'
                            ]
                        }
                    }
                ) AS EXTRACTION_RAW
            FROM classified c
        )
        SELECT
            DOCUMENT_ID, FILE_NAME, DOC_TYPE, CUSTOMER_ID, CUSTOMER_NAME,
            DOC_CLASSIFICATION, BUSINESS_THEMES,
            -- Pull the overall sentiment out of the AI_SENTIMENT categories array
            (
                SELECT f.value:sentiment::VARCHAR
                FROM LATERAL FLATTEN(input => SENTIMENT_DETAIL:categories) f
                WHERE f.value:name::VARCHAR = 'overall'
            )                                                       AS SENTIMENT_OVERALL,
            SENTIMENT_DETAIL,
            TRY_PARSE_JSON(EXTRACTION_RAW)                          AS EXTRACTION_JSON,
            EXTRACTION_RAW
        FROM extracted
    ) AS src
    ON tgt.DOCUMENT_ID = src.DOCUMENT_ID
    WHEN MATCHED THEN UPDATE SET
        tgt.DOC_CLASSIFICATION  = src.DOC_CLASSIFICATION,
        tgt.BUSINESS_THEMES     = src.BUSINESS_THEMES,
        tgt.SENTIMENT_OVERALL   = src.SENTIMENT_OVERALL,
        tgt.SENTIMENT_DETAIL    = src.SENTIMENT_DETAIL,
        tgt.EXECUTIVE_SUMMARY   = src.EXTRACTION_JSON:executive_summary::VARCHAR,
        tgt.RISK_LEVEL          = src.EXTRACTION_JSON:risk_level::VARCHAR,
        tgt.RISK_RATIONALE      = src.EXTRACTION_JSON:risk_rationale::VARCHAR,
        tgt.CHURN_SIGNAL        = src.EXTRACTION_JSON:churn_signal::BOOLEAN,
        tgt.EXPANSION_SIGNAL    = src.EXTRACTION_JSON:expansion_signal::BOOLEAN,
        tgt.COMPLIANCE_SIGNAL   = src.EXTRACTION_JSON:compliance_signal::BOOLEAN,
        tgt.ESCALATION_REQUIRED = src.EXTRACTION_JSON:escalation_required::BOOLEAN,
        tgt.ARR_AT_RISK         = src.EXTRACTION_JSON:arr_at_risk::NUMBER(12,2),
        tgt.KEY_ENTITIES        = src.EXTRACTION_JSON:key_entities,
        tgt.KEY_ACTIONS         = src.EXTRACTION_JSON:key_actions,
        tgt.BLOCKERS            = src.EXTRACTION_JSON:blockers,
        tgt.EXTRACTION_RAW      = src.EXTRACTION_RAW,
        tgt.MODEL_USED          = :MODEL_NAME,
        tgt.ENRICHED_AT         = CURRENT_TIMESTAMP()
    WHEN NOT MATCHED THEN INSERT (
        DOCUMENT_ID, FILE_NAME, DOC_TYPE, CUSTOMER_ID, CUSTOMER_NAME,
        DOC_CLASSIFICATION, BUSINESS_THEMES, SENTIMENT_OVERALL, SENTIMENT_DETAIL,
        EXECUTIVE_SUMMARY, RISK_LEVEL, RISK_RATIONALE,
        CHURN_SIGNAL, EXPANSION_SIGNAL, COMPLIANCE_SIGNAL, ESCALATION_REQUIRED,
        ARR_AT_RISK, KEY_ENTITIES, KEY_ACTIONS, BLOCKERS,
        EXTRACTION_RAW, MODEL_USED, ENRICHED_AT
    ) VALUES (
        src.DOCUMENT_ID, src.FILE_NAME, src.DOC_TYPE, src.CUSTOMER_ID, src.CUSTOMER_NAME,
        src.DOC_CLASSIFICATION, src.BUSINESS_THEMES, src.SENTIMENT_OVERALL, src.SENTIMENT_DETAIL,
        src.EXTRACTION_JSON:executive_summary::VARCHAR,
        src.EXTRACTION_JSON:risk_level::VARCHAR,
        src.EXTRACTION_JSON:risk_rationale::VARCHAR,
        src.EXTRACTION_JSON:churn_signal::BOOLEAN,
        src.EXTRACTION_JSON:expansion_signal::BOOLEAN,
        src.EXTRACTION_JSON:compliance_signal::BOOLEAN,
        src.EXTRACTION_JSON:escalation_required::BOOLEAN,
        src.EXTRACTION_JSON:arr_at_risk::NUMBER(12,2),
        src.EXTRACTION_JSON:key_entities,
        src.EXTRACTION_JSON:key_actions,
        src.EXTRACTION_JSON:blockers,
        src.EXTRACTION_RAW, :MODEL_NAME, CURRENT_TIMESTAMP()
    );

    enriched_count := SQLROWCOUNT;

    RETURN 'Enrichment complete. Documents enriched: ' || enriched_count
           || '. Model: ' || MODEL_NAME
           || '. Total enriched corpus: '
           || (SELECT COUNT(*) FROM ENRICHED.DOCUMENT_INTELLIGENCE);
END;
$$;


-- ============================================================================
-- 3. TASK_ENRICH_DOCUMENTS   [CORTEX EXECUTION POINT]
--
-- Keeps enrichment current as new documents land on the stage. Created
-- SUSPENDED; resume it after validating a manual run.
-- ============================================================================
CREATE OR REPLACE TASK ENRICHED.TASK_ENRICH_DOCUMENTS
    WAREHOUSE = DOCFUSION_WH
    SCHEDULE  = 'USING CRON 0 */4 * * * UTC'
    COMMENT   = '[CORTEX] Every 4 hours: ingest new documents then AI-enrich them'
AS
BEGIN
    CALL RAW.SP_INGEST_DOCUMENTS();
    CALL ENRICHED.SP_ENRICH_DOCUMENTS();
END;

-- Tasks are created suspended. Enable only on a Cortex-enabled account:
-- ALTER TASK ENRICHED.TASK_ENRICH_DOCUMENTS RESUME;


/*
=============================================================================
MANUAL EXECUTION (Cortex-enabled account only)
=============================================================================

-- One-time grant so the executing role can call Cortex AI functions:
--   GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE ACCOUNTADMIN;

-- Enrich all pending documents with the default model:
CALL ENRICHED.SP_ENRICH_DOCUMENTS();

-- Re-enrich the entire corpus after changing prompts or schema:
CALL ENRICHED.SP_ENRICH_DOCUMENTS('claude-sonnet-4-5', TRUE);

-- Use a different model:
CALL ENRICHED.SP_ENRICH_DOCUMENTS('llama3.1-70b', FALSE);

-- Inspect results:
SELECT CUSTOMER_NAME, DOC_TYPE, RISK_LEVEL, SENTIMENT_OVERALL,
       CHURN_SIGNAL, ARR_AT_RISK, EXECUTIVE_SUMMARY
FROM ENRICHED.DOCUMENT_INTELLIGENCE
ORDER BY DECODE(RISK_LEVEL,'CRITICAL',1,'HIGH',2,'MEDIUM',3,'LOW',4);

=============================================================================
BINARY DOCUMENT SUPPORT (PDF / DOCX / PPTX)
=============================================================================
The sample corpus is Markdown. For binary documents, parse them with
AI_PARSE_DOCUMENT before enrichment - the rest of the pipeline is unchanged
because it only depends on RAW.DOCUMENTS_RAW.RAW_TEXT.

CREATE OR REPLACE PROCEDURE RAW.SP_INGEST_BINARY_DOCUMENTS()
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
BEGIN
    ALTER STAGE RAW.DOCUMENTS REFRESH;

    MERGE INTO RAW.DOCUMENTS_RAW AS tgt
    USING (
        SELECT
            SHA2(RELATIVE_PATH, 256)                     AS DOCUMENT_ID,
            RELATIVE_PATH                               AS FILE_PATH,
            REGEXP_SUBSTR(RELATIVE_PATH, '[^/]+$')      AS FILE_NAME,
            UPPER(SPLIT_PART(RELATIVE_PATH, '/', 1))    AS DOC_TYPE,
            AI_PARSE_DOCUMENT(
                TO_FILE(FILE_URL),
                {'mode': 'LAYOUT', 'page_split': FALSE}
            ):content::VARCHAR                          AS RAW_TEXT
        FROM DIRECTORY(@RAW.DOCUMENTS)
        WHERE LOWER(RELATIVE_PATH) RLIKE '.*\\.(pdf|docx|pptx)$'
    ) AS src
    ON tgt.DOCUMENT_ID = src.DOCUMENT_ID
    WHEN NOT MATCHED THEN INSERT
        (DOCUMENT_ID, FILE_PATH, FILE_NAME, DOC_TYPE, RAW_TEXT, CHAR_COUNT, INGESTED_AT)
        VALUES (src.DOCUMENT_ID, src.FILE_PATH, src.FILE_NAME, src.DOC_TYPE,
                src.RAW_TEXT, LENGTH(src.RAW_TEXT), CURRENT_TIMESTAMP());

    RETURN 'Binary document ingestion complete.';
END;
$$;
=============================================================================
*/
