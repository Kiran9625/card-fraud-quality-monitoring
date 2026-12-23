# Card Transaction Data Quality and Fraud Monitoring

A BigQuery pipeline that cleans 1.85 million **simulated** card transactions, checks their quality, masks personal data, tests fraud rules and reports the results in Power BI.

**Tools:** BigQuery (sandbox), SQL, Python, Gemini API, Power BI
**Data:** [Sparkov simulated transactions](https://www.kaggle.com/datasets/kartik2112/fraud-detection): 1,852,394 rows, 9,651 fraud (0.52%)

## Results (holdout period)

| Rules | Alerts | Precision | Recall |
|---|---|---|---|
| Original three rules | 24,975 | 6.45% | 75.15% |
| Final rule | 6,415 | 23.18% | 69.32% |

The final rule raises **74% fewer alerts**, with about 6 points lower recall.

Final rule: flag a transaction if it is over 250 between 10 pm and 4 am, or over 700 at any time.
Build period (rule selection): 17,054 alerts, 31.1% precision, 70.65% recall.

![Fraud monitoring dashboard](images/dashboard_fraud.png)

## Pipeline
`raw` (as received) → `clean` (typed, standardised) → `reporting` (masked, flagged), with `quality` holding check results and the data dictionary.

## Data quality
6 of 7 checks passed.

- **DQ07 failed on every row:** `unix_time` is exactly 7 calendar years behind the transaction time (0 unexplained rows). The cause is unknown; analysis uses the transaction time.
- **Naming issue:** every merchant name began with `fraud_`, including genuine ones, so the prefix was removed.

![Data quality page](images/dashboard_quality.png)

## Privacy
Names, street, birth date and full card number are excluded from the reporting table. Card numbers are replaced by a salted hash, keeping the last 4 digits. The salt is not in this repository.

## Gen AI summary, with a check
Gemini drafts a short summary from aggregate results only. In one run it wrote 1,852,934 instead of 1,852,394. A check comparing the summary's numbers with the source facts caught it. The check does not verify meaning, so a person still reads the summary.

## Run order
1. `python/01_load_raw.py`
2. `sql/01_clean.sql`, `02_quality_checks.sql`, `03_masking_and_dictionary.sql`
3. `sql/00_original_rules.sql`, `04_fraud_rules.sql`, `05_dashboard_summary.sql`
4. `python/02_gemini_summary.py`

## Limitations
- The data is simulated, so results will not transfer directly to real transactions.
- These are simple rules, not a trained model.
- The holdout had been used to view the original rules before the final rule was chosen on the build period.
