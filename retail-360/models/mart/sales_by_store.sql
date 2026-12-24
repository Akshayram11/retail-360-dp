MODEL (
  name retail_mart.sales_by_store,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [store_id, order_month],
  description 'Monthly sales credited to each store. One row per store and order month combination.',
  tags ('mart', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    store_id INTEGER,
    order_month TIMESTAMP,
    orders BIGINT,
    net_revenue NUMERIC(14, 2),
    discounts NUMERIC(14, 2),
    units BIGINT,
    buyers BIGINT,
    avg_order_value NUMERIC(14, 2)
  ),
  column_descriptions (
    store_id = 'Store credited with the order',
    order_month = 'First day of the month of order date',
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
  assertions (unique_combination_of_columns(columns := (store_id, order_month)), not_null(columns := (store_id, order_month)))
);

SELECT
  t.store_id::INTEGER AS store_id,
  t.order_month::TIMESTAMP AS order_month,
  (count(*))::BIGINT AS orders,
  (sum(t.net_revenue))::NUMERIC(14, 2) AS net_revenue,
  (sum(t.discount_amount))::NUMERIC(14, 2) AS discounts,
  (sum(t.item_count))::BIGINT AS units,
  (count(DISTINCT t.customer_id))::BIGINT AS buyers,
  (round(avg(t.net_revenue), 2))::NUMERIC(14, 2) AS avg_order_value
FROM retail_gold.fct_sales AS t
GROUP BY 1, 2
