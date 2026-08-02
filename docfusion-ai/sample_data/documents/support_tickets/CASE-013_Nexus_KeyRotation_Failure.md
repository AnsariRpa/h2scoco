# Support Ticket Thread — CASE-013
## Silent Encryption Key Rotation Failure — Nexus Financial Group

**Document Type:** Support Ticket Thread
**Case ID:** CASE-013
**Customer:** Nexus Financial Group (CUST-003)
**Subject:** Encryption key rotation failure
**Severity:** P2
**Status:** RESOLVED
**Category:** Bug
**Assigned To:** Carlos Mendez
**Escalated:** No (see internal notes — this classification is disputed)
**Opened:** February 20, 2025, 09:30 UTC
**Resolved:** February 25, 2025, 14:00 UTC
**Resolution Time:** 124.5 hours
**CSAT:** 3 / 5
**Compliance Flag:** Section B.4 breach — automated security control assurance

---

## Original Report

**From:** David Kim, Head of Data Governance, Nexus Financial Group
**Date:** February 20, 2025, 09:30 UTC

> Raising this as P2 but I will say up front that our Chief Risk Officer considers it more serious than that,
> and I expect this case to be referenced in a formal context.
>
> SecureVault Pro is configured to rotate our data encryption keys every 90 days. Our policy requires this
> and it is a control we attest to in our regulatory reporting.
>
> During a routine control review yesterday we established that our keys have not been rotated for 135 days.
> The scheduled rotation that should have occurred on approximately December 8 did not happen. Neither did
> the one that should have followed it.
>
> No alert was raised. No error appeared in any report available to us. The SecureVault console displays key
> rotation status as "Healthy" and shows a next-rotation date, but does not show a last-successful-rotation
> date, so there was nothing for us to notice.
>
> I want to be precise about what concerns us. It is not that a scheduled job failed — jobs fail. It is that
> it failed silently for 135 days while the platform reported healthy. Our control framework is built on the
> assumption that an automated control either executes or tells us it did not. If that assumption does not
> hold, we do not have a control, we have an expectation.
>
> I need: root cause, confirmation of whether this affected other automated controls, and a statement of what
> monitoring exists for automated security functions in the platform. The last item is being asked for by our
> internal audit function, not by me.

---

## Response Thread

**From:** Carlos Mendez, Support Engineer
**Date:** February 20, 2025, 12:15 UTC

> David, acknowledged. I have confirmed the failure from our side.
>
> Your tenant's key rotation last executed successfully on **October 6, 2024**. The scheduled rotations on
> approximately January 4 and December 8 did not execute. Your current keys are 137 days old as of today
> against your configured 90-day policy.
>
> I can also confirm your description of the console behaviour is accurate. The rotation status indicator
> reflects whether the rotation *scheduler* is running, not whether rotations have *succeeded*. That is a
> defect in the display, independent of the underlying failure, and I am raising it separately.
>
> Investigating root cause now. On your third question regarding monitoring coverage for automated security
> functions — I am escalating that internally because it is a broader question than this case and I do not
> want to give you a partial answer.

---

**From:** Carlos Mendez
**Date:** February 21, 2025, 16:40 UTC

> Root cause identified.
>
> Your tenant's rotation job requires a lock on the key metadata store to prevent concurrent rotation. On
> December 8 the job acquired the lock, began rotation, and then failed during the re-encryption phase due to
> a transient storage error. The failure path did not release the lock.
>
> Every subsequent scheduled rotation attempted to acquire the lock, failed to acquire it, and exited. The
> exit path for lock acquisition failure was written as a normal condition — the assumption being that
> failure to acquire the lock means another rotation is already in progress, which is a benign state. It
> logged at DEBUG level and did not alert.
>
> So the sequence is: one real failure in December, then 68 days of the system correctly declining to run a
> rotation it believed was already running.
>
> The original December failure did log at ERROR level. It did not alert because rotation job failures were
> configured to alert only on three consecutive failures, and from the system's perspective there was only
> ever one failure — the subsequent attempts were not failures, they were skips.

---

**From:** David Kim
**Date:** February 21, 2025, 18:05 UTC

> Carlos, thank you for the detail and for not softening it. I am going to be blunt about how this reads from
> our side.
>
> A control failed. The mechanism intended to detect repeated failure was defeated because the repeated
> failures were classified as successes. The console that we look at to verify the control reported healthy
> throughout. Every layer of assurance in this design failed simultaneously, and they failed in a way where
> each layer's failure was individually reasonable.
>
> That is the definition of a systemic control weakness rather than a bug, and it is why our CRO is treating
> it as she is.
>
> Two specific things I now need in writing:
>
> 1. Confirmation of whether the same lock-and-skip pattern exists in any other automated security control in
>    the platform. Not "we will look" — an actual answer.
> 2. The monitoring coverage statement. Our internal audit has formally requested it and I cannot defer them
>    indefinitely.
>
> Also please confirm the keys have actually been rotated now.

---

**From:** Carlos Mendez
**Date:** February 25, 2025, 14:00 UTC

