-- Fix family member transactions using shared Pockets.
-- Run in the SQL Editor for the same Supabase project used by the app.
-- This changes constraints only; it does not delete or rewrite transaction data.

alter table public.transactions
    drop constraint if exists transactions_envelope_id_user_id_fkey;

alter table public.transactions
    drop constraint if exists transactions_envelope_id_budget_id_user_id_fkey;

alter table public.transactions
    drop constraint if exists transactions_transfer_to_envelope_id_user_id_fkey;

alter table public.transactions
    drop constraint if exists transactions_transfer_to_envelope_id_budget_id_user_id_fkey;

-- Keep existence checks without coupling a Pocket to the transaction author's
-- user_id. NOT VALID preserves existing rows while enforcing future writes.
alter table public.transactions
    drop constraint if exists transactions_envelope_id_fkey;
alter table public.transactions
    add constraint transactions_envelope_id_fkey
    foreign key (envelope_id) references public.envelopes(id) not valid;

do $$
begin
    if exists (
        select 1 from pg_attribute
        where attrelid = 'public.transactions'::regclass
          and attname = 'transfer_to_envelope_id'
          and not attisdropped
    ) then
        alter table public.transactions
            drop constraint if exists transactions_transfer_to_envelope_id_fkey;
        alter table public.transactions
            add constraint transactions_transfer_to_envelope_id_fkey
            foreign key (transfer_to_envelope_id) references public.envelopes(id) not valid;
    end if;
end $$;

-- Verify the ownership constraint was removed and the simple Pocket reference remains.
select conname, pg_get_constraintdef(oid) as definition
from pg_constraint
where conrelid = 'public.transactions'::regclass
  and conname in (
      'transactions_envelope_id_user_id_fkey',
      'transactions_envelope_id_budget_id_user_id_fkey',
      'transactions_envelope_id_fkey',
      'transactions_transfer_to_envelope_id_user_id_fkey',
      'transactions_transfer_to_envelope_id_budget_id_user_id_fkey',
      'transactions_transfer_to_envelope_id_fkey'
  )
order by conname;
