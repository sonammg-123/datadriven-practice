with case1 as (select
  employee_id,
  emp_name,
  department,
  salary,
  dense_rank() over (order by salary desc) as rnk
from employees
)

select
  employee_id,
  emp_name,
  department,
  salary
from case1
where  rnk = 3;
