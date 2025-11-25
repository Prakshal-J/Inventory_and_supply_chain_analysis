
-- 1. Clean SKU Master

CREATE OR REPLACE TABLE culinary-corner-433718.inventory_and_supply_chain.sku_master_clean AS
SELECT *
FROM culinary-corner-433718.inventory_and_supply_chain.sku_master
WHERE sku IS NOT NULL
  AND category IS NOT NULL
  AND subcategory IS NOT NULL
  AND unit_cost IS NOT NULL
  AND unit_cost >= 0;

-- ==========================================================================================

-- 2. Clean Purchase Orders

CREATE OR REPLACE TABLE culinary-corner-433718.inventory_and_supply_chain.purchase_order_clean AS
SELECT *
FROM culinary-corner-433718.inventory_and_supply_chain.purchase_order
WHERE sku IS NOT NULL
  AND week IS NOT NULL
  AND ordered_qty IS NOT NULL
  AND ordered_qty >= 0
  AND received_qty IS NOT NULL
  AND received_qty >= 0;

-- ==========================================================================================

-- 3. Clean Sales Data

CREATE OR REPLACE TABLE culinary-corner-433718.inventory_and_supply_chain.sales_clean AS
SELECT *
FROM culinary-corner-433718.inventory_and_supply_chain.sales
WHERE store_id IS NOT NULL
  AND sku IS NOT NULL
  AND week IS NOT NULL
  AND sold_units IS NOT NULL
  AND sold_units >= 0
  AND price IS NOT NULL
  AND price >= 0;

-- ==========================================================================================

-- 4. Clean Inventory Data

CREATE OR REPLACE TABLE culinary-corner-433718.inventory_and_supply_chain.inventory_clean AS
SELECT *
FROM culinary-corner-433718.inventory_and_supply_chain.inventory
WHERE store_id IS NOT NULL
  AND sku IS NOT NULL
  AND week IS NOT NULL
  AND on_hand_qty IS NOT NULL
  AND on_hand_qty >= 0;
