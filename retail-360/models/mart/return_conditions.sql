MODEL (
  name retail_mart.return_conditions,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [return_month, return_condition],
  description 'Monthly returns by item condition. One row per return month and return condition combination.',
  tags ('mart', 'customer_service', 'retail360', 'synthetic'),
  terms ('glossary.customer_service'),
  columns (
    return_month TIMESTAMP,
    return_condition TEXT,
    returns BIGINT,
    returned_units BIGINT,
    handling_cost NUMERIC(14, 2)
  ),
  column_descriptions (
    return_month = 'First day of the month of return date',
    return_condition = 'State of the returned item. One of: unopened, opened, damaged, defective',
    returns = 'Number of returns',
    returned_units = 'Units returned',
    handling_cost = 'Cost of handling, in US dollars'
  ),
  assertions (unique_combination_of_columns(columns := (return_month, return_condition)), not_null(columns := (return_month, return_condition)))
);

SELECT
  t.return_month::TIMESTAMP AS return_month,
  t.return_condition::TEXT AS return_condition,
  (count(*))::BIGINT AS returns,
  (sum(t.returned_quantity))::BIGINT AS returned_units,
  (sum(t.restocking_cost))::NUMERIC(14, 2) AS handling_cost
FROM retail_gold.fct_returns AS t
GROUP BY 1, 2
