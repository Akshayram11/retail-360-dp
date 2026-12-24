MODEL (
  name retail_bronze.employees,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [employee_id],
  description 'Raw employee records as loaded from the source system. Retail staff. One row per employee.',
  tags ('bronze', 'people', 'retail360', 'synthetic'),
  terms ('glossary.people'),
  columns (
    employee_id INTEGER,
    employee_name TEXT,
    store_id INTEGER,
    job_role TEXT,
    hire_date TIMESTAMP,
    monthly_salary NUMERIC(14, 2),
    is_active_employee BOOLEAN
  ),
  column_descriptions (
    employee_id = 'Unique identifier of the employee',
    employee_name = 'Synthetic name of the employee',
    store_id = 'Store the employee works in',
    job_role = 'Role of the employee. One of: associate, cashier, supervisor, manager, support_agent',
    hire_date = 'Date the employee was hired',
    monthly_salary = 'Monthly gross salary, in US dollars',
    is_active_employee = 'True while employed'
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
  t.is_active_employee::BOOLEAN AS is_active_employee
FROM retail_src.employees AS t
