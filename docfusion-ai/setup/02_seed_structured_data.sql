-- DocFusion AI: Seed data for structured tables with correlated business scenarios
-- Co-authored with CoCo

/*
=============================================================================
DocFusion AI - Enterprise Unstructured Data Intelligence Platform
Module 2B: Seed Structured Data
=============================================================================
15 fictional customers designed with intentional risk profiles:
  - 3 CRITICAL risk (churn signals, SLA breaches, low adoption)
  - 4 HIGH risk (mixed signals, upcoming renewals)
  - 4 MEDIUM risk (some concerns but manageable)
  - 4 LOW risk (healthy, growing, advocates)

The data correlates with unstructured documents generated in Module 3.
=============================================================================
*/

USE DATABASE DOCFUSION_AI;
USE SCHEMA RAW;

-- ============================================================================
-- PRODUCTS
-- ============================================================================
INSERT INTO PRODUCTS VALUES
('PROD-001', 'DataFlow Platform',     'Data Integration', 4500.00,  'Enterprise data integration and ETL platform', 'SILVER'),
('PROD-002', 'InsightIQ Analytics',   'Analytics',        6200.00,  'AI-powered business analytics and dashboards', 'SILVER'),
('PROD-003', 'SecureVault Pro',       'Security',         3800.00,  'Enterprise data security and compliance suite', 'GOLD'),
('PROD-004', 'CloudSync Enterprise',  'Infrastructure',   8500.00,  'Multi-cloud data synchronization and governance', 'PLATINUM'),
('PROD-005', 'AutoML Studio',         'AI/ML',            7200.00,  'No-code machine learning model builder', 'GOLD'),
('PROD-006', 'StreamPipe Real-Time',  'Streaming',        5500.00,  'Real-time event streaming and processing', 'GOLD');

-- ============================================================================
-- CUSTOMERS (15 customers with varied profiles)
-- ============================================================================
INSERT INTO CUSTOMERS VALUES
-- CRITICAL RISK CUSTOMERS
('CUST-001', 'Meridian Healthcare Systems', 'Healthcare', 'ENTERPRISE', 'PLATINUM', 1850000.00, 'Sarah Chen', 'sarah.chen@example.com', 'North America', 'United States', '2021-03-15', 32, -15, 'Dr. Robert Hayes', 'Lisa Patel', CURRENT_TIMESTAMP()),
('CUST-002', 'TerraForge Manufacturing',   'Manufacturing', 'ENTERPRISE', 'GOLD', 920000.00, 'Michael Torres', 'michael.torres@example.com', 'North America', 'United States', '2020-08-22', 28, -25, 'Hans Mueller', 'James Wright', CURRENT_TIMESTAMP()),
('CUST-003', 'Nexus Financial Group',      'Financial Services', 'ENTERPRISE', 'PLATINUM', 2100000.00, 'Sarah Chen', 'sarah.chen@example.com', 'EMEA', 'United Kingdom', '2019-11-10', 41, 5, 'Victoria Ashworth', 'David Kim', CURRENT_TIMESTAMP()),

-- HIGH RISK CUSTOMERS
('CUST-004', 'Velocity Logistics Corp',    'Logistics', 'MID_MARKET', 'GOLD', 680000.00, 'James Rodriguez', 'james.rodriguez@example.com', 'North America', 'Canada', '2022-01-18', 45, 10, 'Pierre Dubois', 'Amanda Foster', CURRENT_TIMESTAMP()),
('CUST-005', 'Prism Retail Holdings',      'Retail', 'ENTERPRISE', 'GOLD', 1120000.00, 'Emily Watson', 'emily.watson@example.com', 'North America', 'United States', '2021-06-30', 52, 20, 'Sandra Mitchell', 'Kevin Park', CURRENT_TIMESTAMP()),
('CUST-006', 'Atlas Energy Solutions',     'Energy', 'ENTERPRISE', 'PLATINUM', 1650000.00, 'Michael Torres', 'michael.torres@example.com', 'EMEA', 'Germany', '2020-04-12', 48, 15, 'Friedrich Weber', 'Anna Schmidt', CURRENT_TIMESTAMP()),
('CUST-007', 'Zenith Telecom',            'Telecommunications', 'ENTERPRISE', 'GOLD', 890000.00, 'Emily Watson', 'emily.watson@example.com', 'APAC', 'Australia', '2021-09-05', 50, 25, 'Marcus Lee', 'Jennifer Tran', CURRENT_TIMESTAMP()),

-- MEDIUM RISK CUSTOMERS
('CUST-008', 'Cascade BioTech',           'Life Sciences', 'MID_MARKET', 'GOLD', 520000.00, 'James Rodriguez', 'james.rodriguez@example.com', 'North America', 'United States', '2022-05-20', 62, 35, 'Dr. Nina Patel', 'Ryan Morrison', CURRENT_TIMESTAMP()),
('CUST-009', 'Ironclad Insurance',        'Insurance', 'ENTERPRISE', 'GOLD', 780000.00, 'Sarah Chen', 'sarah.chen@example.com', 'North America', 'United States', '2021-11-08', 58, 30, 'Thomas Burke', 'Michelle Lee', CURRENT_TIMESTAMP()),
('CUST-010', 'Summit Education Group',    'Education', 'MID_MARKET', 'SILVER', 340000.00, 'Emily Watson', 'emily.watson@example.com', 'North America', 'United States', '2023-02-14', 65, 40, 'Dr. Angela Ross', 'Brian Taylor', CURRENT_TIMESTAMP()),
('CUST-011', 'Horizon Media Partners',    'Media', 'MID_MARKET', 'SILVER', 420000.00, 'James Rodriguez', 'james.rodriguez@example.com', 'EMEA', 'France', '2022-09-01', 60, 35, 'Julien Moreau', 'Sophie Laurent', CURRENT_TIMESTAMP()),

