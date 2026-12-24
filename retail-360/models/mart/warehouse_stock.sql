MODEL (
  name retail_mart.warehouse_stock,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [warehouse_id, snapshot_month],
  description 'Monthly stock position by warehouse. One row per warehouse and snapshot month combination.',
  tags ('mart', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    warehouse_id INTEGER,
    snapshot_month TIMESTAMP,
    counts BIGINT,
    available_units BIGINT,
    stock_value NUMERIC(14, 2),
    below_reorder BIGINT
  ),
  column_descriptions (
    warehouse_id = 'Warehouse counted',
    snapshot_month = 'First day of the month of snapshot date',
    counts = 'Number of stock counts',
    available_units = 'Units available',
    stock_value = 'Value of stock at cost, in US dollars',
    below_reorder = 'Counts below the reorder point'
  ),
  assertions (unique_combination_of_columns(columns := (warehouse_id, snapshot_month)), not_null(columns := (warehouse_id, snapshot_month)))
);

SELECT
  t.warehouse_id::INTEGER AS warehouse_id,
  t.snapshot_month::TIMESTAMP AS snapshot_month,
  (count(*))::BIGINT AS counts,
  (sum(t.available_quantity))::BIGINT AS available_units,
  (sum(t.stock_value))::NUMERIC(14, 2) AS stock_value,
  (count(*) FILTER (WHERE t.is_below_reorder))::BIGINT AS below_reorder
FROM retail_gold.fct_inventory AS t
GROUP BY 1, 2
