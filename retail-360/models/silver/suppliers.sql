MODEL (
  name retail_silver.suppliers,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [supplier_id],
  description 'Cleaned supplier records with calendar columns, value bands and related attributes. Companies that supply products. One row per supplier.',
  tags ('silver', 'supply_chain', 'retail360', 'synthetic'),
  terms ('glossary.supply_chain'),
  columns (
    supplier_id INTEGER,
    supplier_name TEXT,
    supplier_country TEXT,
    payment_terms TEXT,
    quality_score NUMERIC(6, 2),
    lead_time_days INTEGER,
    is_preferred BOOLEAN
  ),
  column_descriptions (
    supplier_id = 'Unique identifier of the supplier',
    supplier_name = 'Legal name of the supplier',
    supplier_country = 'Country the supplier ships from. One of: US, IN, DE, CN, VN, MX',
    payment_terms = 'Agreed payment terms. One of: net_15, net_30, net_45, net_60',
    quality_score = 'Quality rating from 1 (poor) to 5 (excellent)',
    lead_time_days = 'Usual days from purchase order to receipt',
    is_preferred = 'True for preferred suppliers'
  ),
  assertions (unique_values(columns := (supplier_id)), not_null(columns := (supplier_id)))
);

SELECT
  t.supplier_id::INTEGER AS supplier_id,
  t.supplier_name::TEXT AS supplier_name,
  t.supplier_country::TEXT AS supplier_country,
  t.payment_terms::TEXT AS payment_terms,
  t.quality_score::NUMERIC(6, 2) AS quality_score,
  t.lead_time_days::INTEGER AS lead_time_days,
  t.is_preferred::BOOLEAN AS is_preferred
FROM retail_bronze.suppliers AS t
