MODEL (
  name retail_bronze.payments,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [payment_id],
  description 'Raw payment records as loaded from the source system. One payment attempt for each order. One row per payment.',
  tags ('bronze', 'finance', 'retail360', 'synthetic'),
  terms ('glossary.finance'),
  columns (
    payment_id INTEGER,
    order_id INTEGER,
    payment_date TIMESTAMP,
    payment_method TEXT,
    payment_status TEXT,
    paid_amount NUMERIC(14, 2),
    processing_fee NUMERIC(14, 2)
  ),
  column_descriptions (
    payment_id = 'Unique identifier of the payment',
    order_id = 'Order paid for',
    payment_date = 'Date of the payment',
    payment_method = 'Instrument used. One of: card, upi, wallet, net_banking, cash_on_delivery, gift_card',
    payment_status = 'Outcome of the payment. One of: captured, captured, captured, captured, failed, pending',
    paid_amount = 'Amount paid, in US dollars',
    processing_fee = 'Fee charged by the payment provider, in US dollars'
  ),
  column_terms (
    paid_amount = ('glossary.revenue')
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
  t.processing_fee::NUMERIC(14, 2) AS processing_fee
FROM retail_src.payments AS t
