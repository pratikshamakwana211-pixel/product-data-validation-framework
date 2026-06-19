# FMCG Product Data Coding — Validation Framework

A recreation of the data validation workflow I use in my current role as a Market Research Analyst, applied to a generic dataset of 1,215 FMCG product records.

## Why this project is different from the others

Projects 1–3 in this portfolio use realistic *simulated* business scenarios to demonstrate analytical thinking. This project is different — it's a **direct recreation of my actual day-to-day work process** at TCS, where I research FMCG products, code their attributes into a research database, and validate that data for accuracy before it goes to the client.

No confidential, client, or company-specific data is used here. The dataset, schema, and product names are entirely generic and built from scratch — but the **validation logic and workflow are real**, reflecting how I actually catch and resolve data quality issues in production research data.

## Files in this project

| File | Purpose |
|---|---|
| `product_coding_dataset.csv` | Generic product dataset (1,215 records) with intentionally embedded data quality issues |
| `analysis_queries.sql` | The validation framework — 7 distinct checks used to catch coding errors |
| `Product_Data_Validation_Dashboard.xlsx` | Excel dashboard with conditional formatting, analyst quality scorecards, and an audit log |

## How this was built — step by step

### Step 1: Recreate a realistic product coding dataset
I structured the dataset the way product attribute coding actually works: each row is one product with its category, packaging type, marketing claim tags, listed price, who coded it, and its review status (Validated / Pending Review / Flagged) — similar in spirit to records coded into OGRDS.

### Step 2: Deliberately seed realistic data quality issues
To make the validation framework meaningful, I intentionally introduced the kinds of errors that show up in real research data:
- **Price anomalies** — a few products coded with prices wildly outside their category norm
- **Category mismatches** — a personal care product accidentally coded under the wrong category
- **Duplicate-candidate entries** — the same product entered twice with inconsistent formatting (e.g. different capitalization)
- **Incomplete claim tags** — missing marketing claim information

This mirrors the real-world reason validation exists: raw coded data is never perfectly clean, and catching these issues *before* client delivery is the actual job.

### Step 3: Build the validation framework (SQL)
Seven validation queries, each targeting one type of error:
1. Duplicate product code check
2. Cross-formatting duplicate detection (same product, different text formatting)
3. Statistical price anomaly detection (compared against category average)
4. Keyword-based category mismatch detection
5. Claim tag completeness check by category
6. Review status breakdown (how much is still pending)
7. Analyst-level quality check — which coder has the highest flag rate (used for coaching/feedback)

This is the same logical sequence I follow when validating coded research data, just generalized into reusable SQL.

### Step 4: Build the dashboard (Excel)
The Excel workbook includes:
- **Raw Data** tab with conditional formatting — Flagged rows highlighted red, Validated green, Pending yellow (instant visual QA status)
- **Validation Dashboard** tab — live formulas showing overall validation completion and an analyst-by-analyst quality scorecard
- **Issues Found Log** — a documented audit trail of what was found and how it was resolved, the kind of summary I'd actually hand to a team lead

## Key findings (from the seeded dataset)

- ~6% of records had price anomalies more than 3x the category average — on manual review, most were legitimate premium SKUs, but a few needed re-coding
- ~6% had category mismatches caught by keyword cross-checking — corrected and re-validated
- 15 duplicate-candidate entries were found due to formatting inconsistency (e.g. inconsistent capitalization) — a common, easy-to-miss error without systematic checks
- Analyst-level flag rates varied, highlighting where targeted coaching could reduce error rates

## Why this matters for Data Quality Analyst / Business Analyst roles

This project is the clearest demonstration in my portfolio of what I actually do, day to day: take messy, real-world coded data, apply a systematic validation framework, document what was found, and report it in a format both technical (SQL) and business-facing (Excel dashboard) stakeholders can use.

## Tools used
SQL · Microsoft Excel (conditional formatting, COUNTIFS/SUMIF dashboards) · Data validation methodology from 3+ years of FMCG market research and product data coding experience at TCS

---
*Built by Pratiksha Makwana — Market Research Analyst, TCS. All data shown is generic and synthetic; no client or company-confidential information is included.*
