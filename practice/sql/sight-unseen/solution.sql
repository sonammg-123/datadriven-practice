select
  u.username ,
  t.total_amount
from transactions t
join users u
on u.user_id = t.user_id
where t.transaction_date >= '2026-01-01'
and t.transaction_date <'2027-01-01'
and not exists(
  select
    1 
  from page_views pv
  where pv.user_id = t.user_id
)
order by t.total_amount asc;
