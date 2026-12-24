MODEL (
  name retail_mart.loyalty_tier_sales,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [order_month, loyalty_tier],
  description 'Monthly sales by loyalty tier. One row per order month and loyalty tier combination.',
  tags ('mart', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    order_month TIMESTAMP,
    loyalty_tier TEXT,
    orders BIGINT,
    net_revenue NUMERIC(14, 2),
    discounts NUMERIC(14, 2),
    units BIGINT,
    buyers BIGINT,
    avg_order_value NUMERIC(14, 2)
  ),
  column_descriptions (
    order_month = 'First day of the month of order date',
    loyalty_tier = 'Loyalty programme tier. One of: bronze, silver, gold, platinum',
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
  assertions (unique_combination_of_columns(columns := (order_month, loyalty_tier)), not_null(columns := (order_month, loyalty_tier)))
);

SELECT
  t.order_month::TIMESTAMP AS order_month,
  t.loyalty_tier::TEXT AS loyalty_tier,
  (count(*))::BIGINT AS orders,
  (sum(t.net_revenue))::NUMERIC(14, 2) AS net_revenue,
  (sum(t.discount_amount))::NUMERIC(14, 2) AS discounts,
  (sum(t.item_count))::BIGINT AS units,
  (count(DISTINCT t.customer_id))::BIGINT AS buyers,
  (round(avg(t.net_revenue), 2))::NUMERIC(14, 2) AS avg_order_value
FROM retail_gold.fct_sales AS t
GROUP BY 1, 2
