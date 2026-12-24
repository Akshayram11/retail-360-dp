MODEL (
  name retail_mart.product_performance,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [product_id],
  description 'Sales and margin of each product. One row per product combination.',
  tags ('mart', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    product_id INTEGER,
    lines BIGINT,
    units BIGINT,
    revenue NUMERIC(14, 2),
    margin NUMERIC(14, 2),
    orders BIGINT
  ),
  column_descriptions (
    product_id = 'Product ordered',
    lines = 'Number of order lines',
    units = 'Units sold',
    revenue = 'Line revenue, in US dollars',
    margin = 'Line margin, in US dollars',
    orders = 'Distinct orders'
  ),
  column_terms (
    revenue = ('glossary.revenue'),
    margin = ('glossary.revenue')
  ),
  assertions (unique_values(columns := (product_id)), not_null(columns := (product_id)))
);

SELECT
  t.product_id::INTEGER AS product_id,
  (count(*))::BIGINT AS lines,
  (sum(t.quantity))::BIGINT AS units,
  (sum(t.line_revenue))::NUMERIC(14, 2) AS revenue,
  (sum(t.line_margin))::NUMERIC(14, 2) AS margin,
  (count(DISTINCT t.order_id))::BIGINT AS orders
FROM retail_gold.fct_order_lines AS t
GROUP BY 1
