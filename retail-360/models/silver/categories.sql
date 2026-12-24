MODEL (
  name retail_silver.categories,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [category_id],
  description 'Cleaned category records with calendar columns, value bands and related attributes. Product categories used to group the assortment. One row per category.',
  tags ('silver', 'merchandising', 'retail360', 'synthetic'),
  terms ('glossary.merchandising'),
  columns (
    category_id INTEGER,
    category_name TEXT,
    department TEXT,
    target_margin_pct NUMERIC(6, 2),
    is_seasonal BOOLEAN
  ),
  column_descriptions (
    category_id = 'Unique identifier of the category',
    category_name = 'Display name of the category',
    department = 'Department the category belongs to. One of: electronics, home, apparel, grocery, beauty, sports',
    target_margin_pct = 'Gross margin the category is planned to earn, in percent',
    is_seasonal = 'True when demand is seasonal'
  ),
  assertions (unique_values(columns := (category_id)), not_null(columns := (category_id)))
);

SELECT
  t.category_id::INTEGER AS category_id,
  t.category_name::TEXT AS category_name,
  t.department::TEXT AS department,
  t.target_margin_pct::NUMERIC(6, 2) AS target_margin_pct,
  t.is_seasonal::BOOLEAN AS is_seasonal
FROM retail_bronze.categories AS t
