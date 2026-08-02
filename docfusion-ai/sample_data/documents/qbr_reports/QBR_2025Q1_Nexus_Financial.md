# Quarterly Business Review
## Nexus Financial Group

**Document Type:** Quarterly Business Review
**Customer:** Nexus Financial Group (CUST-003)
**Quarter:** Q1 2025 (January – March)
**Prepared By:** Sarah Chen, Customer Success Manager
**Date:** March 20, 2025
**Attendees (Customer):** David Kim (Head of Data Governance), Victoria Ashworth (Chief Risk Officer)
**Attendees (Vendor):** Sarah Chen (CSM), Alex Rivera (Technical Account Manager), Priya Sharma (Compliance Solutions Architect)

---

## 1. Executive Summary

Nexus Financial Group's relationship with the platform is not primarily a reliability story — uptime
has been broadly acceptable — but a compliance and regulatory exposure story. Two incidents this
quarter created direct regulatory risk for a firm operating under FCA supervision, and the Chief Risk
Officer has now become personally involved in the account.

On January 28 our CloudSync product was found to be replicating EU personally identifiable information
into a US-East region, a GDPR data residency violation. On February 20 a SecureVault Pro scheduled
encryption key rotation failed silently, leaving keys unrotated for 45 days beyond Nexus's stated
policy. Separately, on February 10 a regulatory audit export for an 18-month transaction history timed
out repeatedly, five business days before an FCA deadline.

Victoria Ashworth's position, stated directly: "We are a regulated institution. A silent failure in
key rotation is not a bug, it is a control failure that I have to report." She confirmed that Nexus's
internal audit function has opened a file on the platform, and that the contract's early termination
clause covering material compliance failures is being reviewed by Nexus's legal team.

Adoption and usage remain healthy, and the platform is deeply embedded in Nexus's operations. This is
not an account that wants to leave. It is an account where a governance failure could force a
departure regardless of satisfaction.

**Overall assessment: high risk, driven by compliance exposure rather than dissatisfaction or
competitive pressure.**

---

## 2. Compliance Incidents

### GDPR data residency violation — January 28

CloudSync Enterprise was detected replicating EU-resident PII into the US-East region. The exposure
window was approximately eighteen hours before detection and remediation. Root cause was a failover
configuration that did not respect region pinning constraints.

David Kim's team identified the violation, not our monitoring. This point was raised twice and matters
significantly: Nexus discovered a compliance breach in our product before we did. Ashworth noted that
this materially weakens any argument that the platform's controls are adequate for regulated workloads.

Nexus has filed an internal incident record. Under GDPR they have assessed the event as not requiring
supervisory authority notification, on the basis that the data did not leave our processing environment
and was deleted within the exposure window. Ashworth was clear that this assessment was marginal and
that a longer window would have triggered a mandatory notification.

### Silent key rotation failure — February 20

SecureVault Pro's scheduled encryption key rotation failed without raising an alert. Keys remained
unrotated for 45 days beyond Nexus's 90-day policy. Resolution took five days once identified.

The severity here is the silence, not the failure. Ashworth stated that Nexus's control framework
depends on the assumption that automated controls either succeed or alert on failure. A control that
fails silently invalidates the framework. Nexus's internal audit has requested evidence of monitoring
coverage for all automated security functions in the platform — a request we cannot currently satisfy
in full.

### FCA audit export timeout — February 10

An 18-month transaction history export required for an FCA audit timed out repeatedly. Resolution took
39 hours of active work, completing with two business days remaining before the regulatory deadline.

Kim acknowledged that the deadline was met and that our engineering response was strong. He also noted
that Nexus had to allocate three staff to contingency preparation for a manual extract, and that the
firm will not accept that risk position again.

---

## 3. Performance and Reliability

Uptime against a 99.99% target has been mixed: 99.99% in October, 99.98% in November, 99.995% in
December, then a drop to 99.92% in January before recovering to 99.96% and 99.97% in February and
March. Four of six months recorded a technical breach, though the absolute impact was modest apart
from January.

