CREATE DATABASE IF NOT EXISTS zepto_inventory;

USE zepto_inventory;

SHOW TABLES;

USE zepto_inventory;

INSERT INTO zepto_inventory.zepto (
    Category, name, mrp, discountPercent,
    availableQuantity, discountedSellingPrice,
    weightInGms, outOfStock, quantity
)
SELECT *
FROM (
    SELECT 'Cooking Essentials' AS Category,
    'Maggi Magic Cubes, Vegetarian Masala' AS name,
    3500 AS mrp, 2 AS discountPercent,
    1 AS availableQuantity,
    3400 AS discountedSellingPrice,
    40 AS weightInGms, 'FALSE' AS outOfStock,
    40 AS quantity

    UNION ALL

    SELECT 'Cooking Essentials',
    'Maggi Magic Cubes, Vegetarian Masala (Free 2 Cubes Inside)',
    3500, 2, 6, 3400, 48, 'FALSE', 48

    UNION ALL

    SELECT 'Munchies',
    'Maggi Magic Cubes, Vegetarian Masala',
    3500, 2, 1, 3400, 40, 'FALSE', 40

    UNION ALL

    SELECT 'Munchies',
    'Maggi Magic Cubes, Vegetarian Masala (Free 2 Cubes Inside)',
    3500, 2, 6, 3400, 48, 'FALSE', 48
) AS missing
WHERE NOT EXISTS (
    SELECT 1
    FROM zepto_inventory.zepto z
    WHERE z.Category = missing.Category
      AND TRIM(BOTH '"' FROM TRIM(z.name)) = missing.name
);


CREATE TABLE IF NOT EXISTS zepto (
    Category VARCHAR(150),
    name VARCHAR(255),
    mrp DECIMAL(12,2),
    discountPercent INT,
    availableQuantity INT,
    discountedSellingPrice DECIMAL(12,2),
    weightInGms INT,
    outOfStock VARCHAR(5),
    quantity INT
);

SHOW TABLES;

SELECT COUNT(*) AS total_records
FROM zepto_inventory.zepto;

# Data Cleaning
#Create the cleaned table and remove duplicates

CREATE TABLE IF NOT EXISTS zepto_inventory.zepto_clean AS
SELECT DISTINCT
    TRIM(Category) AS Category,
    TRIM(name) AS name,
    mrp,
    discountPercent,
    availableQuantity,
    discountedSellingPrice,
    weightInGms,
    UPPER(TRIM(outOfStock)) AS outOfStock,
    quantity
FROM zepto_inventory.zepto;

#Verify the cleaned table
SELECT COUNT(*) AS cleaned_records
FROM zepto_inventory.zepto_clean;

# Checking for missing values 
SELECT *
FROM zepto_inventory.zepto_clean
WHERE Category IS NULL
   OR name IS NULL
   OR mrp IS NULL
   OR discountPercent IS NULL
   OR availableQuantity IS NULL
   OR discountedSellingPrice IS NULL
   OR weightInGms IS NULL
   OR outOfStock IS NULL
   OR quantity IS NULL;
   
# Key performance indicators (KPIs)
SELECT
    COUNT(*) AS total_listings,
    COUNT(DISTINCT name) AS unique_product_names,
    COUNT(DISTINCT Category) AS total_categories,
    SUM(availableQuantity) AS total_inventory,
    ROUND(AVG(discountPercent), 2) AS avg_discount,
    SUM(CASE WHEN outOfStock = 'TRUE'
        THEN 1 ELSE 0 END) AS out_of_stock_listings
FROM zepto_inventory.zepto_clean;

# . Business questions

--- Q1. Which categories have the highest out-of-stock rates?
SELECT Category,
    COUNT(*) AS total_listings,
    SUM(CASE WHEN outOfStock = 'TRUE'
        THEN 1 ELSE 0 END) AS unavailable,
    ROUND(100.0 * SUM(CASE WHEN outOfStock = 'TRUE'
        THEN 1 ELSE 0 END) / COUNT(*), 2)
        AS out_of_stock_rate
FROM zepto_inventory.zepto_clean
GROUP BY Category
ORDER BY out_of_stock_rate DESC;

--- Q2 What are the top 10 listings with the highest discounts?
SELECT name, Category, mrp,
    discountedSellingPrice, discountPercent
FROM zepto_inventory.zepto_clean
WHERE mrp > 0
ORDER BY discountPercent DESC
LIMIT 10;

--- Q3. Which categories have the highest inventory value?

SELECT Category,
    SUM(availableQuantity) AS inventory,
    ROUND(SUM(discountedSellingPrice *
        availableQuantity), 2) AS inventory_value
FROM zepto_inventory.zepto_clean
WHERE mrp > 0
  AND discountedSellingPrice >= 0
  AND outOfStock = 'FALSE'
GROUP BY Category
ORDER BY inventory_value DESC;

--- Q4. Which categories provide the highest average discount?
SELECT Category,
    ROUND(AVG(discountPercent), 2) AS avg_discount
FROM zepto_inventory.zepto_clean
WHERE mrp > 0
GROUP BY Category
ORDER BY avg_discount DESC;

--- Q5. Which expensive listings are out of stock?
SELECT name, Category, mrp,
    discountedSellingPrice
FROM zepto_inventory.zepto_clean
WHERE outOfStock = 'TRUE'
    AND mrp > 0
ORDER BY mrp DESC
LIMIT 10;

--- Q6. Rank the top three highest-discount listings in each category
# This demonstrates CTEs and window functions.
WITH ranked_products AS (
    SELECT name, Category, discountPercent,
        DENSE_RANK() OVER (
            PARTITION BY Category
            ORDER BY discountPercent DESC
        ) AS discount_rank
    FROM zepto_inventory.zepto_clean
    WHERE mrp > 0
)
SELECT *
FROM ranked_products
WHERE discount_rank <= 3
ORDER BY Category, discount_rank;

--- Q7. Segment listings according to discount levels
SELECT
    CASE
        WHEN discountPercent = 0 THEN 'No Discount'
        WHEN discountPercent <= 10 THEN 'Low Discount'
        WHEN discountPercent <= 25 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS discount_segment,
    COUNT(*) AS total_listings
FROM zepto_inventory.zepto_clean
GROUP BY discount_segment
ORDER BY total_listings DESC;