> David, resolution and answers.
>
> **Keys rotated.** Stale lock released February 22. Rotation executed successfully February 22 at 03:15 UTC
> and verified. Your keys are now 3 days old. Next scheduled rotation May 23.
>
> **Lock-and-skip pattern audit.** Completed. The pattern exists in two other automated functions:
> certificate renewal and access review generation. Neither has failed on your tenant — I checked your
> specific history — but the same silent-skip behaviour would occur if they did. Both have been corrected
> with the same fix applied to key rotation: lock acquisition failure now verifies that a rotation is
> genuinely in progress before treating the skip as benign, and alerts if it is not.
>
> **Fixes applied:**
> - Lock release added to the rotation failure path.
> - Stale lock detection with automatic release after two missed scheduling windows.
> - Alerting on any rotation skipped for more than one scheduling window.
> - Console now displays last-successful-rotation date and key age alongside scheduler status.
> - Alert threshold changed from three consecutive failures to any single failure, for security controls
>   specifically.
>
> **Monitoring coverage statement.** I have to give you a partial answer and I would rather be straight with
> you than send something incomplete without flagging it. A full monitoring coverage attestation across all
> automated security controls is being prepared by our engineering organisation. It is not something I can
> produce as a support engineer. I have escalated it as a formal request with your internal audit deadline
> attached and it has been accepted. I do not have a delivery date yet.
>
> I recognise that is the item you most need and it is the one I cannot close.

---

**From:** David Kim
**Date:** February 25, 2025, 17:30 UTC

> Carlos — the engineering response has been good and the audit of the other two functions is exactly what I
> asked for. I am marking this case resolved on that basis and rating it 3, which reflects the 135-day
> exposure rather than your handling of it. Your handling was fine.
>
> The monitoring attestation remains outstanding and it is now the item our internal audit is tracking, not
> this case. It has moved above both of us.
>
> One last observation for your record. You found the same silent-skip pattern in certificate renewal and
> access review. Those did not fail on our tenant this time. I have no way to know whether they will, and no
> way to detect it if they do, until the attestation tells me what monitoring exists. That is the position we
> are in and it is why this will not close from our side when the case closes from yours.

---

## Resolution Summary

**Root cause:** Rotation job failed during re-encryption on December 8, 2024 due to a transient storage
error, without releasing its metadata store lock. All 68 subsequent scheduled rotations correctly declined to
run, interpreting the held lock as an in-progress rotation. Skips were logged at DEBUG and did not count
toward the three-consecutive-failure alert threshold.

**Exposure:** Keys unrotated for 137 days against a 90-day policy — 47 days beyond policy.

**Resolution:** Stale lock released February 22, 2025. Rotation executed and verified.

**Systemic fixes:** Lock release on failure path; stale lock auto-detection; alerting on any skipped rotation;
console display of last-successful-rotation; single-failure alert threshold for security controls. Same
pattern identified and corrected in certificate renewal and access review generation.

**Outstanding:** Monitoring coverage attestation for all automated security controls. Escalated to
engineering. No delivery date. Tracked by Nexus internal audit.

---

## Internal Notes — Not Customer Visible

**The P2 severity and non-escalated status on this case are wrong and should be corrected in the record.**

This case is a documented breach of Section B.4 of MSA-2022-1201-NFG, which obliges us to alert within four
hours of any automated security control failing to execute, and to maintain monitoring sufficient to detect
*non-execution* as well as failed execution. Both limbs were breached. The 137-day exposure is not a
degradation of service, it is a failure of a contractual control obligation on a $2.1M FCA-supervised
account.

It is also one of two silent-failure incidents on this account within a month, alongside the GDPR residency
violation (INC-2025-0128) which was likewise detected by the customer rather than by us. Victoria Ashworth
has connected the two explicitly and her stated conclusion — that Nexus's control framework is invalidated
by controls that fail silently — is well-founded under Section B.4(c). Nexus legal is reviewing the
Section E.3 termination provision, which has no cure period for breaches that have already occurred and
cannot be undone.

Three specific points for account management.

Carlos handled this well and Kim said so on the record. The candour in the February 21 root cause message and
the decision to volunteer the certificate renewal and access review findings rather than answer narrowly were
both correct, and they are the reason this closed at CSAT 3 rather than lower. He should stay on this account.

The monitoring coverage attestation is now the entire game. It is the item Nexus internal audit is tracking,
it is the evidence base for the Section E.3 determination, and we currently cannot produce it. Kim's closing
message identifies precisely why it matters: we told him the same silent-skip pattern existed in two other
security functions, which means he now knows there is a class of failure he cannot detect and we cannot
enumerate. Delivering that attestation is the single highest-value action available on a $2.1M account, and
it sits with engineering rather than with Customer Success.

Kim's final paragraph should be read carefully by anyone managing this relationship: "this will not close from
our side when the case closes from yours." The case record shows RESOLVED. The customer's position is that
nothing has been resolved. Any internal reporting that treats this account's open-issue count as reduced by
one is misreading the situation.

---

*Case CASE-013. Recorded as RESOLVED, CSAT 3. Contractual breach of Section B.4 — referred to Legal February 26, 2025. Monitoring coverage attestation outstanding with engineering. Linked to INC-2025-0128 and Nexus internal audit file.*