-- LOW RISK CUSTOMERS (healthy, growing)
('CUST-012', 'Pinnacle Software Labs',    'Technology', 'ENTERPRISE', 'PLATINUM', 1950000.00, 'Michael Torres', 'michael.torres@example.com', 'North America', 'United States', '2020-01-20', 88, 72, 'Raj Krishnan', 'Olivia Chen', CURRENT_TIMESTAMP()),
('CUST-013', 'Evergreen Capital',         'Financial Services', 'MID_MARKET', 'GOLD', 610000.00, 'Sarah Chen', 'sarah.chen@example.com', 'North America', 'United States', '2022-07-15', 82, 65, 'Margaret Thompson', 'Daniel Park', CURRENT_TIMESTAMP()),
('CUST-014', 'NovaTech Dynamics',         'Technology', 'MID_MARKET', 'GOLD', 540000.00, 'Emily Watson', 'emily.watson@example.com', 'APAC', 'Singapore', '2023-04-10', 78, 55, 'Wei Lin', 'Priya Sharma', CURRENT_TIMESTAMP()),
('CUST-015', 'BlueStar Aerospace',        'Aerospace', 'ENTERPRISE', 'PLATINUM', 2400000.00, 'Michael Torres', 'michael.torres@example.com', 'North America', 'United States', '2019-06-01', 91, 80, 'Gen. (Ret.) Alan Ford', 'Catherine Wells', CURRENT_TIMESTAMP());

