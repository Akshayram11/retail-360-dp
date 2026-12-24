MODEL (
  name retail_silver.refunds,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [refund_id],
  description 'Cleaned refund records with calendar columns, value bands and related attributes. Money returned to customers. One row per refund.',
  tags ('silver', 'finance', 'retail360', 'synthetic'),
  terms ('glossary.finance'),
  columns (
    refund_id INTEGER,
    order_id INTEGER,
    refund_date TIMESTAMP,
    refund_reason TEXT,
    refund_amount NUMERIC(14, 2),
    is_full_refund BOOLEAN,
    refund_month TIMESTAMP,
    refund_weekday TEXT,
    refund_amount_band TEXT,
    customer_id INTEGER,
    sales_channel TEXT
  ),
  column_descriptions (
    refund_id = 'Unique identifier of the refund',
    order_id = 'Order being refunded',
    refund_date = 'Date the refund was issued',
    refund_reason = 'Why the money was returned. One of: damaged, not_as_described, late_delivery, changed_mind, duplicate_charge',
    refund_amount = 'Amount refunded, in US dollars',
    is_full_refund = 'True when the whole order was refunded',
    refund_month = 'First day of the month of refund date',
    refund_weekday = 'Day of week of refund date',
    refund_amount_band = 'Size band of refund amount: low under 50, medium under 500, high otherwise',
    customer_id = 'Customer who placed the order (from the order)',
    sales_channel = 'Channel the order came through. One of: web, mobile_app, store, marketplace, phone (from the order)'
  ),
  column_terms (
    refund_amount = ('glossary.revenue'),
    customer_id = ('glossary.customer')
  ),
  assertions (unique_values(columns := (refund_id)), not_null(columns := (refund_id)))
);

SELECT
  t.refund_id::INTEGER AS refund_id,
  t.order_id::INTEGER AS order_id,
  t.refund_date::TIMESTAMP AS refund_date,
  t.refund_reason::TEXT AS refund_reason,
  t.refund_amount::NUMERIC(14, 2) AS refund_amount,
  t.is_full_refund::BOOLEAN AS is_full_refund,
  (date_trunc('month', t.refund_date))::TIMESTAMP AS refund_month,
  (trim(to_char(t.refund_date, 'Day')))::TEXT AS refund_weekday,
  (CASE WHEN t.refund_amount < 50 THEN 'low' WHEN t.refund_amount < 500 THEN 'medium' ELSE 'high' END)::TEXT AS refund_amount_band,
  p0.customer_id::INTEGER AS customer_id,
  p0.sales_channel::TEXT AS sales_channel
FROM retail_bronze.refunds AS t
LEFT JOIN retail_bronze.orders AS p0 ON p0.order_id = t.order_id
