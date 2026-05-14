-- D1-Revenue per Country:

SELECT 
  r.country,
  COUNT(DISTINCT r.retailer_code) AS num_retailers,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(SUM(s.quantity * s.unit_sale_price) / SUM(SUM(s.quantity * s.unit_sale_price)) OVER () * 100, 2) AS revenue_share_pct
FROM `project-goexplore.goexplore.retailers` r
LEFT JOIN `project-goexplore.goexplore.daily_sales` s
  ON r.retailer_code = s.retailer_code
GROUP BY r.country
ORDER BY total_revenue DESC

-- ------------

-- D1-Sales Methods per Country:

SELECT 
  r.country,
  m.order_method_type,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY r.country), 2) AS method_share_pct
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.retailers` r ON s.retailer_code = r.retailer_code
LEFT JOIN `project-goexplore.goexplore.methods` m ON s.order_method_code = m.order_method_code
GROUP BY r.country, m.order_method_type
ORDER BY r.country, method_share_pct DESC

-- ------------------

-- D1-Top Selling Product per Country

SELECT 
  country,
  product_line,
  product_type,
  total_revenue
FROM (
  SELECT 
    r.country,
    p.product_line,
    p.product_type,
    ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
    ROW_NUMBER() OVER (PARTITION BY r.country ORDER BY SUM(s.quantity * s.unit_sale_price) DESC) AS rn
  FROM `project-goexplore.goexplore.daily_sales` s
  LEFT JOIN `project-goexplore.goexplore.retailers` r ON s.retailer_code = r.retailer_code
  LEFT JOIN `project-goexplore.goexplore.products` p ON s.product_number = p.product_number
  GROUP BY r.country, p.product_line, p.product_type
)
WHERE rn = 1
ORDER BY total_revenue DESC

-- --------------------

-- D2-Product Mix & Profitability

SELECT 
  p.product_line,
  p.product_type,
  p.product_name,
  ROUND(AVG(p.unit_cost), 2) AS avg_cost,
  ROUND(AVG(s.unit_sale_price), 2) AS avg_sale_price,
  ROUND(AVG(s.unit_sale_price) - AVG(p.unit_cost), 2) AS avg_profit,
  ROUND((AVG(s.unit_sale_price) - AVG(p.unit_cost)) / AVG(s.unit_sale_price) * 100, 2) AS profit_margin_pct,
  SUM(s.quantity) AS total_quantity,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(SUM(s.quantity * (s.unit_sale_price - p.unit_cost)), 2) AS total_profit
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.products` p
  ON s.product_number = p.product_number
GROUP BY p.product_line, p.product_type, p.product_name
ORDER BY profit_margin_pct DESC

-- ----------------

-- D2-Specialty vs General

SELECT
  r.type,
  CASE 
    WHEN r.type IN ('Eyewear Store', 'Golf Shop') 
    THEN 'Specialty'
    ELSE 'General'
  END AS store_category,
  COUNT(DISTINCT r.retailer_code) AS num_stores,
  COUNT(*) AS total_orders,
  ROUND(COUNT(*) / COUNT(DISTINCT r.retailer_code), 0) AS orders_per_store,
  ROUND(AVG(s.unit_sale_price), 2) AS avg_product_price,
  ROUND(AVG(s.quantity * s.unit_sale_price), 2) AS avg_order_value,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue
FROM `project-goexplore.goexplore.retailers` r
LEFT JOIN `project-goexplore.goexplore.daily_sales` s
  ON r.retailer_code = s.retailer_code
WHERE r.type != 'Equipment Rental Store'
GROUP BY r.type, store_category
ORDER BY store_category, total_revenue DESC

-- -------------------

-- D3-Revenue Trend MoM

SELECT
  FORMAT_DATE('%Y-%m', date) AS year_month,
  FORMAT_DATE('%Y', date) AS year,
  FORMAT_DATE('%m', date) AS month,
  COUNT(*) AS total_orders,
  SUM(quantity) AS total_quantity,
  ROUND(SUM(quantity * unit_sale_price), 2) AS total_revenue,
  ROUND(AVG(quantity * unit_sale_price), 2) AS avg_order_value
FROM `project-goexplore.goexplore.daily_sales`
GROUP BY year_month, year, month
ORDER BY year_month 

-- ------------------

-- D3-Seasonality