-- ============================================================================
-- CUSTOMER_PRODUCTS (subscriptions)
-- ============================================================================
INSERT INTO CUSTOMER_PRODUCTS VALUES
-- Meridian Healthcare (CRITICAL - multiple products, low adoption coming)
('SUB-001', 'CUST-001', 'PROD-001', 500, '2023-04-01', '2025-03-31', 'PENDING_RENEWAL', 45000.00, CURRENT_TIMESTAMP()),
('SUB-002', 'CUST-001', 'PROD-002', 300, '2023-04-01', '2025-03-31', 'PENDING_RENEWAL', 37200.00, CURRENT_TIMESTAMP()),
('SUB-003', 'CUST-001', 'PROD-004', 200, '2023-04-01', '2025-03-31', 'PENDING_RENEWAL', 85000.00, CURRENT_TIMESTAMP()),
-- TerraForge (CRITICAL - scaling back)
('SUB-004', 'CUST-002', 'PROD-001', 250, '2023-07-01', '2025-06-30', 'ACTIVE', 28000.00, CURRENT_TIMESTAMP()),
('SUB-005', 'CUST-002', 'PROD-003', 250, '2023-07-01', '2025-06-30', 'ACTIVE', 23750.00, CURRENT_TIMESTAMP()),
-- Nexus Financial (CRITICAL - compliance concerns)
('SUB-006', 'CUST-003', 'PROD-002', 800, '2022-12-01', '2025-11-30', 'ACTIVE', 99200.00, CURRENT_TIMESTAMP()),
('SUB-007', 'CUST-003', 'PROD-003', 800, '2022-12-01', '2025-11-30', 'ACTIVE', 76000.00, CURRENT_TIMESTAMP()),
('SUB-008', 'CUST-003', 'PROD-004', 400, '2022-12-01', '2025-11-30', 'ACTIVE', 170000.00, CURRENT_TIMESTAMP()),
-- Velocity Logistics (HIGH)
('SUB-009', 'CUST-004', 'PROD-001', 150, '2024-01-01', '2025-12-31', 'ACTIVE', 16875.00, CURRENT_TIMESTAMP()),
('SUB-010', 'CUST-004', 'PROD-006', 100, '2024-01-01', '2025-12-31', 'ACTIVE', 13750.00, CURRENT_TIMESTAMP()),
-- Prism Retail (HIGH)
('SUB-011', 'CUST-005', 'PROD-001', 400, '2023-07-01', '2025-06-30', 'PENDING_RENEWAL', 36000.00, CURRENT_TIMESTAMP()),
('SUB-012', 'CUST-005', 'PROD-002', 350, '2023-07-01', '2025-06-30', 'PENDING_RENEWAL', 43400.00, CURRENT_TIMESTAMP()),
-- Atlas Energy (HIGH)
('SUB-013', 'CUST-006', 'PROD-004', 300, '2023-05-01', '2025-04-30', 'PENDING_RENEWAL', 127500.00, CURRENT_TIMESTAMP()),
('SUB-014', 'CUST-006', 'PROD-005', 200, '2023-05-01', '2025-04-30', 'PENDING_RENEWAL', 72000.00, CURRENT_TIMESTAMP()),
-- Zenith Telecom (HIGH)
('SUB-015', 'CUST-007', 'PROD-001', 200, '2023-10-01', '2025-09-30', 'ACTIVE', 22500.00, CURRENT_TIMESTAMP()),
('SUB-016', 'CUST-007', 'PROD-006', 200, '2023-10-01', '2025-09-30', 'ACTIVE', 27500.00, CURRENT_TIMESTAMP()),
-- Cascade BioTech (MEDIUM)
('SUB-017', 'CUST-008', 'PROD-002', 100, '2024-06-01', '2026-05-31', 'ACTIVE', 12400.00, CURRENT_TIMESTAMP()),
('SUB-018', 'CUST-008', 'PROD-005', 80,  '2024-06-01', '2026-05-31', 'ACTIVE', 14400.00, CURRENT_TIMESTAMP()),
-- Ironclad Insurance (MEDIUM)
('SUB-019', 'CUST-009', 'PROD-002', 250, '2023-12-01', '2025-11-30', 'ACTIVE', 31000.00, CURRENT_TIMESTAMP()),
('SUB-020', 'CUST-009', 'PROD-003', 250, '2023-12-01', '2025-11-30', 'ACTIVE', 23750.00, CURRENT_TIMESTAMP()),
-- Summit Education (MEDIUM)
('SUB-021', 'CUST-010', 'PROD-001', 75,  '2024-03-01', '2026-02-28', 'ACTIVE', 8437.00, CURRENT_TIMESTAMP()),
('SUB-022', 'CUST-010', 'PROD-002', 50,  '2024-03-01', '2026-02-28', 'ACTIVE', 6200.00, CURRENT_TIMESTAMP()),
-- Horizon Media (MEDIUM)
('SUB-023', 'CUST-011', 'PROD-002', 120, '2024-09-01', '2026-08-31', 'ACTIVE', 14880.00, CURRENT_TIMESTAMP()),
('SUB-024', 'CUST-011', 'PROD-006', 80,  '2024-09-01', '2026-08-31', 'ACTIVE', 11000.00, CURRENT_TIMESTAMP()),
-- Pinnacle Software (LOW - advocate)
('SUB-025', 'CUST-012', 'PROD-001', 600, '2023-02-01', '2026-01-31', 'ACTIVE', 67500.00, CURRENT_TIMESTAMP()),
('SUB-026', 'CUST-012', 'PROD-002', 500, '2023-02-01', '2026-01-31', 'ACTIVE', 62000.00, CURRENT_TIMESTAMP()),
('SUB-027', 'CUST-012', 'PROD-004', 400, '2023-02-01', '2026-01-31', 'ACTIVE', 170000.00, CURRENT_TIMESTAMP()),
('SUB-028', 'CUST-012', 'PROD-005', 300, '2023-02-01', '2026-01-31', 'ACTIVE', 108000.00, CURRENT_TIMESTAMP()),
-- Evergreen Capital (LOW)
('SUB-029', 'CUST-013', 'PROD-002', 150, '2024-08-01', '2026-07-31', 'ACTIVE', 18600.00, CURRENT_TIMESTAMP()),
('SUB-030', 'CUST-013', 'PROD-003', 150, '2024-08-01', '2026-07-31', 'ACTIVE', 14250.00, CURRENT_TIMESTAMP()),
-- NovaTech Dynamics (LOW)
('SUB-031', 'CUST-014', 'PROD-001', 100, '2024-05-01', '2026-04-30', 'ACTIVE', 11250.00, CURRENT_TIMESTAMP()),
('SUB-032', 'CUST-014', 'PROD-005', 100, '2024-05-01', '2026-04-30', 'ACTIVE', 18000.00, CURRENT_TIMESTAMP()),
-- BlueStar Aerospace (LOW - largest customer, advocate)
('SUB-033', 'CUST-015', 'PROD-001', 800, '2022-06-01', '2025-05-31', 'ACTIVE', 90000.00, CURRENT_TIMESTAMP()),
('SUB-034', 'CUST-015', 'PROD-003', 800, '2022-06-01', '2025-05-31', 'ACTIVE', 76000.00, CURRENT_TIMESTAMP()),
('SUB-035', 'CUST-015', 'PROD-004', 600, '2022-06-01', '2025-05-31', 'ACTIVE', 255000.00, CURRENT_TIMESTAMP()),
('SUB-036', 'CUST-015', 'PROD-005', 400, '2022-06-01', '2025-05-31', 'ACTIVE', 144000.00, CURRENT_TIMESTAMP());

-- ============================================================================
-- SUPPORT_CASES
-- ============================================================================
INSERT INTO SUPPORT_CASES VALUES
-- Meridian Healthcare: Heavy P1/P2 load, slow resolution, escalations
('CASE-001', 'CUST-001', 'Complete platform outage during patient data sync', 'DataFlow Platform experienced complete outage lasting 4 hours during critical patient records synchronization. Hospital operations impacted.', 'P1', 'RESOLVED', 'OUTAGE', '2025-01-08 03:22:00', '2025-01-08 07:45:00', 4.38, 'Alex Rivera', TRUE, 2),
('CASE-002', 'CUST-001', 'Data corruption in analytics pipeline', 'InsightIQ produced corrupted dashboard data for 3 departments. Root cause: race condition in data ingestion.', 'P1', 'RESOLVED', 'BUG', '2025-01-22 14:10:00', '2025-01-23 09:30:00', 19.33, 'Alex Rivera', TRUE, 1),
('CASE-003', 'CUST-001', 'CloudSync replication lag exceeding 6 hours', 'Multi-region sync falling behind SLA. Compliance risk for HIPAA data residency requirements.', 'P2', 'IN_PROGRESS', 'PERFORMANCE', '2025-02-15 10:00:00', NULL, NULL, 'Priya Sharma', TRUE, NULL),
('CASE-004', 'CUST-001', 'API rate limiting blocking HL7 integration', 'Rate limits prevent full HL7 message throughput during peak admission hours.', 'P2', 'RESOLVED', 'PERFORMANCE', '2025-02-28 08:15:00', '2025-03-02 16:00:00', 55.75, 'Alex Rivera', FALSE, 3),
('CASE-005', 'CUST-001', 'Request for HIPAA audit log enhancement', 'Need granular audit logs for PHI access per new compliance requirement.', 'P3', 'OPEN', 'FEATURE_REQUEST', '2025-03-10 11:00:00', NULL, NULL, 'Nina Patel', FALSE, NULL),

