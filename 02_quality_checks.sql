CREATE SCHEMA IF NOT EXISTS `card-fraud-quality.quality`;

CREATE OR REPLACE TABLE `card-fraud-quality.quality.check_results` AS
WITH s AS (
  SELECT
    COUNT(*) AS total,
    COUNTIF(transaction_id IS NULL OR card_number IS NULL OR amount IS NULL) AS missing_keys,
    COUNTIF(IFNULL(merchant_name,'') = '' OR IFNULL(category,'') = '') AS missing_merchant,
    COUNT(*) - COUNT(DISTINCT transaction_id) AS duplicate_ids,
    COUNTIF(amount <= 0) AS bad_amount,
    COUNTIF(date_of_birth >= DATE(transaction_time)) AS bad_dob,
    COUNTIF(merchant_lat NOT BETWEEN -90 AND 90
            OR merchant_long NOT BETWEEN -180 AND 180) AS bad_location,
    COUNTIF(EXTRACT(YEAR FROM TIMESTAMP_SECONDS(source_unix_time))
            != EXTRACT(YEAR FROM transaction_time)) AS time_mismatch
  FROM `card-fraud-quality.clean.transactions`
)
SELECT c.check_id, c.dimension, c.description, c.failed_rows, s.total AS total_rows,
  ROUND(100 * c.failed_rows / s.total, 2) AS fail_pct,
  IF(c.failed_rows = 0, 'PASS', 'FAIL') AS status,
  CURRENT_TIMESTAMP() AS run_at
FROM s, UNNEST([
  STRUCT('DQ01' AS check_id, 'Completeness' AS dimension, 'Key fields present' AS description, s.missing_keys AS failed_rows),
  STRUCT('DQ02', 'Completeness', 'Merchant and category present', s.missing_merchant),
  STRUCT('DQ03', 'Uniqueness', 'Transaction ID unique', s.duplicate_ids),
  STRUCT('DQ04', 'Validity', 'Amount above zero', s.bad_amount),
  STRUCT('DQ05', 'Validity', 'Birth date before transaction', s.bad_dob),
  STRUCT('DQ06', 'Validity', 'Merchant coordinates in range', s.bad_location),
  STRUCT('DQ07', 'Consistency', 'Unix time matches transaction date', s.time_mismatch)
]) AS c;

-- DQ07 investigation: expected result is 0 unexplained rows
SELECT COUNTIF(transaction_time !=
  DATETIME_ADD(DATETIME(TIMESTAMP_SECONDS(source_unix_time)), INTERVAL 7 YEAR)) AS unexplained_rows
FROM `card-fraud-quality.clean.transactions`;
