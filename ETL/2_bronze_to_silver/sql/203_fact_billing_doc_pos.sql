-- Purpose: Build silver.fact_billing_doc_pos from bronze.vbrp.
-- Dependencies: Run 202_fact_billing_doc first; it provides the deduplicated invoice date and currency.
-- Mandant: 050. Keep the original position amount and quantity units unchanged.

-- Insert data into silver.fact_billing_doc_pos from bronze.vbrp.
INSERT INTO silver.fact_billing_doc_pos (
    billing_document,
    billing_item,
    material_id,
    billed_quantity,
    quantity_unit,
    net_amount,
    net_amount_eur,
    price_unit,
    source_document,
    source_item
)
-- Keep the latest operation for each billing position.
WITH ranked AS (
    SELECT
        v.*,
        ROW_NUMBER() OVER (
            PARTITION BY mandt, vbeln, posnr
            ORDER BY
                CASE operation_flag
                    WHEN 'L' THEN 1
                    WHEN 'U' THEN 2
                    WHEN 'I' THEN 3
                    ELSE 4
                END
        ) AS rn
    FROM bronze.vbrp v
    WHERE mandt = '050'
), positions AS (
    SELECT
        pos.*,
        invoice.billing_date,
        invoice.currency AS invoice_currency
    FROM ranked pos
    JOIN silver.fact_billing_doc invoice
      ON invoice.billing_document = pos.vbeln
    WHERE pos.rn = 1
      AND pos.vbeln IS NOT NULL
      AND pos.posnr IS NOT NULL
)
SELECT
    vbeln AS billing_document,
    posnr AS billing_item,
    matnr AS material_id,
    fkimg AS billed_quantity,
    COALESCE(vrkme, meins) AS quantity_unit,
    netwr AS net_amount,
    CASE
        WHEN netwr IS NULL THEN NULL
        WHEN invoice_currency = 'EUR' THEN netwr
        ELSE COALESCE(
            (
                SELECT
                    netwr * dc.exchange_rate
                        * COALESCE(dc.from_factor, 1)
                        / COALESCE(dc.to_factor, 1)
                FROM silver.dim_currency dc
                WHERE dc.exchange_rate_type = 'M'
                  AND dc.from_currency = invoice_currency
                  AND dc.to_currency = 'EUR'
                  AND dc.exchange_rate_date <= billing_date
                ORDER BY dc.exchange_rate_date DESC
                LIMIT 1
            ),
            (
                SELECT
                    netwr
                    / (
                        dc.exchange_rate
                        * COALESCE(dc.from_factor, 1)
                        / COALESCE(dc.to_factor, 1)
                    )
                FROM silver.dim_currency dc
                WHERE dc.exchange_rate_type = 'M'
                  AND dc.from_currency = 'EUR'
                  AND dc.to_currency = invoice_currency
                  AND dc.exchange_rate_date <= billing_date
                ORDER BY dc.exchange_rate_date DESC
                LIMIT 1
            )
        )
    END::NUMERIC(18,2) AS net_amount_eur,
    COALESCE(vrkme, meins) AS price_unit,
    aubel AS source_document,
    aupos AS source_item
FROM positions
ON CONFLICT (billing_document, billing_item)
DO UPDATE SET
    material_id = EXCLUDED.material_id,
    billed_quantity = EXCLUDED.billed_quantity,
    quantity_unit = EXCLUDED.quantity_unit,
    net_amount = EXCLUDED.net_amount,
    net_amount_eur = EXCLUDED.net_amount_eur,
    price_unit = EXCLUDED.price_unit,
    source_document = EXCLUDED.source_document,
    source_item = EXCLUDED.source_item;
