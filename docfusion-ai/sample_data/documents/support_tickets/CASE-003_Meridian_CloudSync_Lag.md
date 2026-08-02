# Support Ticket Thread — CASE-003
## CloudSync Replication Lag Exceeding SLA — Meridian Healthcare Systems

**Document Type:** Support Ticket Thread
**Case ID:** CASE-003
**Customer:** Meridian Healthcare Systems (CUST-001)
**Subject:** CloudSync replication lag exceeding 6 hours
**Severity:** P2
**Status:** IN_PROGRESS
**Category:** Performance
**Assigned To:** Priya Sharma
**Escalated:** Yes
**Opened:** February 15, 2025, 10:00 UTC
**Age at last update:** 32 days
**Compliance Flag:** HIPAA data residency exposure

---

## Original Report

**From:** Lisa Patel, Director of Data Platforms, Meridian Healthcare Systems
**Date:** February 15, 2025, 10:00 UTC

> Opening this as P2 but flagging that it has a compliance dimension that may warrant higher.
>
> Our CloudSync multi-region replication has been running at a lag of between four and seven hours since
> at least February 11. Our contracted replication target is 15 minutes. I have attached lag measurements
> from our own monitoring covering the last four days.
>
> The reason this matters beyond the SLA number: Meridian operates under HIPAA data residency
> requirements that oblige us to maintain a synchronised replica within a defined geography for continuity
> purposes. A sustained multi-hour lag means that if we lost the primary region we would be recovering to
> a state that is potentially seven hours stale. Our compliance officer's position is that this may
> constitute a failure to maintain adequate continuity controls for PHI.
>
> I need two things: a resolution, and a written statement of the lag we have actually been running at
> since February 11, because I am going to be asked for it.

---

## Response Thread

**From:** Priya Sharma, Compliance Solutions Architect
**Date:** February 15, 2025, 13:20 UTC

> Lisa, acknowledged. I agree the compliance dimension is material and I have flagged this internally as
> escalated rather than leaving it as a standard P2.
>
> Confirming from our side: your tenant's replication lag has averaged 5h 12m since February 11, with a
> peak of 7h 04m on February 13. Your configured target is 15 minutes. I will provide this as a formal
> written statement with per-hour measurements once I have it validated by platform engineering.
>
> Initial investigation points to replication queue contention rather than a network or capacity issue.
> Your tenant shares a replication worker pool with other tenants in the same region, and one of those
> tenants began a large historical backfill on February 10. Your replication is being starved behind that
> workload.
>
> Immediate mitigation options I am pursuing:
> 1. Deprioritise the backfill workload — requires the other tenant's agreement.
> 2. Move your tenant to a dedicated replication worker pool — requires capacity provisioning.
>
> I will update by end of day February 17.

---

**From:** Priya Sharma
**Date:** February 18, 2025, 09:45 UTC

> Update. The backfill workload was deprioritised on February 17 at 14:00 UTC. Lag has improved but not
> resolved — currently averaging 2h 18m against your 15-minute target.
>
> The residual lag indicates the shared pool is undersized for the combined tenant load in this region,
> independent of the backfill. This is a capacity problem, not a scheduling problem, and it means the
> issue would have surfaced eventually without the backfill trigger.
>
> Dedicated worker pool provisioning has been requested. Platform engineering estimate is 10 to 15
> business days because it requires new capacity in the region rather than reallocation of existing
> capacity.
>
> I recognise this is not a satisfactory timeline given the compliance exposure. I am escalating for
> expedited capacity allocation.

---

**From:** Lisa Patel
**Date:** February 18, 2025, 15:30 UTC

> Priya, I appreciate the directness of the diagnosis. Two things.
>
> First, ten to fifteen business days takes us to approximately March 11. That means we will have been
> running outside our continuity control for a month. I need you to understand that I have to report that
> duration to our compliance officer, and the duration is now itself the problem rather than the peak lag
> figure.
>
> Second, and this is the part I want on the record: you have told me the shared pool is undersized for
> combined tenant load independent of the backfill. That means this was going to happen regardless. We are
> paying for a 15-minute replication target on a platform where the capacity to deliver it was not
> provisioned. I would like that reflected in the written statement.
>
> Please continue to update me at least twice weekly.

