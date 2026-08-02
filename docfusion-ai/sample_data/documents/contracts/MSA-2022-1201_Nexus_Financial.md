# Master Services Agreement — Extract
## Nexus Financial Group

**Document Type:** Contract (Service Level and Remedies Extract)
**Customer:** Nexus Financial Group (CUST-003)
**Agreement Reference:** MSA-2022-1201-NFG
**Effective Date:** December 1, 2022
**Expiry Date:** November 30, 2025
**Customer Tier:** PLATINUM
**Governing Law:** England and Wales
**Regulatory Context:** FCA-supervised entity. UK GDPR and EU GDPR obligations. Data Processing Agreement in force (DPA-2022-1201-NFG).

> **Note:** This is an extract covering service levels, remedies, compliance obligations, and termination
> provisions. It is not the complete agreement. Sections not relevant to service delivery and account
> management have been omitted.

---

## Schedule A — Subscribed Services

| Product | Licensed Seats | Monthly Fee |
|---------|----------------|-------------|
| InsightIQ Analytics | 800 | $99,200 |
| SecureVault Pro | 800 | $76,000 |
| CloudSync Enterprise | 400 | $170,000 |
| **Total** | | **$345,200** |

Annual Recurring Revenue: **$2,100,000** (inclusive of contracted annual adjustments).

Second-largest account by contract value in the portfolio.

---

## Schedule B — Service Level Commitments

### B.1 Availability

Provider commits to a monthly availability of **99.99%** for each Subscribed Service, measured per calendar
month, excluding Scheduled Maintenance as defined in Section B.6.

99.99% availability permits approximately **4.4 minutes** of unplanned unavailability per 30-day month. This
is the highest availability commitment in the customer portfolio and reflects Nexus's trading floor
dependency.

### B.2 Incident Response

| Severity | Definition | Response Target | Update Cadence |
|----------|------------|-----------------|----------------|
| P1 | Complete loss of service or data integrity failure affecting production | **10 minutes** | Every 30 minutes |
| P2 | Material degradation or partial loss of function | **30 minutes** | Every 2 hours |
| P3 | Minor degradation with workaround available | 4 business hours | Daily |
| P4 | Enquiry, feature request, or cosmetic defect | 1 business day | As required |

### B.3 Dashboard Query Performance

For InsightIQ Analytics dashboards designated by Customer as **Trading Critical**, Provider commits to a
p95 query response time not exceeding **2 seconds**.

> **Account management note:** CASE-014 concerns Trading Critical dashboards loading in 12–15 seconds
> against this 2-second commitment, open since March 8, 2025. This is a direct breach of Section B.3.
> Trading operations have implemented a cached-extract workaround which reintroduces data staleness into a
> use case where staleness has financial consequences. David Kim has described this as a "watch item that
> will become an escalation if it persists into Q2." Section B.3 breaches attract credits under Section C.3.

### B.4 Automated Security Control Assurance

Where Provider operates automated security controls on Customer's behalf, including encryption key
rotation, certificate renewal, and access review, Provider shall:

(a) execute such controls in accordance with the schedule configured by Customer;
(b) **alert Customer within four (4) hours of any failure of such control to execute successfully**; and
(c) maintain monitoring sufficient to detect non-execution as well as failed execution.

> **Account management note — material.** CASE-013 concerns a SecureVault Pro scheduled encryption key
> rotation that failed **silently** on or before February 20, 2025, leaving keys unrotated for 45 days
> beyond Customer's configured 90-day policy. No alert was raised.
>
> This is a breach of Section B.4(b) and Section B.4(c). Subsection (c) is the significant one: it obliges
> Provider to detect *non-execution*, not merely failed execution. Our monitoring verified process liveness
> rather than functional completion, which is precisely the gap subsection (c) exists to close.
>
> Nexus internal audit has requested evidence of monitoring coverage for all automated security controls.
> **We cannot currently satisfy that request in full.** Victoria Ashworth's position that Nexus's control
> framework is invalidated by a silently failing control is well-founded under this Section.

### B.5 Data Residency

Provider shall maintain all Customer Data, including all replicas, backups, derived data, and data in
transit, exclusively within the regions designated in Schedule D. Provider shall not transfer Customer Data
outside designated regions under any circumstance, **including automated failover, disaster recovery, or
capacity management operations**.

Provider shall maintain continuous monitoring of residency compliance and shall alert Customer within two
(2) hours of any divergence between actual data location and designated regions.

> **Account management note — material.** INC-2025-0128 concerns CloudSync replicating EU-resident PII to
> US-East for approximately eighteen hours on January 27–28, 2025.
>
> The express inclusion of "automated failover" in Section B.5 removes any argument that the failover path
> was outside the scope of the residency obligation. The clause was drafted to cover exactly this scenario.
>
> The second paragraph is equally material: Provider was obliged to maintain continuous residency monitoring
> and alert within two hours. **No monitoring existed. The violation was detected by Nexus's own quarterly
> attestation query 18 hours after it began, and reported to us by the customer.** This is a breach of both
> limbs of Section B.5.

### B.6 Scheduled Maintenance

Minimum **72 hours** advance written notice. Excluded from availability calculations. Data submitted during
maintenance shall be buffered and processed without loss.

---

## Schedule C — Service Credits

### C.1 Availability Credits

| Monthly Availability | Credit |
|----------------------|--------|
| 99.95% – 99.989% | 5% |
| 99.90% – 99.949% | 10% |
| 99.50% – 99.899% | 20% |
| Below 99.50% | 30% |

### C.2 Response Time Credits

Failure to meet the P1 response target on more than one occasion in a calendar month attracts a credit of
10% of the monthly fee for the affected Service.

### C.3 Performance Credits

