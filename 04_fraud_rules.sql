-- Final rule, chosen on the build period (before 2020-06-21 12:14:00)
CREATE OR REPLACE TABLE `card-fraud-quality.reporting.final_flags` AS
SELECT *,
  ((EXTRACT(HOUR FROM transaction_time) >= 22
     OR EXTRACT(HOUR FROM transaction_time) < 4) AND amount > 250)
  OR amount > 700 AS flagged
FROM `card-fraud-quality.reporting.transactions_masked`;

SELECT
  IF(transaction_time >= DATETIME '2020-06-21 12:14:00', 'holdout', 'build') AS period,
  COUNTIF(flagged) AS alerts,
  COUNTIF(flagged AND is_fraud = 1) AS fraud_caught,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(flagged AND is_fraud = 1), COUNTIF(flagged)), 2) AS precision_pct,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(flagged AND is_fraud = 1), COUNTIF(is_fraud = 1)), 2) AS recall_pct
FROM `card-fraud-quality.reporting.final_flags`
GROUP BY period;
