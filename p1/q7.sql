with cte as (
	select 
		branch_id,
		count(account_id) as cnt,
		dense_rank() over (order by count(account_id) desc) as rnk
	from accounts
	group by 1
)
select
	b.branch_name,
	b.city,
	cte.cnt
from cte
join branches b
	on cte.branch_id = b.branch_id
where rnk <= 10
order by 3 desc