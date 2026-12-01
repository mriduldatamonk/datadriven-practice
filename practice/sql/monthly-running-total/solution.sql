select product_id, 
FORMAT_DATE('%Y-%m', DATE (transaction_date)) AS month,
total_amount as monthly_total,
sum(total_amount) over(partition by product_id order by transaction_date) as cumulative_total


from transactions

where product_id is not null
