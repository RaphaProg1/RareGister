-- RareGister direct message push notifications
-- Execute after 017_seed_july_2026_awards.sql.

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

create or replace function public.create_direct_message_notification()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  actor_name text;
  preview text;
begin
  if new.sender_id = new.receiver_id then
    return new;
  end if;

  select coalesce(nullif(trim(display_name), ''), username, 'Alguém')
  into actor_name
  from public.profiles
  where id = new.sender_id;

  preview := coalesce(nullif(trim(new.body), ''), 'Enviou um arquivo.');
  if char_length(preview) > 120 then
    preview := left(preview, 117) || '...';
  end if;

  insert into public.notifications (
    user_id,
    actor_id,
    type,
    title,
    body,
    related_user_id
  )
  values (
    new.receiver_id,
    new.sender_id,
    'message',
    'Nova mensagem',
    coalesce(actor_name, 'Alguém') || ': ' || preview,
    new.sender_id
  );

  return new;
end;
$$;

drop trigger if exists direct_messages_create_notification on public.direct_messages;
create trigger direct_messages_create_notification
after insert on public.direct_messages
for each row
execute function public.create_direct_message_notification();
