MODEL (
  name retail_gold.fct_purchasing,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [purchase_order_id],
  description 'Purchasing fact: purchase orders raised with suppliers. One row per purchase order.',
  tags ('gold', 'supply_chain', 'retail360', 'synthetic'),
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
    days_to_receive INTEGER,
    po_month TIMESTAMP,
    po_weekday TEXT,
    po_amount_band TEXT,
    supplier_country TEXT,
    warehouse_region TEXT,
    category_id INTEGER,
    brand_id INTEGER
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
    days_to_receive = 'Days until the goods arrived',
    po_month = 'First day of the month of po date',
    po_weekday = 'Day of week of po date',
    po_amount_band = 'Size band of po amount: low under 50, medium under 500, high otherwise',
    supplier_country = 'Country the supplier ships from. One of: US, IN, DE, CN, VN, MX (from the supplier)',
    warehouse_region = 'Sales region served. One of: north, south, east, west, central (from the warehouse)',
    category_id = 'Category of the product (from the product)',
    brand_id = 'Brand of the product (from the product)'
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
  t.days_to_receive::INTEGER AS days_to_receive,
  t.po_month::TIMESTAMP AS po_month,
  t.po_weekday::TEXT AS po_weekday,
  t.po_amount_band::TEXT AS po_amount_band,
  t.supplier_country::TEXT AS supplier_country,
  t.warehouse_region::TEXT AS warehouse_region,
  t.category_id::INTEGER AS category_id,
  t.brand_id::INTEGER AS brand_id
FROM retail_silver.purchase_orders AS t
