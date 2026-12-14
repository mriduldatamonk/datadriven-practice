with rows_per_jobs as(select job_name,
sum(rows_done) as rows_processed
from batch_jobs
group by job_name)

select job_name, rank() over(order by rows_processed desc) as rnk
from rows_per_jobs 
order by rnk
limit 5
