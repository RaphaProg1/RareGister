-- RareGister auth/feed RLS hardening
-- Execute after 021_push_trigger_sends_device_tokens.sql.
-- Keeps RLS enabled. This only fixes read access needed by feed/post selects.

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.post_images enable row level security;
alter table public.likes enable row level security;
alter table public.comments enable row level security;
alter table public.saved_posts enable row level security;
alter table public.follows enable row level security;
alter table public.comment_likes enable row level security;

grant usage on schema public to anon, authenticated;

grant select on public.profiles to anon, authenticated;
grant select on public.posts to anon, authenticated;
grant select on public.post_images to anon, authenticated;
grant select on public.likes to anon, authenticated;
grant select on public.comments to anon, authenticated;
grant select on public.follows to anon, authenticated;
grant select on public.comment_likes to anon, authenticated;

-- The post select embeds saved_posts(user_id) so anon users need SELECT
-- privilege, but RLS still returns only the authenticated user's own rows.
grant select on public.saved_posts to anon, authenticated;

drop policy if exists "profiles_select_public" on public.profiles;
create policy "profiles_select_public"
on public.profiles
for select
to anon, authenticated
using (true);

drop policy if exists "posts_select_active_public" on public.posts;
create policy "posts_select_active_public"
on public.posts
for select
to anon, authenticated
using (status = 'active');

drop policy if exists "posts_select_own_any_status" on public.posts;
create policy "posts_select_own_any_status"
on public.posts
for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "post_images_select_public" on public.post_images;
create policy "post_images_select_public"
on public.post_images
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.posts
    where posts.id = post_images.post_id
      and posts.status = 'active'
  )
  or user_id = auth.uid()
);

drop policy if exists "likes_select_public" on public.likes;
create policy "likes_select_public"
on public.likes
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.posts
    where posts.id = likes.post_id
      and posts.status = 'active'
  )
);

drop policy if exists "comments_select_public" on public.comments;
create policy "comments_select_public"
on public.comments
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.posts
    where posts.id = comments.post_id
      and posts.status = 'active'
  )
);

drop policy if exists "comment_likes_select_public" on public.comment_likes;
create policy "comment_likes_select_public"
on public.comment_likes
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.comments
    join public.posts on posts.id = comments.post_id
    where comments.id = comment_likes.comment_id
      and posts.status = 'active'
  )
);

drop policy if exists "follows_select_public" on public.follows;
create policy "follows_select_public"
on public.follows
for select
to anon, authenticated
using (true);

drop policy if exists "saved_posts_select_own" on public.saved_posts;
drop policy if exists "saved_posts_select_own_for_embedded_feed" on public.saved_posts;
create policy "saved_posts_select_own_for_embedded_feed"
on public.saved_posts
for select
to anon, authenticated
using (
  auth.role() = 'authenticated'
  and user_id = auth.uid()
);

update storage.buckets
set
  public = true,
  file_size_limit = greatest(coalesce(file_size_limit, 0), 7340032),
  allowed_mime_types = array[
    'image/jpeg',
    'image/png',
    'image/webp',
    'video/mp4',
    'video/quicktime',
    'video/webm'
  ]
where id = 'post-images';

update storage.buckets
set
  public = true,
  file_size_limit = greatest(coalesce(file_size_limit, 0), 7340032),
  allowed_mime_types = array[
    'image/jpeg',
    'image/png',
    'image/webp'
  ]
where id = 'avatars';

drop policy if exists "avatars_select_public" on storage.objects;
create policy "avatars_select_public"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'avatars');

drop policy if exists "post_images_select_public" on storage.objects;
create policy "post_images_select_public"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'post-images');
