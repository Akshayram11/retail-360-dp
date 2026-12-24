MODEL (
  name retail_gold.dim_customer,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [customer_id],
  description 'Conformed customer dimension: one row per customer, used to slice every fact. One row per customer.',
  tags ('gold', 'customer', 'retail360', 'synthetic'),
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
    signup_weekday TEXT,
    city TEXT,
    address_type TEXT,
    is_remote_area BOOLEAN,
    age_band TEXT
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
    signup_weekday = 'Day of week of signup date',
    city = 'City of the address. One of: Austin, Pune, Berlin, London, Toronto, Sydney, Tokyo, Madrid (from the address)',
    address_type = 'Kind of dwelling. One of: home, office, pickup_point (from the address)',
    is_remote_area = 'True when delivery needs a surcharge (from the address)',
    age_band = 'Age group of the customer'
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
  t.signup_month::TIMESTAMP AS signup_month,
  t.signup_weekday::TEXT AS signup_weekday,
  t.city::TEXT AS city,
  t.address_type::TEXT AS address_type,
  t.is_remote_area::BOOLEAN AS is_remote_area,
  (CASE WHEN t.age_years < 30 THEN '18-29' WHEN t.age_years < 45 THEN '30-44' WHEN t.age_years < 60 THEN '45-59' ELSE '60+' END)::TEXT AS age_band
FROM retail_silver.customer_contacts AS t
