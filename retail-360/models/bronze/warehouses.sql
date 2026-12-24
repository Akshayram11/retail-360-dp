MODEL (
  name retail_bronze.warehouses,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [warehouse_id],
  description 'Raw warehouse records as loaded from the source system. Distribution centres that hold stock. One row per warehouse.',
  tags ('bronze', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    warehouse_id INTEGER,
    warehouse_name TEXT,
    warehouse_region TEXT,
    capacity_units INTEGER,
    is_automated BOOLEAN,
    opened_date TIMESTAMP
  ),
  column_descriptions (
    warehouse_id = 'Unique identifier of the warehouse',
    warehouse_name = 'Display name of the warehouse',
    warehouse_region = 'Sales region served. One of: north, south, east, west, central',
    capacity_units = 'Storage capacity in units',
    is_automated = 'True when picking is automated',
    opened_date = 'Date the warehouse opened'
  ),
  assertions (unique_values(columns := (warehouse_id)), not_null(columns := (warehouse_id)))
);

SELECT
  t.warehouse_id::INTEGER AS warehouse_id,
  t.warehouse_name::TEXT AS warehouse_name,
  t.warehouse_region::TEXT AS warehouse_region,
  t.capacity_units::INTEGER AS capacity_units,
  t.is_automated::BOOLEAN AS is_automated,
  t.opened_date::TIMESTAMP AS opened_date
FROM retail_src.warehouses AS t
