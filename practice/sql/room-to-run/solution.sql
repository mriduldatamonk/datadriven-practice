SELECT 
    job_name,
    SUM(rows_done) AS rows_processed,
    ROW_NUMBER() OVER (
        
        ORDER BY SUM(rows_done) desc
    ) AS rnk
FROM batch_jobs
GROUP BY job_name
limit 5;
