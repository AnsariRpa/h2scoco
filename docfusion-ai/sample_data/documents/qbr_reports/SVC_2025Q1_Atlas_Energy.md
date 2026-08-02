# Service Review Report
## Atlas Energy Solutions — Q1 2025

**Document Type:** Service Review Report
**Customer:** Atlas Energy Solutions (CUST-006)
**Period:** Q1 2025 (January – March)
**Prepared By:** Michael Torres, Customer Success Manager
**Date:** March 19, 2025
**Attendees (Customer):** Anna Schmidt (Head of Data Science), Friedrich Weber (VP Operations)
**Attendees (Vendor):** Michael Torres (CSM), Nina Patel (Solutions Architect)

---

## 1. Summary

Atlas Energy Solutions is an unusual case in the portfolio: the customer wants to spend more money with us
and is currently unable to, because a product defect is blocking the use case that would justify the
expansion.

Atlas has a renewal due April 30, 2025 with a proposed *increase* from $1.65M to $1.8M. Friedrich Weber
confirmed the appetite for expansion is real and budgeted. However, CASE-021 — AutoML Studio crashing on
datasets above 500GB — prevents Atlas from training the energy demand forecasting models that are the
entire basis of the expansion.

Anna Schmidt's position was direct: "We are not asking for a discount. We are asking for the product to do
what we bought it to do, so that we can buy more of it."

The renewal risk is therefore inverted relative to other at-risk accounts. The base renewal is reasonably
secure; what is at risk is the $150,000 increase, and the risk is entirely a product delivery risk.

**Overall assessment: medium risk on renewal value, low risk on churn. Expansion blocked by a single open
defect.**

---

## 2. Service Performance

Availability has not been raised as a concern. Atlas operates under a 99.95% commitment and no sustained
breach pattern comparable to the critical accounts exists on this account.

Two performance issues affected the quarter.

**CASE-022 — CloudSync latency, EU to Middle East (resolved).** Data replication lag of approximately 45
minutes between Frankfurt and Dubai, open January 15 to January 28. Atlas operates regulatory reporting
obligations in both jurisdictions and the lag delayed submission preparation. Resolution took thirteen days.
Weber noted the duration was longer than he would expect for a P2 but acknowledged the issue was resolved
properly rather than worked around.

**CASE-021 — AutoML Studio training failures (open).** See Section 3. This is the substantive item.

---

## 3. CASE-021 — The Expansion Blocker

Open since February 18, 2025. Severity P2. Status IN_PROGRESS. Assigned to Nina Patel.

### The problem

AutoML Studio fails when training on datasets exceeding approximately 500GB. Atlas's energy demand
forecasting models require training sets in the 800GB to 1.2TB range, drawn from five years of half-hourly
meter readings across their generation and distribution estate.

The failure mode is a crash during the feature engineering phase rather than a timeout or resource
exhaustion warning. Nina's current diagnosis is a memory allocation ceiling in the feature transformation
pipeline that was not designed for datasets of this scale.

### Why this matters commercially

Atlas subscribed to AutoML Studio in May 2023 at 200 seats specifically to build energy forecasting
capability in-house rather than continuing with a specialist consultancy. Schmidt confirmed Atlas has spent
approximately eighteen months and considerable internal effort on this programme.

The programme cannot proceed. Atlas's data science team of fourteen people currently uses AutoML Studio for
smaller-scale work — customer segmentation, maintenance prediction — none of which was the reason for
purchase.

The proposed renewal increase from $1.65M to $1.8M is predicated on expanding AutoML Studio and adding
compute capacity for the forecasting workload. Schmidt was explicit that Atlas will not increase spend on a
product that cannot execute the primary use case.

### Current position

Nina has confirmed the diagnosis and a fix is in progress. No target date has been committed. Schmidt asked
for one twice during this review and did not receive it.

This is the single most important open item on the account and the absence of a date is the primary source
of customer frustration. Schmidt's closing comment: "Eighteen months is a long time to be told it is being
looked at."

---

