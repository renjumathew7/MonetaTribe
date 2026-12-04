-- 1. All pockets currently stored:
select e.name as pocket_name, e.allocated_budget, e.budget_id, b.start_date, b.end_date, b.family_id
from public.envelopes e
join public.monthly_budgets b on b.id = e.budget_id
order by b.start_date desc, e.name;

-- 2. All transactions currently stored:
select t.transaction_date, t.description, t.amount, t.transaction_type, e.name as pocket_name, t.budget_id, u.email as user_email
from public.transactions t
left join public.envelopes e on e.id = t.envelope_id
left join auth.users u on u.id = t.user_id
order by t.transaction_date desc;
