# Next Steps

## Project direction

The current Silver scope is centered on SAP billing. The immediate goal is to enrich billing headers and positions with dimensions and reporting-ready dates before adding logistics or purchasing models.

## Execute first

1. Run the Bootstrap SQL to create Bronze and Silver tables.
2. Run the Bronze ingestion for the SAP catalog.
3. Build dimension tables.
4. Build or refresh the fact tables:
   - `silver.fact_billing_doc`
   - `silver.fact_billing_doc_pos`
5. Run data quality checks.
6. Create reporting views or marts.

## Dimensions to build

### Material dimension

Source tables:

- `bronze.mara`
- `bronze.makt`

Suggested fields:

- `material_id`
- `material_description`
- `material_type`
- `industry_sector`
- `material_group`
- `base_unit`
- `language`

Purpose:

- Analyze sales by material, family and material type.
- Translate SAP material descriptions.
- Support product-level dashboards.

### Company dimension

Source table:

- `bronze.t001`

Suggested fields:

- `company_code`
- `company_name`
- `country`
- `city`
- `local_currency`

Purpose:

- Enrich billing documents with company and currency context.
- Support reporting by legal company.
- Explain local versus document currency.

### Plant dimension

Source table:

- `bronze.t001w`

Suggested fields:

- `plant_id`
- `plant_name`
- `country`
- `warehouse_type`

Purpose:

- Support logistics and supply chain analysis.
- Analyze sales or deliveries by plant.
- Add plant context to material movements.

### Billing time dimension

Source field:

- `silver.fact_billing_doc.billing_date`

Suggested fields:

- `date_key`
- `calendar_date`
- `year`
- `quarter`
- `month_number`
- `month_name`
- `week_number`
- `day_number`
- `year_month`

Purpose:

- Support monthly, quarterly and yearly sales reports.
- Avoid repeating date calculations in BI tools.
- Standardize time grouping across facts.

## Additional dimensions

- Customer dimension: already based on `bronze.kna1`.
- Currency dimension: already based on `bronze.tcurr`.
- Billing type dimension: based on SAP billing document types.
- Order dimension: from `VBAK` and `VBAP` for sales order context.
- Calendar dimension: reusable by billing, orders and logistics.

## Recommended facts

### Existing facts

- Billing document header: `silver.fact_billing_doc`
- Billing document position: `silver.fact_billing_doc_pos`

### Next facts

- Sales order header: `silver.fact_sales_order`
- Sales order position: `silver.fact_sales_order_pos`
- Delivery header: `silver.fact_delivery`
- Delivery position: `silver.fact_delivery_pos`
- Inventory movement or stock fact: future scope.

## Reporting deliverables

- Total billing amount by month.
- Billing amount in document currency and EUR.
- Sales by customer.
- Sales by material and material group.
- Sales by company code and plant.
- Top invoices and top products.
- Header-to-position reconciliation.
- Sales order versus invoice comparison.
- Credit and negative billing analysis.

## Data quality

Add checks for:

- Duplicate billing documents.
- Duplicate document-position keys.
- Positions without a valid billing header.
- Null or unexpected net amounts.
- Header totals against position sums within an agreed tolerance.
- Missing currency exchange rates.
- Invalid or missing exchange rates.
- Missing material dimensions.
- Missing company codes.
- Invalid or null billing dates.

## Recommended execution order

```text
001 Deploy
101 Bronze ingestion
201 Customer dimension
201 Currency dimension
202 Billing document fact
203 Billing document position fact
Next: Material, company, plant and time dimensions
Next: Sales order facts
Next: Delivery facts
Next: Reporting marts and dashboard
```

## Scope boundary

The current portfolio is well suited to an **SAP commercial and analytics** case. Logistics should come after the billing model is stable, but shared dimensions such as material, plant and time should be built now because they can be reused by deliveries and inventory.
