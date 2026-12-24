MODEL (
  name retail_silver.returns,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [return_id],
  description 'Cleaned return records with calendar columns, value bands and related attributes. Products sent back by customers. One row per return.',
  tags ('silver', 'customer_service', 'retail360', 'synthetic'),
  terms ('glossary.customer_service'),
  columns (
    return_id INTEGER,
    order_item_id INTEGER,
    warehouse_id INTEGER,
    return_date TIMESTAMP,
    return_condition TEXT,
    returned_quantity INTEGER,
    restocking_cost NUMERIC(14, 2),
    is_resellable BOOLEAN,
    return_month TIMESTAMP,
    return_weekday TEXT,
    restocking_cost_band TEXT,
    order_id INTEGER,
    product_id INTEGER,
    warehouse_region TEXT
  ),
  column_descriptions (
    return_id = 'Unique identifier of the return',
    order_item_id = 'Order line returned',
    warehouse_id = 'Warehouse that received it',
    return_date = 'Date the return was received',
    return_condition = 'State of the returned item. One of: unopened, opened, damaged, defective',
    returned_quantity = 'Units returned',
    restocking_cost = 'Cost of handling the return, in US dollars',
    is_resellable = 'True when it can be sold again',
    return_month = 'First day of the month of return date',
    return_weekday = 'Day of week of return date',
    restocking_cost_band = 'Size band of restocking cost: low under 50, medium under 500, high otherwise',
    order_id = 'Order the line belongs to (from the order line)',
    product_id = 'Product ordered (from the order line)',
    warehouse_region = 'Sales region served. One of: north, south, east, west, central (from the warehouse)'
  ),
  assertions (unique_values(columns := (return_id)), not_null(columns := (return_id)))
);

SELECT
  t.return_id::INTEGER AS return_id,
  t.order_item_id::INTEGER AS order_item_id,
  t.warehouse_id::INTEGER AS warehouse_id,
  t.return_date::TIMESTAMP AS return_date,
  t.return_condition::TEXT AS return_condition,
  t.returned_quantity::INTEGER AS returned_quantity,
  t.restocking_cost::NUMERIC(14, 2) AS restocking_cost,
  t.is_resellable::BOOLEAN AS is_resellable,
  (date_trunc('month', t.return_date))::TIMESTAMP AS return_month,
  (trim(to_char(t.return_date, 'Day')))::TEXT AS return_weekday,
  (CASE WHEN t.restocking_cost < 50 THEN 'low' WHEN t.restocking_cost < 500 THEN 'medium' ELSE 'high' END)::TEXT AS restocking_cost_band,
  p0.order_id::INTEGER AS order_id,
  p0.product_id::INTEGER AS product_id,
  p1.warehouse_region::TEXT AS warehouse_region
FROM retail_bronze.returns AS t
LEFT JOIN retail_bronze.order_items AS p0 ON p0.order_item_id = t.order_item_id
LEFT JOIN retail_bronze.warehouses AS p1 ON p1.warehouse_id = t.warehouse_id
