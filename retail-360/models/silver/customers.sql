MODEL (
  name retail_silver.customers,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [customer_id],
  description 'Cleaned customer records with calendar columns, value bands and related attributes. Registered shoppers. One row per customer.',
  tags ('silver', 'customer', 'retail360', 'synthetic'),
  terms ('glossary.customer'),
  columns (
    customer_id INTEGER,
    customer_name TEXT,
    customer_region TEXT,
    loyalty_tier TEXT,
    acquisition_channel TEXT,
    signup_date TIMESTAMP,
    age_years INTEGER,
    is_marketing_opt_in BOOLEAN,
    is_test_account BOOLEAN,
    signup_month TIMESTAMP,
    signup_weekday TEXT
  ),
  column_descriptions (
    customer_id = 'Unique identifier of the customer',
    customer_name = 'Synthetic name of the customer',
    customer_region = 'Sales region the customer lives in. One of: north, south, east, west, central',
    loyalty_tier = 'Loyalty programme tier. One of: bronze, silver, gold, platinum',
    acquisition_channel = 'How the customer was first acquired. One of: organic, paid_search, social, referral, store, email',
    signup_date = 'Date the customer registered',
    age_years = 'Age in years',
    is_marketing_opt_in = 'True when the customer accepts marketing',
    is_test_account = 'True for internal test accounts',
    signup_month = 'First day of the month of signup date',
    signup_weekday = 'Day of week of signup date'
  ),
  column_terms (
    customer_id = ('glossary.customer')
  ),
  assertions (unique_values(columns := (customer_id)), not_null(columns := (customer_id)))
);

SELECT
  t.customer_id::INTEGER AS customer_id,
  t.customer_name::TEXT AS customer_name,
  t.customer_region::TEXT AS customer_region,
  t.loyalty_tier::TEXT AS loyalty_tier,
  t.acquisition_channel::TEXT AS acquisition_channel,
  t.signup_date::TIMESTAMP AS signup_date,
  t.age_years::INTEGER AS age_years,
  t.is_marketing_opt_in::BOOLEAN AS is_marketing_opt_in,
  t.is_test_account::BOOLEAN AS is_test_account,
  (date_trunc('month', t.signup_date))::TIMESTAMP AS signup_month,
  (trim(to_char(t.signup_date, 'Day')))::TEXT AS signup_weekday
FROM retail_bronze.customers AS t
