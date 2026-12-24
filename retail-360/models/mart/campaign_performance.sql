MODEL (
  name retail_mart.campaign_performance,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [campaign_id],
  description 'Orders and revenue credited to each campaign. One row per campaign combination.',
  tags ('mart', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    campaign_id INTEGER,
    orders BIGINT,
    net_revenue NUMERIC(14, 2),
    discounts NUMERIC(14, 2),
    units BIGINT,
    buyers BIGINT,
    avg_order_value NUMERIC(14, 2)
  ),
  column_descriptions (
    campaign_id = 'Campaign credited with the order',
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
  assertions (unique_values(columns := (campaign_id)), not_null(columns := (campaign_id)))
);

SELECT
  t.campaign_id::INTEGER AS campaign_id,
  (count(*))::BIGINT AS orders,
  (sum(t.net_revenue))::NUMERIC(14, 2) AS net_revenue,
  (sum(t.discount_amount))::NUMERIC(14, 2) AS discounts,
  (sum(t.item_count))::BIGINT AS units,
  (count(DISTINCT t.customer_id))::BIGINT AS buyers,
  (round(avg(t.net_revenue), 2))::NUMERIC(14, 2) AS avg_order_value
FROM retail_gold.fct_sales AS t
GROUP BY 1
