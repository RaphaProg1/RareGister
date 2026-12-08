-- RareGister direct message attachments
-- Execute after 014_comments_badges_push_support.sql.

alter table public.direct_messages
add column if not exists attachment_path text,
add column if not exists attachment_name text,
add column if not exists attachment_mime_type text,
add column if not exists attachment_size_bytes integer,
add column if not exists attachment_kind text;

alter table public.direct_messages
alter column body drop not null;

alter table public.direct_messages
alter column body set default '';

alter table public.direct_messages
drop constraint if exists direct_messages_body_check;

alter table public.direct_messages
drop constraint if exists direct_messages_content_check;

alter table public.direct_messages
add constraint direct_messages_content_check
check (
  (
    body is not null
    and char_length(trim(body)) between 1 and 1000
  )
  or (
    attachment_path is not null
    and attachment_name is not null
    and attachment_mime_type is not null
    and attachment_size_bytes is not null
    and attachment_size_bytes > 0
    and attachment_size_bytes <= 26214400
    and attachment_kind in ('image', 'video', 'file')
  )
);

create index if not exists direct_messages_attachment_path_idx
on public.direct_messages(attachment_path)
where attachment_path is not null;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'message-files',
  'message-files',
  false,
  26214400,
  array[
    'image/jpeg',
    'image/png',
    'image/webp',
    'video/mp4',
    'video/quicktime',
    'video/webm',
    'application/pdf',
    'text/plain'
  ]
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "message_files_select_participants" on storage.objects;
create policy "message_files_select_participants"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'message-files'
  and (
    (storage.foldername(name))[1] = auth.uid()::text
    or (storage.foldername(name))[3] = auth.uid()::text
  )
);

drop policy if exists "message_files_insert_sender_folder" on storage.objects;
create policy "message_files_insert_sender_folder"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'message-files'
  and (storage.foldername(name))[1] = auth.uid()::text
  and (storage.foldername(name))[2] = 'dm'
  and lower(storage.extension(name)) in (
    'jpg',
    'jpeg',
    'png',
    'webp',
    'mp4',
    'mov',
    'webm',
    'pdf',
    'txt'
  )
);

drop policy if exists "message_files_update_sender_folder" on storage.objects;
create policy "message_files_update_sender_folder"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'message-files'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'message-files'
  and (storage.foldername(name))[1] = auth.uid()::text
  and (storage.foldername(name))[2] = 'dm'
  and lower(storage.extension(name)) in (
    'jpg',
    'jpeg',
    'png',
    'webp',
    'mp4',
    'mov',
    'webm',
    'pdf',
    'txt'
  )
);

drop policy if exists "message_files_delete_sender_folder" on storage.objects;
create policy "message_files_delete_sender_folder"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'message-files'
  and (storage.foldername(name))[1] = auth.uid()::text
);
