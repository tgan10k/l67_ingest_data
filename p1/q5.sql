with status_change as (
	select 
		transaction_id,
		old_status,
		new_status, 
		event_time,
		count(*) over (partition by transaction_id) as status_cnt
	from transaction_status_history
)
select 
	transaction_id,
	old_status,
	new_status, 
	event_time
from status_change
where status_cnt > 2
order by 1, 4