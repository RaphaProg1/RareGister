-- RareGister notification copy and message type fix
-- Execute after 018_direct_message_push_notifications.sql.

alter table public.notifications
  drop constraint if exists notifications_type_check;

alter table public.notifications
  add constraint notifications_type_check check (
    type in (
      'like',
      'comment',
      'follow',
      'message',
      'achievement',
      'event',
      'boost',
      'system'
    )
  );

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

  select coalesce(nullif(trim(display_name), ''), username, 'Alguém')
  into actor_name
  from public.profiles
  where id = actor_user_id;

  actor_name := coalesce(actor_name, 'Alguém');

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
        actor_name || ' curtiu sua publicação.',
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
        'Novo comentário',
        actor_name || ' comentou na sua publicação.',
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
      actor_name || ' começou a seguir você.',
      new.follower_id
    );
  end if;

  return new;
end;
$$;