One open performance issue is commercially relevant. InsightIQ dashboards serving the trading floor
are loading in 12 to 15 seconds against a 2-second requirement. This has been open since March 8. Kim
noted that trading operations have implemented a workaround using cached extracts, which reintroduces
staleness into a use case where staleness has direct financial consequences. This is not yet an
escalation but was flagged as a "watch item that will become an escalation if it persists into Q2."

---

## 4. Adoption and Commercial Position

Adoption is genuinely strong and should be recognised as such in any internal risk assessment. Nexus
runs 800 seats each of InsightIQ Analytics and SecureVault Pro, and 400 seats of CloudSync Enterprise,
totalling $2.1M ARR — the second-largest account in the portfolio. The platform supports regulatory
reporting, trading analytics, and firm-wide data governance. Displacement cost for Nexus would be
substantial.

The contract runs to November 30, 2025. The renewal record is marked AT_RISK with proposed ARR held
flat at $2.1M. Neither downsell nor expansion is currently in discussion, which is itself notable for
an account of this size and tenure — Nexus has paused all expansion conversations pending resolution
of the compliance items.

NPS stands at 5 and the health score at 41. The NPS figure is comparatively better than other at-risk
accounts because operational users are broadly satisfied. The risk is concentrated entirely in the
governance and risk function.

---

## 5. Risks

- **Early termination clause exposure — high.** Nexus legal is actively reviewing whether the
  compliance incidents constitute a material failure. This is the single most serious risk in the
  portfolio by contract value at $2.1M.
- **Regulatory escalation — medium.** If the FCA examines Nexus's vendor controls and finds the silent
  key rotation failure, we become a named third-party control weakness in a supervised firm's
  examination. The reputational consequence extends beyond this account.
- **Expansion freeze — confirmed.** All growth conversations are paused. Opportunity cost this year is
  estimated at $300K to $400K across AutoML Studio and additional CloudSync capacity.
- **Trading floor latency — medium and rising.** Currently a watch item. Will escalate if unresolved
  in Q2.
- **Sector reference risk.** Nexus is our flagship financial services account in EMEA. A compliance-
  driven departure would be materially harder to explain to prospects than a competitive loss.

---

## 6. Recommended Actions

1. Treat this as a compliance escalation, not a customer satisfaction issue. Route to the VP of
   Engineering and the Chief Information Security Officer, not solely through Customer Success.
2. Deliver a monitoring coverage attestation for all automated security controls in SecureVault Pro.
   Nexus internal audit has requested this and it is the concrete artifact that would close the most
   serious open item. If coverage gaps exist, disclose them with a remediation timeline rather than
   allowing Nexus to discover them.
3. Provide a written root cause analysis for both the GDPR replication event and the key rotation
   failure, at a standard suitable for submission to a regulator. Nexus will be asked for these by
   their own auditors.
4. Fix region pinning enforcement in CloudSync failover paths. The GDPR event was a design gap, not a
   transient fault, and any recurrence would almost certainly trigger the termination clause review to
   conclude against us.
5. Resolve the trading floor dashboard latency before the end of Q2. This is the item most likely to
   convert a governance-only risk into a broad-based dissatisfaction risk.
6. Schedule an executive session between Victoria Ashworth and our CISO. Ashworth is a risk officer,
   and the appropriate counterpart is a security executive who can speak to control design.
7. Do not attempt commercial remedies. Ashworth explicitly declined a discussion of service credits
   during this review, stating that "credits do not resolve a control finding." Offering financial
   compensation would signal a misunderstanding of the objection.
8. Resume expansion conversations only after the monitoring attestation is delivered. Raising
   expansion prematurely would be poorly received.

---

*Next review scheduled: April 17, 2025. CISO-to-CRO executive session to be scheduled within two weeks.*
