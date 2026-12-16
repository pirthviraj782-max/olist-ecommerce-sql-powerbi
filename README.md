# E-Commerce Sales & Delivery Analysis (MySQL + Power BI)

End-to-end analysis of an e-commerce marketplace: SQL for cleaning and analysis, Power BI for a two-page interactive dashboard.

## Business questions
1. How do revenue and orders change over time?
2. Which product categories and states generate the most revenue?
3. Where and how often are deliveries late, and how long do they take?
4. How many customers come back to buy again?

## Dataset
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), about 100,000 orders from 2016 to 2018. Amounts are in Brazilian reais (R$). The raw files are not included here.

## Tools
MySQL 8 (SQL, CTEs, views), Power BI Desktop (data model, DAX, visuals)

## Dashboard
![Overview](images/overview.png)
![Delivery and customers](images/delivery_customers.png)

## Approach
1. **Data preparation (SQL):** loaded 8 tables into MySQL (the reviews table is loaded but not used in the dashboard), converted text dates, handled missing delivery dates, and checked row counts, duplicates, and order statuses.
2. **Analysis (SQL):** joins, GROUP BY, a CTE for repeat customers, and a view (`vw_sales`) for Power BI.
3. **Dashboard (Power BI):** date table and relationships, DAX measures (revenue, orders, average order value, late-delivery %, repeat customers), slicers, and KPI cards.
4. **Validation:** dashboard totals checked against the SQL results.

## Key findings
- R$13.22M in revenue from 96,478 delivered orders (average order value R$137.04).
- São Paulo generates about 38% of revenue. Health & beauty, watches & gifts, and bed & bath are the top three categories.
- About 8% of delivered orders arrived late: Alagoas about 24% and Maranhão about 20%, versus about 6% in São Paulo. Rio de Janeiro is about 13.5%.
- Average delivery time ranges from about 9 days in São Paulo to over 26 in Amazonas.
- Only 3% of customers placed a second order.

## Notes and limitations
- Analysis covers delivered orders only.
- Late-delivery % compares the delivery date with the estimated delivery date, and only states with 100+ orders are shown on the delivery charts.
- The first and last months of the dataset are incomplete, so the monthly trend shows January 2017 to August 2018.

## Repository structure
- `sql/`: scripts in the order they were run
- `powerbi/`: the Power BI file
- `images/`: dashboard screenshots

## Author
**Pirthvi Raj** | [LinkedIn](https://www.linkedin.com/in/raj-pirthvi)
