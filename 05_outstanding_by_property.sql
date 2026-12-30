-- Outstanding balance, collection rate and delinquency per property.
-- Expected on the generated data (as of 1 Dec 2026):
--   Harbor View 89,815.23 | Maple Court 104,377.18 | Oak Ridge 134,675.50 | total 328,867.91

WITH charge_balance AS (
  SELECT c.charge_id, c.lease_id, c.amount,
         COALESCE(SUM(ra.amount_applied), 0) AS paid
  FROM charge c
  LEFT JOIN receipt_application ra ON ra.charge_id = c.charge_id
  GROUP BY c.charge_id, c.lease_id, c.amount
)
SELECT p.name AS property,
       SUM(cb.amount)               AS total_charges,
       SUM(cb.paid)                 AS total_collected,
       SUM(cb.amount - cb.paid)     AS outstanding,
       100.0 * SUM(cb.paid) / NULLIF(SUM(cb.amount), 0)           AS collection_rate_pct,
       100.0 * SUM(cb.amount - cb.paid) / NULLIF(SUM(cb.amount), 0) AS delinquency_rate_pct
FROM charge_balance cb
JOIN lease l    ON l.lease_id = cb.lease_id
JOIN unit u     ON u.unit_id = l.unit_id
JOIN property p ON p.property_id = u.property_id
GROUP BY p.name
ORDER BY outstanding DESC;
