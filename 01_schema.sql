-- Real Estate Portfolio Analytics: schema (SQL Server)
-- 15 tables, created in dependency order. The Power BI report uses 8 of them.

CREATE TABLE property (
  property_id INT PRIMARY KEY, name VARCHAR(100), street VARCHAR(150),
  city VARCHAR(60), state CHAR(2), zip VARCHAR(10), status VARCHAR(20));

CREATE TABLE unit (
  unit_id INT PRIMARY KEY, property_id INT REFERENCES property(property_id),
  unit_number VARCHAR(20), bedrooms INT, bathrooms DECIMAL(3,1),
  sqft INT, market_rent DECIMAL(10,2));

CREATE TABLE tenant (
  tenant_id INT PRIMARY KEY, first_name VARCHAR(60), last_name VARCHAR(60),
  email VARCHAR(120), phone VARCHAR(20));

CREATE TABLE lease (
  lease_id INT PRIMARY KEY, unit_id INT REFERENCES unit(unit_id),
  lease_start DATE, lease_end DATE, move_in_date DATE, move_out_date DATE,
  monthly_rent DECIMAL(10,2), security_deposit DECIMAL(10,2), status VARCHAR(20),
  month_to_month BIT NOT NULL DEFAULT 0);

CREATE TABLE lease_tenant (
  lease_id INT REFERENCES lease(lease_id), tenant_id INT REFERENCES tenant(tenant_id),
  is_primary BIT, PRIMARY KEY (lease_id, tenant_id));

CREATE TABLE gl_account (
  gl_account_id INT PRIMARY KEY, account_code VARCHAR(20), account_name VARCHAR(100),
  account_type VARCHAR(20), parent_account_id INT NULL REFERENCES gl_account(gl_account_id));

CREATE TABLE charge_type (
  charge_type_id INT PRIMARY KEY, code VARCHAR(20), description VARCHAR(100),
  gl_account_id INT REFERENCES gl_account(gl_account_id));

CREATE TABLE charge (
  charge_id INT PRIMARY KEY, lease_id INT REFERENCES lease(lease_id),
  charge_type_id INT REFERENCES charge_type(charge_type_id),
  charge_date DATE, due_date DATE, period_month DATE, amount DECIMAL(10,2));

CREATE TABLE receipt (
  receipt_id INT PRIMARY KEY, lease_id INT REFERENCES lease(lease_id),
  receipt_date DATE, amount DECIMAL(10,2), payment_method VARCHAR(20), status VARCHAR(20));

-- One receipt can pay several charges, and one charge can be paid in parts.
CREATE TABLE receipt_application (
  application_id INT PRIMARY KEY, receipt_id INT REFERENCES receipt(receipt_id),
  charge_id INT REFERENCES charge(charge_id), amount_applied DECIMAL(10,2));

CREATE TABLE gl_transaction (
  txn_id INT PRIMARY KEY, property_id INT REFERENCES property(property_id),
  gl_account_id INT REFERENCES gl_account(gl_account_id),
  posting_date DATE, period_month DATE, debit DECIMAL(12,2), credit DECIMAL(12,2),
  source_type VARCHAR(20), source_id INT);

-- Common area maintenance: shared costs recharged to tenants by a rule (money in).
CREATE TABLE cam_rule (
  cam_rule_id INT PRIMARY KEY, property_id INT REFERENCES property(property_id),
  charge_type_id INT REFERENCES charge_type(charge_type_id),
  allocation_method VARCHAR(30), cap_amount DECIMAL(10,2) NULL,
  effective_from DATE, effective_to DATE NULL);

-- Maintenance costs (money out), which feed NOI.
CREATE TABLE vendor (
  vendor_id INT PRIMARY KEY, name VARCHAR(100), category VARCHAR(50), phone VARCHAR(20));

CREATE TABLE work_order (
  work_order_id INT PRIMARY KEY, property_id INT REFERENCES property(property_id),
  unit_id INT NULL REFERENCES unit(unit_id), vendor_id INT REFERENCES vendor(vendor_id),
  category VARCHAR(50), priority VARCHAR(20), status VARCHAR(20),
  opened_date DATE, closed_date DATE NULL, description VARCHAR(300));

CREATE TABLE vendor_invoice (
  invoice_id INT PRIMARY KEY, work_order_id INT REFERENCES work_order(work_order_id),
  vendor_id INT REFERENCES vendor(vendor_id), gl_account_id INT REFERENCES gl_account(gl_account_id),
  invoice_date DATE, amount DECIMAL(10,2), status VARCHAR(20));