-- TerraForge Manufacturing: Repeated issues, executive frustration
('CASE-006', 'CUST-002', 'Production line data feed failure', 'DataFlow pipeline stopped processing IoT sensor data from 3 manufacturing lines for 8 hours. Production delays.', 'P1', 'RESOLVED', 'OUTAGE', '2024-11-15 02:30:00', '2024-11-15 10:45:00', 8.25, 'Carlos Mendez', TRUE, 1),
('CASE-007', 'CUST-002', 'Data loss during scheduled maintenance', 'Approximately 2 hours of sensor telemetry data lost during platform maintenance window.', 'P1', 'RESOLVED', 'BUG', '2024-12-03 22:00:00', '2024-12-04 14:30:00', 16.50, 'Carlos Mendez', TRUE, 2),
('CASE-008', 'CUST-002', 'SecureVault causing 40% performance degradation', 'Encryption overhead causing unacceptable latency in real-time quality control checks.', 'P2', 'RESOLVED', 'PERFORMANCE', '2025-01-20 09:00:00', '2025-02-01 17:00:00', 296.00, 'Priya Sharma', TRUE, 2),
('CASE-009', 'CUST-002', 'Recurring ETL failures on third-shift data', 'DataFlow pipelines consistently fail between 11 PM and 5 AM. Third shift data requires manual re-processing.', 'P2', 'OPEN', 'BUG', '2025-03-05 06:00:00', NULL, NULL, 'Carlos Mendez', FALSE, NULL),
('CASE-010', 'CUST-002', 'Request to reduce contract scope', 'Customer requesting to drop SecureVault and reduce DataFlow licenses by 50%.', 'P3', 'ESCALATED', 'QUESTION', '2025-03-18 14:30:00', NULL, NULL, 'Michael Torres', TRUE, NULL),

-- Nexus Financial: Compliance-driven urgency
('CASE-011', 'CUST-003', 'Regulatory audit data export timeout', 'FCA audit export for 18-month transaction history timing out. Regulatory deadline in 5 business days.', 'P1', 'RESOLVED', 'PERFORMANCE', '2025-02-10 07:00:00', '2025-02-11 22:00:00', 39.00, 'Alex Rivera', TRUE, 3),
('CASE-012', 'CUST-003', 'Cross-border data sync violating GDPR residency', 'CloudSync detected replicating EU PII data to US-East region temporarily.', 'P1', 'RESOLVED', 'BUG', '2025-01-28 16:45:00', '2025-01-29 11:00:00', 18.25, 'Priya Sharma', TRUE, 2),
('CASE-013', 'CUST-003', 'Encryption key rotation failure', 'SecureVault scheduled key rotation failed silently. Keys not rotated for 45 days beyond policy.', 'P2', 'RESOLVED', 'BUG', '2025-02-20 09:30:00', '2025-02-25 14:00:00', 124.50, 'Carlos Mendez', FALSE, 3),
('CASE-014', 'CUST-003', 'Dashboard latency unacceptable for trading floor', 'InsightIQ dashboards loading in 12-15 seconds vs. 2-second SLA for trading operations.', 'P2', 'IN_PROGRESS', 'PERFORMANCE', '2025-03-08 08:00:00', NULL, NULL, 'Alex Rivera', FALSE, NULL),

-- Velocity Logistics (HIGH risk)
('CASE-015', 'CUST-004', 'Real-time tracking data gaps during peak shipping', 'StreamPipe dropping events during Black Friday peak. ~5% shipment tracking data lost.', 'P1', 'RESOLVED', 'PERFORMANCE', '2024-11-29 04:00:00', '2024-11-29 18:30:00', 14.50, 'Nina Patel', TRUE, 2),
('CASE-016', 'CUST-004', 'DataFlow connector incompatible with new WMS version', 'Warehouse Management System upgraded; DataFlow connector producing schema mismatch errors.', 'P2', 'RESOLVED', 'BUG', '2025-02-01 11:00:00', '2025-02-10 16:00:00', 221.00, 'Carlos Mendez', FALSE, 3),
('CASE-017', 'CUST-004', 'Request for dedicated streaming capacity', 'Current shared infrastructure insufficient for holiday season scaling needs.', 'P3', 'OPEN', 'FEATURE_REQUEST', '2025-03-15 10:00:00', NULL, NULL, 'Nina Patel', FALSE, NULL),

