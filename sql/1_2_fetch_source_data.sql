SELECT *
FROM {raw_table}
WHERE updated_at <= %(current_watermark)s
    AND (
        %(last_watermark)s::TIMESTAMPTZ IS NULL
        OR updated_at > %(last_watermark)s
    )