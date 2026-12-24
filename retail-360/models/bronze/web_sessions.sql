MODEL (
  name retail_bronze.web_sessions,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [session_id],
  description 'Raw web session records as loaded from the source system. Visits to the website and mobile app. One row per web session.',
  tags ('bronze', 'marketing', 'retail360', 'synthetic'),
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
    is_bounce BOOLEAN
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
    is_bounce = 'True when only one page was seen'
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
  t.is_bounce::BOOLEAN AS is_bounce
FROM retail_src.web_sessions AS t
