# Support Ticket Thread — CASE-009
## Recurring Third-Shift ETL Failures — TerraForge Manufacturing

**Document Type:** Support Ticket Thread
**Case ID:** CASE-009
**Customer:** TerraForge Manufacturing (CUST-002)
**Subject:** Recurring ETL failures on third-shift data
**Severity:** P2
**Status:** OPEN
**Category:** Bug
**Assigned To:** Carlos Mendez
**Escalated:** No
**Opened:** March 5, 2025, 06:00 UTC
**Age at last update:** 14 days
**Commercial Flag:** Cited in customer's in-house build proposal to board (May 2025)

---

## Original Report

**From:** James Wright, Director of Industrial IT, TerraForge Manufacturing
**Date:** March 5, 2025, 06:00 UTC

> Reporting a pattern rather than a single incident, because I think the pattern is the point.
>
> Our DataFlow pipelines fail consistently between 23:00 and 05:00 local time. Not every night, but the
> large majority — I have counted 19 failures in the last 25 nights. Daytime pipelines run without issue.
>
> The practical consequence is that our third-shift production data does not land. Every morning one of my
> analysts spends roughly two hours identifying what failed and manually reprocessing it. That is ten hours
> a week of an analyst's time spent compensating for the platform.
>
> The secondary consequence is worse. My third-shift operations staff have stopped attempting to use the
> platform. They pull manual extracts from the line controllers directly because they cannot rely on the
> data being there when they start their shift. I have not instructed them to go back.
>
> I am filing this as P2 rather than P1 because there is no data loss and daytime operations are fine. But I
> want to be clear that this is the issue currently doing the most damage to our confidence in the platform,
> because it is happening every day and we have adapted around it.
>
> Failure logs from our side attached covering February 8 to March 4.

---

## Response Thread

**From:** Carlos Mendez, Support Engineer
**Date:** March 5, 2025, 11:40 UTC

> James, thank you for the pattern analysis and the log set — that is more useful than a single incident
> report would have been.
>
> Confirming from our side. I can see 19 pipeline failures in your tenant in the window you describe, all
> between 23:00 and 05:00 your local time (04:00 to 10:00 UTC). All failures are on pipelines processing
> your line controller telemetry feeds.
>
> Error signature is consistent across all 19: connection timeout to your on-premises line controller
> gateway during the extract phase. The pipelines are failing at the source connection, not during
> transformation or load.
>
> First question, and I want to establish this before we look further at our side: does anything change on
> your network or on the line controller gateway during that window? Scheduled maintenance, backup jobs,
> firewall rule changes, VPN reconnection cycles?

---

**From:** James Wright
**Date:** March 5, 2025, 14:20 UTC

> Reasonable question and I checked before filing. Nothing scheduled on the gateway in that window. The
> gateway is on a UPS and does not restart. Firewall rules are static.
>
> One thing that may be relevant: third shift is our highest-volume production period. Line controllers
> generate roughly 2.5x the telemetry volume of day shift because we run all six lines overnight versus
> four during the day.

---

**From:** Carlos Mendez
**Date:** March 7, 2025, 16:00 UTC

> James, that volume detail was the useful piece. Revised diagnosis.
>
> The failures are not network timeouts in the ordinary sense. Our extract worker opens a connection to
> your gateway, requests a batch, and waits for response. At third-shift volumes the gateway's response
> assembly is taking longer than our client-side read timeout, which is set to 300 seconds. The connection
> is being closed by us, not dropped by you.
>
> At day-shift volumes the response assembles in roughly 90 to 140 seconds, well within timeout. At
> third-shift volumes we are seeing 280 to 340 seconds, which straddles the limit. That explains why it is
> most nights but not every night.
>
> Two paths:
>
> 1. **Configuration change on our side** — increase the read timeout for your tenant's extract workers.
>    This is a tenant-level setting change. It would work but it is a workaround, and a 600-second read
>    timeout is not a good long-term position.
> 2. **Batch size reduction** — request smaller batches so response assembly stays within timeout
>    regardless of volume. This is the correct fix but it requires a change to the extract connector's
>    batching logic, which is a code change rather than configuration.
>
> I can apply option 1 today as mitigation. Option 2 needs to go to the connector engineering team.

---

**From:** James Wright
**Date:** March 7, 2025, 17:05 UTC

> Apply option 1 today please. I will take a workaround over ten hours a week of manual reprocessing.
>
> But I want option 2 tracked properly with a date, because I have been given a workaround on this platform
> before and then found eight months later that the real fix was never scheduled. I am not going to accept
> a timeout increase as the resolution of this case.

