-- RareGister direct messages permission fix
-- Execute after 007_videos_theme_and_sighting_date.sql.
--
-- RLS policies decide which rows each user can access, but authenticated users
-- still need SQL grants on tables created after the initial grant migration.

grant select, insert, delete on public.direct_messages to authenticated;
grant select, insert on public.stories to authenticated;
grant update, delete on public.stories to authenticated;
grant select, insert on public.story_views to authenticated;

grant execute on function public.mark_direct_thread_read(uuid) to authenticated;

drop policy if exists "direct_messages_select_participants" on public.direct_messages;
create policy "direct_messages_select_participants"
on public.direct_messages
for select
to authenticated
using (sender_id = auth.uid() or receiver_id = auth.uid());

drop policy if exists "direct_messages_insert_sender" on public.direct_messages;
create policy "direct_messages_insert_sender"
on public.direct_messages
for insert
to authenticated
with check (
  sender_id = auth.uid()
  and receiver_id <> auth.uid()
);

drop policy if exists "direct_messages_delete_sender" on public.direct_messages;
create policy "direct_messages_delete_sender"
on public.direct_messages
for delete
to authenticated
using (sender_id = auth.uid());
