-- RareGister social action trigger fixes
-- Execute after 003_storage_policies.sql if likes, comments, saves or deletes fail.

create or replace function public.sync_post_counters()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  target_post_id uuid;
begin
  if tg_op = 'DELETE' then
    target_post_id := old.post_id;
  else
    target_post_id := new.post_id;
  end if;

  if tg_table_name = 'likes' then
    update public.posts
    set likes_count = (
      select count(*) from public.likes where post_id = target_post_id
    )
    where id = target_post_id;

    if tg_op = 'INSERT' then
      perform public.add_profile_xp(
        (select user_id from public.posts where id = target_post_id),
        5
      );
    end if;
  elsif tg_table_name = 'comments' then
    update public.posts
    set comments_count = (
      select count(*) from public.comments where post_id = target_post_id
    )
    where id = target_post_id;
  elsif tg_table_name = 'saved_posts' then
    update public.posts
    set saves_count = (
      select count(*) from public.saved_posts where post_id = target_post_id
    )
    where id = target_post_id;
  end if;

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

create or replace function public.sync_profile_counters()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  target_user_id uuid;
  target_follower_id uuid;
  target_following_id uuid;
begin
  if tg_table_name = 'posts' then
    if tg_op = 'DELETE' then
      target_user_id := old.user_id;
    else
      target_user_id := new.user_id;
    end if;

    update public.profiles
    set
      posts_count = (
        select count(*) from public.posts
        where user_id = target_user_id and status = 'active'
      ),
      spots_count = (
        select count(*) from public.posts
        where user_id = target_user_id and status = 'active'
      )
    where id = target_user_id;

    if tg_op = 'INSERT' then
      perform public.add_profile_xp(new.user_id, 25);
    end if;
  elsif tg_table_name = 'follows' then
    if tg_op = 'DELETE' then
      target_follower_id := old.follower_id;
      target_following_id := old.following_id;
    else
      target_follower_id := new.follower_id;
      target_following_id := new.following_id;
    end if;

    update public.profiles
    set following_count = (
      select count(*) from public.follows
      where follower_id = target_follower_id
    )
    where id = target_follower_id;

    update public.profiles
    set followers_count = (
      select count(*) from public.follows
      where following_id = target_following_id
    )
    where id = target_following_id;

    if tg_op = 'INSERT' then
      perform public.add_profile_xp(new.following_id, 10);
    end if;
  end if;

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

create or replace function public.recount_post(post_uuid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.posts
  set
    likes_count = (select count(*) from public.likes where post_id = post_uuid),
    comments_count = (
      select count(*) from public.comments where post_id = post_uuid
    ),
    saves_count = (
      select count(*) from public.saved_posts where post_id = post_uuid
    )
  where id = post_uuid;
end;
$$;

create or replace function public.recount_profile(profile_uuid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.profiles
  set
    posts_count = (
      select count(*) from public.posts
      where user_id = profile_uuid and status = 'active'
    ),
    spots_count = (
      select count(*) from public.posts
      where user_id = profile_uuid and status = 'active'
    ),
    followers_count = (
      select count(*) from public.follows
      where following_id = profile_uuid
    ),
    following_count = (
      select count(*) from public.follows
      where follower_id = profile_uuid
    )
  where id = profile_uuid;
end;
$$;

create or replace function public.create_social_notification()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  owner_id uuid;
  actor_user_id uuid;
  actor_name text;
begin
  if tg_table_name = 'likes' or tg_table_name = 'comments' then
    actor_user_id := new.user_id;
  elsif tg_table_name = 'follows' then
    actor_user_id := new.follower_id;
  end if;

  select display_name
  into actor_name
  from public.profiles
  where id = actor_user_id;

  actor_name := coalesce(actor_name, 'Alguem');

  if tg_table_name = 'likes' then
    select user_id into owner_id from public.posts where id = new.post_id;
    if owner_id is not null and owner_id <> new.user_id then
      insert into public.notifications (
        user_id,
        actor_id,
        type,
        title,
        body,
        related_post_id,
        related_user_id
      )
      values (
        owner_id,
        new.user_id,
        'like',
        'Nova curtida',
        actor_name || ' curtiu sua publicacao.',
        new.post_id,
        new.user_id
      );
    end if;
  elsif tg_table_name = 'comments' then
    select user_id into owner_id from public.posts where id = new.post_id;
    if owner_id is not null and owner_id <> new.user_id then
      insert into public.notifications (
        user_id,
        actor_id,
        type,
        title,
        body,
        related_post_id,
        related_user_id
      )
      values (
        owner_id,
        new.user_id,
        'comment',
        'Novo comentario',
        actor_name || ' comentou na sua publicacao.',
        new.post_id,
        new.user_id
      );
    end if;
  elsif tg_table_name = 'follows' then
    insert into public.notifications (
      user_id,
      actor_id,
      type,
      title,
      body,
      related_user_id
    )
    values (
      new.following_id,
      new.follower_id,
      'follow',
      'Novo seguidor',
      actor_name || ' comecou a seguir voce.',
      new.follower_id
    );
  end if;

  return new;
end;
$$;

do $$
declare
  post_record record;
  profile_record record;
begin
  for post_record in select id from public.posts loop
    perform public.recount_post(post_record.id);
  end loop;

  for profile_record in select id from public.profiles loop
    perform public.recount_profile(profile_record.id);
  end loop;
end;
$$;
