MODEL (
  name retail_silver.warehouses,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [warehouse_id],
  description 'Cleaned warehouse records with calendar columns, value bands and related attributes. Distribution centres that hold stock. One row per warehouse.',
  tags ('silver', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    warehouse_id INTEGER,
    warehouse_name TEXT,
    warehouse_region TEXT,
    capacity_units INTEGER,
    is_automated BOOLEAN,
    opened_date TIMESTAMP,
    opened_month TIMESTAMP,
    opened_weekday TEXT
  ),
  column_descriptions (
    warehouse_id = 'Unique identifier of the warehouse',
    warehouse_name = 'Display name of the warehouse',
    warehouse_region = 'Sales region served. One of: north, south, east, west, central',
    capacity_units = 'Storage capacity in units',
    is_automated = 'True when picking is automated',
    opened_date = 'Date the warehouse opened',
    opened_month = 'First day of the month of opened date',
    opened_weekday = 'Day of week of opened date'
  ),
  assertions (unique_values(columns := (warehouse_id)), not_null(columns := (warehouse_id)))
);

SELECT
  t.warehouse_id::INTEGER AS warehouse_id,
  t.warehouse_name::TEXT AS warehouse_name,
  t.warehouse_region::TEXT AS warehouse_region,
  t.capacity_units::INTEGER AS capacity_units,
  t.is_automated::BOOLEAN AS is_automated,
  t.opened_date::TIMESTAMP AS opened_date,
  (date_trunc('month', t.opened_date))::TIMESTAMP AS opened_month,
  (trim(to_char(t.opened_date, 'Day')))::TEXT AS opened_weekday
FROM retail_bronze.warehouses AS t
