MODEL (
  name retail_gold.dim_campaign,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [campaign_id],
  description 'Conformed campaign dimension: one row per campaign, used to slice every fact. One row per campaign.',
  tags ('gold', 'marketing', 'retail360', 'synthetic'),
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
    budget_amount_band TEXT,
    click_through_pct NUMERIC(6, 2),
    is_over_budget BOOLEAN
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
    budget_amount_band = 'Size band of budget amount: low under 50, medium under 500, high otherwise',
    click_through_pct = 'Clicks as a percent of impressions',
    is_over_budget = 'True when spend exceeded the budget'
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
  t.start_month::TIMESTAMP AS start_month,
  t.start_weekday::TEXT AS start_weekday,
  t.budget_amount_band::TEXT AS budget_amount_band,
  (round(100.0 * t.clicks / NULLIF(t.impressions, 0), 2))::NUMERIC(6, 2) AS click_through_pct,
  (t.spend_amount > t.budget_amount)::BOOLEAN AS is_over_budget
FROM retail_silver.campaigns AS t
