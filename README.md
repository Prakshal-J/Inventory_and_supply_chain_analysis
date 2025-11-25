# 🛒 Retail Inventory & Supply Chain Analytics

A complete end-to-end SQL project analyzing retail sales, inventory, product master data, and purchase orders using BigQuery.
This project combines Retail Analytics + Supply Chain Analytics to identify stockouts, fast/slow movers, overstock, vendor issues, and store performance.

⸻

## 📁 Project Structure

/data/                                        → Raw CSV files  
/sql/cleaning.sql                             → Dataset cleaning scripts  
/sql/analysis.sql                             → Full SQL analysis  
/dashboard/inventory_and_supply_chain.pbix    → Power BI visualizations  
README.md                                     → Project documentation  


⸻

## 1. Project Overview

This project simulates real work done by a Retail Analyst, Inventory Analyst, Supply Chain Analyst, or Operations Analyst.

It includes:
	•	Cleaning raw datasets
	•	Joining four retail datasets
	•	Creating inventory, supply chain, and sales KPIs
	•	Category, SKU, and store-level insights
	•	Stockout detection
	•	Supplier fulfillment analysis
	•	Business recommendations

⸻

## 2. Dataset Description

### Tables Used

Table	Description
sku_master	SKU description, category, subcategory, unit cost
sales	Weekly sold units & price per store
inventory	On-hand inventory by store & week
purchase_order	Ordered vs received quantities per week

### Cleaned Tables Created
	•	sku_master_clean
	•	sales_clean
	•	inventory_clean
	•	purchase_order_clean

All cleaning was done using SQL.

⸻

## 3. Data Cleaning Summary

Cleaning tasks applied to every table:
	•	Remove rows with missing SKU, store_id, or week
	•	Remove negative values in cost, sold units, ordered qty, on-hand qty
	•	Standardize types
	•	Create clean final tables used for analysis

Cleaning script stored in cleaning.sql.

⸻

## 4. Business Questions Answered

This project answers key retail + supply chain questions:
	1.	Which SKUs sell the most?
	2.	Which stores perform best?
	3.	Which SKUs are slow-moving?
	4.	Where are stockouts happening?
	5.	Are suppliers fulfilling purchase orders properly?
	6.	What category drives the most sales?
	7.	What is the inventory turnover rate?
	8.	Which SKUs are high-risk (low turnover + stockouts)?

⸻

## 5. Full SQL Analysis

Below is the exact SQL used in this project, formatted for GitHub.

⸻

### 5.1 Total Sales & Inventory Overview

Purpose: Understand top-selling and highest-inventory products.
```sql
SELECT 
  s.sku,
  sm.category,
  sm.subcategory,
  SUM(s.sold_units) AS total_sales,
  SUM(i.on_hand_qty) AS total_inventory
FROM culinary-corner-433718.inventory_and_supply_chain.sales_clean s
JOIN culinary-corner-433718.inventory_and_supply_chain.inventory_clean i
  ON s.sku = i.sku
JOIN culinary-corner-433718.inventory_and_supply_chain.sku_master_clean sm
  ON s.sku = sm.sku
GROUP BY s.sku, sm.category, sm.subcategory
ORDER BY total_sales DESC;
```

⸻

### 5.2 SKU-Level Inventory Metrics

Purpose: Measure turnover & weeks of supply.

```sql
SELECT 
  s.sku,
  sm.category,
  sm.subcategory,
  SUM(s.sold_units) as total_sales,
  SUM(i.on_hand_qty) as total_inventory,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(i.on_hand_qty), 0)) as inventory_turnover,
  SAFE_DIVIDE(SUM(i.on_hand_qty), NULLIF(SUM(s.sold_units)/COUNT(DISTINCT s.week), 0)) as weeks_of_supply
FROM culinary-corner-433718.inventory_and_supply_chain.sales_clean s
JOIN culinary-corner-433718.inventory_and_supply_chain.inventory_clean i
  ON s.sku = i.sku
JOIN culinary-corner-433718.inventory_and_supply_chain.sku_master_clean sm
  ON s.sku = sm.sku 
GROUP BY s.sku, sm.category, sm.subcategory
ORDER BY inventory_turnover ASC;
```

⸻

### 5.3 Store-Level Sales & Inventory

Purpose: Compare store performance.
```sql
SELECT 
  s.store_id,
  SUM(s.sold_units) as total_sales,
  SUM(i.on_hand_qty) as total_inventory,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(i.on_hand_qty), 0)) as inventory_turnover
FROM culinary-corner-433718.inventory_and_supply_chain.sales_clean s
JOIN culinary-corner-433718.inventory_and_supply_chain.inventory_clean i
  ON s.sku = i.sku
GROUP BY s.store_id
ORDER BY inventory_turnover ASC;
```

⸻

### 5.4 Stockout Analysis

Purpose: Identify SKUs frequently hitting 0 inventory.
```sql
SELECT 
  i.store_id,
  i.sku,
  sm.category,
  sm.subcategory,
  SUM(CASE WHEN i.stockout_flag = 1 THEN 1 ELSE 0 END) AS stockout_weeks
FROM culinary-corner-433718.inventory_and_supply_chain.inventory_clean i
JOIN culinary-corner-433718.inventory_and_supply_chain.sku_master_clean sm
  ON  i.sku = sm.sku
GROUP BY store_id, i.sku, sm.category, sm.subcategory
ORDER BY stockout_weeks DESC;
```

