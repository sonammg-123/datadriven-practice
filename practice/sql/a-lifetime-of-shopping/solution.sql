select
  u.username,
  min(t.transaction_date) as first_purchase,
  max(t.transaction_date) as latest_purchase,
  sum(t.total_amount) as lifetime_spend
from
  users u
join
  transactions t
on
  u.user_id = t.user_id
group by u.username , u.user_id
order by username asc
