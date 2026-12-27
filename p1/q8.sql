with cte as (
	select 
		channel_id,
		round(count(*)::numeric / count(*) filter (where status = 'FAILED') *100, 2) as failed_rate
	from transactions
	group by 1
)
select
	cte.channel_id,
	c.channel_name,
	cte.failed_rate
from cte
join channels c
	on cte.channel_id = c.channel_id
order by 3 desc