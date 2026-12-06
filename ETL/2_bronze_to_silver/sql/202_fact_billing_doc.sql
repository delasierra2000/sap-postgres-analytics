-- Purpose: Build silver.fact_billing_doc from bronze.vbrk.
-- Dependencies: Run 201_dim_currency before this SQL to enable EUR conversion.
-- Mandant: 050. Keep the original invoice amount and currency unchanged.

-- Insert data into silver.fact_billing_doc from bronze.vbrk.
INSERT INTO silver.fact_billing_doc (
    billing_document,
    billing_date,
    customer_id,
    net_amount,
    currency,
    net_amount_eur,
    billing_type,
    company_code,
    document_type
)
-- Keep the latest operation for each billing document.
WITH ranked AS (
    SELECT
        v.*,
        ROW_NUMBER() OVER (
            PARTITION BY mandt, vbeln
            ORDER BY
                CASE operation_flag
                    WHEN 'L' THEN 1
                    WHEN 'U' THEN 2
                    WHEN 'I' THEN 3
                    ELSE 4
                END
        ) AS rn
    FROM bronze.vbrk v
    WHERE mandt = '050'
), normalized AS (
    SELECT
        ranked.*,
        CASE
            WHEN fkdat IS NULL OR trim(fkdat) = '' THEN NULL
            WHEN fkdat ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN TO_DATE(fkdat, 'YYYY-MM-DD')
            WHEN fkdat ~ '^[0-9]{8}$' THEN TO_DATE(fkdat, 'YYYYMMDD')
            ELSE NULL
        END AS normalized_billing_date
    FROM ranked
    WHERE rn = 1
      AND vbeln IS NOT NULL
)
SELECT
    vbeln AS billing_document,
    normalized_billing_date AS billing_date,
    CASE
        WHEN kunag IS NULL OR trim(kunag) = '' THEN 'NOT_INFORMED'
        ELSE kunag
    END AS customer_id,
    netwr AS net_amount,
    waerk AS currency,
    -- EUR values remain unchanged; all other currencies use the latest valid M exchange rate on or before the billing date.
    CASE
        WHEN netwr IS NULL THEN NULL
        WHEN waerk = 'EUR' THEN netwr
        ELSE COALESCE(
            (
                SELECT
                    netwr * dc.exchange_rate
                        * COALESCE(dc.from_factor, 1)
                        / COALESCE(dc.to_factor, 1)
                FROM silver.dim_currency dc
                WHERE dc.exchange_rate_type = 'M'
                  AND dc.from_currency = waerk
                  AND dc.to_currency = 'EUR'
                  AND dc.exchange_rate_date <= normalized_billing_date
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
                  AND dc.to_currency = waerk
                  AND dc.exchange_rate_date <= normalized_billing_date
                ORDER BY dc.exchange_rate_date DESC
                LIMIT 1
            )
        )
    END::NUMERIC(18,2) AS net_amount_eur,
    fkart AS billing_type,
    bukrs AS company_code,
    vbtyp AS document_type
FROM normalized
ON CONFLICT (billing_document)
DO UPDATE SET
    billing_date = EXCLUDED.billing_date,
    customer_id = EXCLUDED.customer_id,
    net_amount = EXCLUDED.net_amount,
    currency = EXCLUDED.currency,
    net_amount_eur = EXCLUDED.net_amount_eur,
    billing_type = EXCLUDED.billing_type,
    company_code = EXCLUDED.company_code,
    document_type = EXCLUDED.document_type;