CREATE SCHEMA IF NOT EXISTS `banking_bronze`;
CREATE SCHEMA IF NOT EXISTS `banking_ops`;
CREATE SCHEMA IF NOT EXISTS `banking_raw`;

CREATE TABLE IF NOT EXISTS `banking_ops.watermarks` (
    source_table STRING NOT NULL,
    last_watermark_time TIMESTAMP,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS `banking_bronze.accounts` (
    account_id INT64,
    account_number STRING,
    customer_id INT64,
    branch_id INT64,
    product_id INT64,
    currency_code STRING,
    account_status STRING,
    opened_at TIMESTAMP,
    closed_at TIMESTAMP,
    current_balance NUMERIC,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.branches` (
    branch_id INT64,
    branch_code STRING,
    branch_name STRING,
    city STRING,
    region STRING,
    opened_date DATE,
    is_active BOOLEAN,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.cards` (
    card_id INT64,
    masked_card_number STRING,
    account_id INT64,
    card_type STRING,
    card_status STRING,
    issued_at TIMESTAMP,
    expired_at TIMESTAMP,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.channels` (
    channel_id INT64,
    channel_code STRING,
    channel_name STRING,
    is_active BOOLEAN,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.currencies` (
    currency_code STRING,
    currency_name STRING,
    decimal_places INT64,
    is_active BOOLEAN,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.customers` (
    customer_id INT64,
    customer_code STRING,
    full_name STRING,
    date_of_birth DATE,
    gender STRING,
    phone_number STRING,
    email STRING,
    city STRING,
    customer_segment STRING,
    kyc_status STRING,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.merchants` (
    merchant_id INT64,
    merchant_code STRING,
    merchant_name STRING,
    merchant_category STRING,
    city STRING,
    is_active BOOLEAN,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.products` (
    product_id INT64,
    product_code STRING,
    product_name STRING,
    product_type STRING,
    currency_code STRING,
    is_active BOOLEAN,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.transaction_status_history` (
    event_id INT64,
    transaction_id INT64,
    old_status STRING,
    new_status STRING,
    event_time TIMESTAMP,
    source_system STRING,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.transaction_types` (
    transaction_type_id INT64,
    transaction_type_code STRING,
    transaction_type_name STRING,
    is_active BOOLEAN,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);

CREATE TABLE IF NOT EXISTS `banking_bronze.transactions` (
    transaction_id INT64,
    transaction_reference STRING,
    source_account_id INT64,
    destination_account_id INT64,
    card_id INT64,
    merchant_id INT64,
    branch_id INT64,
    channel_id INT64,
    transaction_type_id INT64,
    currency_code STRING,
    amount NUMERIC,
    fee_amount NUMERIC,
    status STRING,
    failure_reason STRING,
    transaction_time TIMESTAMP,
    source_created_at TIMESTAMP,
    source_updated_at TIMESTAMP,
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    run_id STRING
);