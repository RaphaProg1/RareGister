-- RareGister push function service-role grants
-- Execute after 019_fix_notification_texts_and_message_type.sql.
--
-- The Edge Function uses the Supabase service-role key stored only in
-- Supabase Secrets. These grants do not give clients/app users direct access.

grant usage on schema public to service_role;
grant select, update on public.push_subscriptions to service_role;
grant select on public.notifications to service_role;
