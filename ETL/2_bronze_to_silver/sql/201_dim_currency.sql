-- Purpose: Build silver.dim_currency from bronze.tcurr.
-- Dependencies: Run 001_deploy and 101_sap_catalog first.
-- Mandant: 050. SAP inverse GDATU is converted to a PostgreSQL DATE.

-- Insert the latest exchange-rate record for each SAP currency date and pair.

INSERT INTO silver.dim_currency (
    exchange_rate_type,
    from_currency,
    to_currency,
    exchange_rate_date,
    exchange_rate,
    from_factor,
    to_factor
)
-- Normalize SAP inverse dates and default missing SAP factors to 1.
WITH normalized AS (
    SELECT
        kurst,
        fcurr,
        tcurr,
        TO_DATE((99999999 - gdatu::INTEGER)::TEXT, 'YYYYMMDD') AS exchange_rate_date,
        ukurs,
        COALESCE(ffact, 1) AS from_factor,
        COALESCE(tfact, 1) AS to_factor,
        ROW_NUMBER() OVER (
            PARTITION BY kurst, fcurr, tcurr, gdatu
            ORDER BY
                CASE operation_flag
                    WHEN 'L' THEN 1
                    WHEN 'U' THEN 2
                    WHEN 'I' THEN 3
                    ELSE 4
                END
        ) AS rn
    FROM bronze.tcurr
    WHERE mandt = '050'
      AND gdatu IS NOT NULL
      AND gdatu <> ''
      AND gdatu ~ '^[0-9]{8}$'
)
SELECT
    kurst AS exchange_rate_type,
    fcurr AS from_currency,
    tcurr AS to_currency,
    exchange_rate_date,
    ukurs AS exchange_rate,
    from_factor,
    to_factor
FROM normalized
WHERE rn = 1
  AND kurst IS NOT NULL
  AND fcurr IS NOT NULL
  AND tcurr IS NOT NULL
  AND exchange_rate_date IS NOT NULL
ON CONFLICT (
    exchange_rate_type,
    from_currency,
    to_currency,
    exchange_rate_date
)
DO UPDATE SET
    exchange_rate = EXCLUDED.exchange_rate,
    from_factor = EXCLUDED.from_factor,
    to_factor = EXCLUDED.to_factor;
