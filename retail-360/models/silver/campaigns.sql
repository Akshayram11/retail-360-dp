MODEL (
  name retail_silver.campaigns,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [campaign_id],
  description 'Cleaned campaign records with calendar columns, value bands and related attributes. Marketing campaigns. One row per campaign.',
  tags ('silver', 'marketing', 'retail360', 'synthetic'),
  terms ('glossary.marketing'),
  columns (
    campaign_id INTEGER,
    campaign_name TEXT,
    campaign_channel TEXT,
    objective TEXT,
    start_date TIMESTAMP,
    budget_amount NUMERIC(14, 2),
    spend_amount NUMERIC(14, 2),
    impressions INTEGER,
    clicks INTEGER,
    start_month TIMESTAMP,
    start_weekday TEXT,
    budget_amount_band TEXT
  ),
  column_descriptions (
    campaign_id = 'Unique identifier of the campaign',
    campaign_name = 'Name of the campaign',
    campaign_channel = 'Marketing channel. One of: search, social, email, display, affiliate, tv',
    objective = 'What the campaign aims for. One of: acquisition, retention, clearance, awareness',
    start_date = 'First day of the campaign',
    budget_amount = 'Planned spend, in US dollars',
    spend_amount = 'Actual spend, in US dollars',
    impressions = 'Times the adverts were shown',
    clicks = 'Clicks on the adverts',
    start_month = 'First day of the month of start date',
    start_weekday = 'Day of week of start date',
    budget_amount_band = 'Size band of budget amount: low under 50, medium under 500, high otherwise'
  ),
  column_terms (
    budget_amount = ('glossary.revenue'),
    spend_amount = ('glossary.revenue')
  ),
  assertions (unique_values(columns := (campaign_id)), not_null(columns := (campaign_id)))
);

SELECT
  t.campaign_id::INTEGER AS campaign_id,
  t.campaign_name::TEXT AS campaign_name,
  t.campaign_channel::TEXT AS campaign_channel,
  t.objective::TEXT AS objective,
  t.start_date::TIMESTAMP AS start_date,
  t.budget_amount::NUMERIC(14, 2) AS budget_amount,
  t.spend_amount::NUMERIC(14, 2) AS spend_amount,
  t.impressions::INTEGER AS impressions,
  t.clicks::INTEGER AS clicks,
  (date_trunc('month', t.start_date))::TIMESTAMP AS start_month,
  (trim(to_char(t.start_date, 'Day')))::TEXT AS start_weekday,
  (CASE WHEN t.budget_amount < 50 THEN 'low' WHEN t.budget_amount < 500 THEN 'medium' ELSE 'high' END)::TEXT AS budget_amount_band
FROM retail_bronze.campaigns AS t
