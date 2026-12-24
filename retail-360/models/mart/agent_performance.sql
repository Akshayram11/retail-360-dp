MODEL (
  name retail_mart.agent_performance,
  kind FULL,
  owner 'akshaychametmdcio',
  grains [employee_id],
  description 'Workload and satisfaction per support agent. One row per employee combination.',
  tags ('mart', 'customer_service', 'retail360', 'synthetic'),
  terms ('glossary.customer_service'),
  columns (
    employee_id INTEGER,
    tickets BIGINT,
    escalations BIGINT,
    avg_resolution_hours NUMERIC(14, 2),
    avg_satisfaction NUMERIC(14, 2)
  ),
  column_descriptions (
    employee_id = 'Agent who handled it',
    tickets = 'Number of tickets',
    escalations = 'Tickets escalated',
    avg_resolution_hours = 'Average hours to resolve',
    avg_satisfaction = 'Average customer rating'
  ),
  assertions (unique_values(columns := (employee_id)), not_null(columns := (employee_id)))
);

SELECT
  t.employee_id::INTEGER AS employee_id,
  (count(*))::BIGINT AS tickets,
  (count(*) FILTER (WHERE t.is_escalated))::BIGINT AS escalations,
  (round(avg(t.resolution_hours), 2))::NUMERIC(14, 2) AS avg_resolution_hours,
  (round(avg(t.satisfaction_score), 2))::NUMERIC(14, 2) AS avg_satisfaction
FROM retail_gold.fct_support_tickets AS t
GROUP BY 1
