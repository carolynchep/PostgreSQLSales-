SELECT * FROM orders

-- top_five_products_each_category
-- Find the top 5 products from each category based on highest total sales. 
--creating a cte for the ranked products
WITH ranked_products AS (
    SELECT
        products.category, 
        products.product_name,
        ROUND(SUM(orders.sales)::numeric, 2) AS product_total_sales,
        ROUND(SUM(orders.profit)::numeric, 2) AS product_total_profit,
		--ranking products for each category
        RANK() OVER(PARTITION BY products.category ORDER BY SUM(orders.sales) DESC) AS product_rank
    FROM products 
    LEFT JOIN orders 
    ON products.product_id = orders.product_id 
    GROUP BY products.category, products.product_name
)
SELECT
    category,
    product_name,
    product_total_sales,
    product_total_profit,
    product_rank
FROM ranked_products
--selecting only the top products
WHERE product_rank <= 5
ORDER BY category, product_rank;



--Calculate the quantity for orders with missing values in the quantity column. To do this, first calculate the unit price for each product based on the orders where the quantity is available, considering factors that might affect pricing. Then, use this unit price to estimate the missing quantity values for orders where the quantity is missing. 

WITH unit_price_data AS (
    -- Calculate unit price for orders where quantity is available
    SELECT
        product_id,
        discount,
        market,
        region,
        sales,
        quantity,
        (sales / quantity) * (1 - discount) AS unit_price
    FROM orders
    WHERE quantity IS NOT NULL
)

-- Estimate missing quantities by using the calculated unit price
SELECT
	o.product_id,
	o.discount,
	o.market,
	o.region,
	o.sales,
	o.quantity,
	ROUND(CAST((o.sales / AVG(up.unit_price)) * (1 - o.discount) AS NUMERIC), 0) AS calculated_quantity
FROM orders AS o
LEFT JOIN unit_price_data AS up
	ON o.product_id = up.product_id
WHERE o.quantity IS NULL
GROUP BY o.product_id, o.discount, o.market, o.region, o.sales, o.quantity
