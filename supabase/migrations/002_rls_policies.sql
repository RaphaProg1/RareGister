-- RareGister RLS and table grants
-- Execute after 001_initial_schema.sql.

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.post_images enable row level security;
alter table public.likes enable row level security;
alter table public.comments enable row level security;
alter table public.saved_posts enable row level security;
alter table public.follows enable row level security;
alter table public.notifications enable row level security;
alter table public.reports enable row level security;

grant usage on schema public to anon, authenticated;

revoke all on public.profiles from anon, authenticated;
revoke all on public.posts from anon, authenticated;
revoke all on public.post_images from anon, authenticated;
revoke all on public.likes from anon, authenticated;
revoke all on public.comments from anon, authenticated;
revoke all on public.saved_posts from anon, authenticated;
revoke all on public.follows from anon, authenticated;
revoke all on public.notifications from anon, authenticated;
revoke all on public.reports from anon, authenticated;

grant select on public.profiles to anon, authenticated;
grant select on public.posts to anon, authenticated;
grant select on public.post_images to anon, authenticated;
grant select on public.likes to anon, authenticated;
grant select on public.comments to anon, authenticated;
grant select on public.follows to anon, authenticated;

grant insert on public.posts to authenticated;
grant update (make, model, year, category, rarity, description, city, state, status) on public.posts to authenticated;
grant delete on public.posts to authenticated;

grant update (username, display_name, bio, avatar_url, city, state) on public.profiles to authenticated;

grant insert, delete on public.post_images to authenticated;
grant insert, delete on public.likes to authenticated;
grant insert, update (body), delete on public.comments to authenticated;
grant select, insert, delete on public.saved_posts to authenticated;
grant insert, delete on public.follows to authenticated;
grant select, update (is_read) on public.notifications to authenticated;
grant select, insert on public.reports to authenticated;

drop policy if exists "profiles_select_public" on public.profiles;
create policy "profiles_select_public"
on public.profiles
for select
using (true);

drop policy if exists "profiles_update_own_editable" on public.profiles;
create policy "profiles_update_own_editable"
on public.profiles
for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

drop policy if exists "posts_select_active_public" on public.posts;
create policy "posts_select_active_public"
on public.posts
for select
using (status = 'active');

drop policy if exists "posts_select_own_any_status" on public.posts;
create policy "posts_select_own_any_status"
on public.posts
for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "posts_insert_own" on public.posts;
create policy "posts_insert_own"
on public.posts
for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "posts_update_own" on public.posts;
create policy "posts_update_own"
on public.posts
for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "posts_delete_own" on public.posts;
create policy "posts_delete_own"
on public.posts
for delete
to authenticated
using (user_id = auth.uid());

drop policy if exists "post_images_select_public" on public.post_images;
create policy "post_images_select_public"
on public.post_images
for select
using (true);

drop policy if exists "post_images_insert_post_author" on public.post_images;
create policy "post_images_insert_post_author"
on public.post_images
for insert
to authenticated
with check (
  user_id = auth.uid()
  and exists (
    select 1
    from public.posts
    where posts.id = post_images.post_id
      and posts.user_id = auth.uid()
  )
);

drop policy if exists "post_images_delete_post_author" on public.post_images;
create policy "post_images_delete_post_author"
on public.post_images
for delete
to authenticated
using (
  user_id = auth.uid()
  and exists (
    select 1
    from public.posts
    where posts.id = post_images.post_id
      and posts.user_id = auth.uid()
  )
);

drop policy if exists "likes_select_public" on public.likes;
create policy "likes_select_public"
on public.likes
for select
using (true);

drop policy if exists "likes_insert_own" on public.likes;
create policy "likes_insert_own"
on public.likes
for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "likes_delete_own" on public.likes;
create policy "likes_delete_own"
on public.likes
for delete
to authenticated
using (user_id = auth.uid());

drop policy if exists "comments_select_public" on public.comments;
create policy "comments_select_public"
on public.comments
for select
using (true);

drop policy if exists "comments_insert_own" on public.comments;
create policy "comments_insert_own"
on public.comments
for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "comments_update_own" on public.comments;
create policy "comments_update_own"
on public.comments
for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "comments_delete_own" on public.comments;
create policy "comments_delete_own"
on public.comments
for delete
to authenticated
using (user_id = auth.uid());

drop policy if exists "saved_posts_select_own" on public.saved_posts;
create policy "saved_posts_select_own"
on public.saved_posts
for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "saved_posts_insert_own" on public.saved_posts;
create policy "saved_posts_insert_own"
on public.saved_posts
for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "saved_posts_delete_own" on public.saved_posts;
create policy "saved_posts_delete_own"
on public.saved_posts
for delete
to authenticated
using (user_id = auth.uid());

drop policy if exists "follows_select_public" on public.follows;
create policy "follows_select_public"
on public.follows
for select
using (true);

drop policy if exists "follows_insert_own" on public.follows;
create policy "follows_insert_own"
on public.follows
for insert
to authenticated
with check (follower_id = auth.uid());

drop policy if exists "follows_delete_own" on public.follows;
create policy "follows_delete_own"
on public.follows
for delete
to authenticated
using (follower_id = auth.uid());

drop policy if exists "notifications_select_own" on public.notifications;
create policy "notifications_select_own"
on public.notifications
for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "notifications_update_own_read_state" on public.notifications;
create policy "notifications_update_own_read_state"
on public.notifications
for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "reports_select_own" on public.reports;
create policy "reports_select_own"
on public.reports
for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "reports_insert_own" on public.reports;
create policy "reports_insert_own"
on public.reports
for insert
to authenticated
with check (user_id = auth.uid());

create or replace function public.delete_own_post(post_uuid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  owner_id uuid;
begin
  select user_id
  into owner_id
  from public.posts
  where id = post_uuid;

  if owner_id is null then
    raise exception 'Publicacao nao encontrada.';
  end if;

  if owner_id <> auth.uid() then
    raise exception 'Voce nao pode apagar publicacao de outro usuario.';
  end if;

  update public.posts
  set status = 'deleted'
  where id = post_uuid;
end;
$$;

revoke all on function public.delete_own_post(uuid) from public;
grant execute on function public.delete_own_post(uuid) to authenticated;
