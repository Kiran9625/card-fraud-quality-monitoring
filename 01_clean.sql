CREATE SCHEMA IF NOT EXISTS `card-fraud-quality.clean`;

CREATE OR REPLACE TABLE `card-fraud-quality.clean.transactions` AS
SELECT
  trans_num AS transaction_id,
  SAFE_CAST(trans_date_trans_time AS DATETIME) AS transaction_time,
  cc_num AS card_number,
  REGEXP_REPLACE(TRIM(merchant), r'^fraud_', '') AS merchant_name,
  category,
  SAFE_CAST(amt AS NUMERIC) AS amount,
  first AS first_name, last AS last_name, gender, street, city, state, zip,
  SAFE_CAST(lat AS FLOAT64) AS customer_lat,
  SAFE_CAST(`long` AS FLOAT64) AS customer_long,
  SAFE_CAST(city_pop AS INT64) AS city_population,
  job,
  SAFE_CAST(dob AS DATE) AS date_of_birth,
  SAFE_CAST(merch_lat AS FLOAT64) AS merchant_lat,
  SAFE_CAST(merch_long AS FLOAT64) AS merchant_long,
  SAFE_CAST(unix_time AS INT64) AS source_unix_time,
  SAFE_CAST(is_fraud AS INT64) AS is_fraud,
  source_file
FROM `card-fraud-quality.raw.transactions`;
