# Renewal Summary — REN-001
## Meridian Healthcare Systems

**Document Type:** Renewal Summary
**Renewal ID:** REN-001
**Customer:** Meridian Healthcare Systems (CUST-001)
**Prepared By:** Sarah Chen, Customer Success Manager
**Date:** March 20, 2025
**Renewal Date:** March 31, 2025
**Status:** AT_RISK
**Risk Level:** CRITICAL
**Circulation:** VP Customer Success, VP Sales, Deals Desk, VP Engineering

---

## Commercial Position

| Item | Value |
|------|-------|
| Current ARR | $1,850,000 |
| Customer-proposed ARR | $1,650,000 |
| Proposed reduction | $200,000 (10.8%) |
| Contract term | 2 years (Apr 2023 – Mar 2025) |
| Renewal date | March 31, 2025 |
| Multi-year proposed | No |
| Customer tier | PLATINUM |
| Health score | 32 |
| NPS | -15 |

### Subscriptions at renewal

| Subscription | Product | Seats | Monthly | Status |
|--------------|---------|-------|---------|--------|
| SUB-001 | DataFlow Platform | 500 | $45,000 | PENDING_RENEWAL |
| SUB-002 | InsightIQ Analytics | 300 | $37,200 | PENDING_RENEWAL |
| SUB-003 | CloudSync Enterprise | 200 | $85,000 | PENDING_RENEWAL |

---

## Renewal Will Not Close On Time

The renewal will not be signed by March 31. This was confirmed by Lisa Patel on March 12.

Meridian's procurement policy requires a competitive evaluation for any renewal above $1.5M where the
incumbent has recorded repeated SLA breaches. Meridian has recorded six consecutive months of breach.
The policy is not discretionary and Patel cannot waive it.

The competitive evaluation is scheduled for the week of **April 7, 2025**.

**Recommended commercial action: prepare a three-month bridge extension** through June 30, 2025 at
current terms. This preserves the relationship and revenue continuity while the evaluation proceeds and
gives us a window to demonstrate reliability improvement.

---

## Why This Account Is At Critical Risk

### Reliability record

Six consecutive months of SLA breach against a 99.95% uptime commitment:

| Month | Uptime | Target | P1 Response | Target | Credits |
|-------|--------|--------|-------------|--------|---------|
| Oct 2024 | 99.810% | 99.95% | 18 min | 15 min | $5,500 |
| Nov 2024 | 99.920% | 99.95% | 12 min | 15 min | $2,200 |
| Dec 2024 | 99.870% | 99.95% | 22 min | 15 min | $8,100 |
| Jan 2025 | 99.650% | 99.95% | 35 min | 15 min | $15,000 |
| Feb 2025 | 99.780% | 99.95% | 20 min | 15 min | $6,800 |
| Mar 2025 | 99.890% | 99.95% | 14 min | 15 min | $3,200 |

Cumulative credits: **$40,800**.

The January 8 outage (INC-2025-0108) is the defining event. A 4 hour 23 minute complete platform outage
during patient records synchronisation forced three hospital facilities onto manual paper-based intake and
caused two elective procedures to be rescheduled.

### Adoption collapse

Adoption has declined every month for six months, from 84% to 49%:

| Month | Active Users | Licensed | Adoption |
|-------|--------------|----------|----------|
| Oct 2024 | 420 | 500 | 84.0% |
| Nov 2024 | 390 | 500 | 78.0% |
| Dec 2024 | 355 | 500 | 71.0% |
| Jan 2025 | 310 | 500 | 62.0% |
| Feb 2025 | 280 | 500 | 56.0% |
| Mar 2025 | 245 | 500 | 49.0% |

The cause is directly attributable. Two clinical departments built manual workarounds during the January
outage and have not returned. Patel has declined to instruct them to return, stating she "cannot ask a
clinical team to trust a system that took their records offline during admissions."

Meridian is paying for 255 unused seats. This is the quantitative basis for the $200,000 reduction and it
is not contestable.

### Open commitments

