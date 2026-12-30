-- Current occupancy status per unit, derived from leases (no status column to go stale).
-- CREATE VIEW must be the first statement in its batch, so run this file on its own.
-- A unit is Occupied today if a non-cancelled lease has started and not yet moved out.
-- Data rule: a unit should never have two overlapping active leases (see 04_validation_checks.sql).

CREATE VIEW v_unit_current_status AS
SELECT u.unit_id, u.property_id, u.unit_number,
       CASE WHEN l.lease_id IS NOT NULL THEN 'Occupied' ELSE 'Vacant' END AS status,
       l.lease_id, l.move_in_date
FROM unit u
LEFT JOIN lease l
  ON l.unit_id = u.unit_id
 AND l.move_in_date <= CAST(GETDATE() AS DATE)
 AND (l.move_out_date IS NULL OR l.move_out_date >= CAST(GETDATE() AS DATE))
 AND l.status <> 'Cancelled';
