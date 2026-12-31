SELECT
  u.account_status,
  COUNT(t.transaction_id) AS transaction_count,
  COUNT(DISTINCT u.user_id) AS user_count,
  COALESCE(SUM(t.total_amount), 0) AS total_revenue
FROM users u
LEFT JOIN transactions t
  ON u.user_id = t.user_id
GROUP BY u.account_status
HAVING COUNT(t.transaction_id) > 50
ORDER BY total_revenue DESC;
