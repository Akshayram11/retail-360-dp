MODEL (
  name retail_gold.fct_converted_sessions,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [session_id],
  description 'Visits that ended in an order. One row per web session.',
  tags ('gold', 'marketing', 'retail360', 'synthetic'),
  terms ('glossary.marketing'),
  columns (
    session_id INTEGER,
    customer_id INTEGER,
    campaign_id INTEGER,
    session_date TIMESTAMP,
    device_type TEXT,
    traffic_source TEXT,
    page_views INTEGER,
    duration_seconds INTEGER,
    is_converted BOOLEAN,
    is_bounce BOOLEAN,
    session_month TIMESTAMP,
    session_weekday TEXT,
    customer_region TEXT,
    loyalty_tier TEXT,
    campaign_channel TEXT,
    objective TEXT
  ),
  column_descriptions (
    session_id = 'Unique identifier of the web session',
    customer_id = 'Signed-in customer',
    campaign_id = 'Campaign that brought the visit',
    session_date = 'Date of the visit',
    device_type = 'Device used. One of: desktop, mobile, tablet',
    traffic_source = 'Where the visit came from. One of: direct, search, social, email, referral, ads',
    page_views = 'Pages viewed',
    duration_seconds = 'Length of the visit in seconds',
    is_converted = 'True when the visit ended in an order',
    is_bounce = 'True when only one page was seen',
    session_month = 'First day of the month of session date',
    session_weekday = 'Day of week of session date',
    customer_region = 'Sales region the customer lives in. One of: north, south, east, west, central (from the customer)',
    loyalty_tier = 'Loyalty programme tier. One of: bronze, silver, gold, platinum (from the customer)',
    campaign_channel = 'Marketing channel. One of: search, social, email, display, affiliate, tv (from the campaign)',
    objective = 'What the campaign aims for. One of: acquisition, retention, clearance, awareness (from the campaign)'
  ),
  column_terms (
    customer_id = ('glossary.customer')
  ),
  assertions (unique_values(columns := (session_id)), not_null(columns := (session_id)))
);

SELECT
  t.session_id::INTEGER AS session_id,
  t.customer_id::INTEGER AS customer_id,
  t.campaign_id::INTEGER AS campaign_id,
  t.session_date::TIMESTAMP AS session_date,
  t.device_type::TEXT AS device_type,
  t.traffic_source::TEXT AS traffic_source,
  t.page_views::INTEGER AS page_views,
  t.duration_seconds::INTEGER AS duration_seconds,
  t.is_converted::BOOLEAN AS is_converted,
  t.is_bounce::BOOLEAN AS is_bounce,
  t.session_month::TIMESTAMP AS session_month,
  t.session_weekday::TEXT AS session_weekday,
  t.customer_region::TEXT AS customer_region,
  t.loyalty_tier::TEXT AS loyalty_tier,
  t.campaign_channel::TEXT AS campaign_channel,
  t.objective::TEXT AS objective
FROM retail_gold.fct_web_sessions AS t
WHERE t.is_converted
