MODEL (
  name retail_mart.web_traffic,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [session_month, traffic_source],
  description 'Monthly visits by traffic source. One row per session month and traffic source combination.',
  tags ('mart', 'marketing', 'retail360', 'synthetic'),
  terms ('glossary.marketing'),
  columns (
    session_month TIMESTAMP,
    traffic_source TEXT,
    sessions BIGINT,
    page_views BIGINT,
    conversions BIGINT,
    bounces BIGINT,
    avg_duration_seconds NUMERIC(14, 2)
  ),
  column_descriptions (
    session_month = 'First day of the month of session date',
    traffic_source = 'Where the visit came from. One of: direct, search, social, email, referral, ads',
    sessions = 'Number of visits',
    page_views = 'Pages viewed',
    conversions = 'Visits that ended in an order',
    bounces = 'Single page visits',
    avg_duration_seconds = 'Average visit length in seconds'
  ),
  assertions (unique_combination_of_columns(columns := (session_month, traffic_source)), not_null(columns := (session_month, traffic_source)))
);

SELECT
  t.session_month::TIMESTAMP AS session_month,
  t.traffic_source::TEXT AS traffic_source,
  (count(*))::BIGINT AS sessions,
  (sum(t.page_views))::BIGINT AS page_views,
  (count(*) FILTER (WHERE t.is_converted))::BIGINT AS conversions,
  (count(*) FILTER (WHERE t.is_bounce))::BIGINT AS bounces,
  (round(avg(t.duration_seconds), 2))::NUMERIC(14, 2) AS avg_duration_seconds
FROM retail_gold.fct_web_sessions AS t
GROUP BY 1, 2
