MODEL (
  name retail_bronze.support_tickets,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [ticket_id],
  description 'Raw support ticket records as loaded from the source system. Customer service cases. One row per support ticket.',
  tags ('bronze', 'customer_service', 'retail360', 'synthetic'),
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
    is_escalated BOOLEAN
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
    is_escalated = 'True when escalated to a supervisor'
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
  t.is_escalated::BOOLEAN AS is_escalated
FROM retail_src.support_tickets AS t
