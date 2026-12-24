MODEL (
  name retail_silver.brands,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [brand_id],
  description 'Cleaned brand records with calendar columns, value bands and related attributes. Brands sold by the retailer. One row per brand.',
  tags ('silver', 'merchandising', 'retail360', 'synthetic'),
  terms ('glossary.merchandising'),
  columns (
    brand_id INTEGER,
    brand_name TEXT,
    brand_tier TEXT,
    origin_country TEXT,
    is_private_label BOOLEAN
  ),
  column_descriptions (
    brand_id = 'Unique identifier of the brand',
    brand_name = 'Display name of the brand',
    brand_tier = 'Positioning of the brand. One of: value, mid, premium, luxury',
    origin_country = 'Country the brand comes from. One of: US, IN, DE, CN, JP, GB',
    is_private_label = 'True for the retailer''s own brand'
  ),
  assertions (unique_values(columns := (brand_id)), not_null(columns := (brand_id)))
);

SELECT
  t.brand_id::INTEGER AS brand_id,
  t.brand_name::TEXT AS brand_name,
  t.brand_tier::TEXT AS brand_tier,
  t.origin_country::TEXT AS origin_country,
  t.is_private_label::BOOLEAN AS is_private_label
FROM retail_bronze.brands AS t
