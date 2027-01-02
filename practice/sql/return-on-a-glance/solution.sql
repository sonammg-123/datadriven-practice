SELECT
  ad_campaign,
  COUNT(impression_id) AS impressions,
  ROUND(AVG(COALESCE(revenue, 0))::numeric, 6) AS avg_revenue_per_impression
FROM ad_impressions
GROUP BY ad_campaign
ORDER BY avg_revenue_per_impression DESC;