---

**From:** Carlos Mendez
**Date:** March 7, 2025, 18:30 UTC

> Read timeout increased to 600 seconds for your tenant's extract workers, effective immediately. This will
> apply from tonight's third shift.
>
> Option 2 raised with connector engineering as a defect. I will get you a tracking reference and a target
> release. I take your point on the workaround-becomes-permanent risk and I am not going to close this case
> on the configuration change.

---

**From:** Carlos Mendez
**Date:** March 12, 2025, 10:15 UTC

> Five-night update. Zero failures since the timeout increase was applied on March 7. Response assembly
> times observed between 285 and 355 seconds, so the 600-second timeout has adequate headroom.
>
> Connector engineering has accepted the batching defect. I do not yet have a target release, which I know
> is not the answer you asked for. Chasing.

---

**From:** James Wright
**Date:** March 12, 2025, 11:00 UTC

> Five clean nights is good and I have told my analyst to stop the morning reprocessing routine.
>
> I have not told third shift to go back to the platform. I want a longer run of clean nights before I ask
> them to, and frankly I want the real fix rather than the timeout. They have built a manual process that
> works and I am not going to move them twice.
>
> Still waiting on a target release date.

---

**From:** Carlos Mendez
**Date:** March 18, 2025, 09:00 UTC

> Eleven nights clean now. No failures since March 7.
>
> On the batching fix: connector engineering has scheduled it but the target is the Q3 connector release,
> which is currently indicated for August. I know that is not what you wanted to hear and I am escalating
> for earlier inclusion, because an August fix for a March defect on your account specifically is a
> difficult position to defend.
>
> Keeping the case open. Not closing on a workaround.

---

**From:** James Wright
**Date:** March 18, 2025, 13:45 UTC

> August.
>
> Carlos, I want to be straightforward with you because you have handled this case well and this is not
> aimed at you. Our board reviews a proposal in May to replace DataFlow with an internally built pipeline.
> One of the two technical justifications in that proposal is this case — recurring overnight failures. The
> other is the December data loss.
>
> When I am asked in that review whether the vendor has fixed it, my honest answer will be that the vendor
> applied a timeout workaround in March and scheduled the actual fix for August. I do not think that answer
> helps your position.
>
> I would suggest whoever you are escalating to should know that.

---

## Current Status

**As of March 19, 2025:** Case remains OPEN. Mitigation in place and effective — 11 consecutive clean
nights. Underlying connector batching defect scheduled for Q3 release (indicated August 2025). Escalation
in progress for earlier inclusion.

**Root cause:** Extract connector requests batch sizes that produce gateway response assembly times
exceeding the client-side read timeout at third-shift telemetry volumes. Volume-dependent, which is why
failures were intermittent rather than constant.

**Mitigation:** Tenant-level read timeout increased from 300s to 600s, March 7, 2025.

**Permanent fix:** Adaptive batch sizing in extract connector. Q3 connector release.

---

## Internal Notes — Not Customer Visible

This case is more commercially significant than its P2 severity suggests and should be escalated on that
basis.

Wright's March 18 message is an explicit warning. TerraForge's board reviews an in-house build proposal in
May, this case is one of two cited justifications, and Wright has told us plainly that our answer will not
survive scrutiny in that review. The account is a $920,000 ARR relationship with a confirmed $240,000
reduction request already on the table (CASE-010) and total loss possible if the board approves the build.

An August fix date is not viable. The board reviews in May. Whatever the connector release schedule says,
this needs to ship — or at minimum have a credible committed date earlier than August — before that review.
This is the only open reliability item on the account that we can still visibly resolve in time, and it is
therefore the highest-leverage engineering action available on TerraForge.

Two further observations.

The mitigation is working and Wright acknowledges it, but he has explicitly declined to migrate third-shift
staff back to the platform on the strength of a workaround. So the adoption recovery — which is what would
undermine his 44% utilisation argument for halving seats — is being withheld pending the real fix. The
commercial value of fixing this properly is therefore larger than the case itself: it is the only path to
recovering adoption before the June renewal.

Carlos has handled this case well and Wright said so. That matters on an account where trust is otherwise
depleted, and Carlos should stay on it rather than being rotated.

---

*Case CASE-009. Open. Mitigation effective. Escalation requested for pre-May fix delivery. Linked to CASE-010 scope reduction request and TerraForge board review May 2025.*
