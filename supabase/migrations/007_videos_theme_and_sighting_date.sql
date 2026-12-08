-- RareGister videos and sighting date
-- Execute after 006_messages_and_stories.sql.

alter table public.posts
add column if not exists sighted_at timestamptz not null default now();

create index if not exists posts_sighted_recent_idx
on public.posts (sighted_at desc)
where status = 'active';

alter table public.post_images
add column if not exists media_type text not null default 'image';

alter table public.post_images
drop constraint if exists post_images_media_type_check;

alter table public.post_images
add constraint post_images_media_type_check
check (media_type in ('image', 'video'));

alter table public.stories
add column if not exists media_type text not null default 'image';

alter table public.stories
drop constraint if exists stories_media_type_check;

alter table public.stories
add constraint stories_media_type_check
check (media_type in ('image', 'video'));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  (
    'post-images',
    'post-images',
    true,
    52428800,
    array[
      'image/jpeg',
      'image/png',
      'image/webp',
      'video/mp4',
      'video/quicktime',
      'video/webm'
    ]
  ),
  (
    'stories',
    'stories',
    true,
    52428800,
    array[
      'image/jpeg',
      'image/png',
      'image/webp',
      'video/mp4',
      'video/quicktime',
      'video/webm'
    ]
  )
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "post_images_insert_own_folder_images_only" on storage.objects;
create policy "post_images_insert_own_folder_images_only"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'post-images'
  and (storage.foldername(name))[1] = auth.uid()::text
  and lower(storage.extension(name)) in ('jpg', 'jpeg', 'png', 'webp', 'mp4', 'mov', 'webm')
);

drop policy if exists "post_images_update_own_folder_images_only" on storage.objects;
create policy "post_images_update_own_folder_images_only"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'post-images'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'post-images'
  and (storage.foldername(name))[1] = auth.uid()::text
  and lower(storage.extension(name)) in ('jpg', 'jpeg', 'png', 'webp', 'mp4', 'mov', 'webm')
);

drop policy if exists "stories_storage_insert_own_folder_images_only" on storage.objects;
create policy "stories_storage_insert_own_folder_images_only"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'stories'
  and (storage.foldername(name))[1] = auth.uid()::text
  and lower(storage.extension(name)) in ('jpg', 'jpeg', 'png', 'webp', 'mp4', 'mov', 'webm')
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
  and lower(storage.extension(name)) in ('jpg', 'jpeg', 'png', 'webp', 'mp4', 'mov', 'webm')
);
