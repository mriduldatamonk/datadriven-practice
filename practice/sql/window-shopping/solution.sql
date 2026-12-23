select p.product_id
, p.product_name

from products p
where in_stock=1

or exists (
  select 1 from transactions t
  where p.product_id=t.product_id
  and t.transaction_date >= date_sub(date(current_date()), interval 7 day)
)
