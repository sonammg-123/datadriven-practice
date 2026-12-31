SELECT
  tbl_name,
  COUNT(check_id) AS failed_checks,
  COUNT(DISTINCT LOWER(TRIM(rule))) AS distinct_rules,
  AVG(fail_pct) AS avg_fail_pct
FROM dq_checks
WHERE passed = FALSE
GROUP BY tbl_name
HAVING AVG(fail_pct) > 30
ORDER BY avg_fail_pct DESC;