-- Prism Retail (HIGH risk)
('CASE-018', 'CUST-005', 'Analytics dashboard incorrect inventory calculations', 'InsightIQ showing 15% variance vs. actual warehouse inventory counts across 12 locations.', 'P2', 'RESOLVED', 'BUG', '2025-01-10 09:00:00', '2025-01-25 14:00:00', 365.00, 'Alex Rivera', TRUE, 2),
('CASE-019', 'CUST-005', 'ETL job timeout during holiday data surge', 'DataFlow nightly batch exceeding 8-hour window. Morning reports delayed by 3 hours.', 'P2', 'RESOLVED', 'PERFORMANCE', '2024-12-26 06:00:00', '2025-01-05 10:00:00', 244.00, 'Carlos Mendez', FALSE, 3),
('CASE-020', 'CUST-005', 'Competitive evaluation - requesting benchmark data', 'Customer asked for TCO comparison documentation vs. competitor platform.', 'P3', 'ESCALATED', 'QUESTION', '2025-03-01 14:00:00', NULL, NULL, 'Emily Watson', TRUE, NULL),

-- Atlas Energy (HIGH risk)
('CASE-021', 'CUST-006', 'ML model training failures on large datasets', 'AutoML Studio crashing when processing datasets over 500GB. Energy forecasting models cannot be trained.', 'P2', 'IN_PROGRESS', 'BUG', '2025-02-18 10:30:00', NULL, NULL, 'Nina Patel', FALSE, NULL),
('CASE-022', 'CUST-006', 'CloudSync latency between EU and Middle East regions', 'Data replication lag of 45 minutes between Frankfurt and Dubai. Regulatory reporting impacted.', 'P2', 'RESOLVED', 'PERFORMANCE', '2025-01-15 07:00:00', '2025-01-28 16:00:00', 321.00, 'Priya Sharma', FALSE, 3),

-- Zenith Telecom (HIGH risk)
('CASE-023', 'CUST-007', 'StreamPipe event ordering not guaranteed', 'Network event processing producing out-of-order alerts. Causing false positive outage notifications to customers.', 'P2', 'RESOLVED', 'BUG', '2025-01-05 03:00:00', '2025-01-20 09:00:00', 366.00, 'Nina Patel', FALSE, 2),
('CASE-024', 'CUST-007', 'DataFlow connector failing for 5G telemetry format', 'New 5G network telemetry format not supported by current DataFlow connector version.', 'P2', 'OPEN', 'FEATURE_REQUEST', '2025-02-25 11:00:00', NULL, NULL, 'Carlos Mendez', FALSE, NULL),

-- Cascade BioTech (MEDIUM)
('CASE-025', 'CUST-008', 'AutoML model accuracy degradation over time', 'Clinical trial prediction models showing 12% accuracy drop after 3 months without retraining.', 'P3', 'RESOLVED', 'QUESTION', '2025-02-05 14:00:00', '2025-02-12 10:00:00', 164.00, 'Nina Patel', FALSE, 4),

-- Ironclad Insurance (MEDIUM)
('CASE-026', 'CUST-009', 'Claims dashboard showing stale data', 'InsightIQ claims processing dashboard showing data 24 hours behind instead of real-time.', 'P2', 'RESOLVED', 'BUG', '2025-02-12 08:00:00', '2025-02-18 17:00:00', 153.00, 'Alex Rivera', FALSE, 3),
('CASE-027', 'CUST-009', 'Compliance report generation exceeding time limit', 'Monthly state regulatory reports timing out for 3 of 12 jurisdictions.', 'P3', 'RESOLVED', 'PERFORMANCE', '2025-01-30 09:00:00', '2025-02-06 11:00:00', 170.00, 'Carlos Mendez', FALSE, 4),

-- Pinnacle Software (LOW - minimal issues)
('CASE-028', 'CUST-012', 'Feature request: custom ML model import', 'Would like to import PyTorch models trained externally into AutoML Studio.', 'P4', 'OPEN', 'FEATURE_REQUEST', '2025-03-01 15:00:00', NULL, NULL, 'Nina Patel', FALSE, NULL),

-- BlueStar Aerospace (LOW - rare issues, fast resolution)
('CASE-029', 'CUST-015', 'Scheduled maintenance notification preference', 'Request for 72-hour advance notice instead of 48 for maintenance windows.', 'P4', 'RESOLVED', 'QUESTION', '2025-02-20 10:00:00', '2025-02-21 09:00:00', 23.00, 'Priya Sharma', FALSE, 5),
('CASE-030', 'CUST-015', 'Minor UI formatting in CloudSync dashboard', 'Timezone display incorrect for ITAR-controlled data regions.', 'P3', 'RESOLVED', 'BUG', '2025-01-18 14:00:00', '2025-01-20 11:00:00', 45.00, 'Alex Rivera', FALSE, 5);

