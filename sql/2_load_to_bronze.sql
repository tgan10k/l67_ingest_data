MERGE `banking_bronze.accounts` target
USING (
    SELECT
        account_id,
        account_number,
        customer_id,
        branch_id,
        product_id,
        currency_code,
        account_status,
        opened_at,
        closed_at,
        current_balance,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.accounts`
    WHERE run_id = @run_id
) source
ON target.account_id = source.account_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    account_id = source.account_id,
    account_number = source.account_number,
    customer_id = source.customer_id,
    branch_id = source.branch_id,
    product_id = source.product_id,
    currency_code = source.currency_code,
    account_status = source.account_status,
    opened_at = source.opened_at,
    closed_at = source.closed_at,
    current_balance = source.current_balance,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        account_id,
        account_number,
        customer_id,
        branch_id,
        product_id,
        currency_code,
        account_status,
        opened_at,
        closed_at,
        current_balance,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.account_id,
        source.account_number,
        source.customer_id,
        source.branch_id,
        source.product_id,
        source.currency_code,
        source.account_status,
        source.opened_at,
        source.closed_at,
        source.current_balance,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.branches` target
USING (
    SELECT
        branch_id,
        branch_code,
        branch_name,
        city,
        region,
        opened_date,
        is_active,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.branches`
    WHERE run_id = @run_id
) source
ON target.branch_id = source.branch_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    branch_id = source.branch_id,
    branch_code = source.branch_code,
    branch_name = source.branch_name,
    city = source.city,
    region = source.region,
    opened_date = source.opened_date,
    is_active = source.is_active,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        branch_id,
        branch_code,
        branch_name,
        city,
        region,
        opened_date,
        is_active,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.branch_id,
        source.branch_code,
        source.branch_name,
        source.city,
        source.region,
        source.opened_date,
        source.is_active,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.cards` target
USING (
    SELECT
        card_id,
        masked_card_number,
        account_id,
        card_type,
        card_status,
        issued_at,
        expired_at,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.cards`
    WHERE run_id = @run_id
) source
ON target.card_id = source.card_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    card_id = source.card_id,
    masked_card_number = source.masked_card_number,
    account_id = source.account_id,
    card_type = source.card_type,
    card_status = source.card_status,
    issued_at = source.issued_at,
    expired_at = source.expired_at,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        card_id,
        masked_card_number,
        account_id,
        card_type,
        card_status,
        issued_at,
        expired_at,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.card_id,
        source.masked_card_number,
        source.account_id,
        source.card_type,
        source.card_status,
        source.issued_at,
        source.expired_at,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.channels` target
USING (
    SELECT
        channel_id,
        channel_code,
        channel_name,
        is_active,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.channels`
    WHERE run_id = @run_id
) source
ON target.channel_id = source.channel_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    channel_id = source.channel_id,
    channel_code = source.channel_code,
    channel_name = source.channel_name,
    is_active = source.is_active,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        channel_id,
        channel_code,
        channel_name,
        is_active,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.channel_id,
        source.channel_code,
        source.channel_name,
        source.is_active,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.currencies` target
USING (
    SELECT
        currency_code,
        currency_name,
        decimal_places,
        is_active,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.currencies`
    WHERE run_id = @run_id
) source
ON target.currency_code = source.currency_code

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    currency_code = source.currency_code,
    currency_name = source.currency_name,
    decimal_places = source.decimal_places,
    is_active = source.is_active,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        currency_code,
        currency_name,
        decimal_places,
        is_active,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.currency_code,
        source.currency_name,
        source.decimal_places,
        source.is_active,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.customers` target
USING (
    SELECT
        customer_id,
        customer_code,
        full_name,
        date_of_birth,
        gender,
        phone_number,
        email,
        city,
        customer_segment,
        kyc_status,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.customers`
    WHERE run_id = @run_id
) source
ON target.customer_id = source.customer_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    customer_id = source.customer_id,
    customer_code = source.customer_code,
    full_name = source.full_name,
    date_of_birth = source.date_of_birth,
    gender = source.gender,
    phone_number = source.phone_number,
    email = source.email,
    city = source.city,
    customer_segment = source.customer_segment,
    kyc_status = source.kyc_status,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        customer_id,
        customer_code,
        full_name,
        date_of_birth,
        gender,
        phone_number,
        email,
        city,
        customer_segment,
        kyc_status,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.customer_id,
        source.customer_code,
        source.full_name,
        source.date_of_birth,
        source.gender,
        source.phone_number,
        source.email,
        source.city,
        source.customer_segment,
        source.kyc_status,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.merchants` target
USING (
    SELECT
        merchant_id,
        merchant_code,
        merchant_name,
        merchant_category,
        city,
        is_active,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.merchants`
    WHERE run_id = @run_id
) source
ON target.merchant_id = source.merchant_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    merchant_id = source.merchant_id,
    merchant_code = source.merchant_code,
    merchant_name = source.merchant_name,
    merchant_category = source.merchant_category,
    city = source.city,
    is_active = source.is_active,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        merchant_id,
        merchant_code,
        merchant_name,
        merchant_category,
        city,
        is_active,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.merchant_id,
        source.merchant_code,
        source.merchant_name,
        source.merchant_category,
        source.city,
        source.is_active,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.products` target
USING (
    SELECT
        product_id,
        product_code,
        product_name,
        product_type,
        currency_code,
        is_active,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.products`
    WHERE run_id = @run_id
) source
ON target.product_id = source.product_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    product_id = source.product_id,
    product_code = source.product_code,
    product_name = source.product_name,
    product_type = source.product_type,
    currency_code = source.currency_code,
    is_active = source.is_active,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        product_id,
        product_code,
        product_name,
        product_type,
        currency_code,
        is_active,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.product_id,
        source.product_code,
        source.product_name,
        source.product_type,
        source.currency_code,
        source.is_active,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.transaction_types` target
USING (
    SELECT
        transaction_type_id,
        transaction_type_code,
        transaction_type_name,
        is_active,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.transaction_types`
    WHERE run_id = @run_id
) source
ON target.transaction_type_id = source.transaction_type_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    transaction_type_id = source.transaction_type_id,
    transaction_type_code = source.transaction_type_code,
    transaction_type_name = source.transaction_type_name,
    is_active = source.is_active,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,

    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()


WHEN NOT MATCHED THEN
    INSERT (
        transaction_type_id,
        transaction_type_code,
        transaction_type_name,
        is_active,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.transaction_type_id,
        source.transaction_type_code,
        source.transaction_type_name,
        source.is_active,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.transaction_status_history` target
USING (
    SELECT
        event_id,
        transaction_id,
        old_status,
        new_status,
        event_time,
        source_system,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.transaction_status_history`
) source
ON target.event_id = source.event_id

WHEN NOT MATCHED THEN
    INSERT (
        event_id,
        transaction_id,
        old_status,
        new_status,
        event_time,
        source_system,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.event_id,
        source.transaction_id,
        source.old_status,
        source.new_status,
        source.event_time,
        source.source_system,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );

MERGE `banking_bronze.transactions` target
USING (
    SELECT
        transaction_id,
        transaction_reference,
        source_account_id,
        destination_account_id,
        card_id,
        merchant_id,
        branch_id,
        channel_id,
        transaction_type_id,
        currency_code,
        amount,
        fee_amount,
        status,
        failure_reason,
        transaction_time,
        created_at AS source_created_at,
        updated_at AS source_updated_at,
        run_id
    FROM `banking_raw.transactions`
) source
ON target.transaction_id = source.transaction_id

WHEN MATCHED AND source.source_updated_at > target.source_updated_at
THEN UPDATE SET
    transaction_id = source.transaction_id,
    transaction_reference = source.transaction_reference,
    source_account_id = source.source_account_id,
    destination_account_id = source.destination_account_id,
    card_id = source.card_id,
    merchant_id = source.merchant_id,
    branch_id = source.branch_id,
    channel_id = source.channel_id,
    transaction_type_id = source.transaction_type_id,
    currency_code = source.currency_code,
    amount = source.amount,
    fee_amount = source.fee_amount,
    status = source.status,
    failure_reason = source.failure_reason,
    transaction_time = source.transaction_time,
    source_created_at = source.source_created_at,
    source_updated_at = source.source_updated_at,
    run_id = source.run_id,
    updated_at = CURRENT_TIMESTAMP()

WHEN NOT MATCHED THEN
    INSERT (
        transaction_id,
        transaction_reference,
        source_account_id,
        destination_account_id,
        card_id,
        merchant_id,
        branch_id,
        channel_id,
        transaction_type_id,
        currency_code,
        amount,
        fee_amount,
        status,
        failure_reason,
        transaction_time,
        source_created_at,
        source_updated_at,

        run_id,
        created_at,
        updated_at
    )
    VALUES(
        source.transaction_id,
        source.transaction_reference,
        source.source_account_id,
        source.destination_account_id,
        source.card_id,
        source.merchant_id,
        source.branch_id,
        source.channel_id,
        source.transaction_type_id,
        source.currency_code,
        source.amount,
        source.fee_amount,
        source.status,
        source.failure_reason,
        source.transaction_time,
        source.source_created_at,
        source.source_updated_at,

        source.run_id,
        CURRENT_TIMESTAMP(),
        CURRENT_TIMESTAMP()
    );