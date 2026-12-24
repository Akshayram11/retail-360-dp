MODEL (
  name retail_silver.order_lines,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [order_item_id],
  description 'Every order line with its order, product and category context. One row per order line.',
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
    brand_id INTEGER,
    order_date TIMESTAMP,
    order_month TIMESTAMP,
    order_status TEXT,
    customer_region TEXT,
    supplier_id INTEGER,
    unit_cost NUMERIC(14, 2),
    category_name TEXT,
    department TEXT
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
    brand_id = 'Brand of the product (from the product)',
    order_date = 'Date the order was placed (from the order)',
    order_month = 'First day of the month of order date (from the order)',
    order_status = 'Current state of the order. One of: completed, completed, completed, shipped, processing, cancelled (from the order)',
    customer_region = 'Sales region the customer lives in. One of: north, south, east, west, central (from the order)',
    supplier_id = 'Main supplier of the product (from the product)',
    unit_cost = 'Cost to buy one unit, in US dollars (from the product)',
    category_name = 'Display name of the category (from the category)',
    department = 'Department the category belongs to. One of: electronics, home, apparel, grocery, beauty, sports (from the category)'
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
  t.unit_price_band::TEXT AS unit_price_band,
  t.customer_id::INTEGER AS customer_id,
  t.sales_channel::TEXT AS sales_channel,
  t.category_id::INTEGER AS category_id,
  t.brand_id::INTEGER AS brand_id,
  o.order_date::TIMESTAMP AS order_date,
  o.order_month::TIMESTAMP AS order_month,
  o.order_status::TEXT AS order_status,
  o.customer_region::TEXT AS customer_region,
  p.supplier_id::INTEGER AS supplier_id,
  p.unit_cost::NUMERIC(14, 2) AS unit_cost,
  c.category_name::TEXT AS category_name,
  c.department::TEXT AS department
FROM retail_silver.order_items AS t
LEFT JOIN retail_silver.orders AS o ON o.order_id = t.order_id
LEFT JOIN retail_silver.products AS p ON p.product_id = t.product_id
LEFT JOIN retail_silver.categories AS c ON c.category_id = p.category_id
