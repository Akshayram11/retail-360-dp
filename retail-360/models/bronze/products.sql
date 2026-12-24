MODEL (
  name retail_bronze.products,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [product_id],
  description 'Raw product records as loaded from the source system. The product assortment. One row per product.',
  tags ('bronze', 'merchandising', 'retail360', 'synthetic'),
  terms ('glossary.merchandising'),
  columns (
    product_id INTEGER,
    product_name TEXT,
    category_id INTEGER,
    brand_id INTEGER,
    supplier_id INTEGER,
    list_price NUMERIC(14, 2),
    unit_cost NUMERIC(14, 2),
    weight_grams INTEGER,
    launch_date TIMESTAMP,
    is_discontinued BOOLEAN
  ),
  column_descriptions (
    product_id = 'Unique identifier of the product',
    product_name = 'Display name of the product',
    category_id = 'Category of the product',
    brand_id = 'Brand of the product',
    supplier_id = 'Main supplier of the product',
    list_price = 'Recommended selling price, in US dollars',
    unit_cost = 'Cost to buy one unit, in US dollars',
    weight_grams = 'Shipping weight in grams',
    launch_date = 'Date the product was first sold',
    is_discontinued = 'True when no longer replenished'
  ),
  assertions (unique_values(columns := (product_id)), not_null(columns := (product_id)))
);

SELECT
  t.product_id::INTEGER AS product_id,
  t.product_name::TEXT AS product_name,
  t.category_id::INTEGER AS category_id,
  t.brand_id::INTEGER AS brand_id,
  t.supplier_id::INTEGER AS supplier_id,
  t.list_price::NUMERIC(14, 2) AS list_price,
  t.unit_cost::NUMERIC(14, 2) AS unit_cost,
  t.weight_grams::INTEGER AS weight_grams,
  t.launch_date::TIMESTAMP AS launch_date,
  t.is_discontinued::BOOLEAN AS is_discontinued
FROM retail_src.products AS t
