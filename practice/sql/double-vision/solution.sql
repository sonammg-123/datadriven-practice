SELECT
  email,
  COUNT(user_id) AS occurrence_count,
  MIN(signup_date) AS earliest_signup,
  MAX(signup_date) AS latest_signup
FROM users
where email is not null
GROUP BY email
HAVING COUNT(user_id) > 1
ORDER BY occurrence_count DESC, email ASC;
