MODEL (
  name retail_mart.product_stock,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [product_id],
  description 'Stock position of each product. One row per product combination.',
  tags ('mart', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    product_id INTEGER,
    counts BIGINT,
    available_units BIGINT,
    stock_value NUMERIC(14, 2),
    below_reorder BIGINT
  ),
  column_descriptions (
    product_id = 'Product counted',
    counts = 'Number of stock counts',
    available_units = 'Units available',
    stock_value = 'Value of stock at cost, in US dollars',
    below_reorder = 'Counts below the reorder point'
  ),
  assertions (unique_values(columns := (product_id)), not_null(columns := (product_id)))
);

SELECT
  t.product_id::INTEGER AS product_id,
  (count(*))::BIGINT AS counts,
  (sum(t.available_quantity))::BIGINT AS available_units,
  (sum(t.stock_value))::NUMERIC(14, 2) AS stock_value,
  (count(*) FILTER (WHERE t.is_below_reorder))::BIGINT AS below_reorder
FROM retail_gold.fct_inventory AS t
GROUP BY 1
