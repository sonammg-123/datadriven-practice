SELECT DISTINCT
    u.username,
    d.device_type
FROM users u
JOIN user_sessions us
    ON u.user_id = us.user_id
JOIN devices d
    ON us.device_id = d.device_id;
