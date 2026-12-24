MODEL (
  name retail_bronze.shipments,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [shipment_id],
  description 'Raw shipment records as loaded from the source system. Deliveries of orders from a warehouse. One row per shipment.',
  tags ('bronze', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    shipment_id INTEGER,
    order_id INTEGER,
    warehouse_id INTEGER,
    shipped_date TIMESTAMP,
    carrier TEXT,
    transit_days INTEGER,
    shipping_cost NUMERIC(14, 2),
    is_delayed BOOLEAN
  ),
  column_descriptions (
    shipment_id = 'Unique identifier of the shipment',
    order_id = 'Order delivered',
    warehouse_id = 'Warehouse that shipped it',
    shipped_date = 'Date the parcel left the warehouse',
    carrier = 'Delivery company. One of: dhl, fedex, ups, bluedart, inhouse',
    transit_days = 'Days in transit',
    shipping_cost = 'Cost paid to the carrier, in US dollars',
    is_delayed = 'True when delivered after the promise date'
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
  t.is_delayed::BOOLEAN AS is_delayed
FROM retail_src.shipments AS t