⸻

### 5.5 Purchase vs Sales Analysis

Purpose: Compare vendor reliability vs product demand.
```sql
SELECT 
  po.sku,
  sm.category,
  sm.subcategory,
  SUM(s.sold_units) as total_sales,
  SUM(po.ordered_qty) as total_ordered,
  SUM(po.received_qty) as total_receieved,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(po.received_qty),0)) as fulfillment_rate
FROM culinary-corner-433718.inventory_and_supply_chain.purchase_order_clean po
JOIN culinary-corner-433718.inventory_and_supply_chain.sales_clean s
ON po.sku = s.sku AND po.week = s.week
JOIN culinary-corner-433718.inventory_and_supply_chain.sku_master_clean sm
ON po.sku = sm.sku
GROUP BY po.sku, sm.category, sm.subcategory
ORDER BY fulfillment_rate ASC;
```

⸻

### 5.6 Category-Level Inventory Insights

Purpose: Identify best and worst categories.
```sql
SELECT
  sm.category,
  SUM(s.sold_units) as total_sales,
  SUM(i.on_hand_qty) as total_inventory,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(i.on_hand_qty),0)) as inventory_turnover
FROM culinary-corner-433718.inventory_and_supply_chain.inventory_clean i
JOIN culinary-corner-433718.inventory_and_supply_chain.sales_clean s
ON i.store_id = s.store_id AND i.sku = s.sku AND i.week = s.week
JOIN culinary-corner-433718.inventory_and_supply_chain.sku_master_clean sm
ON i.sku = sm.sku
GROUP BY sm.category
ORDER BY inventory_turnover ASC;
```

⸻

### 5.7 Weekly Sales Trend

Purpose: Show store-level weekly performance.
```sql
SELECT
  week,
  store_id,
  SUM(sold_units) as weekly_sales
FROM culinary-corner-433718.inventory_and_supply_chain.sales_clean 
GROUP BY week, store_id
ORDER BY week, store_id;
```

⸻

### 5.8 High-Risk SKUs

Purpose: Detect items with low turnover or frequent stockouts.
```sql
SELECT
  s.sku,
  sm.category,
  sm.subcategory,
  SUM(s.sold_units) as total_sales,
  SUM(i.on_hand_qty) as total_inventory,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(i.on_hand_qty),0)) as inventory_turnover,
  SUM(CASE WHEN i.stockout_flag = 1 THEN 1 ELSE 0 END) as stockout_weeks
FROM culinary-corner-433718.inventory_and_supply_chain.inventory_clean i
JOIN culinary-corner-433718.inventory_and_supply_chain.sales_clean s
ON i.store_id = s.store_id AND i.sku = s.sku AND i.week = s.week
JOIN culinary-corner-433718.inventory_and_supply_chain.sku_master_clean sm
ON i.sku = sm.sku
GROUP BY s.sku, sm.category, sm.subcategory
HAVING inventory_turnover < 1 OR stockout_weeks > 0 
ORDER BY stockout_weeks DESC, inventory_turnover ASC;
```

⸻

## 6. Insights & Findings

🔹 Top Sellers
	•	Several SKUs consistently generated the highest unit sales.

🔹 Slow Movers
	•	Many items had high inventory but low weekly sales → overstock risk.

🔹 Stockouts
	•	Certain SKUs hit stockouts multiple weeks → missed revenue opportunities.

🔹 Store Performance
	•	Some stores had higher sales but lower turnover → poor replenishment.

🔹 Supplier Issues
	•	A few SKUs had low fulfillment rates (received < ordered).

🔹 Categories
	•	Category-level turnover helped identify strong vs weak categories.

🔹 High-Risk SKUs
	•	Low inventory_turnover + high stockouts → priority items for action.

⸻

## 7. Recommendations

1. Improve Forecasting
	•	Increase orders for stockout-heavy SKUs.

2. Reduce Overstock
	•	Slow-moving SKUs need promotions or lower purchasing.

3. Fix Supplier Issues
	•	Low fulfillment rate SKUs may require vendor follow-up.

4. Focus on High-Performing Stores
	•	Use them as a model for replenishment accuracy.

5. Track KPIs Monthly
	•	Turnover, fill rate, stockouts should be monitored regularly.

⸻

## 8. Visualizations (Coming Soon)

Planned charts in Power BI:
	•	Overall Sales & Inventory KPIs
	•	SKU-Level Inventory Turnover
	•	Slow Movers Dashboard
	•	Stockout Heatmap
	•	Weekly Trend Line Chart
	•	Category Sales Breakdown
	•	Fulfillment Rate chart

You may upload dashboards in /dashboard/.

⸻

## 9. How to Reproduce
	1.	Upload all CSV files into BigQuery
	2.	Run cleaning scripts
	3.	Run analysis.sql
	4.	Export results for charts
	5.	Build dashboard

⸻

## 10. Conclusion

This project demonstrates:
	•	SQL cleaning & joins
	•	Retail metrics (sales, stockouts)
	•	Supply chain metrics (fulfillment, turnover)
	•	Dashboard-ready output
	•	Professional documentation

Perfect for Data Analyst, Supply Chain Analyst, Business Analyst, or Operations Analyst roles.
