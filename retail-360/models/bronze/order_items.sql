MODEL (
  name retail_bronze.order_items,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [order_item_id],
  description 'Raw order line records as loaded from the source system. Lines of each order: one product and its quantity. One row per order line.',
  tags ('bronze', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    order_item_id INTEGER,
    order_id INTEGER,
    product_id INTEGER,
    quantity INTEGER,
    unit_price NUMERIC(14, 2),
    line_discount NUMERIC(14, 2),
    is_promotional BOOLEAN
  ),
  column_descriptions (
    order_item_id = 'Unique identifier of the order line',
    order_id = 'Order the line belongs to',
    product_id = 'Product ordered',
    quantity = 'Units of the product ordered',
    unit_price = 'Selling price of one unit, in US dollars',
    line_discount = 'Discount on the line, in US dollars',
    is_promotional = 'True when sold on promotion'
  ),
  assertions (unique_values(columns := (order_item_id)), not_null(columns := (order_item_id)))
);

SELECT
  t.order_item_id::INTEGER AS order_item_id,
  t.order_id::INTEGER AS order_id,
  t.product_id::INTEGER AS product_id,
  t.quantity::INTEGER AS quantity,
  t.unit_price::NUMERIC(14, 2) AS unit_price,
  t.line_discount::NUMERIC(14, 2) AS line_discount,
  t.is_promotional::BOOLEAN AS is_promotional
FROM retail_src.order_items AS t