-- ============================================================================
-- RENEWALS
-- ============================================================================
INSERT INTO RENEWALS VALUES
-- CRITICAL
('REN-001', 'CUST-001', '2023-04-01', '2025-03-31', '2025-03-31', 1850000.00, 1650000.00, 'AT_RISK', 'CRITICAL', FALSE, 'Customer expressing dissatisfaction with reliability. Executive sponsor disengaged. Competitor demo scheduled.', CURRENT_TIMESTAMP()),
('REN-002', 'CUST-002', '2023-07-01', '2025-06-30', '2025-06-30', 920000.00, 680000.00, 'IN_NEGOTIATION', 'CRITICAL', FALSE, 'Customer requesting 26% reduction. Threatening to move manufacturing analytics in-house.', CURRENT_TIMESTAMP()),
('REN-003', 'CUST-003', '2022-12-01', '2025-11-30', '2025-11-30', 2100000.00, 2100000.00, 'AT_RISK', 'HIGH', FALSE, 'Compliance concerns could trigger early termination clause. FCA audit scrutiny.', CURRENT_TIMESTAMP()),
-- HIGH
('REN-004', 'CUST-004', '2024-01-01', '2025-12-31', '2025-12-31', 680000.00, 720000.00, 'UPCOMING', 'HIGH', FALSE, 'Peak season reliability concerns. Customer evaluating dedicated infrastructure from competitor.', CURRENT_TIMESTAMP()),
('REN-005', 'CUST-005', '2023-07-01', '2025-06-30', '2025-06-30', 1120000.00, 1050000.00, 'IN_NEGOTIATION', 'HIGH', FALSE, 'CFO requesting competitive TCO analysis. Budget pressure from board.', CURRENT_TIMESTAMP()),
('REN-006', 'CUST-006', '2023-05-01', '2025-04-30', '2025-04-30', 1650000.00, 1800000.00, 'IN_NEGOTIATION', 'MEDIUM', FALSE, 'Interested in expansion but ML training failures blocking new use cases.', CURRENT_TIMESTAMP()),
('REN-007', 'CUST-007', '2023-10-01', '2025-09-30', '2025-09-30', 890000.00, 890000.00, 'UPCOMING', 'HIGH', FALSE, '5G expansion plans on hold pending feature gap resolution. May delay renewal.', CURRENT_TIMESTAMP()),
-- MEDIUM
('REN-008', 'CUST-008', '2024-06-01', '2026-05-31', '2026-05-31', 520000.00, 580000.00, 'UPCOMING', 'LOW', TRUE, 'Positive trajectory. Discussing expansion for Phase III trial data.', CURRENT_TIMESTAMP()),
('REN-009', 'CUST-009', '2023-12-01', '2025-11-30', '2025-11-30', 780000.00, 780000.00, 'UPCOMING', 'MEDIUM', FALSE, 'Regulatory reporting concerns need resolution before renewal discussions.', CURRENT_TIMESTAMP()),
('REN-010', 'CUST-010', '2024-03-01', '2026-02-28', '2026-02-28', 340000.00, 380000.00, 'UPCOMING', 'LOW', FALSE, 'Budget dependent on next fiscal year allocation. Positive signals from provost.', CURRENT_TIMESTAMP()),
('REN-011', 'CUST-011', '2024-09-01', '2026-08-31', '2026-08-31', 420000.00, 460000.00, 'UPCOMING', 'LOW', FALSE, 'New streaming content strategy driving need for more real-time analytics.', CURRENT_TIMESTAMP()),
-- LOW RISK
('REN-012', 'CUST-012', '2023-02-01', '2026-01-31', '2026-01-31', 1950000.00, 2300000.00, 'UPCOMING', 'LOW', TRUE, 'Champion customer. Planning expansion into AutoML Studio. Executive sponsor highly engaged.', CURRENT_TIMESTAMP()),
('REN-013', 'CUST-013', '2024-08-01', '2026-07-31', '2026-07-31', 610000.00, 680000.00, 'UPCOMING', 'LOW', TRUE, 'Strong adoption metrics. CTO presented at our user conference.', CURRENT_TIMESTAMP()),
('REN-014', 'CUST-014', '2024-05-01', '2026-04-30', '2026-04-30', 540000.00, 620000.00, 'UPCOMING', 'LOW', FALSE, 'Rapid adoption. Exploring additional products for APAC expansion.', CURRENT_TIMESTAMP()),
('REN-015', 'CUST-015', '2022-06-01', '2025-05-31', '2025-05-31', 2400000.00, 2650000.00, 'RENEWED', 'LOW', TRUE, 'Renewed early with 3-year commitment. Adding 200 additional licenses.', CURRENT_TIMESTAMP());

