# Customer Meeting Notes
## Meridian Healthcare Systems — Escalation Call

**Document Type:** Meeting Notes
**Customer:** Meridian Healthcare Systems (CUST-001)
**Meeting Type:** Customer-requested escalation call
**Date:** March 12, 2025
**Duration:** 45 minutes
**Attendees (Customer):** Lisa Patel (Director of Data Platforms), Marcus Webb (VP Infrastructure)
**Attendees (Vendor):** Sarah Chen (CSM), Alex Rivera (Technical Account Manager)
**Notes By:** Sarah Chen
**Circulation:** VP Customer Success, VP Engineering

---

## Purpose

Lisa Patel requested this call at short notice on March 11. The stated agenda was "renewal position and
outstanding technical commitments." In practice the call was used by Meridian to communicate a set of
conditions for renewal.

This was not a hostile conversation. Both Patel and Webb were professional and, at points,
sympathetic. It was nonetheless the clearest statement of churn risk we have received on this account.

---

## Key Discussion Points

### Renewal position

Patel opened by confirming that the renewal, due March 31, will not be signed by that date. Meridian
intends to request a short bridge extension. She was explicit that this is not a negotiating tactic:
Meridian's procurement process now requires a competitive evaluation for any renewal above $1.5M where
the incumbent has recorded repeated SLA breaches. That evaluation is scheduled for the week of April 7
and cannot be waived.

Webb added that he does not personally expect the competitive evaluation to produce a better technical
option, and said "you are still probably the right platform, but I can no longer be the person who says
that without evidence."

I read this as genuine. Webb has been our strongest internal advocate and this was the first call where
he declined to defend the platform.

### The reliability record

Webb walked through the six-month SLA record from his own tracking, not ours. His figures matched ours.
He noted six consecutive months of breach and made the point that the trend is not improving in a way
that is visible to him — March at 99.89% is better than January at 99.65%, but still below the 99.95%
commitment.

His summary: "Six months is no longer a bad patch. Six months is the service level."

He raised the connection reaper failure from the January 8 outage again, unprompted. This is the third
separate occasion on which he has raised it. His concern is specifically that a safety mechanism failed
and reported healthy. He asked directly whether we had audited for other instances of the same pattern.

Alex confirmed that we had, and that four additional instances were identified and corrected under
corrective action CA-5. Webb's response was that this was "the right answer, and it would have been a
much better answer in January." Fair.

### Adoption decline

Patel raised adoption before we did, which was notable. She has the figures: 245 active users against
500 licensed seats as of March.

She was direct about the cause and about the consequence. Two clinical departments built manual
workarounds during the January outage and have not returned. She has not instructed them to return
because, in her words, "I cannot ask a clinical team to trust a system that took their records offline
during admissions."

The consequence is commercial. Meridian's finance function has flagged the 255 unused seats. Patel said
the finance argument for a seat reduction is now "unanswerable" and that she is not going to try to
answer it.

### Executive sponsor

I raised Dr. Hayes's absence from the last three business reviews and our two unanswered outreach
attempts.

Patel's answer was uncomfortable but useful. Dr. Hayes has not disengaged from the platform decision —
he has delegated it to Patel and Webb with an instruction to "resolve or replace." He is not attending
reviews because he considers the operational relationship to be below his threshold for direct
involvement until a decision is reached.

Webb added that Dr. Hayes would attend a session with our VP of Engineering if one were offered, but
that he would not attend another business review.

This changes my read on the sponsor situation. This is not apathy. It is an executive who has set a
decision gate and is waiting for it to be reached.

---

## Meridian's Stated Renewal Conditions

Patel set these out explicitly and asked that they be recorded and circulated internally on our side.

1. **A written reliability remediation plan** with named engineering owners and committed dates. Not a
   summary of corrective actions already taken — a forward plan.
2. **Resolution of the CloudSync replication lag** (open since February 15). Patel noted this is now the
   longest-running open issue on the account and touches HIPAA data residency. Her compliance officer has
   been notified internally and has asked for a resolution date.
3. **Delivery commitment on HIPAA audit log enhancement** (requested March 10). Patel restated that this
   is a renewal condition, not a feature request. Meridian has a new internal compliance requirement for
   granular PHI access logging and cannot satisfy it with current platform capability.
4. **An executive session between Dr. Hayes and our VP of Engineering**, to take place before any renewal
   is signed.

She did not present pricing as a condition. When I asked whether the proposed reduction from $1.85M to
$1.65M was firm, she said the figure "reflects the seats we actually use" and that Meridian would discuss
pricing after the four conditions above were addressed.

---

## Assessment

The account is at critical risk but is not lost, and the shape of the risk is now much clearer than it
was at the Q1 review.

What is encouraging: Meridian is telling us precisely what they need. Four specific, actionable
conditions with no pricing demand attached. Webb still believes we are technically the right platform.
Dr. Hayes is available for an executive session. None of that would be true of an account that had
already decided to leave.

What is serious: the competitive evaluation will happen regardless, the seat reduction is effectively
conceded, and we are relying on a customer whose clinical teams have independently stopped using the
product. Even a successful renewal is likely to be at reduced value with a shorter term.

The CloudSync replication lag is the single most urgent item. It has been open twenty-five days, it is
the only issue with a compliance dimension, and it is the one condition where continued delay actively
worsens our position rather than merely failing to improve it.

---

## Actions

| Action | Owner | Due |
|--------|-------|-----|
| Escalate to VP Customer Success and VP Engineering with these conditions | Sarah Chen | Mar 13 |
| Resolution date for CloudSync replication lag (CASE-003) | Alex Rivera / Platform Eng | Mar 17 |
| Draft written reliability remediation plan for Meridian | Alex Rivera | Mar 21 |
| Roadmap position and indicative date for HIPAA audit log enhancement (CASE-005) | Product | Mar 24 |
| Propose executive session — VP Engineering to Dr. Hayes | Sarah Chen | Mar 19 |
| Prepare three-month bridge extension paperwork | Sarah Chen / Deals Desk | Mar 26 |
| Remove Meridian from the healthcare reference list until further notice | Sarah Chen | Mar 13 |

---

*Follow-up call scheduled March 26, 2025. Bridge extension to be presented at that call.*