SELECT
  month,
  ROUND(AVG(monthly_revenue), 2) AS avg_revenue,
  ROUND(SUM(monthly_revenue), 2) AS total_revenue
FROM (
  SELECT
    FORMAT_DATE('%Y-%m', date) AS year_month,
    FORMAT_DATE('%m', date) AS month,
    SUM(quantity * unit_sale_price) AS monthly_revenue
  FROM `project-goexplore.goexplore.daily_sales`
  GROUP BY year_month, month
)
GROUP BY month
ORDER BY month

-- -----------------

-- D3-YoY Growth

SELECT
  year_month,
  year,
  month,
  total_orders,
  total_quantity,
  total_revenue,
  avg_order_value,
  ROUND(total_revenue - LAG(total_revenue) OVER (PARTITION BY month ORDER BY year), 2) AS mom_revenue_change,
  ROUND((total_revenue - LAG(total_revenue) OVER (PARTITION BY month ORDER BY year)) / 
    LAG(total_revenue) OVER (PARTITION BY month ORDER BY year) * 100, 2) AS yoy_growth_pct
FROM (
  SELECT
    FORMAT_DATE('%Y-%m', date) AS year_month,
    FORMAT_DATE('%Y', date) AS year,
    FORMAT_DATE('%m', date) AS month,
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    ROUND(SUM(quantity * unit_sale_price), 2) AS total_revenue,
    ROUND(AVG(quantity * unit_sale_price), 2) AS avg_order_value
  FROM `project-goexplore.goexplore.daily_sales`
  GROUP BY year_month, year, month
)
ORDER BY year_month

-- ---------------------

-- D4-Bottom Retailers (with orders above10)

SELECT
  r.retailer_code,
  r.retailer_name,
  r.country,
  r.type,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(AVG(s.quantity * s.unit_sale_price), 2) AS avg_order_value
FROM `project-goexplore.goexplore.retailers` r
INNER JOIN `project-goexplore.goexplore.daily_sales` s
  ON r.retailer_code = s.retailer_code
GROUP BY r.retailer_code, r.retailer_name, r.country, r.type
HAVING total_orders > 10
ORDER BY total_revenue ASC
LIMIT 10

-- --------------------

-- D4-Bottom Retailers(reversed)

SELECT
  r.retailer_code,
  r.retailer_name,
  r.country,
  r.type,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(AVG(s.quantity * s.unit_sale_price), 2) AS avg_order_value
FROM `project-goexplore.goexplore.retailers` r
LEFT JOIN `project-goexplore.goexplore.daily_sales` s
  ON r.retailer_code = s.retailer_code
GROUP BY r.retailer_code, r.retailer_name, r.country, r.type
ORDER BY total_revenue ASC
LIMIT 10

-- --------------------

-- D4-Revenue vs Quantity by Product Line

SELECT
  p.product_line,
  p.product_type,
  SUM(s.quantity) AS total_quantity,
  ROUND(AVG(s.unit_sale_price), 2) AS avg_price,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(SUM(s.quantity * (s.unit_sale_price - p.unit_cost)), 2) AS total_profit,
  ROUND(SUM(s.quantity * (s.unit_sale_price - p.unit_cost)) / 
    SUM(s.quantity * s.unit_sale_price) * 100, 2) AS profit_margin_pct
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.products` p
  ON s.product_number = p.product_number
GROUP BY p.product_line, p.product_type
ORDER BY total_revenue DESC

-- -------------------

-- D4-Top vs Bottom Retailers

SELECT
  r.retailer_code,
  r.retailer_name,
  r.country,
  r.type,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(AVG(s.quantity * s.unit_sale_price), 2) AS avg_order_value
FROM `project-goexplore.goexplore.retailers` r
LEFT JOIN `project-goexplore.goexplore.daily_sales` s
  ON r.retailer_code = s.retailer_code
GROUP BY r.retailer_code, r.retailer_name, r.country, r.type
ORDER BY total_revenue DESC

-- --------------------

-- D5-Order Method Analysis

SELECT
  m.order_method_type,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(AVG(s.quantity * s.unit_sale_price), 2) AS avg_order_value,
  ROUND(SUM(s.quantity * s.unit_sale_price) / SUM(SUM(s.quantity * s.unit_sale_price)) OVER () * 100, 2) AS revenue_share_pct
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.methods` m
  ON s.order_method_code = m.order_method_code
