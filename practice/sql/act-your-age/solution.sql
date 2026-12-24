select
     u.age_bucket,
     sum(a.revenue) as total_revenue
from ad_impressions a
join
  users u
on
  a.user_id = u.user_id
where age_bucket is not null
group by u.age_bucket
order by total_revenue desc
;
