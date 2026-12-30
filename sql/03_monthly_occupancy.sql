-- Monthly occupancy by property.
-- Definition: a unit is occupied in a month if a lease covers the LAST DAY of that month.
-- A recursive CTE generates the month list (Jan 2025 to Dec 2026).

WITH months AS (
  SELECT CAST('2025-01-01' AS DATE) AS month_start
  UNION ALL
  SELECT DATEADD(month, 1, month_start) FROM months WHERE month_start < '2026-12-01'
)
SELECT m.month_start, u.property_id,
       COUNT(DISTINCT u.unit_id) AS total_units,
       COUNT(DISTINCT l.unit_id) AS occupied_units,   -- NULL (no lease) is not counted
       100.0 * COUNT(DISTINCT l.unit_id) / COUNT(DISTINCT u.unit_id) AS occupancy_pct
FROM months m
CROSS JOIN unit u
LEFT JOIN lease l
  ON l.unit_id = u.unit_id
 AND l.move_in_date <= EOMONTH(m.month_start)
 AND (l.move_out_date IS NULL OR l.move_out_date >= EOMONTH(m.month_start))
GROUP BY m.month_start, u.property_id
ORDER BY m.month_start, u.property_id;
