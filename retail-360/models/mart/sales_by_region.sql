MODEL (
  name retail_mart.sales_by_region,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [order_month, customer_region],
  description 'Monthly sales by customer region. One row per order month and customer region combination.',
  tags ('mart', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    order_month TIMESTAMP,
    customer_region TEXT,
    orders BIGINT,
    net_revenue NUMERIC(14, 2),
    discounts NUMERIC(14, 2),
    units BIGINT,
    buyers BIGINT,
    avg_order_value NUMERIC(14, 2)
  ),
  column_descriptions (
    order_month = 'First day of the month of order date',
    customer_region = 'Sales region the customer lives in. One of: north, south, east, west, central',
    orders = 'Number of orders',
    net_revenue = 'Net revenue, in US dollars',
    discounts = 'Discount given, in US dollars',
    units = 'Units sold',
    buyers = 'Distinct customers who ordered',
    avg_order_value = 'Average net revenue per order, in US dollars'
  ),
  column_terms (
    net_revenue = ('glossary.revenue')
  ),
  assertions (unique_combination_of_columns(columns := (order_month, customer_region)), not_null(columns := (order_month, customer_region)))
);

SELECT
  t.order_month::TIMESTAMP AS order_month,
  t.customer_region::TEXT AS customer_region,
  (count(*))::BIGINT AS orders,
  (sum(t.net_revenue))::NUMERIC(14, 2) AS net_revenue,
  (sum(t.discount_amount))::NUMERIC(14, 2) AS discounts,
  (sum(t.item_count))::BIGINT AS units,
  (count(DISTINCT t.customer_id))::BIGINT AS buyers,
  (round(avg(t.net_revenue), 2))::NUMERIC(14, 2) AS avg_order_value
FROM retail_gold.fct_sales AS t
GROUP BY 1, 2
