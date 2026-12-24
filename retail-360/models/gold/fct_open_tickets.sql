MODEL (
  name retail_gold.fct_open_tickets,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [ticket_id],
  description 'Support tickets that are still open or waiting. One row per support ticket.',
  tags ('gold', 'customer_service', 'retail360', 'synthetic'),
  terms ('glossary.customer_service'),
  columns (
    ticket_id INTEGER,
    customer_id INTEGER,
    employee_id INTEGER,
    opened_on TIMESTAMP,
    ticket_category TEXT,
    priority TEXT,
    ticket_status TEXT,
    resolution_hours INTEGER,
    satisfaction_score NUMERIC(6, 2),
    is_escalated BOOLEAN,
    opened_month TIMESTAMP,
    opened_weekday TEXT,
    customer_region TEXT,
    loyalty_tier TEXT,
    job_role TEXT
  ),
  column_descriptions (
    ticket_id = 'Unique identifier of the support ticket',
    customer_id = 'Customer who raised it',
    employee_id = 'Agent who handled it',
    opened_on = 'Date the ticket was opened',
    ticket_category = 'Subject of the ticket. One of: delivery, payment, product, return, account',
    priority = 'Urgency. One of: low, medium, high, urgent',
    ticket_status = 'Current state. One of: resolved, resolved, resolved, open, waiting',
    resolution_hours = 'Hours to resolve',
    satisfaction_score = 'Customer rating from 1 to 5',
    is_escalated = 'True when escalated to a supervisor',
    opened_month = 'First day of the month of opened on',
    opened_weekday = 'Day of week of opened on',
    customer_region = 'Sales region the customer lives in. One of: north, south, east, west, central (from the customer)',
    loyalty_tier = 'Loyalty programme tier. One of: bronze, silver, gold, platinum (from the customer)',
    job_role = 'Role of the employee. One of: associate, cashier, supervisor, manager, support_agent (from the employee)'
  ),
  column_terms (
    customer_id = ('glossary.customer')
  ),
  assertions (unique_values(columns := (ticket_id)), not_null(columns := (ticket_id)))
);

SELECT
  t.ticket_id::INTEGER AS ticket_id,
  t.customer_id::INTEGER AS customer_id,
  t.employee_id::INTEGER AS employee_id,
  t.opened_on::TIMESTAMP AS opened_on,
  t.ticket_category::TEXT AS ticket_category,
  t.priority::TEXT AS priority,
  t.ticket_status::TEXT AS ticket_status,
  t.resolution_hours::INTEGER AS resolution_hours,
  t.satisfaction_score::NUMERIC(6, 2) AS satisfaction_score,
  t.is_escalated::BOOLEAN AS is_escalated,
  t.opened_month::TIMESTAMP AS opened_month,
  t.opened_weekday::TEXT AS opened_weekday,
  t.customer_region::TEXT AS customer_region,
  t.loyalty_tier::TEXT AS loyalty_tier,
  t.job_role::TEXT AS job_role
FROM retail_gold.fct_support_tickets AS t
WHERE t.ticket_status <> 'resolved'
