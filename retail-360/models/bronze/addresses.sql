MODEL (
  name retail_bronze.addresses,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [address_id],
  description 'Raw address records as loaded from the source system. Primary delivery address of each customer. One row per address.',
  tags ('bronze', 'customer', 'retail360', 'synthetic'),
  terms ('glossary.customer'),
  columns (
    address_id INTEGER,
    customer_id INTEGER,
    city TEXT,
    address_type TEXT,
    is_remote_area BOOLEAN
  ),
  column_descriptions (
    address_id = 'Unique identifier of the address',
    customer_id = 'Customer the address belongs to',
    city = 'City of the address. One of: Austin, Pune, Berlin, London, Toronto, Sydney, Tokyo, Madrid',
    address_type = 'Kind of dwelling. One of: home, office, pickup_point',
    is_remote_area = 'True when delivery needs a surcharge'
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
  t.is_remote_area::BOOLEAN AS is_remote_area
FROM retail_src.addresses AS t
