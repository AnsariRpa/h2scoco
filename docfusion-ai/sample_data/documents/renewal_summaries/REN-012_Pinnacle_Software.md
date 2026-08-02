# Renewal Summary — REN-012
## Pinnacle Software Labs

**Document Type:** Renewal Summary
**Renewal ID:** REN-012
**Customer:** Pinnacle Software Labs (CUST-012)
**Prepared By:** Michael Torres, Customer Success Manager
**Date:** March 27, 2025
**Renewal Date:** January 31, 2026
**Status:** UPCOMING
**Risk Level:** LOW
**Circulation:** VP Customer Success, VP Sales, Product Management

---

## Commercial Position

| Item | Value |
|------|-------|
| Current ARR | $1,950,000 |
| Proposed ARR | $2,300,000 |
| Proposed increase | $350,000 (17.9%) |
| Contract term | 3 years (Feb 2023 – Jan 2026) |
| Renewal date | January 31, 2026 |
| Multi-year proposed | Yes |
| Customer tier | PLATINUM |
| Health score | 88 |
| NPS | 72 |

### Current subscriptions

| Subscription | Product | Seats | Monthly | Status |
|--------------|---------|-------|---------|--------|
| SUB-025 | DataFlow Platform | 600 | $67,500 | ACTIVE |
| SUB-026 | InsightIQ Analytics | 500 | $62,000 | ACTIVE |
| SUB-027 | CloudSync Enterprise | 400 | $170,000 | ACTIVE |
| SUB-028 | AutoML Studio | 300 | $108,000 | ACTIVE |

---

## Summary

Pinnacle is the healthiest account in the portfolio and the renewal is not the commercial event that
matters here. The renewal is ten months out, the relationship is strong, and there is no churn risk to
manage.

The commercial event that matters is an expansion opportunity of approximately $350,000 tied to a Pinnacle
product launch in Q3 2025 — six months *before* the renewal date. That expansion is currently gated on two
items we control, and the risk on this account is entirely that we fail to deliver them on time.

---

## Account Health

### Service performance — clean

Six consecutive months with no SLA breach against a 99.95% target:

| Month | Uptime | Target | P1 Response | Target | Credits |
|-------|--------|--------|-------------|--------|---------|
| Oct 2024 | 99.995% | 99.95% | 3 min | 15 min | $0 |
| Nov 2024 | 99.998% | 99.95% | 2 min | 15 min | $0 |
| Dec 2024 | 99.990% | 99.95% | 5 min | 15 min | $0 |
| Jan 2025 | 99.997% | 99.95% | 3 min | 15 min | $0 |
| Feb 2025 | 99.999% | 99.95% | 2 min | 15 min | $0 |
| Mar 2025 | 99.995% | 99.95% | 4 min | 15 min | $0 |

Zero P1 incidents in four of six months. Zero credits issued. Olivia Chen reports that Pinnacle's internal
reliability tracking treats our services as a "green by default" dependency.

### Adoption — increasing every month

| Month | Active Users | Licensed | Adoption |
|-------|--------------|----------|----------|
| Oct 2024 | 520 | 600 | 86.7% |
| Nov 2024 | 540 | 600 | 90.0% |
| Dec 2024 | 555 | 600 | 92.5% |
| Jan 2025 | 570 | 600 | 95.0% |
| Feb 2025 | 580 | 600 | 96.7% |
| Mar 2025 | 590 | 600 | 98.3% |

API volume grew from 4.5M to 6.0M monthly. Storage from 2,200 GB to 2,950 GB. Compute hours from 1,800 to
2,300.

The March step to 98.3% reflects completion of a three-team platform consolidation programme in February.
All previously independent Pinnacle data teams are now on the platform.

### Open cases — one, a feature request

| Case | Issue | Severity | Age | Status |
|------|-------|----------|-----|--------|
| CASE-028 | PyTorch model import into AutoML Studio | P4 | 26 days | Open — no roadmap position |

---

## The Expansion Opportunity

Pinnacle is launching a machine learning-driven feature set across its product portfolio in Q3 2025. The
launch is committed internally: headcount is allocated and the window has been communicated to Pinnacle's
own customers. The date is fixed.

Requirements as described by Raj Krishnan and Daniel Osei on March 25:

- **AutoML Studio:** 300 → approximately 600 seats. Data science team growing from 34 to 58, plus platform
  engineers requiring model deployment access.
- **Training compute:** 3–4x increase, bursty rather than sustained. Peak difficult to forecast.
- **DataFlow Platform:** additional seats required immediately to onboard new hires — the account is at
  98.3% of licensed capacity with no headroom.

