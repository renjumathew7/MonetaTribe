-- RUN THIS IN SUPABASE DASHBOARD > SQL EDITOR
-- This checks if your pockets, transactions, and budgets are still in the database.
-- Queries in the SQL Editor bypass all app security policies (RLS).

-- 1. Check all monthly budgets (personal and family)
select 
    b.id as budget_id,
    b.user_id,
    u.email as owner_email,
    b.family_id,
    f.name as family_name,
    b.monthly_income,
    b.start_date,
    b.end_date,
    b.created_at
from public.monthly_budgets b
left join auth.users u on u.id = b.user_id
left join public.families f on f.id = b.family_id
order by b.created_at desc;

-- 2. Check all pockets (envelopes)
select 
    e.id as envelope_id,
    e.budget_id,
    e.user_id,
    e.name as pocket_name,
    e.allocated_budget,
    e.icon_key,
    e.created_at
from public.envelopes e
order by e.created_at desc;

-- 3. Check all transactions
select 
    t.id as transaction_id,
    t.budget_id,
    t.user_id,
    u.email as author_email,
    t.envelope_id,
    e.name as pocket_name,
    t.transaction_type,
    t.transaction_date,
    t.amount,
    t.description,
    t.created_at
from public.transactions t
left join auth.users u on u.id = t.user_id
left join public.envelopes e on e.id = t.envelope_id
order by t.created_at desc;

-- 4. Check family members
select 
    fm.family_id,
    f.name as family_name,
    fm.user_id,
    u.email,
    fm.role,
    fm.is_restricted,
    fm.joined_at
from public.family_members fm
join public.families f on f.id = fm.family_id
join auth.users u on u.id = fm.user_id;
