select
	status,
	count(transaction_id) as so_luong
from transactions
group by 1
order by 2 desc