select
	customer_code, 
	full_name, 
	city, 
	customer_segment
from customers
where city = 'Ha Noi'
order by created_at desc