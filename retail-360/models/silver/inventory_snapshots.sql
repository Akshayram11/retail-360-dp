MODEL (
  name retail_silver.inventory_snapshots,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [snapshot_id],
  description 'Cleaned stock snapshot records with calendar columns, value bands and related attributes. Stock of a product in a warehouse on a date. One row per stock snapshot.',
  tags ('silver', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    snapshot_id INTEGER,
    product_id INTEGER,
    warehouse_id INTEGER,
    snapshot_date TIMESTAMP,
    on_hand_quantity INTEGER,
    reserved_quantity INTEGER,
    reorder_point INTEGER,
    stock_value NUMERIC(14, 2),
    snapshot_month TIMESTAMP,
    snapshot_weekday TEXT,
    stock_value_band TEXT,
    category_id INTEGER,
    brand_id INTEGER,
    warehouse_region TEXT
  ),
  column_descriptions (
    snapshot_id = 'Unique identifier of the stock snapshot',
    product_id = 'Product counted',
    warehouse_id = 'Warehouse counted',
    snapshot_date = 'Date of the count',
    on_hand_quantity = 'Units physically in stock',
    reserved_quantity = 'Units held for open orders',
    reorder_point = 'Stock level at which to reorder',
    stock_value = 'Value of the stock at cost, in US dollars',
    snapshot_month = 'First day of the month of snapshot date',
    snapshot_weekday = 'Day of week of snapshot date',
    stock_value_band = 'Size band of stock value: low under 50, medium under 500, high otherwise',
    category_id = 'Category of the product (from the product)',
    brand_id = 'Brand of the product (from the product)',
    warehouse_region = 'Sales region served. One of: north, south, east, west, central (from the warehouse)'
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
  t.stock_value::NUMERIC(14, 2) AS stock_value,
  (date_trunc('month', t.snapshot_date))::TIMESTAMP AS snapshot_month,
  (trim(to_char(t.snapshot_date, 'Day')))::TEXT AS snapshot_weekday,
  (CASE WHEN t.stock_value < 50 THEN 'low' WHEN t.stock_value < 500 THEN 'medium' ELSE 'high' END)::TEXT AS stock_value_band,
  p0.category_id::INTEGER AS category_id,
  p0.brand_id::INTEGER AS brand_id,
  p1.warehouse_region::TEXT AS warehouse_region
FROM retail_bronze.inventory_snapshots AS t
LEFT JOIN retail_bronze.products AS p0 ON p0.product_id = t.product_id
LEFT JOIN retail_bronze.warehouses AS p1 ON p1.warehouse_id = t.warehouse_id