## 4. Adoption and Usage

Adoption is moderate and stable rather than declining. Atlas runs 300 seats of CloudSync Enterprise and 200
of AutoML Studio.

Schmidt noted that AutoML Studio utilisation is "artificially healthy" because her team is using the seats
for secondary work. If the forecasting programme were running, utilisation would be higher and the
expansion case self-evident. If the programme is abandoned, utilisation will fall as the team returns to
consultancy-led forecasting.

This is a useful framing to record: current adoption metrics on this account understate both the upside and
the downside, because the primary use case has never been active.

---

## 5. Commercial Position

| Item | Value |
|------|-------|
| Current ARR | $1,650,000 |
| Proposed ARR | $1,800,000 |
| Proposed change | +$150,000 (+9.1%) |
| Renewal date | April 30, 2025 |
| Status | IN_NEGOTIATION |
| Risk level | MEDIUM |
| Health score | 48 |
| NPS | 15 |

### Subscriptions

| Subscription | Product | Seats | Monthly | Status |
|--------------|---------|-------|---------|--------|
| SUB-013 | CloudSync Enterprise | 300 | $127,500 | PENDING_RENEWAL |
| SUB-014 | AutoML Studio | 200 | $72,000 | PENDING_RENEWAL |

Weber confirmed budget approval for the increase is in place for the current fiscal year but noted that
unspent expansion budget does not carry forward. If the expansion does not proceed at the April renewal, the
budget is lost and would need to be re-approved in a subsequent cycle.

This creates a hard commercial deadline that is independent of the technical fix timeline.

---

## 6. Risks

- **Expansion loss — high, $150,000.** Budget expires with the fiscal year. Without a committed fix date
  before April 30, the increase will not be signed and the budget will not carry forward.
- **Base renewal — low to medium risk.** CloudSync is embedded in Atlas's regulatory reporting and is not
  under threat. AutoML Studio at 200 seats is more exposed: if the forecasting programme is abandoned, Atlas
  has limited justification for maintaining the subscription at current levels beyond the following renewal.
- **Credibility risk — medium and growing.** Eighteen months of a purchased capability being unusable is
  difficult to defend. Schmidt has been patient but the patience is clearly finite, and her framing has
  shifted from "when will this work" to "was this ever going to work."
- **Competitive risk — low.** No evaluation underway and none mentioned. Atlas's alternative is returning to
  their previous specialist consultancy, which is a partial substitution rather than a platform displacement.

---

## 7. Recommended Actions

1. **Obtain a committed fix date for CASE-021 before April 15.** This is the only action that materially
   affects the outcome. A date — even a date several months out — allows Atlas to justify the expansion on
   the basis of a known delivery commitment. No date means no expansion, because Weber cannot commit budget
   against an open-ended engineering effort.
2. **Escalate CASE-021 to the product organisation with the commercial context attached.** A P2 defect with
   $150,000 of expansion attached to it, on an account where the affected capability has never worked since
   purchase eighteen months ago, warrants prioritisation above its severity classification.
3. **Offer a phased expansion structure.** If a fix date cannot be committed before April 30, propose signing
   the base renewal at $1.65M with a contractual option to add the expansion at agreed pricing within twelve
   months, exercisable on delivery of the fix. This preserves the commercial opportunity beyond the budget
   expiry.
4. **Provide an interim technical path.** Nina to assess whether the forecasting workload can be partitioned
   below the 500GB threshold as a workaround. This is not architecturally ideal but would let Atlas begin the
   programme and demonstrate value while the permanent fix proceeds.
5. **Acknowledge the eighteen-month position explicitly.** Schmidt raised it and it was not addressed
   directly in this review. It should be acknowledged in writing, with an explanation of why the defect was
   not identified earlier, before the next conversation.
6. **Do not offer discounting.** Schmidt pre-empted this: "We are not asking for a discount." Offering one
   would signal that we have no fix and are substituting price for capability.

---

*Next review: April 16, 2025, ahead of April 30 renewal. CASE-021 fix date required by April 15.*
