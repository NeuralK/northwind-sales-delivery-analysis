# Northwind Traders: Sales & Delivery Analysis

End-to-end data analyst project: cleaning raw order data with **Python (Polars)**, modeling it in **MySQL**, and building an interactive **Power BI** dashboard on sales performance and delivery compliance.

## Dashboard preview

![Sales Overview](images/sales_overview.png)

![Delivery Performance](images/delivery_performance.png)

## Business questions

1. How much revenue does the company generate, and how does it evolve over time?
2. Which countries drive the most revenue?
3. How much revenue is given away in discounts?
4. Are orders shipped on time? Where and by how much are they late?

## Data

- Source: *Sales Analysis on Northwind Database* (Kaggle), two files: `orders` (830 rows) and `order_details` (2,155 rows). Public sample data.
- Period: July 1996 to May 1998.
- The dataset has no product, customer or employee tables, so the analysis is by **order, date, country and delivery status** only.

## Workflow

1. **Cleaning (Python + Polars):** exact column names and types, ISO dates (`YYYY-MM-DD`), null audit, duplicate and orphan checks, UTF-8 export.
   - Nulls found in `orders`: 21 in `shipped_date` (orders not yet shipped), 507 in `ship_region`, 19 in `ship_postal_code`.
   - `order_details`: 0 nulls, 0 duplicates.
2. **Database (MySQL):** tables `orders` and `order_details` (primary and foreign keys), with `net_revenue` as a generated column: `ROUND(unit_price * quantity * (1 - discount), 2)`.
3. **Analytical view:** `vw_sales_analysis` joins both tables and adds `gross_revenue`, `discount_amount`, `delivery_status` (`On Time` / `Late` / `Pending`) and `delay_days`.
4. **Validation in SQL** before building any visual: row counts, no orphan rows, monthly revenue and delivery status totals.
5. **Dashboard (Power BI):** two pages, built on the view exported to CSV.

```sql
CASE
  WHEN o.shipped_date IS NULL            THEN 'Pending'
  WHEN o.shipped_date <= o.required_date THEN 'On Time'
  ELSE 'Late'
END AS delivery_status
```

## Dashboard

### Page 1: Sales Overview
- KPI cards: net revenue, orders, average order value (AOV), discount %.
- Net revenue by month.
- Top 10 countries by net revenue.
- Slicers: delivery status and country.

### Page 2: Delivery Performance
- Orders by delivery status.
- KPI cards: on-time %, late orders, average delay.
- Average delay by country (late orders only).
- Detail table of late orders.

### Main measures

| Measure | Definition |
|---|---|
| AOV | Net revenue / distinct orders |
| Discount % | Discount amount / gross revenue |
| On Time % | On-time orders / shipped orders (pending excluded) |
| Late Orders | Distinct orders with `delivery_status = "Late"` |
| Avg Delay | Average `delay_days` of late orders |

## Key findings

- **Revenue:** net revenue of **1,265,793** across **830 orders**, with an average order value of about **1,525**.
- **Discounts:** **88,665** given in discounts, which is **6.5%** of gross revenue (1,354,459).
- **Delivery:** **772** orders on time (93.0% of all orders), **37** late (4.5%) and **21** pending (2.5%). Excluding pending orders, the on-time rate is **95.4%**.
- **Delay:** late orders ship **6.17 days** after the required date on average.
- **Pending orders:** the 21 unshipped orders are all recent (April and May 1998), worth **25,937** in net revenue. This reflects the end of the dataset, not a logistics problem.
- **Geography:** the USA and Germany lead revenue, followed by Austria, Brazil and France.

## Limitations

- The first and last months (July 1996 and May 1998) are **partial**, so the drop in the final point of the monthly chart is not a real decline.
- Several countries have only one or two late orders, so their **average delay is based on very few cases** (for example, Spain's high average comes from a single order).
- Without product and customer tables, no product, category or customer analysis is possible.

## Repository contents

```
.
├── Northwind_Dashboard.pbix   # Power BI report (open with Power BI Desktop)
├── images/                    # dashboard screenshots
└── README.md
```

The SQL scripts and the cleaning notebook can be added later.

## Tools

Python, Polars, MySQL, DAX, Power BI Desktop.
