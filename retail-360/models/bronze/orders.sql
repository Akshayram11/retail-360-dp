MODEL (
  name retail_bronze.orders,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [order_id],
  description 'Raw order records as loaded from the source system. Customer orders across every sales channel. One row per order.',
  tags ('bronze', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    order_id INTEGER,
    customer_id INTEGER,
    store_id INTEGER,
    campaign_id INTEGER,
    order_date TIMESTAMP,
    sales_channel TEXT,
    order_status TEXT,
    gross_amount NUMERIC(14, 2),
    discount_amount NUMERIC(14, 2),
    tax_amount NUMERIC(14, 2),
    shipping_fee NUMERIC(14, 2),
    item_count INTEGER,
    is_gift BOOLEAN
  ),
  column_descriptions (
    order_id = 'Unique identifier of the order',
    customer_id = 'Customer who placed the order',
    store_id = 'Store credited with the order',
    campaign_id = 'Campaign credited with the order',
    order_date = 'Date the order was placed',
    sales_channel = 'Channel the order came through. One of: web, mobile_app, store, marketplace, phone',
    order_status = 'Current state of the order. One of: completed, completed, completed, shipped, processing, cancelled',
    gross_amount = 'Order value before discount and tax, in US dollars',
    discount_amount = 'Discount given, in US dollars',
    tax_amount = 'Tax charged, in US dollars',
    shipping_fee = 'Delivery fee charged, in US dollars',
    item_count = 'Units on the order',
    is_gift = 'True when sent as a gift'
  ),
  column_terms (
    customer_id = ('glossary.customer'),
    gross_amount = ('glossary.revenue'),
    discount_amount = ('glossary.revenue'),
    tax_amount = ('glossary.revenue')
  ),
  assertions (unique_values(columns := (order_id)), not_null(columns := (order_id)))
);

SELECT
  t.order_id::INTEGER AS order_id,
  t.customer_id::INTEGER AS customer_id,
  t.store_id::INTEGER AS store_id,
  t.campaign_id::INTEGER AS campaign_id,
  t.order_date::TIMESTAMP AS order_date,
  t.sales_channel::TEXT AS sales_channel,
  t.order_status::TEXT AS order_status,
  t.gross_amount::NUMERIC(14, 2) AS gross_amount,
  t.discount_amount::NUMERIC(14, 2) AS discount_amount,
  t.tax_amount::NUMERIC(14, 2) AS tax_amount,
  t.shipping_fee::NUMERIC(14, 2) AS shipping_fee,
  t.item_count::INTEGER AS item_count,
  t.is_gift::BOOLEAN AS is_gift
FROM retail_src.orders AS t
