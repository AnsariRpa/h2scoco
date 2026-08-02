# Customer Meeting Notes
## Pinnacle Software Labs — Expansion Planning Session

**Document Type:** Meeting Notes
**Customer:** Pinnacle Software Labs (CUST-012)
**Meeting Type:** Expansion and architecture planning
**Date:** March 25, 2025
**Duration:** 60 minutes
**Attendees (Customer):** Raj Krishnan (CTO), Olivia Chen (VP Data Engineering), Daniel Osei (Principal ML Engineer)
**Attendees (Vendor):** Michael Torres (CSM), Nina Patel (Solutions Architect)
**Notes By:** Michael Torres
**Circulation:** VP Customer Success, VP Sales, Product Management

---

## Purpose

Follow-up to the Q1 business review, at Raj Krishnan's request. Agenda was capacity planning for
Pinnacle's Q3 2025 product launch and the technical dependencies attached to it.

This was a constructive, forward-looking session. No reliability or service issues were raised at any
point, which is worth recording explicitly given the contrast with other accounts this quarter.

---

## Pinnacle's Q3 Product Initiative

Krishnan described the initiative in more detail than at the Q1 review.

Pinnacle is launching a machine learning-driven feature set across its own product portfolio in Q3 2025.
The commitment is already made internally — engineering headcount has been allocated and a launch window
communicated to Pinnacle's own customers. Krishnan was clear that the launch date is fixed and that
platform capacity planning needs to accommodate it rather than the reverse.

Requirements as described:

- **AutoML Studio seats:** increase from 300 to approximately 600. Driven by Pinnacle's data science team
  growing from 34 to an expected 58 people, plus platform engineers who will need model deployment access.
- **Compute allocation for model training:** Daniel Osei estimated a 3x to 4x increase in training compute
  over current levels, concentrated in bursts rather than sustained. Peak requirement is difficult to
  forecast precisely.
- **DataFlow Platform seats:** currently at 590 active against 600 licensed. Chen noted they will need
  additional seats simply to onboard the new data science hires, independent of the AutoML expansion.

Estimated incremental ARR is approximately $350,000, consistent with the figure in the renewal record.

---

## The PyTorch Model Import Dependency

This was the substantive technical discussion and the most commercially important item from the session.

Daniel Osei explained Pinnacle's current position. Their data science team trains a substantial portion of
models in PyTorch outside AutoML Studio, for reasons of framework familiarity and access to specific
model architectures. AutoML Studio currently has no path to import externally trained models.

The consequence is that Pinnacle maintains two deployment paths: AutoML Studio for models built in the
platform, and a self-managed serving stack for externally trained models. Osei described maintaining both
as "the thing I would most like to delete."

If model import ships, Pinnacle standardises on AutoML Studio as the single deployment surface. That is
what drives the 600-seat figure, because platform engineers who currently only touch the self-managed
stack would move onto AutoML Studio.

If it does not ship, Pinnacle keeps the parallel stack. In that scenario Krishnan estimated the AutoML
expansion would be "closer to 400 than 600 seats," because the platform engineering cohort would not
onboard.

The delta is roughly $150,000 of the $350,000 expansion.

This request is currently logged as CASE-028 at severity **P4**, opened March 1. I flagged internally at
the Q1 review that this severity is misaligned with the commercial dependency, and this session confirms
it. A P4 backlog item is gating approximately $150,000 of expansion on our highest-health account.

Nina Patel walked through what is currently possible as a workaround — containerised model serving via
CloudSync with manual registration. Osei's assessment was that it "would work and I would not use it,"
because it reintroduces the operational overhead he is trying to remove. That is a reasonable position.

---

## Capacity and Architecture Discussion

Nina Patel and Daniel Osei worked through the training compute question. Summary of the technical
conclusions:

- Pinnacle's training workload is bursty, with concentrated periods around model iteration cycles. A
  fixed capacity allocation sized for peak would be substantially underutilised.
- Osei is interested in burst capacity with a lower committed baseline. This is available but requires a
  contract structure change rather than simply increasing allocated capacity.
- Storage growth is predictable and not a concern. Current 2,950 GB, projected to approximately 4,500 GB
  by Q4.
- No concerns raised about DataFlow ingestion capacity at projected volumes.

Nina to produce a written capacity plan with two options: fixed allocation sized to p95 requirement, and
committed baseline plus burst. Krishnan asked for this within three weeks so Pinnacle can finalise
internal budget before the end of Q2.

---

## Adoption Context

Chen provided figures unprompted, which is characteristic of this account. As of March, 590 active users
against 600 licensed DataFlow seats — 98.3%. API volume at 6.0 million monthly, up from 4.5 million in
October.

She attributed the final step-change to the three-team platform consolidation completed in February. That
programme is now finished and all previously independent data teams are on the platform.

The practical implication is that Pinnacle has no headroom. Chen noted that onboarding the first new data
science hire in Q2 will exceed licensed capacity. She asked whether we could add seats mid-term rather
than waiting for the January 2026 renewal. Confirmed we can, and I will prepare that.

---

## Advocacy

Krishnan reconfirmed the commitments made at the Q1 review and added one.

- **Reference calls:** confirmed for both technology-sector prospects discussed at Q1. Krishnan asked for
  a week's notice and said he would take the calls personally.
- **User conference speaking:** confirmed. Topic will be the three-team consolidation programme. Krishnan
  asked for the date to be locked so he can hold it.
- **New:** Krishnan offered to participate in a product advisory discussion on the AutoML roadmap. He was
  candid that his interest is partly self-serving — he wants influence on model import prioritisation —
  but the offer is genuine and valuable regardless.

Chen confirmed she will participate in the written case study. She asked for a draft by end of April while
the migration details are fresh.

---

## Assessment

This is the strongest account in the portfolio and the most under-served relative to its value.

The expansion is real, quantified, and time-bound to a launch date Pinnacle has already committed to
externally. It does not require a sales motion — it requires us to answer two questions on time: what
capacity structure is available, and whether model import is going to ship.

The risk on this account is entirely of our own making. A $150,000 expansion dependency is sitting in the
product backlog at P4. If Pinnacle's Q3 planning concludes before we give a roadmap answer, they will plan
around the absence of the feature and the expansion will land at $200,000 rather than $350,000. That
outcome would be a self-inflicted revenue loss on an account with 98% adoption, zero SLA breaches, and a
CTO who volunteers to speak at our conference.

The capacity plan is the other time-critical item. Krishnan gave a three-week window tied to Pinnacle's
internal budget cycle. Missing it does not lose the expansion but pushes it a quarter.

---

## Actions

| Action | Owner | Due |
|--------|-------|-----|
| Written capacity plan — fixed allocation vs. committed baseline plus burst | Nina Patel | Apr 15 |
| Escalate CASE-028 PyTorch model import from P4 to tracked roadmap item with owner | Michael Torres / Product | Apr 4 |
| Obtain indicative roadmap position for model import; communicate to Krishnan | Product | Apr 22 |
| Prepare mid-term seat addition quote for DataFlow (capacity ceiling reached) | Michael Torres | Apr 8 |
| Confirm user conference speaking slot and lock date | Michael Torres / Events | Apr 11 |
| Brief account teams for the two reference prospects | Michael Torres | Apr 4 |
| Draft case study on three-team consolidation for Chen review | Marketing | Apr 30 |
| Add Krishnan to AutoML product advisory list | Product | Apr 11 |

---

*Next session: capacity plan review, targeted week of April 21, 2025.*