---

**From:** Priya Sharma
**Date:** February 25, 2025, 11:00 UTC

> Update. Capacity request approved but scheduled for the standard provisioning cycle. Current estimate
> for dedicated pool availability is March 14.
>
> Interim position: lag is stable at 1h 45m to 2h 30m. This is materially better than the 7h peak but
> remains approximately 8x your contracted target.
>
> On your second point from February 18 — that is a fair characterisation and I will not dispute it in the
> written statement. The shared pool was sized against forecast load that has been exceeded. I have raised
> internally that residency-constrained tenants should not share replication capacity with unconstrained
> tenants, because the failure mode has compliance consequences that ordinary tenants do not face. That is
> a design position, not a commitment, but I wanted you to know it has been raised.

---

**From:** Lisa Patel
**Date:** March 12, 2025, 16:00 UTC

> Priya — raising this in our escalation call today. Recording here for the case record.
>
> This case is 25 days old. It is the longest-running open issue on our account. It is the only open issue
> with a compliance dimension. And the resolution date has moved from "end of February" to March 11 to
> March 14.
>
> Resolution of this case is now one of four conditions Meridian has set for renewal. I have communicated
> that to Sarah Chen. I want it recorded here as well so there is no ambiguity about the commercial
> significance.

---

**From:** Priya Sharma
**Date:** March 17, 2025, 10:30 UTC

> Lisa, update and an apology for the date movement.
>
> Dedicated replication worker pool provisioning completed March 16. Your tenant was migrated to the
> dedicated pool at 22:00 UTC March 16.
>
> Current lag measurements since migration: averaging 11 minutes, peak 19 minutes. This is within your
> 15-minute target on average with occasional excursions. Platform engineering is tuning worker
> concurrency to eliminate the excursions.
>
> I am not closing this case until we have seven consecutive days within target, and I will provide the
> written statement covering February 11 to March 16 by March 21 as requested.

---

**From:** Lisa Patel
**Date:** March 17, 2025, 14:15 UTC

> Understood, and I appreciate you holding the case open until you have seven clean days rather than
> closing on the first good measurement. That is the right call and it is noted.
>
> The written statement is still required. My compliance officer needs it for our own records regardless of
> the resolution.

---

## Current Status

**As of March 19, 2025:** Case remains IN_PROGRESS pending seven consecutive days within target.
Measurements since March 16 migration are within target on average. Written compliance statement due
March 21.

**Root cause:** Shared replication worker pool undersized for combined tenant load. Triggered by an
unrelated tenant's historical backfill on February 10, but the underlying capacity shortfall was
pre-existing.

**Resolution:** Migration to dedicated replication worker pool, completed March 16, 2025.

**Total open duration to mitigation:** 29 days.

---

## Internal Notes — Not Customer Visible

Three things worth recording for account management.

The duration is the damage here, not the peak lag. Patel said this explicitly on February 18 and repeated
it on March 12. A seven-hour lag resolved in three days would have been a routine P2. The same lag
unresolved for a month became a renewal condition. Our provisioning cycle, not our engineering, is what
converted this into a commercial problem.

Priya's February 25 concession — that the shared pool was undersized independent of the trigger — was
correct and honest, and Patel used it immediately and effectively. It is now in the case record and will
appear in Meridian's compliance documentation. I do not think it was the wrong thing to say, but it should
be understood that it has been repurposed as evidence.

The design point Priya raised internally is worth pursuing beyond this account. Residency-constrained
tenants sharing replication capacity with unconstrained tenants means an unrelated customer's backfill can
create a compliance exposure for a healthcare or financial services customer. Nexus Financial Group has
the same architecture. This is a latent version of the same problem on a $2.1M account.

---

*Case CASE-003. Escalated. Compliance flag active. Linked to renewal conditions communicated March 12, 2025.*
