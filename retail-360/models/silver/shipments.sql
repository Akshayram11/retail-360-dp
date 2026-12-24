MODEL (
  name retail_silver.shipments,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [shipment_id],
  description 'Cleaned shipment records with calendar columns, value bands and related attributes. Deliveries of orders from a warehouse. One row per shipment.',
  tags ('silver', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    shipment_id INTEGER,
    order_id INTEGER,
    warehouse_id INTEGER,
    shipped_date TIMESTAMP,
    carrier TEXT,
    transit_days INTEGER,
    shipping_cost NUMERIC(14, 2),
    is_delayed BOOLEAN,
    shipped_month TIMESTAMP,
    shipped_weekday TEXT,
    shipping_cost_band TEXT,
    customer_id INTEGER,
    sales_channel TEXT,
    warehouse_region TEXT
  ),
  column_descriptions (
    shipment_id = 'Unique identifier of the shipment',
    order_id = 'Order delivered',
    warehouse_id = 'Warehouse that shipped it',
    shipped_date = 'Date the parcel left the warehouse',
    carrier = 'Delivery company. One of: dhl, fedex, ups, bluedart, inhouse',
    transit_days = 'Days in transit',
    shipping_cost = 'Cost paid to the carrier, in US dollars',
    is_delayed = 'True when delivered after the promise date',
    shipped_month = 'First day of the month of shipped date',
    shipped_weekday = 'Day of week of shipped date',
    shipping_cost_band = 'Size band of shipping cost: low under 50, medium under 500, high otherwise',
    customer_id = 'Customer who placed the order (from the order)',
    sales_channel = 'Channel the order came through. One of: web, mobile_app, store, marketplace, phone (from the order)',
    warehouse_region = 'Sales region served. One of: north, south, east, west, central (from the warehouse)'
  ),
  column_terms (
    customer_id = ('glossary.customer')
  ),
  assertions (unique_values(columns := (shipment_id)), not_null(columns := (shipment_id)))
);

SELECT
  t.shipment_id::INTEGER AS shipment_id,
  t.order_id::INTEGER AS order_id,
  t.warehouse_id::INTEGER AS warehouse_id,
  t.shipped_date::TIMESTAMP AS shipped_date,
  t.carrier::TEXT AS carrier,
  t.transit_days::INTEGER AS transit_days,
  t.shipping_cost::NUMERIC(14, 2) AS shipping_cost,
  t.is_delayed::BOOLEAN AS is_delayed,
  (date_trunc('month', t.shipped_date))::TIMESTAMP AS shipped_month,
  (trim(to_char(t.shipped_date, 'Day')))::TEXT AS shipped_weekday,
  (CASE WHEN t.shipping_cost < 50 THEN 'low' WHEN t.shipping_cost < 500 THEN 'medium' ELSE 'high' END)::TEXT AS shipping_cost_band,
  p0.customer_id::INTEGER AS customer_id,
  p0.sales_channel::TEXT AS sales_channel,
  p1.warehouse_region::TEXT AS warehouse_region
FROM retail_bronze.shipments AS t
LEFT JOIN retail_bronze.orders AS p0 ON p0.order_id = t.order_id
LEFT JOIN retail_bronze.warehouses AS p1 ON p1.warehouse_id = t.warehouse_id