| Case | Issue | Severity | Age | Status |
|------|-------|----------|-----|--------|
| CASE-003 | CloudSync replication lag — HIPAA continuity exposure | P2 | 32 days | Mitigated Mar 16, monitoring |
| CASE-005 | HIPAA audit log enhancement | P3 | 9 days | Open — no roadmap position |

---

## Meridian's Four Renewal Conditions

Communicated by Lisa Patel on March 12 and requested to be recorded formally.

1. **Written reliability remediation plan** with named engineering owners and committed dates. A forward
   plan, not a summary of completed corrective actions.
2. **Resolution of CASE-003** CloudSync replication lag. Mitigated March 16; case remains open pending
   seven consecutive clean days. Written compliance statement covering Feb 11 – Mar 16 due March 21.
3. **Delivery commitment on CASE-005** HIPAA audit log enhancement. Patel has stated this is a renewal
   condition, not a feature request.
4. **Executive session** between Dr. Robert Hayes and our VP of Engineering, before signature.

Patel did not present pricing as a condition. When asked whether $1.65M was firm she said the figure
"reflects the seats we actually use" and that pricing would be discussed after the four conditions were
addressed.

---

## Executive Sponsor Position

Dr. Robert Hayes has not attended a business review since Q2 2024 and did not respond to two outreach
attempts in Q1 2025.

The Q1 assessment recorded this as disengagement. The March 12 call corrected that. Hayes has delegated
the platform decision to Patel and Webb with an instruction to **"resolve or replace."** He is not
attending reviews because he considers the operational relationship below his threshold for involvement
until a decision is reached.

Webb confirmed Hayes would attend a session with our VP of Engineering if offered.

This is a materially better position than disengagement. There is a reachable executive with a defined
decision gate.

---

## Risk Assessment

| Risk | Level | Exposure |
|------|-------|----------|
| Full churn | Critical | $1,850,000 |
| Downsell (conceded) | Certain | $200,000 |
| Further downsell beyond proposal | Medium | $100,000–$300,000 |
| Compliance escalation (HIPAA continuity) | Medium | Contractual remedies beyond SLA credits |
| Reference loss | Realised | Removed from healthcare reference list Mar 13 |

**Most likely outcome:** three-month bridge extension at current terms, followed by renewal at $1.5M–$1.65M
on a one-year term, contingent on the four conditions being met and the April competitive evaluation not
producing a superior option.

**Downside outcome:** bridge extension followed by migration. Meridian would likely require 6–9 months to
migrate given platform depth, so revenue impact would land in FY2026.

---

## Recommended Actions

1. **Prepare bridge extension paperwork immediately.** Three months through June 30 at current terms.
   Present at the March 26 follow-up call. Do not wait for March 31.
2. **Deliver the written reliability remediation plan by March 21.** This is condition one and the only
   condition entirely within our control to satisfy on time.
3. **Close CASE-003 properly.** Seven consecutive clean days from March 16 completes March 23. Deliver the
   written compliance statement March 21 as committed.
4. **Obtain a roadmap position for CASE-005 by March 24.** Meridian needs a date, not an acknowledgement.
   If the feature cannot be committed, say so explicitly rather than leaving it open — Patel will treat
   silence as a negative answer and she is entitled to.
5. **Propose the executive session this week.** VP Engineering to Dr. Hayes. Hayes is reachable and has a
   decision gate; this is the highest-value single intervention available.
6. **Offer premium support at no cost for two quarters.** Practical reliability improvement and a goodwill
   signal that does not require discounting.
7. **Concede the seat reduction.** At 49% adoption, defending 500 DataFlow seats is not credible. Negotiate
   for term length in exchange rather than contesting the count.
8. **Do not lead with price.** Meridian's objection is reliability. A discount without a credible
   remediation plan reads as an admission that the platform cannot be fixed.

---

*Bridge extension to be presented March 26, 2025. Competitive evaluation week of April 7, 2025. Escalated to VP Customer Success and VP Engineering March 13, 2025.*
