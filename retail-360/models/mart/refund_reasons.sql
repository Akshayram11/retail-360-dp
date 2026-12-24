MODEL (
  name retail_mart.refund_reasons,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [refund_month, refund_reason],
  description 'Monthly refunds by reason. One row per refund month and refund reason combination.',
  tags ('mart', 'finance', 'retail360', 'synthetic'),
  terms ('glossary.finance'),
  columns (
    refund_month TIMESTAMP,
    refund_reason TEXT,
    refunds BIGINT,
    refunded_value NUMERIC(14, 2),
    full_refunds BIGINT
  ),
  column_descriptions (
    refund_month = 'First day of the month of refund date',
    refund_reason = 'Why the money was returned. One of: damaged, not_as_described, late_delivery, changed_mind, duplicate_charge',
    refunds = 'Number of refunds',
    refunded_value = 'Amount refunded, in US dollars',
    full_refunds = 'Full refunds'
  ),
  assertions (unique_combination_of_columns(columns := (refund_month, refund_reason)), not_null(columns := (refund_month, refund_reason)))
);

SELECT
  t.refund_month::TIMESTAMP AS refund_month,
  t.refund_reason::TEXT AS refund_reason,
  (count(*))::BIGINT AS refunds,
  (sum(t.refund_amount))::NUMERIC(14, 2) AS refunded_value,
  (count(*) FILTER (WHERE t.is_full_refund))::BIGINT AS full_refunds
FROM retail_gold.fct_refunds AS t
GROUP BY 1, 2
