-- RareGister comments, badges and notification support
-- Execute after 013_boost_owner_edit_delete.sql.

alter table public.comments
  add column if not exists parent_comment_id uuid references public.comments(id) on delete cascade,
  add column if not exists is_pinned boolean not null default false,
  add column if not exists pinned_at timestamptz,
  add column if not exists likes_count integer not null default 0 check (likes_count >= 0);

create index if not exists comments_post_pinned_created_idx
on public.comments (post_id, is_pinned desc, pinned_at desc, created_at asc);

create index if not exists comments_parent_idx
on public.comments (parent_comment_id, created_at asc);

create table if not exists public.comment_likes (
  comment_id uuid not null references public.comments(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (comment_id, user_id)
);

create index if not exists comment_likes_user_idx
on public.comment_likes (user_id, created_at desc);

alter table public.comment_likes enable row level security;

revoke all on public.comment_likes from anon, authenticated;
grant select on public.comment_likes to anon, authenticated;
grant insert, delete on public.comment_likes to authenticated;

drop policy if exists "comment_likes_select_public" on public.comment_likes;
create policy "comment_likes_select_public"
on public.comment_likes
for select
using (true);

drop policy if exists "comment_likes_insert_own" on public.comment_likes;
create policy "comment_likes_insert_own"
on public.comment_likes
for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "comment_likes_delete_own" on public.comment_likes;
create policy "comment_likes_delete_own"
on public.comment_likes
for delete
to authenticated
using (user_id = auth.uid());

drop policy if exists "comments_delete_own" on public.comments;
drop policy if exists "comments_delete_own_or_post_author" on public.comments;
create policy "comments_delete_own_or_post_author"
on public.comments
for delete
to authenticated
using (
  user_id = auth.uid()
  or exists (
    select 1
    from public.posts
    where posts.id = comments.post_id
      and posts.user_id = auth.uid()
  )
);

drop policy if exists "comments_insert_own" on public.comments;
create policy "comments_insert_own"
on public.comments
for insert
to authenticated
with check (
  user_id = auth.uid()
  and (
    parent_comment_id is null
    or exists (
      select 1
      from public.comments parent
      where parent.id = comments.parent_comment_id
        and parent.post_id = comments.post_id
    )
  )
);

create or replace function public.sync_comment_like_count()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  target_comment_id uuid;
begin
  target_comment_id := coalesce(new.comment_id, old.comment_id);
  update public.comments
  set likes_count = (
    select count(*)::integer
    from public.comment_likes
    where comment_id = target_comment_id
  )
  where id = target_comment_id;
  return null;
end;
$$;

drop trigger if exists comment_likes_sync_count on public.comment_likes;
create trigger comment_likes_sync_count
after insert or delete on public.comment_likes
for each row execute function public.sync_comment_like_count();

create or replace function public.set_comment_pinned(
  comment_uuid uuid,
  pinned boolean
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  target_post_id uuid;
begin
  select c.post_id
  into target_post_id
  from public.comments c
  join public.posts p on p.id = c.post_id
  where c.id = comment_uuid
    and p.user_id = auth.uid();

  if target_post_id is null then
    raise exception 'not_allowed';
  end if;

  if pinned then
    update public.comments
    set is_pinned = false,
        pinned_at = null
    where post_id = target_post_id
      and id <> comment_uuid;
  end if;

  update public.comments
  set is_pinned = pinned,
      pinned_at = case when pinned then now() else null end
  where id = comment_uuid;
end;
$$;

grant execute on function public.set_comment_pinned(uuid, boolean) to authenticated;

create table if not exists public.push_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  platform text not null check (platform in ('android', 'ios')),
  device_token text not null,
  enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, device_token)
);

create index if not exists push_subscriptions_user_idx
on public.push_subscriptions (user_id, enabled);

drop trigger if exists push_subscriptions_set_updated_at on public.push_subscriptions;
create trigger push_subscriptions_set_updated_at
before update on public.push_subscriptions
for each row execute function public.set_updated_at();

alter table public.push_subscriptions enable row level security;

revoke all on public.push_subscriptions from anon, authenticated;
grant select, insert, update, delete on public.push_subscriptions to authenticated;

drop policy if exists "push_subscriptions_select_own" on public.push_subscriptions;
create policy "push_subscriptions_select_own"
on public.push_subscriptions
for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "push_subscriptions_insert_own" on public.push_subscriptions;
create policy "push_subscriptions_insert_own"
on public.push_subscriptions
for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "push_subscriptions_update_own" on public.push_subscriptions;
create policy "push_subscriptions_update_own"
on public.push_subscriptions
for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "push_subscriptions_delete_own" on public.push_subscriptions;
create policy "push_subscriptions_delete_own"
on public.push_subscriptions
for delete
to authenticated
using (user_id = auth.uid());
