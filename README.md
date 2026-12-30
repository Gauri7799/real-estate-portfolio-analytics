# Real Estate Portfolio Analytics (Power BI + SQL + Python)

An end-to-end analytics project for a property management team: a relational schema, a synthetic dataset generated in Python, and a 3-page Power BI report covering occupancy, collections, delinquency and leasing.

**Questions it answers:** How full is the portfolio, and how has that changed over time? How much of the rent billed has been collected? Which properties and tenants are behind on payments, and for how long? When do leases expire, and how do rents compare with market?

## Data

All data is **synthetic**, generated in Python (pandas). No real client data was used.

| Table | Rows |
|---|---|
| properties | 3 |
| units | 60 |
| leases | 90 (60 original + 30 re-leases) |
| tenants / lease_tenant | 90 / 90 |
| charges (monthly rent) | 1,128 |
| receipts / receipt_application | 1,023 / 1,023 |

About 105 charges are unpaid and 85 are partially paid, with some late payments.

The full design is a 15-table SQL Server schema (`sql/01_schema.sql`), including GL, CAM rules, vendors, work orders and invoices. The dashboard uses 8 of those tables.

## Data model

- **Facts:** Charges, ReceiptApplication
- **Dimensions:** Properties, Units, Tenants, DimDate
- **Leases** is a hybrid: it describes a contract but also drives occupancy.
- All relationships are one-to-many with single-direction filtering. The Properties, Units, Leases and Charges chain is a snowflake rather than a pure star, which I accepted for clarity.

[Insert a screenshot of the Model view here.]

## Key metrics

| Metric | Definition |
|---|---|
| Occupancy % | Occupied units / total units. A unit is occupied in a month if a lease covers the **last day of that month**. |
| Collection rate | Total collected / total charges |
| Outstanding | Total charges minus total collected |
| Overdue balance | Unpaid charge balances, split into ageing buckets (0-30, 31-60, 61+ days past due, as of 1 Dec 2026) |
| Delinquency rate | Overdue balance / total charges |
| Rent vs market % | Average lease rent compared with the unit's market rent |

## Findings (synthetic data, as of 1 Dec 2026)

- Portfolio occupancy is **95%** (57 of 60 units). Harbor View is at 90%, Maple Court at 95% and Oak Ridge at 100%.
- **$2.33M of $2.66M** billed has been collected (88%), leaving **$328.9K** outstanding, a delinquency rate of about 12%.
- **Oak Ridge** has the highest delinquency rate at 14% ($134.7K overdue on $947.9K billed), about 41% of the portfolio's overdue balance, even though it is fully occupied.
- 27 of the 57 active leases are month-to-month.
- Only 1 lease expires within the next 90 days.
- [Add one finding from the ageing chart after confirming which bucket holds most of the balance.]

## Data issues found and how I handled them

1. **Leases past their end date with no move-out date** made units look occupied with no rent. I added a `month_to_month` flag, a rule that a move-out may follow the lease end only for month-to-month leases, and a check that flags violations.
2. **Vacated units were never re-leased**, so occupancy was unrealistically low. I added a re-leasing step, which brought occupancy to about 95%.
3. **Early 2025 occupancy is low** because leases begin gradually, so the first months show a portfolio ramp-up.

## Validation checks

- No receipt applies more than its charge (0 over-applied charges).
- No charge is dated before the lease move-in (0).
- No unit has two overlapping leases (0).
- Overdue balance equals outstanding balance.
- Active leases (57) equal occupied units (57).
- Unpaid charge count (105) equals charges minus receipts (1,128 - 1,023).

## Limitations

- Data is synthetic and the as-of date is fixed at 1 Dec 2026.
- Old unpaid balances are never written off or collected, which is why the overdue balance accumulates.
- Row-level security and drill-through are not implemented.

## Screenshots

![Executive Summary](images/executive_summary.png)
![Delinquency](images/delinquency.png)
![Leasing](images/leasing.png)

## Repository layout

```
data/        8 CSV files
notebooks/   generate_and_validate_data.ipynb (generates and validates the data)
sql/         01_schema.sql, 02_unit_status_view.sql, 03_monthly_occupancy.sql,
             04_validation_checks.sql, 05_outstanding_by_property.sql
powerbi/     real_estate_portfolio.pbix and PDF export
images/      screenshots of each report page and the model
```

## How to reproduce

1. Run `notebooks/generate_and_validate_data.ipynb` top to bottom. It recreates the CSVs in `data/` and runs the validation checks.
2. Optionally create the schema in SQL Server with `sql/01_schema.sql` and load the CSVs.
3. Open `powerbi/real_estate_portfolio.pbix` and point the data source at your local `data/` folder.

## Tools

Power BI (Power Query, DAX), SQL Server (T-SQL), Python (pandas), Google Colab
