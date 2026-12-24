MODEL (
  name retail_bronze.inventory_snapshots,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [snapshot_id],
  description 'Raw stock snapshot records as loaded from the source system. Stock of a product in a warehouse on a date. One row per stock snapshot.',
  tags ('bronze', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    snapshot_id INTEGER,
    product_id INTEGER,
    warehouse_id INTEGER,
    snapshot_date TIMESTAMP,
    on_hand_quantity INTEGER,
    reserved_quantity INTEGER,
    reorder_point INTEGER,
    stock_value NUMERIC(14, 2)
  ),
  column_descriptions (
    snapshot_id = 'Unique identifier of the stock snapshot',
    product_id = 'Product counted',
    warehouse_id = 'Warehouse counted',
    snapshot_date = 'Date of the count',
    on_hand_quantity = 'Units physically in stock',
    reserved_quantity = 'Units held for open orders',
    reorder_point = 'Stock level at which to reorder',
    stock_value = 'Value of the stock at cost, in US dollars'
  ),
  assertions (unique_values(columns := (snapshot_id)), not_null(columns := (snapshot_id)))
);

SELECT
  t.snapshot_id::INTEGER AS snapshot_id,
  t.product_id::INTEGER AS product_id,
  t.warehouse_id::INTEGER AS warehouse_id,
  t.snapshot_date::TIMESTAMP AS snapshot_date,
  t.on_hand_quantity::INTEGER AS on_hand_quantity,
  t.reserved_quantity::INTEGER AS reserved_quantity,
  t.reorder_point::INTEGER AS reorder_point,
  t.stock_value::NUMERIC(14, 2) AS stock_value
FROM retail_src.inventory_snapshots AS t
