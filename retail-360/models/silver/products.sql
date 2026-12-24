MODEL (
  name retail_silver.products,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [product_id],
  description 'Cleaned product records with calendar columns, value bands and related attributes. The product assortment. One row per product.',
  tags ('silver', 'merchandising', 'retail360', 'synthetic'),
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
    is_discontinued BOOLEAN,
    launch_month TIMESTAMP,
    launch_weekday TEXT,
    list_price_band TEXT,
    category_name TEXT,
    department TEXT,
    brand_name TEXT,
    brand_tier TEXT,
    supplier_country TEXT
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
    is_discontinued = 'True when no longer replenished',
    launch_month = 'First day of the month of launch date',
    launch_weekday = 'Day of week of launch date',
    list_price_band = 'Size band of list price: low under 50, medium under 500, high otherwise',
    category_name = 'Display name of the category (from the category)',
    department = 'Department the category belongs to. One of: electronics, home, apparel, grocery, beauty, sports (from the category)',
    brand_name = 'Display name of the brand (from the brand)',
    brand_tier = 'Positioning of the brand. One of: value, mid, premium, luxury (from the brand)',
    supplier_country = 'Country the supplier ships from. One of: US, IN, DE, CN, VN, MX (from the supplier)'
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
  t.is_discontinued::BOOLEAN AS is_discontinued,
  (date_trunc('month', t.launch_date))::TIMESTAMP AS launch_month,
  (trim(to_char(t.launch_date, 'Day')))::TEXT AS launch_weekday,
  (CASE WHEN t.list_price < 50 THEN 'low' WHEN t.list_price < 500 THEN 'medium' ELSE 'high' END)::TEXT AS list_price_band,
  p0.category_name::TEXT AS category_name,
  p0.department::TEXT AS department,
  p1.brand_name::TEXT AS brand_name,
  p1.brand_tier::TEXT AS brand_tier,
  p2.supplier_country::TEXT AS supplier_country
FROM retail_bronze.products AS t
LEFT JOIN retail_bronze.categories AS p0 ON p0.category_id = t.category_id
LEFT JOIN retail_bronze.brands AS p1 ON p1.brand_id = t.brand_id
LEFT JOIN retail_bronze.suppliers AS p2 ON p2.supplier_id = t.supplier_id
