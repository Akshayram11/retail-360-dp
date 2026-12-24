MODEL (
  name retail_mart.supplier_purchasing,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [supplier_id, po_month],
  description 'Monthly purchasing by supplier. One row per supplier and po month combination.',
  tags ('mart', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    supplier_id INTEGER,
    po_month TIMESTAMP,
    purchase_orders BIGINT,
    ordered_units BIGINT,
    po_value NUMERIC(14, 2),
    avg_days_to_receive NUMERIC(14, 2)
  ),
  column_descriptions (
    supplier_id = 'Supplier ordered from',
    po_month = 'First day of the month of po date',
    purchase_orders = 'Number of purchase orders',
    ordered_units = 'Units ordered',
    po_value = 'Value ordered, in US dollars',
    avg_days_to_receive = 'Average days to receive'
  ),
  assertions (unique_combination_of_columns(columns := (supplier_id, po_month)), not_null(columns := (supplier_id, po_month)))
);

SELECT
  t.supplier_id::INTEGER AS supplier_id,
  t.po_month::TIMESTAMP AS po_month,
  (count(*))::BIGINT AS purchase_orders,
  (sum(t.ordered_quantity))::BIGINT AS ordered_units,
  (sum(t.po_amount))::NUMERIC(14, 2) AS po_value,
  (round(avg(t.days_to_receive), 2))::NUMERIC(14, 2) AS avg_days_to_receive
FROM retail_gold.fct_purchasing AS t
GROUP BY 1, 2
