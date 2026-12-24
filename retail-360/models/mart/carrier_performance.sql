MODEL (
  name retail_mart.carrier_performance,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [carrier, shipped_month],
  description 'Monthly delivery performance by carrier. One row per carrier and shipped month combination.',
  tags ('mart', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    carrier TEXT,
    shipped_month TIMESTAMP,
    shipments BIGINT,
    shipping_cost NUMERIC(14, 2),
    avg_transit_days NUMERIC(14, 2),
    delayed BIGINT
  ),
  column_descriptions (
    carrier = 'Delivery company. One of: dhl, fedex, ups, bluedart, inhouse',
    shipped_month = 'First day of the month of shipped date',
    shipments = 'Number of shipments',
    shipping_cost = 'Cost paid to carriers, in US dollars',
    avg_transit_days = 'Average days in transit',
    delayed = 'Shipments delivered late'
  ),
  assertions (unique_combination_of_columns(columns := (carrier, shipped_month)), not_null(columns := (carrier, shipped_month)))
);

SELECT
  t.carrier::TEXT AS carrier,
  t.shipped_month::TIMESTAMP AS shipped_month,
  (count(*))::BIGINT AS shipments,
  (sum(t.shipping_cost))::NUMERIC(14, 2) AS shipping_cost,
  (round(avg(t.transit_days), 2))::NUMERIC(14, 2) AS avg_transit_days,
  (count(*) FILTER (WHERE t.is_delayed))::BIGINT AS delayed
FROM retail_gold.fct_shipments AS t
GROUP BY 1, 2
