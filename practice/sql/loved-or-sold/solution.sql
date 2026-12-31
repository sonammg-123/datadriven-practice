WITH rated_products AS (
  SELECT
    product_id,
    category,
    rating
  FROM products
  WHERE rating IS NOT NULL
),
category_ratings AS (
  SELECT
    category,
    AVG(rating) AS avg_rating
  FROM rated_products
  GROUP BY category
),
category_revenue AS (
  SELECT
    rp.category,
    SUM(t.total_amount) AS total_revenue
  FROM rated_products rp
  JOIN transactions t
    ON rp.product_id = t.product_id
  GROUP BY rp.category
)
SELECT
  cr.category,
  cr.avg_rating,
  COALESCE(rev.total_revenue, 0) AS total_revenue
FROM category_ratings cr
LEFT JOIN category_revenue rev
  ON cr.category = rev.category
ORDER BY cr.category;
