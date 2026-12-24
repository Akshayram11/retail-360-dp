MODEL (
  name retail_bronze.returns,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [return_id],
  description 'Raw return records as loaded from the source system. Products sent back by customers. One row per return.',
  tags ('bronze', 'customer_service', 'retail360', 'synthetic'),
  terms ('glossary.customer_service'),
  columns (
    return_id INTEGER,
    order_item_id INTEGER,
    warehouse_id INTEGER,
    return_date TIMESTAMP,
    return_condition TEXT,
    returned_quantity INTEGER,
    restocking_cost NUMERIC(14, 2),
    is_resellable BOOLEAN
  ),
  column_descriptions (
    return_id = 'Unique identifier of the return',
    order_item_id = 'Order line returned',
    warehouse_id = 'Warehouse that received it',
    return_date = 'Date the return was received',
    return_condition = 'State of the returned item. One of: unopened, opened, damaged, defective',
    returned_quantity = 'Units returned',
    restocking_cost = 'Cost of handling the return, in US dollars',
    is_resellable = 'True when it can be sold again'
  ),
  assertions (unique_values(columns := (return_id)), not_null(columns := (return_id)))
);

SELECT
  t.return_id::INTEGER AS return_id,
  t.order_item_id::INTEGER AS order_item_id,
  t.warehouse_id::INTEGER AS warehouse_id,
  t.return_date::TIMESTAMP AS return_date,
  t.return_condition::TEXT AS return_condition,
  t.returned_quantity::INTEGER AS returned_quantity,
  t.restocking_cost::NUMERIC(14, 2) AS restocking_cost,
  t.is_resellable::BOOLEAN AS is_resellable
FROM retail_src.returns AS t
