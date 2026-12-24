MODEL (
  name retail_bronze.stores,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [store_id],
  description 'Raw store records as loaded from the source system. Physical retail stores. One row per store.',
  tags ('bronze', 'store_operations', 'retail360', 'synthetic'),
  terms ('glossary.store_operations'),
  columns (
    store_id INTEGER,
    store_name TEXT,
    store_region TEXT,
    store_format TEXT,
    floor_area_sqft INTEGER,
    store_opened_date TIMESTAMP,
    is_franchise BOOLEAN
  ),
  column_descriptions (
    store_id = 'Unique identifier of the store',
    store_name = 'Display name of the store',
    store_region = 'Sales region of the store. One of: north, south, east, west, central',
    store_format = 'Store format. One of: flagship, standard, express, outlet',
    floor_area_sqft = 'Selling floor area in square feet',
    store_opened_date = 'Date the store opened',
    is_franchise = 'True when run by a franchisee'
  ),
  assertions (unique_values(columns := (store_id)), not_null(columns := (store_id)))
);

SELECT
  t.store_id::INTEGER AS store_id,
  t.store_name::TEXT AS store_name,
  t.store_region::TEXT AS store_region,
  t.store_format::TEXT AS store_format,
  t.floor_area_sqft::INTEGER AS floor_area_sqft,
  t.store_opened_date::TIMESTAMP AS store_opened_date,
  t.is_franchise::BOOLEAN AS is_franchise
FROM retail_src.stores AS t
