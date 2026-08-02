# Quarterly Business Review
## TerraForge Manufacturing

**Document Type:** Quarterly Business Review
**Customer:** TerraForge Manufacturing (CUST-002)
**Quarter:** Q1 2025 (January – March)
**Prepared By:** Michael Torres, Customer Success Manager
**Date:** March 26, 2025
**Attendees (Customer):** James Wright (Director of Industrial IT), Hans Mueller (COO)
**Attendees (Vendor):** Michael Torres (CSM), Carlos Mendez (Support Engineer)

---

## 1. Executive Summary

TerraForge has formally requested a reduction in contract scope. On March 18 the customer opened an
escalated case asking to drop SecureVault Pro entirely and cut DataFlow Platform licenses by 50%.
This request was reiterated directly by Hans Mueller, the COO, during this review.

The underlying driver is a sustained pattern of reliability failures affecting production operations,
combined with a specific performance problem where our security product degraded the customer's
real-time quality control processes by approximately 40%. Mueller stated that TerraForge's board has
asked for a business case comparing continued vendor spend against building manufacturing analytics
capability in-house.

Uptime has declined every month for six consecutive months, from 99.95% in October 2024 to 99.60% in
March 2025, against a 99.90% contracted target. Platform adoption has fallen from 88% to 44% over the
same period. NPS for this account is -25, the lowest in the portfolio.

**Overall assessment: critical risk. The realistic best case this quarter is a managed downsell that
preserves the relationship.**

---

## 2. Service Reliability Review

### Incidents

- **November 15, 2024** — DataFlow pipeline stopped processing IoT sensor data from three
  manufacturing lines for eight hours and fifteen minutes. Production scheduling was disrupted and
  TerraForge reported downstream delivery delays to two automotive customers.
- **December 3, 2024** — Approximately two hours of sensor telemetry data was permanently lost during
  a scheduled maintenance window. James Wright noted that TerraForge cannot reconstruct this data and
  that it created a gap in their ISO 9001 quality records. This was raised as the most serious issue
  of the engagement because it is not recoverable.
- **January 20, 2025** — SecureVault Pro encryption overhead caused a 40% latency increase in
  real-time quality control checks. Resolution took twelve days. During that period TerraForge
  disabled encryption on two production lines, which they described as "an unacceptable position to
  be placed in."
- **March 5, 2025** — Recurring ETL failures on third-shift data. DataFlow pipelines fail
  consistently between 11 PM and 5 AM. This remains open. Third-shift data currently requires manual
  reprocessing every morning, consuming roughly two hours of an analyst's time daily.

### SLA performance

Contracted uptime is 99.90%. TerraForge has breached in five of the last six months with a clear
downward trend. P1 response time averaged 40 minutes in March against a 15-minute target. Cumulative
credits issued total approximately $40,000.

Mueller's summary position: "We are being paid compensation for a service we cannot rely on. That is
not a partnership, it is a refund cycle."

---

## 3. The In-House Alternative

This is the most commercially significant development of the quarter and warrants separate treatment.

TerraForge has an internal data engineering team of eleven people. Mueller disclosed that this team has
produced a proposal to replace DataFlow Platform with an internally maintained pipeline built on
open-source components, at an estimated run-rate cost of $310K annually versus our $336K for DataFlow
alone. The proposal explicitly cites the December data loss event and the recurring third-shift
failures as justification.

James Wright was more measured. He acknowledged that the internal estimate almost certainly
understates ongoing maintenance cost and that TerraForge would lose vendor support and the connector
ecosystem. He did not, however, defend the platform's reliability record, and he did not commit to
opposing the internal proposal.

The board reviews this proposal in May 2025, ahead of the June 30 renewal date.

---

## 4. Adoption and Usage

Adoption has fallen sharply and consistently. Active DataFlow users declined from 220 in October 2024
to 110 in March 2025, against 250 licensed seats — from 88% down to 44%. API call volume dropped from
1.5 million to 600,000 monthly.

Wright attributed the decline to two causes. First, the third-shift ETL failures mean night operations
staff have stopped attempting to use the platform and rely on manual extracts. Second, following the
December data loss, the quality engineering group reverted to a legacy on-premises system for
compliance-critical records and has not migrated back.

The 44% adoption figure is the primary quantitative support for TerraForge's request to halve license
count. It is difficult to argue against on the merits.

---

## 5. Commercial Position

Current ARR is $920,000 across two subscriptions:

- DataFlow Platform, 250 seats, $28,000/month
- SecureVault Pro, 250 seats, $23,750/month

TerraForge's request is to drop SecureVault Pro entirely and reduce DataFlow to 125 seats. This would
take ARR to approximately $680,000, a 26% reduction. The renewal record has been updated to
IN_NEGOTIATION with a proposed value of $680,000.

The SecureVault cancellation is driven specifically by the January performance incident. Wright stated
that TerraForge has already begun evaluating an alternative encryption approach at the storage layer,
which would remove the application-level latency entirely. This is a credible technical position and
not merely a negotiating tactic.

---

## 6. Risks

- **Churn risk — critical.** A board-level in-house build proposal with a May decision point, ahead of
  a June renewal.
- **Confirmed downsell — $240,000.** The 26% reduction should be treated as the baseline case, not the
  worst case.
- **Product-specific loss — SecureVault Pro.** This is a technical loss driven by a real performance
  defect. Retaining this subscription requires an engineering fix, not a commercial concession.
- **Reference and expansion risk.** TerraForge is our most significant manufacturing account. Loss or
  major downsell removes our primary manufacturing reference and materially weakens sector credibility.
- **Unrecoverable trust damage from December data loss.** Unlike an outage, permanent data loss cannot
  be remediated after the fact. This event is cited in every customer conversation and should be
  assumed to be a permanent feature of the relationship narrative.

---

## 7. Recommended Actions

1. Escalate to the VP of Customer Success immediately. A COO has stated that a board is reviewing a
   replacement proposal; this cannot be managed at CSM level.
2. Resolve the third-shift ETL failures as the top engineering priority. This is the only open
   reliability issue actively costing TerraForge staff time daily, and fixing it is the single most
   visible proof point available before the May board review.
3. Build a counter-analysis to the in-house proposal. Focus on total cost of ownership including
   maintenance headcount, connector development, and support burden — not on list price comparison.
   Wright is already sympathetic to this argument and should be equipped to make it internally.
4. Address SecureVault separately with an engineering commitment on encryption overhead. If the
   latency issue cannot be resolved within the quarter, concede the cancellation and protect DataFlow
   rather than losing both.
5. Accept a managed downsell rather than contesting the seat reduction. At 44% adoption, defending 250
   seats is not credible and will damage the relationship further. Negotiate for a longer term or
   multi-year commitment in exchange for the reduction.
6. Schedule an executive review with Hans Mueller and our COO before the May board meeting.
7. Do not offer discounting as the primary response. TerraForge's objection is reliability and a
   permanent data loss event. Price concessions will not address either and will be interpreted as
   confirmation that the platform is not worth its list price.

---

*Next review scheduled: April 30, 2025. Executive session to be scheduled separately before May board review.*
