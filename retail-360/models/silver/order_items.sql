MODEL (
  name retail_silver.order_items,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [order_item_id],
  description 'Cleaned order line records with calendar columns, value bands and related attributes. Lines of each order: one product and its quantity. One row per order line.',
  tags ('silver', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    order_item_id INTEGER,
    order_id INTEGER,
    product_id INTEGER,
    quantity INTEGER,
    unit_price NUMERIC(14, 2),
    line_discount NUMERIC(14, 2),
    is_promotional BOOLEAN,
    unit_price_band TEXT,
    customer_id INTEGER,
    sales_channel TEXT,
    category_id INTEGER,
    brand_id INTEGER
  ),
  column_descriptions (
    order_item_id = 'Unique identifier of the order line',
    order_id = 'Order the line belongs to',
    product_id = 'Product ordered',
    quantity = 'Units of the product ordered',
    unit_price = 'Selling price of one unit, in US dollars',
    line_discount = 'Discount on the line, in US dollars',
    is_promotional = 'True when sold on promotion',
    unit_price_band = 'Size band of unit price: low under 50, medium under 500, high otherwise',
    customer_id = 'Customer who placed the order (from the order)',
    sales_channel = 'Channel the order came through. One of: web, mobile_app, store, marketplace, phone (from the order)',
    category_id = 'Category of the product (from the product)',
    brand_id = 'Brand of the product (from the product)'
  ),
  column_terms (
    customer_id = ('glossary.customer')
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
  t.is_promotional::BOOLEAN AS is_promotional,
  (CASE WHEN t.unit_price < 50 THEN 'low' WHEN t.unit_price < 500 THEN 'medium' ELSE 'high' END)::TEXT AS unit_price_band,
  p0.customer_id::INTEGER AS customer_id,
  p0.sales_channel::TEXT AS sales_channel,
  p1.category_id::INTEGER AS category_id,
  p1.brand_id::INTEGER AS brand_id
FROM retail_bronze.order_items AS t
LEFT JOIN retail_bronze.orders AS p0 ON p0.order_id = t.order_id
LEFT JOIN retail_bronze.products AS p1 ON p1.product_id = t.product_id
