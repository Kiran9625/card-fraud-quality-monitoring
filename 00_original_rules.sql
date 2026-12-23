-- First version of the rules, kept to show the comparison. Run after 03.
CREATE OR REPLACE TABLE `card-fraud-quality.reporting.fraud_flags` AS
WITH f AS (
  SELECT transaction_id, transaction_time, amount, is_fraud,
    AVG(amount) OVER (PARTITION BY card_token ORDER BY transaction_time
      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS past_avg,
    COUNT(*) OVER (PARTITION BY card_token ORDER BY transaction_time
      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS past_count,
    COUNT(*) OVER (PARTITION BY card_token
      ORDER BY UNIX_SECONDS(TIMESTAMP(transaction_time))
      RANGE BETWEEN 3600 PRECEDING AND CURRENT ROW) AS txns_last_hour
  FROM `card-fraud-quality.reporting.transactions_masked`
)
SELECT transaction_id, transaction_time, amount, is_fraud,
  IFNULL(past_count >= 5 AND amount > 3 * past_avg, FALSE) AS r1_unusual_amount,
  txns_last_hour >= 4 AS r2_many_in_hour,
  (EXTRACT(HOUR FROM transaction_time) >= 22
     OR EXTRACT(HOUR FROM transaction_time) < 4) AND amount > 200 AS r3_night_high
FROM f;