Estimated incremental ARR: **$350,000**.

---

## Two Gating Items — Both Ours

### 1. CASE-028 PyTorch model import — approximately $150,000 of the expansion

Pinnacle trains a substantial portion of models in PyTorch outside AutoML Studio and currently maintains
two deployment paths: AutoML Studio for in-platform models, and a self-managed serving stack for external
models.

If model import ships, Pinnacle standardises on AutoML Studio and the platform engineering cohort onboards
— that is what produces the 600-seat figure. If it does not ship, Krishnan estimated the expansion lands
"closer to 400 than 600 seats."

The delta is approximately $150,000.

**This request is logged at severity P4 with no roadmap position.** A $150,000 expansion dependency on the
highest-health account in the portfolio is sitting at the lowest severity in the product backlog. This is
the single clearest misallocation in the account portfolio and should be corrected immediately.

A workaround exists — containerised model serving via CloudSync with manual registration. Osei's assessment
was that it "would work and I would not use it," because it reintroduces the operational overhead the
request is intended to remove. That is a reasonable position and the workaround should not be presented as
an answer.

### 2. Capacity plan — deadline April 15

Krishnan asked for a written capacity plan within three weeks of the March 25 session, tied to Pinnacle's
internal budget cycle. Two options requested: fixed allocation sized to p95 requirement, and committed
baseline plus burst.

The bursty training profile makes fixed allocation inefficient, so the burst structure is likely correct —
but it requires a contract structure change rather than a simple capacity increase, which is why it needs
to be modelled properly rather than quoted.

Missing the April 15 date does not lose the expansion but pushes it a quarter.

---

## Advocacy Assets

Krishnan has volunteered, and reconfirmed on March 25:

- **Reference calls** for two named technology-sector prospects. Krishnan will take the calls personally
  with a week's notice.
- **User conference speaking slot** in the autumn, on the three-team consolidation programme. Krishnan has
  presented at industry events previously. He has asked for the date to be locked so he can hold it.
- **AutoML product advisory participation.** Krishnan was candid that his interest is partly to influence
  model import prioritisation, but the offer is genuine.

Chen has agreed to a written case study on the consolidation migration and asked for a draft by end of
April while details are fresh.

---

## Risk Assessment

| Risk | Level | Exposure |
|------|-------|----------|
| Churn | Very low | — |
| Base renewal at reduced value | Very low | — |
| Expansion reduced to ~$200K (model import not shipped) | Medium | $150,000 |
| Expansion slips a quarter (capacity plan late) | Medium | Timing only |
| Capacity ceiling hit before seats added | Medium | Experience damage on best account |
| Relationship concentration (Krishnan and Chen) | Low | No succession risk identified |
| Under-investment because account is healthy | Medium | Opportunity cost |

**Most likely outcome:** renewal at $2.3M on a multi-year term, with expansion landing in Q3 2025 ahead of
the renewal date.

**Downside outcome:** renewal at approximately $2.15M with the AutoML expansion reduced because model import
did not ship. This would be a self-inflicted result on an account with 98% adoption and zero service issues.

---

## Recommended Actions

1. **Escalate CASE-028 from P4 to a tracked roadmap item with a named product owner by April 4.** This is
   the highest-value action available on the account and it costs nothing but attention.
2. **Deliver the capacity plan by April 15** as requested. Two options: fixed allocation at p95, and
   committed baseline plus burst.
3. **Obtain an indicative roadmap position for model import by April 22** and communicate it to Krishnan
   honestly. If it will not ship before Q3, say so — Pinnacle can plan around a known answer but not around
   silence.
4. **Prepare a mid-term DataFlow seat addition quote by April 8.** The account is at 98.3% utilisation with
   new hires arriving in Q2. Approach this as capacity planning, not an upsell.
5. **Lock the user conference speaking slot** and confirm with Krishnan in writing before the programme is
   finalised.
6. **Brief the account teams for the two reference prospects** and formalise Pinnacle on the approved
   reference list for technology sector opportunities.
7. **Initiate the case study** with Chen while the migration is recent.
8. **Maintain executive cadence.** The structural risk on healthy accounts is reduced CSM attention. Given
   $350,000 of expansion and material advocacy value, this account warrants the same engagement frequency as
   an at-risk account.

---

*Capacity plan due April 15, 2025. CASE-028 escalation due April 4, 2025. Renewal January 31, 2026. Next session week of April 21, 2025.*
