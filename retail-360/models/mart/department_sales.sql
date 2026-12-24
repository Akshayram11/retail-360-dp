MODEL (
  name retail_mart.department_sales,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [department, order_month],
  description 'Monthly sales and margin by department. One row per department and order month combination.',
  tags ('mart', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    department TEXT,
    order_month TIMESTAMP,
    lines BIGINT,
    units BIGINT,
    revenue NUMERIC(14, 2),
    margin NUMERIC(14, 2),
    orders BIGINT
  ),
  column_descriptions (
    department = 'Department the category belongs to. One of: electronics, home, apparel, grocery, beauty, sports',
    order_month = 'First day of the month of order date',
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
  assertions (unique_combination_of_columns(columns := (department, order_month)), not_null(columns := (department, order_month)))
);

SELECT
  t.department::TEXT AS department,
  t.order_month::TIMESTAMP AS order_month,
  (count(*))::BIGINT AS lines,
  (sum(t.quantity))::BIGINT AS units,
  (sum(t.line_revenue))::NUMERIC(14, 2) AS revenue,
  (sum(t.line_margin))::NUMERIC(14, 2) AS margin,
  (count(DISTINCT t.order_id))::BIGINT AS orders
FROM retail_gold.fct_order_lines AS t
GROUP BY 1, 2
