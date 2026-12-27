with success_txn as (
	select 
		source_account_id as account_id,
		sum(amount) as total_amount,
		dense_rank() over (order by sum(amount) desc) as rnk
	from transactions
	where status = 'SUCCESS'
	group by 1
)
select 
	c.customer_code, 
	c.full_name,
	t.total_amount
from success_txn t
join accounts a
	on t.account_id = a.account_id
join customers c
	on a.customer_id = c.customer_id
where rnk <= 10
order by 3 desc