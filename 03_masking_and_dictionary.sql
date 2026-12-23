CREATE SCHEMA IF NOT EXISTS `card-fraud-quality.reporting`;

-- Replace YOUR_SECRET_SALT before running. Never commit the real value.
CREATE OR REPLACE TABLE `card-fraud-quality.reporting.transactions_masked` AS
SELECT
  transaction_id, transaction_time,
  TO_HEX(SHA256(CONCAT('YOUR_SECRET_SALT', card_number))) AS card_token,
  RIGHT(card_number, 4) AS card_last4,
  merchant_name, category, amount, gender,
  DATE_DIFF(DATE(transaction_time), date_of_birth, YEAR)
    - IF(FORMAT_DATE('%m%d', DATE(transaction_time))
         < FORMAT_DATE('%m%d', date_of_birth), 1, 0) AS customer_age,
  state,
  ROUND(ST_DISTANCE(ST_GEOGPOINT(customer_long, customer_lat),
    ST_GEOGPOINT(merchant_long, merchant_lat)) / 1000, 2) AS distance_km,
  is_fraud
FROM `card-fraud-quality.clean.transactions`;

CREATE OR REPLACE TABLE `card-fraud-quality.quality.data_dictionary` AS
SELECT c.column_name, c.data_type, d.description, d.sensitivity
FROM `card-fraud-quality.reporting.INFORMATION_SCHEMA.COLUMNS` AS c
LEFT JOIN UNNEST([
  STRUCT('transaction_id' AS column_name, 'Unique transaction ID' AS description, 'Internal' AS sensitivity),
  STRUCT('transaction_time', 'Date and time of purchase', 'Internal'),
  STRUCT('card_token', 'Salted hash of card number', 'Confidential'),
  STRUCT('card_last4', 'Last 4 digits of card', 'Confidential'),
  STRUCT('merchant_name', 'Merchant name without source prefix', 'Internal'),
  STRUCT('category', 'Purchase category', 'Internal'),
  STRUCT('amount', 'Transaction amount', 'Confidential'),
  STRUCT('gender', 'Cardholder gender', 'Personal'),
  STRUCT('customer_age', 'Age at time of purchase', 'Personal'),
  STRUCT('state', 'Cardholder state', 'Personal'),
  STRUCT('distance_km', 'Distance from customer home to merchant', 'Confidential'),
  STRUCT('is_fraud', 'Fraud label, 1 means fraud', 'Restricted')
]) AS d USING (column_name)
WHERE c.table_name = 'transactions_masked'
ORDER BY c.ordinal_position;