GROUP BY m.order_method_type
ORDER BY total_revenue DESC

-- -----------------

-- D5-Order Method per Country

SELECT 
  r.country,
  m.order_method_type,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(AVG(s.quantity * s.unit_sale_price), 2) AS avg_order_value,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY r.country), 2) AS method_share_pct
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.retailers` r ON s.retailer_code = r.retailer_code
LEFT JOIN `project-goexplore.goexplore.methods` m ON s.order_method_code = m.order_method_code
GROUP BY r.country, m.order_method_type
ORDER BY r.country, method_share_pct DESC

-- -----------------

-- DS- Best Order Method

SELECT
  m.order_method_type,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(AVG(s.quantity * s.unit_sale_price), 2) AS avg_order_value,
  ROUND(SUM(s.quantity * s.unit_sale_price) / SUM(SUM(s.quantity * s.unit_sale_price)) OVER () * 100, 2) AS revenue_share_pct
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.methods` m
  ON s.order_method_code = m.order_method_code
GROUP BY m.order_method_type
ORDER BY total_revenue DESC

-- -----------------

-- DS- Revenue YoY Growth

SELECT
  year,
  total_revenue,
  ROUND(total_revenue - LAG(total_revenue) OVER (ORDER BY year), 2) AS revenue_change,
  ROUND((total_revenue - LAG(total_revenue) OVER (ORDER BY year)) / 
    LAG(total_revenue) OVER (ORDER BY year) * 100, 2) AS growth_pct
FROM (
  SELECT
    FORMAT_DATE('%Y', date) AS year,
    ROUND(SUM(quantity * unit_sale_price), 2) AS total_revenue
  FROM `project-goexplore.goexplore.daily_sales`
  GROUP BY year
)
ORDER BY year

-- ------------------

-- DS- Specialty vs General Comparison

SELECT
  CASE 
    WHEN r.type IN ('Eyewear Store', 'Golf Shop') 
    THEN 'Specialty'
    ELSE 'General'
  END AS store_category,
  COUNT(DISTINCT r.retailer_code) AS num_stores,
  COUNT(*) AS total_orders,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(AVG(s.quantity * s.unit_sale_price), 2) AS avg_order_value,
  ROUND(SUM(s.quantity * s.unit_sale_price) / COUNT(DISTINCT r.retailer_code), 2) AS revenue_per_store
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.retailers` r
  ON s.retailer_code = r.retailer_code
WHERE r.type != 'Equipment Rental Store'
GROUP BY store_category
ORDER BY total_revenue DESC

-- -------------------

-- DS- Top 5 Countries by Revenue

SELECT
  r.country,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(SUM(s.quantity * s.unit_sale_price) / SUM(SUM(s.quantity * s.unit_sale_price)) OVER () * 100, 2) AS revenue_share_pct
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.retailers` r
  ON s.retailer_code = r.retailer_code
GROUP BY r.country
ORDER BY total_revenue DESC
LIMIT 5

-- ------------------

-- DS- Top Product Lines by Revenue & Profit

SELECT
  p.product_line,
  SUM(s.quantity) AS total_quantity,
  ROUND(SUM(s.quantity * s.unit_sale_price), 2) AS total_revenue,
  ROUND(SUM(s.quantity * (s.unit_sale_price - p.unit_cost)), 2) AS total_profit,
  ROUND(SUM(s.quantity * (s.unit_sale_price - p.unit_cost)) / 
    SUM(s.quantity * s.unit_sale_price) * 100, 2) AS profit_margin_pct
FROM `project-goexplore.goexplore.daily_sales` s
LEFT JOIN `project-goexplore.goexplore.products` p
  ON s.product_number = p.product_number
GROUP BY p.product_line
ORDER BY total_revenue DESC

-- ----------------

-- S- big numbers 

SELECT
  ROUND(SUM(quantity * unit_sale_price), 2) AS total_revenue,
  COUNT(*) AS total_orders,
  COUNT(DISTINCT retailer_code) AS total_retailers,
  ROUND(AVG(quantity * unit_sale_price), 2) AS avg_order_value,
  ROUND(SUM(quantity * unit_sale_price) / COUNT(DISTINCT retailer_code), 2) AS revenue_per_retailer
FROM `project-goexplore.goexplore.daily_sales`

-- -------------------






