-- Purpose: Create Bronze and Silver schemas and base table structures.
-- Dependency: Run before 101_sap_catalog and every 201/202/203 transformation.
-- Mandant: Silver transformations select 050; the Bronze tables remain unfiltered.

-- Bootstrap deploy script for an empty PostgreSQL database.
-- Creates all schemas and tables needed by the ETL pipeline.

CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;

-- =========================
-- Bronze layer tables
-- =========================

-- 1) Cliente
CREATE TABLE IF NOT EXISTS bronze.kna1 (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    kunnr VARCHAR(20),
    name1 VARCHAR(255),
    land1 VARCHAR(10),
    ort01 VARCHAR(120),
    stceg VARCHAR(30),
    ktokd VARCHAR(10),
    telf1 VARCHAR(30),
    operation_flag VARCHAR(2)
);

-- 2) Cabecera de pedido
CREATE TABLE IF NOT EXISTS bronze.vbak (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    vbeln VARCHAR(20),
    erdat VARCHAR(20),
    kunnr VARCHAR(20),
    vkorg VARCHAR(20),
    vtweg VARCHAR(20),
    spart VARCHAR(20),
    netwr NUMERIC(18,2),
    waerk VARCHAR(10),
    audat VARCHAR(20),
    bstnk VARCHAR(40),
    operation_flag VARCHAR(2)
);

-- 3) Posicion de pedido
CREATE TABLE IF NOT EXISTS bronze.vbap (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    vbeln VARCHAR(20),
    posnr VARCHAR(20),
    matnr VARCHAR(40),
    netpr NUMERIC(18,2),
    kwmeng NUMERIC(18,3),
    vrkme VARCHAR(10),
    meins VARCHAR(10),
    abgru VARCHAR(10),
    operation_flag VARCHAR(2)
);

-- 4) Cabecera de factura
CREATE TABLE IF NOT EXISTS bronze.vbrk (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    vbeln VARCHAR(20),
    fkdat VARCHAR(20),
    kunag VARCHAR(20),
    netwr NUMERIC(18,2),
    waerk VARCHAR(10),
    fkart VARCHAR(10),
    bukrs VARCHAR(10),
    vbtyp VARCHAR(10),
    operation_flag VARCHAR(2)
);

-- 5) Posicion de factura
CREATE TABLE IF NOT EXISTS bronze.vbrp (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    vbeln VARCHAR(20),
    posnr VARCHAR(20),
    matnr VARCHAR(40),
    fkimg NUMERIC(18,3),
    vrkme VARCHAR(10),
    netwr NUMERIC(18,2),
    meins VARCHAR(10),
    aubel VARCHAR(20),
    aupos VARCHAR(20),
    operation_flag VARCHAR(2)
);

-- 6) Maestro de materiales
CREATE TABLE IF NOT EXISTS bronze.mara (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    matnr VARCHAR(40),
    mtart VARCHAR(10),
    mbrsh VARCHAR(10),
    matkl VARCHAR(20),
    meins VARCHAR(10),
    ersda VARCHAR(20),
    operation_flag VARCHAR(2)
);

-- 7) Partners
CREATE TABLE IF NOT EXISTS bronze.vbpa (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    vbeln VARCHAR(20),
    posnr VARCHAR(20),
    parvw VARCHAR(10),
    kunnr VARCHAR(20),
    operation_flag VARCHAR(2)
);

-- 8) Almacen
CREATE TABLE IF NOT EXISTS bronze.t001w (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    werks VARCHAR(20),
    name1 VARCHAR(255),
    land1 VARCHAR(10),
    operation_flag VARCHAR(2)
);

-- 9) Texto producto
CREATE TABLE IF NOT EXISTS bronze.makt (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    matnr VARCHAR(40),
    spras VARCHAR(10),
    maktx VARCHAR(255),
    operation_flag VARCHAR(2)
);

-- 10) Sociedad / compaÃ±Ã­a
CREATE TABLE IF NOT EXISTS bronze.t001 (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    bukrs VARCHAR(10),
    butxt VARCHAR(255),
    ort01 VARCHAR(120),
    land1 VARCHAR(10),
    waers VARCHAR(10),
    spras VARCHAR(10),
    operation_flag VARCHAR(2)
);

