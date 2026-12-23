CREATE OR REPLACE TABLE `card-fraud-quality.reporting.dashboard_summary` AS
SELECT
  DATE_TRUNC(DATE(transaction_time), MONTH) AS month,
  IF(transaction_time >= DATETIME '2020-06-21 12:14:00', 'holdout', 'build') AS period,
  category,
  EXTRACT(HOUR FROM transaction_time) AS hour,
  COUNT(*) AS transactions,
  COUNTIF(is_fraud = 1) AS fraud,
  COUNTIF(flagged) AS alerts,
  COUNTIF(flagged AND is_fraud = 1) AS fraud_caught
FROM `card-fraud-quality.reporting.final_flags`
GROUP BY month, period, category, hour;
