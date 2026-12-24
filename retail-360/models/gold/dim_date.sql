MODEL (
  name retail_gold.dim_date,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [date_day],
  description 'Calendar of every day on which an order was placed. One row per calendar day.',
  tags ('gold', 'sales', 'retail360', 'synthetic'),
  terms ('glossary.sales'),
  columns (
    date_day TIMESTAMP,
    calendar_month TIMESTAMP,
    calendar_quarter TIMESTAMP,
    calendar_year INTEGER,
    weekday_name TEXT,
    is_weekend BOOLEAN
  ),
  column_descriptions (
    date_day = 'Calendar day',
    calendar_month = 'First day of the month',
    calendar_quarter = 'First day of the quarter',
    calendar_year = 'Calendar year',
    weekday_name = 'Name of the weekday',
    is_weekend = 'True on Saturday and Sunday'
  ),
  assertions (unique_values(columns := (date_day)), not_null(columns := (date_day)))
);

SELECT DISTINCT
  t.order_date::TIMESTAMP AS date_day,
  date_trunc('month', t.order_date)::TIMESTAMP AS calendar_month,
  date_trunc('quarter', t.order_date)::TIMESTAMP AS calendar_quarter,
  extract(year FROM t.order_date)::INTEGER AS calendar_year,
  trim(to_char(t.order_date, 'Day'))::TEXT AS weekday_name,
  (extract(isodow FROM t.order_date) > 5)::BOOLEAN AS is_weekend
FROM retail_silver.orders AS t
