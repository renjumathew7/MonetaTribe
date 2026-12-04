-- Fix composite foreign key constraints and enable Realtime for shared family budgets.
-- Run once in Supabase Dashboard SQL Editor.
--
-- Background:
-- Earlier schemas constrained (budget_id, user_id) on envelopes and transactions
-- to match monthly_budgets(id, user_id). In a shared family budget, different
-- family members have different user_ids but share the same budget_id.
-- This migration replaces the composite constraints with proper budget_id references,
-- so any authorized family member can save pockets and transactions.
-- It also adds the tables to the Supabase Realtime publication.

-- 1. Drop composite foreign key constraints on envelopes
alter table public.envelopes drop constraint if exists envelopes_budget_id_user_id_fkey;

-- 2. Drop composite foreign key constraints on transactions
alter table public.transactions drop constraint if exists transactions_budget_id_user_id_fkey;

-- 3. Ensure envelopes references monthly_budgets(id) directly
do $$
begin
    if not exists (
        select 1 from pg_constraint
        where conrelid = 'public.envelopes'::regclass
          and contype = 'f'
          and confrelid = 'public.monthly_budgets'::regclass
          and conkey = array(
              select attnum from pg_attribute
              where attrelid = 'public.envelopes'::regclass and attname = 'budget_id'
          )
    ) then
        alter table public.envelopes
            add constraint envelopes_budget_id_fkey
            foreign key (budget_id) references public.monthly_budgets(id) on delete cascade;
    end if;
end $$;

-- 4. Ensure transactions references monthly_budgets(id) directly
do $$
begin
    if not exists (
        select 1 from pg_constraint
        where conrelid = 'public.transactions'::regclass
          and contype = 'f'
          and confrelid = 'public.monthly_budgets'::regclass
          and conkey = array(
              select attnum from pg_attribute
              where attrelid = 'public.transactions'::regclass and attname = 'budget_id'
          )
    ) then
        alter table public.transactions
            add constraint transactions_budget_id_fkey
            foreign key (budget_id) references public.monthly_budgets(id) on delete cascade;
    end if;
end $$;

-- 5. Enable Supabase Realtime replication on shared tables
do $$
begin
    if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
        begin
            alter publication supabase_realtime add table public.transactions;
        exception when duplicate_object then null;
        end;
        begin
            alter publication supabase_realtime add table public.envelopes;
        exception when duplicate_object then null;
        end;
        begin
            alter publication supabase_realtime add table public.monthly_budgets;
        exception when duplicate_object then null;
        end;
    end if;
end $$;
