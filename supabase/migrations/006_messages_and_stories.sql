-- RareGister DMs and stories
-- Execute after 005_fix_delete_reset_and_links.sql.

create table if not exists public.direct_messages (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  receiver_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 1000),
  is_read boolean not null default false,
  created_at timestamptz not null default now(),
  check (sender_id <> receiver_id)
);

create index if not exists direct_messages_sender_created_idx
on public.direct_messages(sender_id, created_at desc);

create index if not exists direct_messages_receiver_created_idx
on public.direct_messages(receiver_id, created_at desc);

create index if not exists direct_messages_pair_created_idx
on public.direct_messages(
  least(sender_id, receiver_id),
  greatest(sender_id, receiver_id),
  created_at desc
);

create table if not exists public.stories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  image_url text not null,
  image_path text not null,
  caption text check (caption is null or char_length(caption) <= 180),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '24 hours')
);

create index if not exists stories_active_created_idx
on public.stories(expires_at, created_at desc);

create index if not exists stories_user_created_idx
on public.stories(user_id, created_at desc);

create table if not exists public.story_views (
  story_id uuid not null references public.stories(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  viewed_at timestamptz not null default now(),
  primary key (story_id, user_id)
);

alter table public.direct_messages enable row level security;
alter table public.stories enable row level security;
alter table public.story_views enable row level security;

drop policy if exists "direct_messages_select_participants" on public.direct_messages;
create policy "direct_messages_select_participants"
on public.direct_messages
for select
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

drop policy if exists "direct_messages_update_receiver" on public.direct_messages;

drop policy if exists "direct_messages_delete_sender" on public.direct_messages;
create policy "direct_messages_delete_sender"
on public.direct_messages
for delete
to authenticated
using (sender_id = auth.uid());

create or replace function public.mark_direct_thread_read(other_uuid uuid)
returns void
language sql
security definer
set search_path = public
as $$
  update public.direct_messages
  set is_read = true
  where receiver_id = auth.uid()
    and sender_id = other_uuid
    and is_read = false;
$$;

revoke all on function public.mark_direct_thread_read(uuid) from public;
grant execute on function public.mark_direct_thread_read(uuid) to authenticated;

drop policy if exists "stories_select_active" on public.stories;
create policy "stories_select_active"
on public.stories
for select
using (expires_at > now());

drop policy if exists "stories_insert_own" on public.stories;
create policy "stories_insert_own"
on public.stories
for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "stories_update_own" on public.stories;
create policy "stories_update_own"
on public.stories
for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "stories_delete_own" on public.stories;
create policy "stories_delete_own"
on public.stories
for delete
to authenticated
using (user_id = auth.uid());

drop policy if exists "story_views_select_own" on public.story_views;
create policy "story_views_select_own"
on public.story_views
for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "story_views_insert_own" on public.story_views;
create policy "story_views_insert_own"
on public.story_views
for insert
to authenticated
with check (user_id = auth.uid());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'stories',
  'stories',
  true,
  7340032,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "stories_storage_select_public" on storage.objects;
create policy "stories_storage_select_public"
on storage.objects
for select
using (bucket_id = 'stories');

drop policy if exists "stories_storage_insert_own_folder_images_only" on storage.objects;
create policy "stories_storage_insert_own_folder_images_only"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'stories'
  and (storage.foldername(name))[1] = auth.uid()::text
  and lower(storage.extension(name)) in ('jpg', 'jpeg', 'png', 'webp')
);

drop policy if exists "stories_storage_update_own_folder_images_only" on storage.objects;
create policy "stories_storage_update_own_folder_images_only"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'stories'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'stories'
  and (storage.foldername(name))[1] = auth.uid()::text
  and lower(storage.extension(name)) in ('jpg', 'jpeg', 'png', 'webp')
);

drop policy if exists "stories_storage_delete_own_folder" on storage.objects;
create policy "stories_storage_delete_own_folder"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'stories'
  and (storage.foldername(name))[1] = auth.uid()::text
);
