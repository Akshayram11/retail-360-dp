MODEL (
  name retail_silver.stores,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [store_id],
  description 'Cleaned store records with calendar columns, value bands and related attributes. Physical retail stores. One row per store.',
  tags ('silver', 'store_operations', 'retail360', 'synthetic'),
  terms ('glossary.store_operations'),
  columns (
    store_id INTEGER,
    store_name TEXT,
    store_region TEXT,
    store_format TEXT,
    floor_area_sqft INTEGER,
    store_opened_date TIMESTAMP,
    is_franchise BOOLEAN,
    store_opened_month TIMESTAMP,
    store_opened_weekday TEXT
  ),
  column_descriptions (
    store_id = 'Unique identifier of the store',
    store_name = 'Display name of the store',
    store_region = 'Sales region of the store. One of: north, south, east, west, central',
    store_format = 'Store format. One of: flagship, standard, express, outlet',
    floor_area_sqft = 'Selling floor area in square feet',
    store_opened_date = 'Date the store opened',
    is_franchise = 'True when run by a franchisee',
    store_opened_month = 'First day of the month of store opened date',
    store_opened_weekday = 'Day of week of store opened date'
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
  t.is_franchise::BOOLEAN AS is_franchise,
  (date_trunc('month', t.store_opened_date))::TIMESTAMP AS store_opened_month,
  (trim(to_char(t.store_opened_date, 'Day')))::TEXT AS store_opened_weekday
FROM retail_bronze.stores AS t
