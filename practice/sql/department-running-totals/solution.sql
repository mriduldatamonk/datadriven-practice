select metric_id,
department,
metric_name,
metric_value,
fiscal_quarter,
fiscal_year,

sum(metric_value) over (partition by department 
order by fiscal_year, fiscal_quarter
range between unbounded preceding and current row) as 
running_total
from employee_metrics

order by department,
    fiscal_year,
    fiscal_quarter,
    metric_id;
