MERGE `banking_ops.watermarks` AS target
USING (
    SELECT
        @source_table AS source_table,
        @last_watermark_time AS last_watermark_time
) source 
ON target.source_table = source.source_table

WHEN MATCHED THEN
UPDATE SET
    last_watermark_time = source.last_watermark_time,
    updated_at = CURRENT_TIMESTAMP()

WHEN NOT MATCHED THEN
INSERT (
    source_table,
    last_watermark_time,
    updated_at
)
VALUES (
    source.source_table,
    source.last_watermark_time,
    CURRENT_TIMESTAMP()
)