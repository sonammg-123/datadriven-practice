with dl as (
  select
    lower(trim(author)) as author,
    lower(trim(svc_name)) as svc_name,
    count(*) as deploy_count
  from deploy_logs
  group by 1, 2
),
sh as (
  select
    lower(trim(svc_name)) as svc_name,
    sum(latency) as lat_sum,
    count(latency) as count_sum
  from svc_health
  group by 1
)
select
  dl.author,
  round(
    sum(dl.deploy_count * sh.lat_sum) / sum(dl.deploy_count * sh.count_sum),
    2
  ) as avg_score
from dl
join sh
  on dl.svc_name = sh.svc_name
group by dl.author
order by avg_score desc;
