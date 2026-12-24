MODEL (
  name retail_mart.device_usage,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [session_date, device_type],
  description 'Daily visits by device. One row per session date and device type combination.',
  tags ('mart', 'marketing', 'retail360', 'synthetic'),
  terms ('glossary.marketing'),
  columns (
    session_date TIMESTAMP,
    device_type TEXT,
    sessions BIGINT,
    page_views BIGINT,
    conversions BIGINT,
    bounces BIGINT,
    avg_duration_seconds NUMERIC(14, 2)
  ),
  column_descriptions (
    session_date = 'Date of the visit',
    device_type = 'Device used. One of: desktop, mobile, tablet',
    sessions = 'Number of visits',
    page_views = 'Pages viewed',
    conversions = 'Visits that ended in an order',
    bounces = 'Single page visits',
    avg_duration_seconds = 'Average visit length in seconds'
  ),
  assertions (unique_combination_of_columns(columns := (session_date, device_type)), not_null(columns := (session_date, device_type)))
);

SELECT
  t.session_date::TIMESTAMP AS session_date,
  t.device_type::TEXT AS device_type,
  (count(*))::BIGINT AS sessions,
  (sum(t.page_views))::BIGINT AS page_views,
  (count(*) FILTER (WHERE t.is_converted))::BIGINT AS conversions,
  (count(*) FILTER (WHERE t.is_bounce))::BIGINT AS bounces,
  (round(avg(t.duration_seconds), 2))::NUMERIC(14, 2) AS avg_duration_seconds
FROM retail_gold.fct_web_sessions AS t
GROUP BY 1, 2
