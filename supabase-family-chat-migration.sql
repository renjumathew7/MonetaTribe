-- Enable a shared text chat for each family.
-- Run after supabase-family-migration.sql and the latest
-- supabase-family-members-migration.sql in Supabase Dashboard > SQL Editor.
-- This creates a new RLS-protected table. It does not change budget data.

create table if not exists public.family_messages (
    id uuid primary key default gen_random_uuid(),
    family_id uuid not null references public.families(id) on delete cascade,
    sender_id uuid not null references auth.users(id) on delete cascade,
    sender_name text not null,
    body text not null check (length(btrim(body)) between 1 and 2000),
    created_at timestamptz not null default now()
);

alter table public.family_messages enable row level security;

create index if not exists family_messages_family_created_idx
    on public.family_messages(family_id, created_at desc, id desc);
create index if not exists family_messages_unread_idx
    on public.family_messages(family_id, sender_id, created_at desc);

grant select, insert on public.family_messages to authenticated;
revoke all on public.family_messages from anon;

drop policy if exists "Family members can read family chat" on public.family_messages;
create policy "Family members can read family chat" on public.family_messages
    for select to authenticated
    using (public.is_family_member(family_id));

drop policy if exists "Family members can send family chat messages" on public.family_messages;
create policy "Family members can send family chat messages" on public.family_messages
    for insert to authenticated
    with check (
        sender_id = auth.uid()
        and public.is_family_member(family_id)
    );

-- The sender name is captured from trusted Auth metadata at insert time, so
-- messages keep a readable author label even if that member later leaves.
create or replace function public.set_family_message_sender_name()
returns trigger
language plpgsql
security definer
set search_path = public, auth
as $$
begin
    if auth.uid() is null or new.sender_id <> auth.uid() then
        raise exception 'Family chat messages must be sent as the signed-in user.';
    end if;

    select coalesce(
        nullif(btrim(u.raw_user_meta_data ->> 'full_name'), ''),
        nullif(btrim(u.raw_user_meta_data ->> 'name'), ''),
        nullif(split_part(coalesce(u.email, ''), '@', 1), ''),
        'Family member'
    )
    into new.sender_name
    from auth.users u
    where u.id = auth.uid();

    if new.sender_name is null then
        new.sender_name := 'Family member';
    end if;
    return new;
end;
$$;

revoke all on function public.set_family_message_sender_name() from public, anon, authenticated;
drop trigger if exists family_messages_set_sender_name on public.family_messages;
create trigger family_messages_set_sender_name
    before insert on public.family_messages
    for each row execute function public.set_family_message_sender_name();

do $$
begin
    if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
        begin
            alter publication supabase_realtime add table public.family_messages;
        exception when duplicate_object then null;
        end;
    end if;
end $$;
