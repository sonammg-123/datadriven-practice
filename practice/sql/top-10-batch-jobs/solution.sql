with case1 as (
select job_name,
  sum(rows_done) as rows
from batch_jobs
group by job_name
),
case2 as (
select job_name,
  Rank() over (order by rows desc) as rnk
from case1
)

select
  job_name,
  rnk
from case2
where rnk <= 5
order by rnk;
