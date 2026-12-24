MODEL (
  name retail_mart.support_categories,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [opened_month, ticket_category],
  description 'Monthly support workload by subject. One row per opened month and ticket category combination.',
  tags ('mart', 'customer_service', 'retail360', 'synthetic'),
  terms ('glossary.customer_service'),
  columns (
    opened_month TIMESTAMP,
    ticket_category TEXT,
    tickets BIGINT,
    escalations BIGINT,
    avg_resolution_hours NUMERIC(14, 2),
    avg_satisfaction NUMERIC(14, 2)
  ),
  column_descriptions (
    opened_month = 'First day of the month of opened on',
    ticket_category = 'Subject of the ticket. One of: delivery, payment, product, return, account',
    tickets = 'Number of tickets',
    escalations = 'Tickets escalated',
    avg_resolution_hours = 'Average hours to resolve',
    avg_satisfaction = 'Average customer rating'
  ),
  assertions (unique_combination_of_columns(columns := (opened_month, ticket_category)), not_null(columns := (opened_month, ticket_category)))
);

SELECT
  t.opened_month::TIMESTAMP AS opened_month,
  t.ticket_category::TEXT AS ticket_category,
  (count(*))::BIGINT AS tickets,
  (count(*) FILTER (WHERE t.is_escalated))::BIGINT AS escalations,
  (round(avg(t.resolution_hours), 2))::NUMERIC(14, 2) AS avg_resolution_hours,
  (round(avg(t.satisfaction_score), 2))::NUMERIC(14, 2) AS avg_satisfaction
FROM retail_gold.fct_support_tickets AS t
GROUP BY 1, 2
