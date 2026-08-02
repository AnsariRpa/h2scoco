# Customer Meeting Notes
## TerraForge Manufacturing — Contract Scope Discussion

**Document Type:** Meeting Notes
**Customer:** TerraForge Manufacturing (CUST-002)
**Meeting Type:** Customer-requested commercial discussion
**Date:** March 18, 2025
**Duration:** 60 minutes
**Attendees (Customer):** James Wright (Director of Industrial IT), Hans Mueller (COO)
**Attendees (Vendor):** Michael Torres (CSM)
**Notes By:** Michael Torres
**Circulation:** VP Customer Success, VP Sales, Deals Desk

---

## Purpose

Hans Mueller requested this call to formally communicate TerraForge's intent to reduce contract scope at
the June 30 renewal. Case CASE-010 was opened following this call to record the request formally.

Mueller led the conversation. This is the first time TerraForge's COO has taken the lead in a commercial
discussion with us, and the significance is that the decision has moved above James Wright.

---

## The Request

Mueller stated TerraForge's position at the outset without preamble:

1. **Drop SecureVault Pro entirely** — 250 seats, $23,750/month, $285,000 annually.
2. **Reduce DataFlow Platform from 250 to 125 seats** — reducing $28,000/month to approximately
   $14,000/month.

Combined this takes ARR from $920,000 to approximately $680,000, a reduction of $240,000 or 26%.

Mueller described this as "the position we are starting from, not a proposal to negotiate against." He was
courteous but left no ambiguity that TerraForge considers this settled internally.

---

## Rationale as Presented

### On SecureVault Pro

This is a technical rejection, not a budget decision, and it is important not to conflate the two.

Mueller referred to the January 20 incident where SecureVault encryption overhead caused approximately
40% latency increase in TerraForge's real-time quality control checks. Resolution took twelve days.
During that period TerraForge disabled encryption on two production lines.

Wright elaborated on the technical position. TerraForge has evaluated moving encryption to the storage
layer, which removes application-level latency entirely. He described this as "architecturally better for
our workload regardless of vendor," and I think that assessment is correct. Real-time quality control at
millisecond tolerances is a genuinely poor fit for application-layer encryption.

Wright was explicit that a performance fix from us would not change this decision. TerraForge has already
begun implementing the storage-layer approach. This subscription should be treated as lost.

### On DataFlow seat reduction

Mueller went straight to utilisation. TerraForge is running 110 active users against 250 licensed seats
as of March — 44%.

He asked me directly whether I disputed the figure. I did not; it matches our telemetry.

His argument was that TerraForge has been paying for 140 unused seats for several months, and that the
underuse is a consequence of platform reliability rather than a change in TerraForge's needs. Specifically:

- Third-shift operations staff have stopped using the platform because of the recurring overnight ETL
  failures (CASE-009, open since March 5). They rely on manual extracts.
- The quality engineering group reverted to a legacy on-premises system after the December 3 data loss
  event and has not migrated back.

Mueller's framing: "We are not reducing because we need less. We are reducing to match what your platform
is actually able to deliver to us."

That is a difficult argument to counter on the facts.

---

## The In-House Build Proposal

I asked Mueller directly about the internal build proposal referenced at the Q1 review. He was open about
it.

TerraForge's internal data engineering team — eleven people — has produced a proposal to replace DataFlow
Platform with an internally maintained pipeline on open-source components. Estimated run-rate is $310,000
annually against our $336,000 for DataFlow. The proposal cites the December data loss and the recurring
third-shift failures as primary justification.

The board reviews it in **May 2025**, ahead of the June 30 renewal.

Mueller's own view was more nuanced than I expected. He said he is "not persuaded" by the internal
estimate and expects it understates maintenance cost. He also said that if he takes the proposal to the
board and the board asks why TerraForge should continue paying a vendor that lost their quality records,
he does not currently have a good answer.

Wright was more sceptical of the internal proposal than Mueller. He noted TerraForge would lose the
connector ecosystem, vendor support, and roughly two engineers' worth of capacity to maintenance. He did
not, however, defend our reliability record at any point in the call, and when Mueller asked him directly
whether the platform had been reliable, he said "no."

---

## The December Data Loss

Mueller raised this unprompted, as he has in every conversation since December.

His specific grievance is not the loss itself but the remedy. TerraForge received $7,200 in SLA credits
for December. The event cost them approximately 40 staff hours of manual inspection, required written
disclosure to two automotive customers, and created a permanent gap in their ISO 9001 quality records.

Mueller: "You compensated us for downtime. We did not have downtime. We had our records destroyed and
were paid for an outage that did not happen."

He confirmed TerraForge's legal team reviewed the contract in January and found no data loss provision.
He was not threatening litigation and said so explicitly. His point was narrower and, I think, more
damaging: the contract does not contemplate the category of harm TerraForge actually suffered.

I had no adequate response to this. I acknowledged the gap and committed to raising it internally.

---

## Assessment

The 26% reduction should be treated as the baseline outcome, not the downside case. Attempting to defend
250 DataFlow seats at 44% utilisation will not succeed and will consume credibility we need for the May
board review.

SecureVault Pro is lost. Wright's storage-layer encryption reasoning is technically sound and
implementation has started. Continuing to contest it would signal that we do not understand their
workload.

The real exposure is not the $240,000 reduction — it is the May board review. If the board approves the
in-house build, we lose DataFlow entirely at the June renewal, taking the full $920,000. The reduction
Mueller has proposed is, viewed correctly, the outcome in which we retain the account.

The single most useful lever available is CASE-009, the third-shift ETL failures. It is open, it is
costing TerraForge roughly two analyst hours daily, and it is one of the two justifications cited in the
in-house proposal. Resolving it before May is the only concrete reliability proof point we can produce in
time, and it directly removes a line item from the document the board will read.

Wright is a viable internal ally but is not currently equipped. He is sceptical of the internal build on
TCO grounds but has no analysis to support that scepticism. Giving him a credible total cost model —
including maintenance headcount and connector development — is the highest-leverage thing we can do
before May.

---

## Actions

| Action | Owner | Due |
|--------|-------|-----|
| Open case to record formal scope reduction request | Michael Torres | Mar 18 (done — CASE-010) |
| Escalate to VP Customer Success and VP Sales — board review May | Michael Torres | Mar 19 |
| Prioritise CASE-009 third-shift ETL failures as top engineering item | Platform Eng | Mar 28 |
| Build TCO counter-analysis vs. in-house build; brief Wright | Michael Torres / Solutions | Apr 11 |
| Concede SecureVault Pro cancellation; model retention scenarios for DataFlow only | Deals Desk | Apr 4 |
| Propose multi-year term in exchange for accepting seat reduction | Michael Torres | Apr 18 |
| Request executive session — our COO to Hans Mueller, before May board | Michael Torres | Mar 25 |
| Raise contractual data loss remedy gap with Legal and Product | Michael Torres | Mar 21 |

---

*Executive session to be requested before the May board review. Next commercial discussion targeted for week of April 21.*
