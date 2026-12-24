MODEL (
  name retail_mart.payment_methods,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [payment_month, payment_method],
  description 'Monthly payments by method. One row per payment month and payment method combination.',
  tags ('mart', 'finance', 'retail360', 'synthetic'),
  terms ('glossary.finance'),
  columns (
    payment_month TIMESTAMP,
    payment_method TEXT,
    payments BIGINT,
    paid_value NUMERIC(14, 2),
    fees NUMERIC(14, 2),
    failures BIGINT
  ),
  column_descriptions (
    payment_month = 'First day of the month of payment date',
    payment_method = 'Instrument used. One of: card, upi, wallet, net_banking, cash_on_delivery, gift_card',
    payments = 'Payment attempts',
    paid_value = 'Amount paid, in US dollars',
    fees = 'Provider fees, in US dollars',
    failures = 'Failed payments'
  ),
  assertions (unique_combination_of_columns(columns := (payment_month, payment_method)), not_null(columns := (payment_month, payment_method)))
);

SELECT
  t.payment_month::TIMESTAMP AS payment_month,
  t.payment_method::TEXT AS payment_method,
  (count(*))::BIGINT AS payments,
  (sum(t.paid_amount))::NUMERIC(14, 2) AS paid_value,
  (sum(t.processing_fee))::NUMERIC(14, 2) AS fees,
  (count(*) FILTER (WHERE t.is_failed))::BIGINT AS failures
FROM retail_gold.fct_payments AS t
GROUP BY 1, 2
