select
	customer_segment,
	count(customer_id) as cnt
from customers
group by 1
order by 2 desc