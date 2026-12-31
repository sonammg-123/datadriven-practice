select
  count(*) as success_count
from api_calls
where
  status = 200
and 
endpoint = "/api/v1/orders";
