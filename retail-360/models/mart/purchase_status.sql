MODEL (
  name retail_mart.purchase_status,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [po_month, po_status],
  description 'Monthly purchase orders by state. One row per po month and po status combination.',
  tags ('mart', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    po_month TIMESTAMP,
    po_status TEXT,
    purchase_orders BIGINT,
    ordered_units BIGINT,
    po_value NUMERIC(14, 2),
    avg_days_to_receive NUMERIC(14, 2)
  ),
  column_descriptions (
    po_month = 'First day of the month of po date',
    po_status = 'State of the purchase order. One of: open, received, received, received, cancelled',
    purchase_orders = 'Number of purchase orders',
    ordered_units = 'Units ordered',
    po_value = 'Value ordered, in US dollars',
    avg_days_to_receive = 'Average days to receive'
  ),
  assertions (unique_combination_of_columns(columns := (po_month, po_status)), not_null(columns := (po_month, po_status)))
);

SELECT
  t.po_month::TIMESTAMP AS po_month,
  t.po_status::TEXT AS po_status,
  (count(*))::BIGINT AS purchase_orders,
  (sum(t.ordered_quantity))::BIGINT AS ordered_units,
  (sum(t.po_amount))::NUMERIC(14, 2) AS po_value,
  (round(avg(t.days_to_receive), 2))::NUMERIC(14, 2) AS avg_days_to_receive
FROM retail_gold.fct_purchasing AS t
GROUP BY 1, 2
