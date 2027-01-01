select
  p.category,
  avg(t.total_amount) as avg_amount
from 
  products p
join
  transactions t
on p.product_id = t.product_id
group by p.category
order by avg_amount desc
limit 3;
