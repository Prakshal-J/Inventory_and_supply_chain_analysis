
-- Total sales & Inventory Overview

SELECT 
  s.sku,
  sm.category,
  sm.subcategory,
  SUM(s.sold_units) AS total_sales,
  SUM(i.on_hand_qty) AS total_inventory
FROM `culinary-corner-433718.inventory_and_supply_chain.sales_clean` s
JOIN `culinary-corner-433718.inventory_and_supply_chain.inventory_clean` i
  ON s.sku = i.sku
JOIN `culinary-corner-433718.inventory_and_supply_chain.sku_master_clean` sm
  ON s.sku = sm.sku
GROUP BY s.sku, sm.category, sm.subcategory
ORDER BY total_sales DESC;

-- SKU Level inventory metrics

SELECT 
  s.sku,
  sm.category,
  sm.subcategory,
  SUM(s.sold_units) as total_sales,
  SUM(i.on_hand_qty) as total_inventory,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(i.on_hand_qty), 0)) as inventory_turnover,
  SAFE_DIVIDE(SUM(i.on_hand_qty), NULLIF(SUM(s.sold_units)/COUNT(DISTINCT s.week), 0)) as weeks_of_supply
FROM `culinary-corner-433718.inventory_and_supply_chain.sales_clean` s
JOIN `culinary-corner-433718.inventory_and_supply_chain.inventory_clean` i
  ON s.sku = i.sku
JOIN `culinary-corner-433718.inventory_and_supply_chain.sku_master_clean` sm
  ON s.sku = sm.sku 
GROUP BY s.sku, sm.category, sm.subcategory
ORDER BY inventory_turnover ASC;

-- Store level sales & inventory

SELECT 
  s.store_id,
  SUM(s.sold_units) as total_sales,
  SUM(i.on_hand_qty) as total_inventory,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(i.on_hand_qty), 0)) as inventory_turnover
FROM `culinary-corner-433718.inventory_and_supply_chain.sales_clean` s
JOIN `culinary-corner-433718.inventory_and_supply_chain.inventory_clean` i
  ON s.sku = i.sku
GROUP BY s.store_id
ORDER BY inventory_turnover ASC;

-- Stockout analysis

SELECT 
  i.store_id,
  i.sku,
  sm.category,
  sm.subcategory,
  SUM(CASE WHEN i.stockout_flag = 1 THEN 1 ELSE 0 END) AS stockout_weeks
FROM `culinary-corner-433718.inventory_and_supply_chain.inventory_clean` i
JOIN `culinary-corner-433718.inventory_and_supply_chain.sku_master_clean` sm
  ON  i.sku = sm.sku
GROUP BY store_id, i.sku, sm.category, sm.subcategory
ORDER BY stockout_weeks DESC;

-- Purchase vs Sale analysis

SELECT 
  po.sku,
  sm.category,
  sm.subcategory,
  SUM(s.sold_units) as total_sales,
  SUM(po.ordered_qty) as total_ordered,
  SUM(po.received_qty) as total_receieved,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(po.received_qty),0)) as fulfillment_rate
FROM `culinary-corner-433718.inventory_and_supply_chain.purchase_order_clean` po
JOIN `culinary-corner-433718.inventory_and_supply_chain.sales_clean` s
ON po.sku = s.sku AND po.week = s.week
JOIN `culinary-corner-433718.inventory_and_supply_chain.sku_master_clean` sm
ON po.sku = sm.sku
GROUP BY po.sku, sm.category, sm.subcategory
ORDER BY fulfillment_rate ASC;

-- category level inventory insights

SELECT
  sm.category,
  SUM(s.sold_units) as total_sales,
  SUM(i.on_hand_qty) as total_inventory,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(i.on_hand_qty),0)) as inventory_turnover
FROM `culinary-corner-433718.inventory_and_supply_chain.inventory_clean` i
JOIN `culinary-corner-433718.inventory_and_supply_chain.sales_clean` s
ON i.store_id = s.store_id AND i.sku = s.sku AND i.week = s.week
JOIN `culinary-corner-433718.inventory_and_supply_chain.sku_master_clean` sm
ON i.sku = sm.sku
GROUP BY sm.category
ORDER BY inventory_turnover ASC;

-- Weekly sales trend

SELECT
  week,
  store_id,
  SUM(sold_units) as weekly_sales
FROM `culinary-corner-433718.inventory_and_supply_chain.sales_clean` 
GROUP BY week, store_id
ORDER BY week, store_id;

-- High risk SKUs

SELECT
  s.sku,
  sm.category,
  sm.subcategory,
  SUM(s.sold_units) as total_sales,
  SUM(i.on_hand_qty) as total_inventory,
  SAFE_DIVIDE(SUM(s.sold_units), NULLIF(SUM(i.on_hand_qty),0)) as inventory_turnover,
  SUM(CASE WHEN i.stockout_flag = 1 THEN 1 ELSE 0 END) as stockout_weeks
FROM `culinary-corner-433718.inventory_and_supply_chain.inventory_clean` i
JOIN `culinary-corner-433718.inventory_and_supply_chain.sales_clean` s
ON i.store_id = s.store_id AND i.sku = s.sku AND i.week = s.week
JOIN `culinary-corner-433718.inventory_and_supply_chain.sku_master_clean` sm
ON i.sku = sm.sku
GROUP BY s.sku, sm.category, sm.subcategory
HAVING inventory_turnover < 1 OR stockout_weeks > 0 
ORDER BY stockout_weeks DESC, inventory_turnover ASC;