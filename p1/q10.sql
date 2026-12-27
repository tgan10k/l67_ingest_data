select
	m.merchant_category,
	sum(t.amount) as total_amount
from transactions t
join merchants m 
	on t.merchant_id = m.merchant_id
where t.status = 'SUCCESS'
group by 1
order by 2 desc 
limit 5