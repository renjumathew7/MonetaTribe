-- RUN THIS IN SUPABASE SQL EDITOR TO FIND YOUR EXACT DATA
-- This single query shows all budgets, how many pockets they have, and how many transactions.

select 
    b.id as budget_id,
    b.start_date,
    b.end_date,
    case when b.family_id is not null then 'FAMILY' else 'PERSONAL' end as type,
    f.name as family_name,
    u.email as creator_email,
    count(distinct e.id) as pockets_count,
    count(distinct t.id) as transactions_count,
    coalesce(sum(t.amount), 0) as total_spent_amount
from public.monthly_budgets b
left join public.families f on f.id = b.family_id
left join auth.users u on u.id = b.user_id
left join public.envelopes e on e.budget_id = b.id
left join public.transactions t on t.budget_id = b.id
group by b.id, b.start_date, b.end_date, b.family_id, f.name, u.email
order by b.start_date desc;
