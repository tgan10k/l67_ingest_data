select
	date(transaction_time),
	count(*) as cnt,
	sum(amount) as total_amount
from transactions
group by 1
order by 1 desc 
limit 30