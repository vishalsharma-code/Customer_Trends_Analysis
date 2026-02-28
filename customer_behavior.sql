show databases;
use customer_behavior;
SELECT * FROM customer limit 5;

# Q1. Total revenue by gender

SELECT gender, sum(purchase_amount) AS revenue
FROM customer
GROUP BY gender;

# Q2. Customers who used discount AND spent above average

SELECT customer_id, purchase_amount
FROM customer
WHERE discount_applied='yes'
AND purchase_amount>=(
SELECT AVG(purchase_amount)
FROM customer
);

# Q3. Top 5 products with highest average rating

SELECT item_purchased,
ROUND(AVG(CAST(review_rating AS DECIMAL(10,2))), 2) AS
avg_product_rating
FROM customer
GROUP BY item_purchased
ORDER BY avg_product_rating DESC
LIMIT 5;

# Q4. Average purchase for Standard vs Express shipping

SELECT shipping_type,
ROUND(AVG(purchase_amount), 2) AS avg_purchase
FROM customer
WHERE shipping_type IN ('Standard', 'Express')
GROUP BY shipping_type;

# Q5. Subscriber vs Non-subscriber spending comparison

SELECT subscription_status,
COUNT(customer_id) AS total_customers,
ROUND(AVG(purchase_amount), 2) AS avg_spend,
ROUND(SUM(purchase_amount), 2) AS total_revenue
FROM customer
GROUP BY subscription_status
ORDER BY total_revenue DESC, avg_spend DESC;

# Q6. Top 5 products with highest discount percentage

SELECT item_purchased,
ROUND(
    100 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END) / COUNT(*),
    2
) AS discount_rate
FROM customer
GROUP BY item_purchased
ORDER BY discount_rate DESC
LIMIT 5;

# Q7. Customer segmentation (New / Returning / Loyal)

WITH customer_type AS (
    SELECT customer_id,
           previous_purchases,
           CASE
               WHEN previous_purchases = 1 THEN 'New'
               WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
               ELSE 'Loyal'
           END AS customer_segment
    FROM customer
)

SELECT customer_segment,
COUNT(*) AS number_of_customers
FROM customer_type
GROUP BY customer_segment;

#Q8. Top 3 products within each category

WITH item_counts AS (
    SELECT category,
           item_purchased,
           COUNT(customer_id) AS total_orders,
           ROW_NUMBER() OVER (
               PARTITION BY category
               ORDER BY COUNT(customer_id) DESC
           ) AS item_rank
    FROM customer
    GROUP BY category, item_purchased
)

SELECT item_rank, category, item_purchased, total_orders
FROM item_counts
WHERE item_rank <= 3;

# Q9. Repeat buyers (>5 purchases) vs subscription

SELECT subscription_status,
COUNT(customer_id) AS repeat_buyers
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;

# Q10. Revenue contribution by age group

SELECT age_group,
SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY age_group
ORDER BY total_revenue DESC;
