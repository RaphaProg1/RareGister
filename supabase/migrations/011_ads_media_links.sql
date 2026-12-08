-- RareGister ads media/link support.
-- Execute after 010_growth_events_ads_highlights.sql if your project already ran 010.

alter table public.boost_requests
  add column if not exists title text not null default 'Anúncio RareGister',
  add column if not exists body text not null default '',
  add column if not exists media_url text,
  add column if not exists media_type text not null default 'image',
  add column if not exists target_url text not null default 'https://raregister.netlify.app',
  add column if not exists cta_label text not null default 'Saiba mais',
  add column if not exists impressions_count integer not null default 0,
  add column if not exists clicks_count integer not null default 0;

alter table public.boost_requests
  drop constraint if exists boost_requests_category_check,
  drop constraint if exists boost_requests_title_check,
  drop constraint if exists boost_requests_body_check,
  drop constraint if exists boost_requests_media_url_check,
  drop constraint if exists boost_requests_media_type_check,
  drop constraint if exists boost_requests_target_url_check,
  drop constraint if exists boost_requests_cta_label_check,
  drop constraint if exists boost_requests_impressions_count_check,
  drop constraint if exists boost_requests_clicks_count_check;

alter table public.boost_requests
  add constraint boost_requests_category_check check (
    category in (
      'Consórcio',
      'Concessionária',
      'Autopeças',
      'Mecânica',
      'Estética automotiva',
      'Evento',
      'Outro'
    )
  ),
  add constraint boost_requests_title_check
    check (char_length(trim(title)) between 3 and 90),
  add constraint boost_requests_body_check
    check (char_length(body) <= 220),
  add constraint boost_requests_media_url_check
    check (media_url is null or media_url ~ '^https?://'),
  add constraint boost_requests_media_type_check
    check (media_type in ('image', 'video')),
  add constraint boost_requests_target_url_check
    check (target_url ~ '^https?://'),
  add constraint boost_requests_cta_label_check
    check (char_length(trim(cta_label)) between 2 and 24),
  add constraint boost_requests_impressions_count_check
    check (impressions_count >= 0),
  add constraint boost_requests_clicks_count_check
    check (clicks_count >= 0);

revoke all on public.boost_requests from anon, authenticated;
grant select on public.boost_requests to anon, authenticated;
grant insert on public.boost_requests to authenticated;

drop policy if exists "boost_requests_select_own" on public.boost_requests;
drop policy if exists "boost_requests_select_visible_or_own" on public.boost_requests;
create policy "boost_requests_select_visible_or_own"
on public.boost_requests
for select
using (
  user_id = auth.uid()
  or (status = 'active' and expires_at > now())
);

drop policy if exists "boost_requests_insert_own" on public.boost_requests;
create policy "boost_requests_insert_own"
on public.boost_requests
for insert
to authenticated
with check (
  user_id = auth.uid()
  and status in ('active', 'pending_payment')
  and char_length(trim(title)) between 3 and 90
  and char_length(body) <= 220
  and (media_url is null or media_url ~ '^https?://')
  and media_type in ('image', 'video')
  and target_url ~ '^https?://'
  and char_length(trim(cta_label)) between 2 and 24
  and (
    (plan_amount = 0 and visibility_weight = 0 and status = 'active')
    or
    (plan_amount in (25, 50, 100, 200) and visibility_weight > 0 and status = 'pending_payment')
  )
);
