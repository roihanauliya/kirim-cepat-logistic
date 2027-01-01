# Kirim Cepat Logistics On-Time Delivery Investigation

**Module 1 Capstone Project | Applied Data Science with AI (ITB × RevoU)**

This repository contains the end-to-end data validation, exploratory data analysis (EDA), statistical quality control (P-Chart), hypothesis testing, and executive decision brief investigating Kirim Cepat's Q3 2026 on-time delivery drop.

---

## Key Finding

The Q3 on-time delivery drop is **real, sustained, and strictly localized to Antar Jaya in Surabaya starting in Week 8**:

* **On-Time Rate:** Dropped **-40.0 pp** (76.7% $\rightarrow$ 36.7%, 95% CI: \[-43.4, -36.7\] pp, $p = 2.99 \times 10^{-104}$), breaching the $3\sigma$ P-Chart lower control limit for 6 consecutive weeks (Weeks 8–13).
* **Delivery Delay:** Worsened by **+31.3 minutes** (-20.8 $\rightarrow$ +10.5 min, 95% CI: \[+29.0, +33.6\] min, Cohen's $d = 1.02$).
* **Guardrail:** Missing delivery scans nearly quadrupled (1.19% $\rightarrow$ 4.69%, **+3.49 pp**).
* **Recommendation:** Reallocate 30–50% of Surabaya volume from Antar Jaya to Kilat Express and Mitra Kirim, issue an SLA breach notice, and re-check on **14 September 2026** with a <65% on-time / \$\\ge\$2% missing-scan escalation trigger.

---

## Repository Structure

```text
.
├── Kirim_Cepat_OnTime_Analysis_BigQuery.ipynb   # Main Colab notebook (BigQuery + Python)
├── decision_brief.md                            # One-page executive decision brief
├── sql/
│   └── 01_delivery_events_clean.sql             # Reproducible BigQuery cleaning & feature SQL
├── data_dictionary.md                           # Raw dataset schema & definitions
├── README.md                                    # Project overview & run instructions
└── .gitignore                                   # Excludes raw data, temp files & credentials
```

---

## How to Run (Google Colab + BigQuery Sandbox)

1. **Open the notebook:** Upload `Kirim_Cepat_OnTime_Analysis_BigQuery.ipynb` to [Google Colab](https://colab.research.google.com/).
2. **Upload the dataset:** Click the **Files** icon on the left sidebar of Colab and upload `kirim_cepat_delivery_events.csv` to the session root (`/content/`).
3. **Configure BigQuery Project ID:** In the first code cell, verify `PROJECT_ID` matches your Google Cloud BigQuery Sandbox project ID (location: `asia-southeast2`).
4. **Run end-to-end:** Click **Runtime $\rightarrow$ Restart session and run all**, and complete the Google authentication pop-up when prompted.

The notebook automatically loads the raw CSV into BigQuery (`kirim_cepat.delivery_events_raw`), executes the SQL cleaning pipeline (`delivery_events_dedup` $\rightarrow$ `delivery_events_clean`), exports `sql/01_delivery_events_clean.sql`, and reproduces all tables, charts, and statistical tests.