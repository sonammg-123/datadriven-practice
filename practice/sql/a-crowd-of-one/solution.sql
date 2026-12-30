select
  endpoint, 
  count(distinct user_id) as user_count
from
  api_calls
group by endpoint
order by user_count desc;
