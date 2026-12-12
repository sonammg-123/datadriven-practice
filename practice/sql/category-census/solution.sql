select
  category,
  count(*) as product_count
from products
where rating >= 4.0
group by category
having count(*) > 4
order by product_count desc