-- 11) Cabecera de documento contable
CREATE TABLE IF NOT EXISTS bronze.bkpf (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    bukrs VARCHAR(10),
    belnr VARCHAR(20),
    gjahr VARCHAR(4),
    blart VARCHAR(2),
    bldat VARCHAR(20),
    budat VARCHAR(20),
    monat VARCHAR(2),
    waers VARCHAR(10),
    kursf NUMERIC(18,6),
    hwaer VARCHAR(10),
    hwae2 VARCHAR(10),
    hwae3 VARCHAR(10),
    kurs2 NUMERIC(18,6),
    kurs3 NUMERIC(18,6),
    awtyp VARCHAR(5),
    awkey VARCHAR(20),
    stblg VARCHAR(20),
    stjah VARCHAR(4),
    operation_flag VARCHAR(2)
);

-- 12) PosiciÃ³n de documento contable
CREATE TABLE IF NOT EXISTS bronze.bseg (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    bukrs VARCHAR(10),
    belnr VARCHAR(20),
    gjahr VARCHAR(4),
    buzei VARCHAR(3),
    bschl VARCHAR(2),
    koart VARCHAR(1),
    shkzg VARCHAR(1),
    gsber VARCHAR(4),
    saknr VARCHAR(10),
    hkont VARCHAR(10),
    kunnr VARCHAR(20),
    lifnr VARCHAR(20),
    dmbtr NUMERIC(18,2),
    wrbtr NUMERIC(18,2),
    hwbas NUMERIC(18,2),
    fwbas NUMERIC(18,2),
    mwskz VARCHAR(2),
    kostl VARCHAR(10),
    prctr VARCHAR(10),
    matnr VARCHAR(40),
    werks VARCHAR(20),
    menge NUMERIC(18,3),
    meins VARCHAR(10),
    rebzg VARCHAR(20),
    rebzj VARCHAR(4),
    rebzz VARCHAR(3),
    operation_flag VARCHAR(2)
);

-- 13) Tipo de cambio
CREATE TABLE IF NOT EXISTS bronze.tcurr (
    batch_id TEXT,
    source_system TEXT,
    mandt VARCHAR(3),
    kurst VARCHAR(4),
    fcurr VARCHAR(5),
    tcurr VARCHAR(5),
    gdatu VARCHAR(8),
    ukurs NUMERIC(18,9),
    ffact NUMERIC(18,9),
    tfact NUMERIC(18,9),
    operation_flag VARCHAR(2)
);

-- =========================
-- Silver layer tables
-- =========================

CREATE TABLE IF NOT EXISTS silver.dim_customer (
    cod_cliente VARCHAR(20) NOT NULL,
    nombre_cliente VARCHAR(255),
    pais VARCHAR(10),
    ciudad VARCHAR(120),
    tipo_cliente VARCHAR(10),
    telefono VARCHAR(30),
    CONSTRAINT pk_dim_customer PRIMARY KEY (cod_cliente)
);

CREATE TABLE IF NOT EXISTS silver.fact_billing_doc (
    billing_document VARCHAR(20) NOT NULL,
    billing_date DATE,
    customer_id VARCHAR(20),
    net_amount NUMERIC(18,2),
    currency VARCHAR(10),
    net_amount_eur NUMERIC(18,2),
    billing_type VARCHAR(10),
    company_code VARCHAR(10),
    document_type VARCHAR(10),
    PRIMARY KEY (billing_document)
);

CREATE TABLE IF NOT EXISTS silver.fact_billing_doc_pos (
    billing_document VARCHAR(20) NOT NULL,
    billing_item VARCHAR(20) NOT NULL,
    material_id VARCHAR(40),
    billed_quantity NUMERIC(18,3),
    quantity_unit VARCHAR(10),
    net_amount NUMERIC(18,2),
    net_amount_eur NUMERIC(18,2),
    price_unit VARCHAR(10),
    source_document VARCHAR(20),
    source_item VARCHAR(20),
    PRIMARY KEY (billing_document, billing_item)
);

CREATE TABLE IF NOT EXISTS silver.dim_currency (
    exchange_rate_type VARCHAR(4) NOT NULL,
    from_currency VARCHAR(5) NOT NULL,
    to_currency VARCHAR(5) NOT NULL,
    exchange_rate_date DATE NOT NULL,
    exchange_rate NUMERIC(18,9),
    from_factor NUMERIC(18,9),
    to_factor NUMERIC(18,9),
    CONSTRAINT pk_dim_currency PRIMARY KEY (
        exchange_rate_type,
        from_currency,
        to_currency,
        exchange_rate_date
    )
);

