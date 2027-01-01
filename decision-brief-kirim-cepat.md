# Decision Brief: Kirim Cepat On-Time Delivery Investigation
---

## 1. Executive Decision

**Do not switch courier partners nationwide or add internal fleet.** The Q3 on-time drop is a **real, sustained operational failure strictly isolated to Antar Jaya in Surabaya starting in Week 8**—not normal weekly noise and not a city-wide or company-wide issue.

**Immediate Action (Week 14):** Issue a formal SLA breach notice to Antar Jaya's Surabaya hub, audit their Week 8 dispatch/routing and scan-compliance changes, and temporarily reallocate **30–50% of Surabaya volume** to Kilat Express and Mitra Kirim.\
**Re-check Date & Escalation Trigger:** Re-evaluate via the weekly P-Chart on **Monday, 14 September 2026 (after 2 weeks)**. If Antar Jaya Surabaya fails to recover above **65% on-time** and **<2.0% missing-scan rate**, initiate formal partner replacement in Surabaya.

---

## 2. Locked Operational Definitions & Cost of Error

* **On-Time Delivery:** `actual_time <= promised_time` (`delay_min <= 0` minutes), reflecting the hard SLA promised at checkout.
* **Missing Delivery Scans (blank `actual_time`):** Excluded from the primary on-time rate to avoid conflating scan-compliance issues with delivery speed, but tracked separately via `missing_scan_rate` (guardrail) and stress-tested by treating all missing scans as late.
* **Week Assignment:** Anchored to `promised_time` starting Monday, 1 June 2026 (Weeks 1–13), ensuring zero nulls and preventing late orders crossing midnight from shifting weeks.
* **Cost of Error:**
  * *Type I (False Alarm):* Switching partners or adding fleet over normal weekly noise or a one-off event incurs unnecessary contract penalties, onboarding costs, and dispatch disruption.
  * *Type II (Miss):* Ignoring a real, sustained degradation leads to compounding SLA breaches, customer churn, refund/voucher costs, and brand damage.

---

## 3. Data Validation Summary

From **27,387 raw rows** loaded into BigQuery (`delivery_events_raw`), cleaning produced **27,327 unique orders** (`delivery_events_clean`) and **26,960 scanned orders** for primary SLA analysis:

* Standardized **14 inconsistent `city` labels** (casing, trailing spaces, `JKT`/`SBY`/`BDG`/`MDN`) into 4 canonical cities prior to deduplication.
* Removed **50 exact duplicates** and resolved **10 key duplicates** (`order_id` with a second scan +47 min later) by retaining the earliest `actual_time`.
* Flagged and nullified **20 invalid `distance_km` values** (`<= 0` or `999.0` km) while retaining those rows for on-time SLA calculations.
* Excluded **367 blank `actual_time` rows** from primary on-time calculations (monitored via guardrail).

---

## 4. Key Evidence (SQC P-Chart & Hypothesis Tests)

| Comparison | Metric | Baseline / Ctrl | Recent / Target | Effect Size | 95% CI | *p*-value |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **Surabaya — Antar Jaya** (Wk 8–13 vs Wk 1–7) | On-time rate (primary) | 76.7% | 36.7% | **-40.0 pp** | \[-43.4, -36.7\] pp | $2.99 \times 10^{-104}$ |
| **Surabaya — Antar Jaya** (Wk 8–13 vs Wk 1–7) | On-time rate (missing=late) | 75.8% | 34.9% | **-40.8 pp** | \[-44.1, -37.6\] pp | $1.16 \times 10^{-110}$ |
| **Surabaya — Antar Jaya** (Wk 8–13 vs Wk 1–7) | Mean delivery delay | \-20.8 min | +10.5 min | **+31.3 min** ($d=1.02$) | \[+29.0, +33.6\] min | $3.32 \times 10^{-143}$ |
| **Surabaya — Antar Jaya** (Wk 8–13 vs Wk 1–7) | Missing-scan rate (guardrail) | 1.19% | 4.69% | **+3.49 pp** | \[+2.25, +4.74\] pp | $1.00 \times 10^{-8}$ |
| **Surabaya Wk 8–13:** Antar Jaya vs Others | On-time rate | 73.3% | 36.7% | **-36.6 pp** | \[-39.9, -33.3\] pp | $1.80 \times 10^{-95}$ |
| **Surabaya — Other Couriers** (Wk 8–13 vs Wk 1–7) | On-time rate (control) | 73.8% | 73.3% | **-0.5 pp** | \[-3.2, +2.2\] pp | $0.71$ |

* **Statistical Process Control (P-Chart):** Calibrated on Week 1–7 baseline, Antar Jaya Surabaya breached the $3\sigma$ Lower Control Limit (`LCL` $\approx$ 67.5%–68.3%) for **6 consecutive weeks (Weeks 8–13)**, whereas other couriers in Surabaya recorded **0 out-of-control weeks**.
* **Confounders & Controls Ruled Out:** Antar Jaya Surabaya's weekly volume (224.4 $\rightarrow$ 216.8/wk), mean distance (8.28 $\rightarrow$ 8.35 km), and Large package share (11.6% $\rightarrow$ 12.5%) remained stable. Antar Jaya also performed normally in Jakarta, Bandung, and Medan (73.1% $\rightarrow$ 76.5%).
* **Bandung Week 5 (Not a Courier Issue):** All three couriers dropped together in Week 5 (34.2% city-wide) and immediately rebounded in Week 6 (77.1%), pointing to a transient local disruption rather than partner failure.