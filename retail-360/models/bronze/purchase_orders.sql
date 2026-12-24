MODEL (
  name retail_bronze.purchase_orders,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [purchase_order_id],
  description 'Raw purchase order records as loaded from the source system. Orders placed with suppliers to replenish stock. One row per purchase order.',
  tags ('bronze', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    purchase_order_id INTEGER,
    supplier_id INTEGER,
    warehouse_id INTEGER,
    product_id INTEGER,
    po_date TIMESTAMP,
    po_status TEXT,
    ordered_quantity INTEGER,
    po_amount NUMERIC(14, 2),
    days_to_receive INTEGER
  ),
  column_descriptions (
    purchase_order_id = 'Unique identifier of the purchase order',
    supplier_id = 'Supplier ordered from',
    warehouse_id = 'Warehouse to deliver to',
    product_id = 'Product ordered',
    po_date = 'Date the purchase order was raised',
    po_status = 'State of the purchase order. One of: open, received, received, received, cancelled',
    ordered_quantity = 'Units ordered',
    po_amount = 'Value of the purchase order, in US dollars',
    days_to_receive = 'Days until the goods arrived'
  ),
  column_terms (
    po_amount = ('glossary.revenue')
  ),
  assertions (unique_values(columns := (purchase_order_id)), not_null(columns := (purchase_order_id)))
);

SELECT
  t.purchase_order_id::INTEGER AS purchase_order_id,
  t.supplier_id::INTEGER AS supplier_id,
  t.warehouse_id::INTEGER AS warehouse_id,
  t.product_id::INTEGER AS product_id,
  t.po_date::TIMESTAMP AS po_date,
  t.po_status::TEXT AS po_status,
  t.ordered_quantity::INTEGER AS ordered_quantity,
  t.po_amount::NUMERIC(14, 2) AS po_amount,
  t.days_to_receive::INTEGER AS days_to_receive
FROM retail_src.purchase_orders AS t
