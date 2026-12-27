with rnk_txn as (
	select
		transaction_reference, 
		amount, 
		branch_id,
		transaction_time,
		dense_rank() over (order by amount desc) as rnk
	from transactions
	order by amount
), top_20_txn as (
	select
		transaction_reference, 
		amount, 
		branch_id,
		transaction_time
	from rnk_txn
	where rnk <= 20
)
select
	t.transaction_reference, 
	t.amount, 
	b.branch_name,
	t.transaction_time
from top_20_txn t
left join branches b
	on b.branch_id = t.branch_id
order by 2 desc