-- ============================================================================
-- SLA_METRICS (last 6 months: Oct 2024 - Mar 2025)
-- ============================================================================
INSERT INTO SLA_METRICS VALUES
-- Meridian Healthcare: Consistent SLA breaches
('SLA-001', 'CUST-001', '2024-10-01', 99.810, 99.950, TRUE,  18, 15, 45, 60, 8, 2, 5500.00),
('SLA-002', 'CUST-001', '2024-11-01', 99.920, 99.950, TRUE,  12, 15, 38, 60, 5, 1, 2200.00),
('SLA-003', 'CUST-001', '2024-12-01', 99.870, 99.950, TRUE,  22, 15, 55, 60, 9, 3, 8100.00),
('SLA-004', 'CUST-001', '2025-01-01', 99.650, 99.950, TRUE,  35, 15, 72, 60, 12, 4, 15000.00),
('SLA-005', 'CUST-001', '2025-02-01', 99.780, 99.950, TRUE,  20, 15, 48, 60, 7, 2, 6800.00),
('SLA-006', 'CUST-001', '2025-03-01', 99.890, 99.950, TRUE,  14, 15, 42, 60, 6, 1, 3200.00),
-- TerraForge: Degrading over time
('SLA-007', 'CUST-002', '2024-10-01', 99.950, 99.900, FALSE, 10, 15, 30, 60, 3, 0, 0.00),
('SLA-008', 'CUST-002', '2024-11-01', 99.820, 99.900, TRUE,  25, 15, 50, 60, 7, 2, 4500.00),
('SLA-009', 'CUST-002', '2024-12-01', 99.750, 99.900, TRUE,  30, 15, 65, 60, 9, 3, 7200.00),
('SLA-010', 'CUST-002', '2025-01-01', 99.680, 99.900, TRUE,  28, 15, 70, 60, 11, 3, 9800.00),
('SLA-011', 'CUST-002', '2025-02-01', 99.710, 99.900, TRUE,  32, 15, 58, 60, 8, 2, 6500.00),
('SLA-012', 'CUST-002', '2025-03-01', 99.600, 99.900, TRUE,  40, 15, 75, 60, 10, 4, 12000.00),
-- Nexus Financial: Occasional but severe breaches
('SLA-013', 'CUST-003', '2024-10-01', 99.990, 99.990, FALSE, 5,  10, 20, 30, 2, 0, 0.00),
('SLA-014', 'CUST-003', '2024-11-01', 99.980, 99.990, TRUE,  8,  10, 25, 30, 3, 0, 1500.00),
('SLA-015', 'CUST-003', '2024-12-01', 99.995, 99.990, FALSE, 4,  10, 18, 30, 1, 0, 0.00),
('SLA-016', 'CUST-003', '2025-01-01', 99.920, 99.990, TRUE,  15, 10, 40, 30, 5, 2, 12000.00),
('SLA-017', 'CUST-003', '2025-02-01', 99.960, 99.990, TRUE,  9,  10, 28, 30, 4, 1, 4500.00),
('SLA-018', 'CUST-003', '2025-03-01', 99.970, 99.990, TRUE,  7,  10, 22, 30, 3, 1, 3000.00),
-- Pinnacle Software: Clean record
('SLA-019', 'CUST-012', '2024-10-01', 99.995, 99.950, FALSE, 3,  15, 12, 60, 1, 0, 0.00),
('SLA-020', 'CUST-012', '2024-11-01', 99.998, 99.950, FALSE, 2,  15, 10, 60, 0, 0, 0.00),
('SLA-021', 'CUST-012', '2024-12-01', 99.990, 99.950, FALSE, 5,  15, 15, 60, 1, 0, 0.00),
('SLA-022', 'CUST-012', '2025-01-01', 99.997, 99.950, FALSE, 3,  15, 8,  60, 0, 0, 0.00),
('SLA-023', 'CUST-012', '2025-02-01', 99.999, 99.950, FALSE, 2,  15, 10, 60, 0, 0, 0.00),
('SLA-024', 'CUST-012', '2025-03-01', 99.995, 99.950, FALSE, 4,  15, 12, 60, 1, 0, 0.00),
-- BlueStar Aerospace: Excellent
('SLA-025', 'CUST-015', '2024-10-01', 99.998, 99.990, FALSE, 2,  10, 8,  30, 0, 0, 0.00),
('SLA-026', 'CUST-015', '2024-11-01', 99.999, 99.990, FALSE, 3,  10, 10, 30, 0, 0, 0.00),
('SLA-027', 'CUST-015', '2024-12-01', 99.995, 99.990, FALSE, 4,  10, 12, 30, 1, 0, 0.00),
('SLA-028', 'CUST-015', '2025-01-01', 99.999, 99.990, FALSE, 2,  10, 9,  30, 0, 0, 0.00),
('SLA-029', 'CUST-015', '2025-02-01', 99.998, 99.990, FALSE, 3,  10, 11, 30, 0, 0, 0.00),
('SLA-030', 'CUST-015', '2025-03-01', 99.997, 99.990, FALSE, 3,  10, 10, 30, 1, 0, 0.00),
-- Velocity Logistics: Spiky issues around peak
('SLA-031', 'CUST-004', '2024-10-01', 99.950, 99.950, FALSE, 8,  15, 25, 60, 2, 0, 0.00),
('SLA-032', 'CUST-004', '2024-11-01', 99.720, 99.950, TRUE,  22, 15, 55, 60, 8, 3, 8500.00),
('SLA-033', 'CUST-004', '2024-12-01', 99.880, 99.950, TRUE,  15, 15, 40, 60, 5, 1, 3200.00),
('SLA-034', 'CUST-004', '2025-01-01', 99.960, 99.950, FALSE, 7,  15, 22, 60, 2, 0, 0.00),
('SLA-035', 'CUST-004', '2025-02-01', 99.940, 99.950, TRUE,  10, 15, 30, 60, 3, 0, 1200.00),
('SLA-036', 'CUST-004', '2025-03-01', 99.955, 99.950, FALSE, 9,  15, 28, 60, 2, 0, 0.00);

