-- Allow each family member to edit and permanently delete only their own chat messages.
-- Run after supabase-family-chat-migration.sql in Supabase Dashboard > SQL Editor.
-- Does not delete existing messages or budget data.

grant delete on public.family_messages to authenticated;
grant update (body) on public.family_messages to authenticated;
revoke all on public.family_messages from anon;

drop policy if exists "Members can delete own family chat messages" on public.family_messages;
create policy "Members can delete own family chat messages" on public.family_messages
    for delete to authenticated
    using (
        sender_id = auth.uid()
        and public.is_family_member(family_id)
    );

drop policy if exists "Members can edit own family chat messages" on public.family_messages;
create policy "Members can edit own family chat messages" on public.family_messages
    for update to authenticated
    using (
        sender_id = auth.uid()
        and public.is_family_member(family_id)
    )
    with check (
        sender_id = auth.uid()
        and public.is_family_member(family_id)
    );

