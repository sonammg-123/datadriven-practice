SELECT
    LOWER(author) AS author,
    COUNT(DISTINCT LOWER(env_name)) AS env_count
FROM deploy_logs
WHERE LOWER(env_name) IN ('dev', 'staging', 'production')
GROUP BY LOWER(author)
HAVING COUNT(DISTINCT LOWER(env_name)) >= 2
ORDER BY author;