-- ============================================================================
-- PRODUCT_USAGE (last 6 months for key customers)
-- ============================================================================
INSERT INTO PRODUCT_USAGE VALUES
-- Meridian Healthcare: Declining adoption
('USG-001', 'CUST-001', 'PROD-001', '2024-10-01', 420, 500, 2800000, 1200.50, 850.00, 84.00, NULL),
('USG-002', 'CUST-001', 'PROD-001', '2024-11-01', 390, 500, 2500000, 1180.00, 820.00, 78.00, NULL),
('USG-003', 'CUST-001', 'PROD-001', '2024-12-01', 355, 500, 2200000, 1150.00, 790.00, 71.00, NULL),
('USG-004', 'CUST-001', 'PROD-001', '2025-01-01', 310, 500, 1900000, 1100.00, 750.00, 62.00, NULL),
('USG-005', 'CUST-001', 'PROD-001', '2025-02-01', 280, 500, 1700000, 1050.00, 710.00, 56.00, NULL),
('USG-006', 'CUST-001', 'PROD-001', '2025-03-01', 245, 500, 1500000, 1000.00, 680.00, 49.00, NULL),
-- TerraForge: Sharp decline
('USG-007', 'CUST-002', 'PROD-001', '2024-10-01', 220, 250, 1500000, 800.00, 600.00, 88.00, NULL),
('USG-008', 'CUST-002', 'PROD-001', '2024-11-01', 200, 250, 1350000, 780.00, 580.00, 80.00, NULL),
('USG-009', 'CUST-002', 'PROD-001', '2024-12-01', 175, 250, 1100000, 750.00, 550.00, 70.00, NULL),
('USG-010', 'CUST-002', 'PROD-001', '2025-01-01', 150, 250, 900000,  720.00, 520.00, 60.00, NULL),
('USG-011', 'CUST-002', 'PROD-001', '2025-02-01', 130, 250, 750000,  690.00, 480.00, 52.00, NULL),
('USG-012', 'CUST-002', 'PROD-001', '2025-03-01', 110, 250, 600000,  650.00, 440.00, 44.00, NULL),
-- Pinnacle Software: Growing strongly
('USG-013', 'CUST-012', 'PROD-001', '2024-10-01', 520, 600, 4500000, 2200.00, 1800.00, 86.67, NULL),
('USG-014', 'CUST-012', 'PROD-001', '2024-11-01', 540, 600, 4800000, 2350.00, 1900.00, 90.00, NULL),
('USG-015', 'CUST-012', 'PROD-001', '2024-12-01', 555, 600, 5100000, 2500.00, 2000.00, 92.50, NULL),
('USG-016', 'CUST-012', 'PROD-001', '2025-01-01', 570, 600, 5400000, 2650.00, 2100.00, 95.00, NULL),
('USG-017', 'CUST-012', 'PROD-001', '2025-02-01', 580, 600, 5700000, 2800.00, 2200.00, 96.67, NULL),
('USG-018', 'CUST-012', 'PROD-001', '2025-03-01', 590, 600, 6000000, 2950.00, 2300.00, 98.33, NULL),
-- BlueStar Aerospace: Stable high usage
('USG-019', 'CUST-015', 'PROD-001', '2024-10-01', 780, 800, 8200000, 4500.00, 3800.00, 97.50, NULL),
('USG-020', 'CUST-015', 'PROD-001', '2024-11-01', 785, 800, 8400000, 4600.00, 3900.00, 98.13, NULL),
('USG-021', 'CUST-015', 'PROD-001', '2024-12-01', 790, 800, 8500000, 4700.00, 4000.00, 98.75, NULL),
('USG-022', 'CUST-015', 'PROD-001', '2025-01-01', 792, 800, 8600000, 4800.00, 4100.00, 99.00, NULL),
('USG-023', 'CUST-015', 'PROD-001', '2025-02-01', 795, 800, 8700000, 4900.00, 4200.00, 99.38, NULL),
('USG-024', 'CUST-015', 'PROD-001', '2025-03-01', 798, 800, 8800000, 5000.00, 4300.00, 99.75, NULL),
-- Prism Retail: Stagnant
('USG-025', 'CUST-005', 'PROD-001', '2024-10-01', 310, 400, 2000000, 900.00, 700.00, 77.50, NULL),
('USG-026', 'CUST-005', 'PROD-001', '2024-11-01', 305, 400, 1950000, 890.00, 690.00, 76.25, NULL),
('USG-027', 'CUST-005', 'PROD-001', '2024-12-01', 300, 400, 1900000, 880.00, 680.00, 75.00, NULL),
('USG-028', 'CUST-005', 'PROD-001', '2025-01-01', 295, 400, 1850000, 870.00, 670.00, 73.75, NULL),
('USG-029', 'CUST-005', 'PROD-001', '2025-02-01', 290, 400, 1800000, 860.00, 660.00, 72.50, NULL),
('USG-030', 'CUST-005', 'PROD-001', '2025-03-01', 285, 400, 1750000, 850.00, 650.00, 71.25, NULL);

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================
SELECT 'CUSTOMERS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT FROM CUSTOMERS
UNION ALL SELECT 'PRODUCTS', COUNT(*) FROM PRODUCTS
UNION ALL SELECT 'CUSTOMER_PRODUCTS', COUNT(*) FROM CUSTOMER_PRODUCTS
UNION ALL SELECT 'SUPPORT_CASES', COUNT(*) FROM SUPPORT_CASES
UNION ALL SELECT 'RENEWALS', COUNT(*) FROM RENEWALS
UNION ALL SELECT 'SLA_METRICS', COUNT(*) FROM SLA_METRICS
UNION ALL SELECT 'PRODUCT_USAGE', COUNT(*) FROM PRODUCT_USAGE;
