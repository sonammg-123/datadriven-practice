SELECT u.username
FROM users u
JOIN transactions t
    ON u.user_id = t.user_id
JOIN user_sessions s
    ON u.user_id = s.user_id
GROUP BY u.user_id, u.username
ORDER BY u.username ASC;
