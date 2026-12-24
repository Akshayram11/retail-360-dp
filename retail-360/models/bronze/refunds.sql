MODEL (
  name retail_bronze.refunds,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [refund_id],
  description 'Raw refund records as loaded from the source system. Money returned to customers. One row per refund.',
  tags ('bronze', 'finance', 'retail360', 'synthetic'),
  terms ('glossary.finance'),
  columns (
    refund_id INTEGER,
    order_id INTEGER,
    refund_date TIMESTAMP,
    refund_reason TEXT,
    refund_amount NUMERIC(14, 2),
    is_full_refund BOOLEAN
  ),
  column_descriptions (
    refund_id = 'Unique identifier of the refund',
    order_id = 'Order being refunded',
    refund_date = 'Date the refund was issued',
    refund_reason = 'Why the money was returned. One of: damaged, not_as_described, late_delivery, changed_mind, duplicate_charge',
    refund_amount = 'Amount refunded, in US dollars',
    is_full_refund = 'True when the whole order was refunded'
  ),
  column_terms (
    refund_amount = ('glossary.revenue')
  ),
  assertions (unique_values(columns := (refund_id)), not_null(columns := (refund_id)))
);

SELECT
  t.refund_id::INTEGER AS refund_id,
  t.order_id::INTEGER AS order_id,
  t.refund_date::TIMESTAMP AS refund_date,
  t.refund_reason::TEXT AS refund_reason,
  t.refund_amount::NUMERIC(14, 2) AS refund_amount,
  t.is_full_refund::BOOLEAN AS is_full_refund
FROM retail_src.refunds AS t
