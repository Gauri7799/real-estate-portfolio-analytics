-- Data validation checks. Checks 1 to 4 should return no rows.
-- Run each statement on its own.

-- 1. A receipt application must never pay more than the charge.
SELECT c.charge_id, c.amount, SUM(ra.amount_applied) AS applied
FROM charge c
JOIN receipt_application ra ON ra.charge_id = c.charge_id
GROUP BY c.charge_id, c.amount
HAVING SUM(ra.amount_applied) > c.amount + 0.01;

-- 2. No rent charge before the month of the lease move-in.
SELECT c.charge_id, c.lease_id, c.charge_date, l.move_in_date
FROM charge c
JOIN lease l ON l.lease_id = c.lease_id
WHERE c.charge_date < DATEFROMPARTS(YEAR(l.move_in_date), MONTH(l.move_in_date), 1);

-- 3. A unit must not have two overlapping leases.
SELECT a.unit_id, a.lease_id AS lease_a, b.lease_id AS lease_b
FROM lease a
JOIN lease b
  ON a.unit_id = b.unit_id AND a.lease_id < b.lease_id
 AND a.move_in_date <= ISNULL(b.move_out_date, '2099-01-01')
 AND b.move_in_date <= ISNULL(a.move_out_date, '2099-01-01');

-- 4. Move-out may follow the lease end only for month-to-month leases, and
--    a lease past its end with no move-out must be flagged month-to-month.
SELECT lease_id, unit_id, lease_end, move_out_date, month_to_month
FROM lease
WHERE month_to_month = 0
  AND ( move_out_date > lease_end
        OR (lease_end < CAST(GETDATE() AS DATE) AND move_out_date IS NULL) );

-- 5. Unpaid charges (no receipt applied). Expected 105 on the generated data.
SELECT COUNT(*) AS unpaid_charges
FROM charge c
LEFT JOIN receipt_application ra ON ra.charge_id = c.charge_id
WHERE ra.charge_id IS NULL;

-- 6. Outstanding balance per charge (charge amount minus amount applied).
SELECT c.charge_id, c.lease_id, c.due_date,
       c.amount - COALESCE(SUM(ra.amount_applied), 0) AS balance
FROM charge c
LEFT JOIN receipt_application ra ON ra.charge_id = c.charge_id
GROUP BY c.charge_id, c.lease_id, c.due_date, c.amount
HAVING c.amount - COALESCE(SUM(ra.amount_applied), 0) > 0.01;
