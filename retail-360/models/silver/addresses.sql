MODEL (
  name retail_silver.addresses,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [address_id],
  description 'Cleaned address records with calendar columns, value bands and related attributes. Primary delivery address of each customer. One row per address.',
  tags ('silver', 'customer', 'retail360', 'synthetic'),
  terms ('glossary.customer'),
  columns (
    address_id INTEGER,
    customer_id INTEGER,
    city TEXT,
    address_type TEXT,
    is_remote_area BOOLEAN,
    customer_region TEXT,
    loyalty_tier TEXT
  ),
  column_descriptions (
    address_id = 'Unique identifier of the address',
    customer_id = 'Customer the address belongs to',
    city = 'City of the address. One of: Austin, Pune, Berlin, London, Toronto, Sydney, Tokyo, Madrid',
    address_type = 'Kind of dwelling. One of: home, office, pickup_point',
    is_remote_area = 'True when delivery needs a surcharge',
    customer_region = 'Sales region the customer lives in. One of: north, south, east, west, central (from the customer)',
    loyalty_tier = 'Loyalty programme tier. One of: bronze, silver, gold, platinum (from the customer)'
  ),
  column_terms (
    customer_id = ('glossary.customer')
  ),
  assertions (unique_values(columns := (address_id)), not_null(columns := (address_id)))
);

SELECT
  t.address_id::INTEGER AS address_id,
  t.customer_id::INTEGER AS customer_id,
  t.city::TEXT AS city,
  t.address_type::TEXT AS address_type,
  t.is_remote_area::BOOLEAN AS is_remote_area,
  p0.customer_region::TEXT AS customer_region,
  p0.loyalty_tier::TEXT AS loyalty_tier
FROM retail_bronze.addresses AS t
LEFT JOIN retail_bronze.customers AS p0 ON p0.customer_id = t.customer_id
