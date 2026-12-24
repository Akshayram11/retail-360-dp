MODEL (
  name retail_silver.employees,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [employee_id],
  description 'Cleaned employee records with calendar columns, value bands and related attributes. Retail staff. One row per employee.',
  tags ('silver', 'people', 'retail360', 'synthetic'),
  terms ('glossary.people'),
  columns (
    employee_id INTEGER,
    employee_name TEXT,
    store_id INTEGER,
    job_role TEXT,
    hire_date TIMESTAMP,
    monthly_salary NUMERIC(14, 2),
    is_active_employee BOOLEAN,
    hire_month TIMESTAMP,
    hire_weekday TEXT,
    monthly_salary_band TEXT,
    store_region TEXT,
    store_format TEXT
  ),
  column_descriptions (
    employee_id = 'Unique identifier of the employee',
    employee_name = 'Synthetic name of the employee',
    store_id = 'Store the employee works in',
    job_role = 'Role of the employee. One of: associate, cashier, supervisor, manager, support_agent',
    hire_date = 'Date the employee was hired',
    monthly_salary = 'Monthly gross salary, in US dollars',
    is_active_employee = 'True while employed',
    hire_month = 'First day of the month of hire date',
    hire_weekday = 'Day of week of hire date',
    monthly_salary_band = 'Size band of monthly salary: low under 50, medium under 500, high otherwise',
    store_region = 'Sales region of the store. One of: north, south, east, west, central (from the store)',
    store_format = 'Store format. One of: flagship, standard, express, outlet (from the store)'
  ),
  assertions (unique_values(columns := (employee_id)), not_null(columns := (employee_id)))
);

SELECT
  t.employee_id::INTEGER AS employee_id,
  t.employee_name::TEXT AS employee_name,
  t.store_id::INTEGER AS store_id,
  t.job_role::TEXT AS job_role,
  t.hire_date::TIMESTAMP AS hire_date,
  t.monthly_salary::NUMERIC(14, 2) AS monthly_salary,
  t.is_active_employee::BOOLEAN AS is_active_employee,
  (date_trunc('month', t.hire_date))::TIMESTAMP AS hire_month,
  (trim(to_char(t.hire_date, 'Day')))::TEXT AS hire_weekday,
  (CASE WHEN t.monthly_salary < 50 THEN 'low' WHEN t.monthly_salary < 500 THEN 'medium' ELSE 'high' END)::TEXT AS monthly_salary_band,
  p0.store_region::TEXT AS store_region,
  p0.store_format::TEXT AS store_format
FROM retail_bronze.employees AS t
LEFT JOIN retail_bronze.stores AS p0 ON p0.store_id = t.store_id
