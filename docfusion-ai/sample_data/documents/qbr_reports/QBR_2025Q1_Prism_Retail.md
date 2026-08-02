# Quarterly Business Review
## Prism Retail Holdings

**Document Type:** Quarterly Business Review
**Customer:** Prism Retail Holdings (CUST-005)
**Quarter:** Q1 2025 (January – March)
**Prepared By:** Emily Watson, Customer Success Manager
**Date:** March 21, 2025
**Attendees (Customer):** Kevin Park (Director of Retail Analytics), Sandra Mitchell (CFO)
**Attendees (Vendor):** Emily Watson (CSM), Alex Rivera (Technical Account Manager)

---

## 1. Executive Summary

Prism Retail Holdings presents a cost-pressure risk rather than a reliability risk. Service performance
has been adequate, though not exemplary, and the customer has raised no significant availability
complaints. The dominant theme is commercial: Sandra Mitchell, the CFO, attended this review personally
and used it to request a total cost of ownership comparison against a named competitor platform.

An escalated case was opened on March 1 requesting competitive benchmark documentation. Mitchell
confirmed during this review that Prism's board has instructed all functions to identify 10% cost
reductions in the next fiscal year, and that the analytics platform is a candidate.

Adoption is stagnant rather than declining, sitting at 71.25% in March against 400 licensed DataFlow
seats — down from 77.5% in October but on a shallow trajectory. The flat-to-slightly-down usage pattern
gives the finance team a reasonable argument for seat reduction without any reliability grievance
attached.

Two quality issues did surface in the period and weakened our position in the cost conversation: an
inventory calculation defect in InsightIQ producing a 15% variance across twelve locations, and an ETL
timeout during the holiday surge that delayed morning reporting by three hours.

**Overall assessment: high risk of downsell driven by budget pressure. Low risk of outright churn.**

---

## 2. Service Performance

Uptime and response metrics were not raised as concerns and were not discussed in detail. No SLA
metrics for this account showed sustained breach patterns comparable to the critical accounts in the
portfolio.

Two defects did affect the quarter materially:

**Inventory calculation variance (January 10 – January 25).** InsightIQ was producing inventory figures
with approximately 15% variance against actual warehouse counts across twelve locations. Resolution took
fifteen days. Kevin Park explained that during this window Prism's merchandising team could not use
platform data for replenishment decisions and reverted to warehouse management system extracts. Park was
measured about this but noted the timing was poor, coinciding with post-holiday inventory reconciliation.

**Holiday ETL timeout (December 26 – January 5).** The DataFlow nightly batch exceeded its eight-hour
window during peak holiday data volumes, delaying morning reports by up to three hours for ten days.
Park noted that Prism had warned us about expected holiday volume increases in November and that
capacity planning should have anticipated this.

Mitchell referenced both incidents during the cost discussion, using them to argue that Prism is "paying
enterprise pricing for a service that struggles at our busiest time of year." This is the practical
consequence of the two defects: they did not create a reliability escalation, but they removed our
ability to argue that Prism is receiving premium value.

---

## 3. Adoption and Usage

Adoption has drifted downward gradually. Active DataFlow users moved from 310 in October 2024 to 285 in
March 2025 against 400 licensed seats, taking utilisation from 77.5% to 71.25%. API call volume declined
from 2.0 million to 1.75 million monthly.

Park attributed the drift to organisational change rather than dissatisfaction. Prism closed a regional
merchandising office in January and consolidated two analytics teams, reducing headcount with platform
access. He did not report any team abandoning the platform, in contrast to the pattern seen at other
at-risk accounts.

The distinction matters. Prism's usage decline is structural, reflecting a smaller user population, not
behavioural. However, from a commercial standpoint the effect is the same: Prism is paying for 115 seats
it is not using, and Mitchell is aware of the figure.

---

## 4. Commercial Position and Cost Pressure

This was the substance of the review.

Current ARR is $1,120,000 across two subscriptions in PENDING_RENEWAL status:

- DataFlow Platform, 400 seats, $36,000/month
- InsightIQ Analytics, 350 seats, $43,400/month

The contract expires June 30, 2025. The renewal record is marked IN_NEGOTIATION with a proposed value of
$1,050,000, reflecting an initial modest reduction. Based on this review, that proposal is likely
optimistic.

Mitchell's requests were specific:

1. A total cost of ownership comparison against the named competitor, including migration cost
   assumptions.
2. A proposal reflecting actual utilisation rather than licensed capacity.
3. Multi-year pricing options, which she indicated Prism would consider in exchange for a lower annual
   rate.

The third point is the most useful opening. Mitchell explicitly raised multi-year commitment as
acceptable, which suggests the objective is annual budget relief rather than exiting the platform. Prism
has no active migration project and Park confirmed the platform is embedded in daily merchandising
operations.

NPS for the account is 20 and the health score is 52. Neither figure suggests dissatisfaction severe
enough to drive churn.

---

## 5. Risks

- **Downsell risk — high.** A CFO-driven 10% cost reduction mandate, 71% utilisation, and an explicit
  request for a utilisation-based proposal. Exposure is $100,000 to $200,000.
- **Competitive displacement risk — low to medium.** A competitive TCO request is a genuine signal but
  Prism has no migration project, no technical evaluation underway, and Park is not advocating for
  change. Treat the competitive angle as negotiating leverage rather than an active threat.
- **Credibility risk from Q1 defects — medium.** The inventory variance and holiday ETL timeout are both
  resolved but both are being cited in the commercial conversation. Any further quality issue before the
  June renewal would convert a price negotiation into a value negotiation, which is a materially worse
  position.
- **Peak season capacity — medium and recurring.** The holiday ETL failure will recur in December 2025
  unless capacity planning changes. For a retail customer, failing at peak is structurally the worst
  possible failure mode.

---

## 6. Recommended Actions

1. Produce the requested TCO comparison rather than deflecting it. Mitchell asked directly and declining
   would damage credibility. Build the analysis around migration cost, retraining, and integration
   rework, where our position is genuinely strong.
2. Lead with a multi-year proposal. Mitchell volunteered willingness to consider multi-year terms. A
   three-year commitment at a reduced annual rate protects total contract value while satisfying the
   board's annual cost reduction target.
3. Restructure rather than simply discount. Propose reducing DataFlow to 320 seats to align with actual
   usage while holding InsightIQ flat, then reinvest the difference into a service commitment such as
   dedicated peak-season capacity. This converts a pure cost reduction into a value trade.
4. Commit formally to holiday capacity planning for December 2025, with a written capacity plan agreed by
   September. This addresses the most credible operational objection and is a low-cost commitment.
5. Conduct a root cause review of the inventory calculation defect and share it with Park. Fifteen days
   to resolve a data accuracy defect affecting twelve locations is difficult to defend, and Park will be
   asked internally why it took that long.
6. Engage Park as an internal advocate. He is not driving the cost reduction and depends on the platform
   operationally. Equipping him with utilisation and value data strengthens our position in Prism's
   internal budget discussions.
7. Do not wait for the June renewal date to respond to the competitive request. The escalated case has
   been open since March 1 and delay will be read as evasion.

---

*Next review scheduled: May 20, 2025, ahead of June 30 renewal. TCO analysis to be delivered within three weeks.*