Failure to meet the Trading Critical query performance commitment in Section B.3, sustained for more than
five (5) business days in a calendar month, attracts a credit of 10% of the monthly fee for InsightIQ
Analytics.

### C.4 Credit Cap

Total credits in any calendar month shall not exceed **40%** of the monthly fee for the affected Service.

### C.5 Credits Not Sole Remedy

> **Account management note — material.** Unlike the Meridian agreement, this Agreement does **not** contain
> a provision making service credits the sole and exclusive remedy. Nexus retains all rights and remedies at
> law and under Schedule E in addition to credits.
>
> This is a materially weaker position for Provider. It also explains Victoria Ashworth's conduct: she
> declined a commercial discussion of credits during the Q1 review, stating that "credits do not resolve a
> control finding." She is not negotiating for compensation because compensation is not her remedy of
> interest. Her remedy of interest is under Section E.3.

---

## Schedule D — Data Residency Designation

Customer Data shall be maintained exclusively within:

- **Primary:** EU-West (Ireland)
- **Designated Replica:** EU-Central (Frankfurt)

No transfer outside the European Economic Area or the United Kingdom is authorised under any circumstance.

Provider acknowledges that Customer Data includes personal data subject to UK GDPR and EU GDPR, and that
Customer is a data controller with obligations under Articles 32 to 34 that depend on Provider's compliance
with this Schedule.

---

## Schedule E — Term and Termination

### E.1 Term

Initial term of thirty-six (36) months from the Effective Date, expiring November 30, 2025.

### E.2 Termination for Persistent Service Failure

Customer may terminate without penalty on thirty (30) days written notice where Provider has failed to meet
the availability commitment in Section B.1 in three (3) or more consecutive calendar months.

> **Account management note:** Availability against the 99.99% target: Oct 99.99% (met), Nov 99.98%
> (breach), Dec 99.995% (met), Jan 99.92% (breach), Feb 99.96% (breach), Mar 99.97% (breach).
>
> January, February and March 2025 constitute **three consecutive months** of breach. The condition in
> Section E.2 is satisfied as of March 31, 2025.
>
> Nexus therefore holds a termination right under Section E.2 in addition to the compliance route under
> Section E.3. Neither has been exercised.

### E.3 Termination for Material Compliance Failure

Customer may terminate immediately upon written notice where Provider has committed a material breach of
Schedule D (Data Residency), Section B.4 (Automated Security Control Assurance), or the Data Processing
Agreement, **and Customer's regulatory obligations are thereby prejudiced**. No cure period applies where
the breach has already occurred and cannot be undone.

> **Account management note — this is the central contractual risk in the portfolio.**
>
> Nexus legal commenced review of this provision following INC-2025-0128 and CASE-013. Two candidate
> breaches exist:
>
> 1. **Schedule D / Section B.5** — the GDPR residency violation. The breach occurred and cannot be undone;
>    no cure period applies. Nexus was required to conduct an Article 33 assessment, which prejudiced their
>    regulatory position irrespective of the outcome.
> 2. **Section B.4** — the silent key rotation failure. Nexus internal audit has an open file. Provider
>    cannot produce the monitoring coverage evidence requested.
>
> Contract value at risk: **$2,100,000**.
>
> The determination has not been communicated. The absence of any commercial demand from Nexus is
> consistent with a customer weighing a termination right rather than seeking remediation — which is the
> opposite of the Meridian pattern, where four explicit remediation conditions were presented.

### E.4 Termination for Convenience

Not available during the initial term.

---

## Schedule F — Compliance Obligations

### F.1 Data Processing

Provider acts as processor. Bound by DPA-2022-1201-NFG.

### F.2 Regulatory Cooperation

Provider shall cooperate fully with any FCA enquiry concerning Customer's use of the Services and shall
provide requested information within **five (5) business days**.

> **Account management note:** If the FCA examines Nexus's third-party controls and identifies the silent
> key rotation failure, Provider becomes a named third-party control weakness in a supervised firm's
> examination. The reputational consequence extends well beyond this account.

### F.3 Incident Notification

Provider shall notify Customer within **twelve (12) hours** of becoming aware of any unauthorised access to,
disclosure of, loss of, or unauthorised transfer of Customer Data.

> **Account management note:** Notification for INC-2025-0128 was compliant only because the clock started
> when Nexus told us. Had our own monitoring detected the violation at 22:50 on January 27, the 12-hour
> obligation would have expired at 10:50 on January 28 — before Nexus contacted us at 16:45. The
> notification obligation was met by accident of our own detection failure.

### F.4 Right to Audit

Customer may audit Provider's controls twice per contract year on thirty days notice, and **without notice**
following any incident affecting Customer Data.

> **Account management note:** Nexus internal audit has an open file and has already requested monitoring
> coverage evidence under this provision. A formal without-notice audit is a plausible next step and should
> be planned for.

### F.5 Sub-processor Restrictions

No new sub-processor may be engaged without thirty days prior written notice and Customer's right to object.

---

## Schedule G — Fees and Adjustment

### G.1 Annual Adjustment

Fees increase by 3% on each anniversary of the Effective Date.

### G.2 Seat Reduction

No reduction during the initial term. Negotiable at renewal.

### G.3 Expansion Pricing

Additional seats within the initial term are priced at the then-current rate less 15%, in recognition of
the initial commitment volume.

> **Account management note:** Nexus has paused all expansion discussions pending resolution of compliance
> items. Estimated deferred ARR is $300,000–$400,000 across AutoML Studio and additional CloudSync
> capacity, at the favourable Section G.3 rate. Raising expansion before the monitoring attestation is
> delivered would be poorly received.

---

*Extract prepared for account management reference, March 2025. Full agreement held by Legal. Contract expires November 30, 2025 — renewal AT_RISK, see REN-003. Referred to Legal and DPO January 28, 2025.*
