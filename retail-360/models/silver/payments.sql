MODEL (
  name retail_silver.payments,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [payment_id],
  description 'Cleaned payment records with calendar columns, value bands and related attributes. One payment attempt for each order. One row per payment.',
  tags ('silver', 'finance', 'retail360', 'synthetic'),
  terms ('glossary.finance'),
  columns (
    payment_id INTEGER,
    order_id INTEGER,
    payment_date TIMESTAMP,
    payment_method TEXT,
    payment_status TEXT,
    paid_amount NUMERIC(14, 2),
    processing_fee NUMERIC(14, 2),
    payment_month TIMESTAMP,
    payment_weekday TEXT,
    paid_amount_band TEXT,
    customer_id INTEGER,
    sales_channel TEXT
  ),
  column_descriptions (
    payment_id = 'Unique identifier of the payment',
    order_id = 'Order paid for',
    payment_date = 'Date of the payment',
    payment_method = 'Instrument used. One of: card, upi, wallet, net_banking, cash_on_delivery, gift_card',
    payment_status = 'Outcome of the payment. One of: captured, captured, captured, captured, failed, pending',
    paid_amount = 'Amount paid, in US dollars',
    processing_fee = 'Fee charged by the payment provider, in US dollars',
    payment_month = 'First day of the month of payment date',
    payment_weekday = 'Day of week of payment date',
    paid_amount_band = 'Size band of paid amount: low under 50, medium under 500, high otherwise',
    customer_id = 'Customer who placed the order (from the order)',
    sales_channel = 'Channel the order came through. One of: web, mobile_app, store, marketplace, phone (from the order)'
  ),
  column_terms (
    paid_amount = ('glossary.revenue'),
    customer_id = ('glossary.customer')
  ),
  assertions (unique_values(columns := (payment_id)), not_null(columns := (payment_id)))
);

SELECT
  t.payment_id::INTEGER AS payment_id,
  t.order_id::INTEGER AS order_id,
  t.payment_date::TIMESTAMP AS payment_date,
  t.payment_method::TEXT AS payment_method,
  t.payment_status::TEXT AS payment_status,
  t.paid_amount::NUMERIC(14, 2) AS paid_amount,
  t.processing_fee::NUMERIC(14, 2) AS processing_fee,
  (date_trunc('month', t.payment_date))::TIMESTAMP AS payment_month,
  (trim(to_char(t.payment_date, 'Day')))::TEXT AS payment_weekday,
  (CASE WHEN t.paid_amount < 50 THEN 'low' WHEN t.paid_amount < 500 THEN 'medium' ELSE 'high' END)::TEXT AS paid_amount_band,
  p0.customer_id::INTEGER AS customer_id,
  p0.sales_channel::TEXT AS sales_channel
FROM retail_bronze.payments AS t
LEFT JOIN retail_bronze.orders AS p0 ON p0.order_id = t.order_id
