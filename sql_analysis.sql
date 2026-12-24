

USE customer_behavior;

-- Q1. Headline dataset KPIs
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customers,
    ROUND(SUM(purchase_amount), 2) AS total_purchase_amount,
    ROUND(AVG(purchase_amount), 2) AS average_purchase_amount,
    ROUND(AVG(review_rating), 2) AS average_review_rating
FROM customer;

-- Q2. Purchase amount and share by category
SELECT
    category,
    SUM(purchase_amount) AS purchase_amount,
    ROUND(
        100.0 * SUM(purchase_amount) /
        SUM(SUM(purchase_amount)) OVER (), 1
    ) AS amount_share_pct
FROM customer
GROUP BY category
ORDER BY purchase_amount DESC;

-- Q3. Customer segments by previous-purchase count
WITH segmented AS (
    SELECT
        customer_id,
        purchase_amount,
        subscription_status,
        CASE
            WHEN previous_purchases = 1 THEN 'New'
            WHEN previous_purchases <= 10 THEN 'Returning'
            ELSE 'Loyal'
        END AS customer_segment
    FROM customer
)
SELECT
    customer_segment,
    COUNT(*) AS customers,
    SUM(purchase_amount) AS purchase_amount,
    ROUND(AVG(purchase_amount), 2) AS average_purchase_amount,
    ROUND(
        100.0 * AVG(CASE WHEN subscription_status = 'Yes' THEN 1 ELSE 0 END),
        1
    ) AS subscribed_pct
FROM segmented
GROUP BY customer_segment
ORDER BY customers DESC;

-- Q4. Compare purchase amount by subscription status
SELECT
    subscription_status,
    COUNT(*) AS rows_count,
    ROUND(AVG(purchase_amount), 2) AS average_purchase_amount,
    SUM(purchase_amount) AS total_purchase_amount
FROM customer
GROUP BY subscription_status;

-- Q5. Top three items by purchase count within each category
WITH item_counts AS (
    SELECT
        category,
        item_purchased,
        COUNT(*) AS row_count
    FROM customer
    GROUP BY category, item_purchased
),
ranked_items AS (
    SELECT
        category,
        item_purchased,
        row_count,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY row_count DESC
        ) AS item_rank
    FROM item_counts
)
SELECT category, item_rank, item_purchased, row_count
FROM ranked_items
WHERE item_rank <= 3
ORDER BY category, item_rank, item_purchased;

-- Q6. Discount and subscription distribution by gender
SELECT
    gender,
    COUNT(*) AS rows_count,
    SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END) AS discounted_rows,
    SUM(CASE WHEN subscription_status = 'Yes' THEN 1 ELSE 0 END) AS subscribed_rows
FROM customer
GROUP BY gender
ORDER BY gender;

-- Q7. Discounted rows with purchase amount at or above the overall average
SELECT COUNT(*) AS discounted_at_or_above_average
FROM customer
WHERE discount_applied = 'Yes'
  AND purchase_amount >= (
      SELECT AVG(purchase_amount)
      FROM customer
  );

-- Q8. Repeat customers who are not subscribed
SELECT
    COUNT(*) AS repeat_non_subscribers,
    SUM(purchase_amount) AS total_purchase_amount,
    ROUND(AVG(purchase_amount), 2) AS average_purchase_amount
FROM customer
WHERE previous_purchases > 5
  AND subscription_status = 'No';
