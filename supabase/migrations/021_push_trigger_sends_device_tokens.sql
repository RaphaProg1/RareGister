-- RareGister push trigger with device tokens in payload
-- Execute after 020_push_function_service_role_grants.sql.
--
-- Replace YOUR_ANON_KEY_EYJ and YOUR_PUSH_WEBHOOK_SECRET before running.

create extension if not exists pg_net with schema extensions;

create or replace function public.send_push_on_notification_insert()
returns trigger
language plpgsql
security definer
set search_path = public, extensions, net
as $$
declare
  subscriptions jsonb;
begin
  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'id', id,
        'device_token', device_token
      )
    ),
    '[]'::jsonb
  )
  into subscriptions
  from public.push_subscriptions
  where user_id = new.user_id
    and enabled = true;

  perform net.http_post(
    url := 'https://ioaoecnutnaqzogmswen.supabase.co/functions/v1/send-push-notification',
    headers := jsonb_build_object(
      'content-type', 'application/json',
      'apikey', 'YOUR_ANON_KEY_EYJ',
      'authorization', 'Bearer ' || 'YOUR_ANON_KEY_EYJ',
      'x-raregister-push-secret', 'YOUR_PUSH_WEBHOOK_SECRET'
    ),
    body := jsonb_build_object(
      'record', to_jsonb(new),
      'subscriptions', subscriptions
    ),
    timeout_milliseconds := 5000
  );

  return new;
end;
$$;

drop trigger if exists send_push_on_notification_insert on public.notifications;

create trigger send_push_on_notification_insert
after insert on public.notifications
for each row
execute function public.send_push_on_notification_insert();
