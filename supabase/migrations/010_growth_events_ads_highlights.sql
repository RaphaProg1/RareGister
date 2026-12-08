-- RareGister growth features: events, boosted ads, achievements and monthly highlights.
-- Execute after 009_sales_fields.sql.

create table if not exists public.car_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null check (char_length(trim(title)) between 3 and 90),
  description text not null default '' check (char_length(description) <= 700),
  city text not null check (char_length(trim(city)) between 2 and 60),
  state text not null check (state ~ '^[A-Z]{2}$'),
  address_hint text check (address_hint is null or char_length(address_hint) <= 160),
  schedule_type text not null default 'once' check (schedule_type in ('once', 'weekly', 'range')),
  starts_at timestamptz not null,
  ends_at timestamptz,
  recurrence_note text check (recurrence_note is null or char_length(recurrence_note) <= 160),
  signup_url text check (signup_url is null or signup_url ~ '^https?://'),
  whatsapp_url text check (whatsapp_url is null or whatsapp_url ~ '^https?://'),
  status text not null default 'active' check (status in ('active', 'cancelled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint car_events_range_valid check (ends_at is null or ends_at >= starts_at)
);

create index if not exists car_events_upcoming_idx
on public.car_events (starts_at)
where status = 'active';

drop trigger if exists car_events_set_updated_at on public.car_events;
create trigger car_events_set_updated_at
before update on public.car_events
for each row execute function public.set_updated_at();

create table if not exists public.boost_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  post_id uuid references public.posts(id) on delete cascade,
  business_name text not null check (char_length(trim(business_name)) between 2 and 80),
  category text not null check (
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
  title text not null default 'Anúncio RareGister'
    check (char_length(trim(title)) between 3 and 90),
  body text not null default ''
    check (char_length(body) <= 220),
  media_url text check (media_url is null or media_url ~ '^https?://'),
  media_type text not null default 'image'
    check (media_type in ('image', 'video')),
  target_url text not null default 'https://raregister.netlify.app'
    check (target_url ~ '^https?://'),
  cta_label text not null default 'Saiba mais'
    check (char_length(trim(cta_label)) between 2 and 24),
  impressions_count integer not null default 0 check (impressions_count >= 0),
  clicks_count integer not null default 0 check (clicks_count >= 0),
  plan_amount integer not null check (plan_amount in (0, 25, 50, 100, 200)),
  visibility_weight integer not null check (visibility_weight between 0 and 4),
  status text not null default 'pending_payment'
    check (status in ('active', 'pending_payment', 'expired', 'rejected')),
  starts_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '1 month'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint boost_status_plan_consistency check (
    (plan_amount = 0 and visibility_weight = 0 and status in ('active', 'expired', 'rejected'))
    or
    (plan_amount in (25, 50, 100, 200) and visibility_weight > 0)
  )
);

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

create index if not exists boost_requests_visible_idx
on public.boost_requests (status, visibility_weight desc, expires_at desc)
where status = 'active';

drop trigger if exists boost_requests_set_updated_at on public.boost_requests;
create trigger boost_requests_set_updated_at
before update on public.boost_requests
for each row execute function public.set_updated_at();

create table if not exists public.achievement_awards (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  period_type text not null check (period_type in ('weekly', 'monthly')),
  period_start date not null,
  category text not null check (
    category in ('top_spotter', 'top_liked', 'top_commenter', 'community_builder')
  ),
  rank integer not null check (rank between 1 and 10),
  label text not null check (char_length(label) between 3 and 80),
  xp_reward integer not null default 0 check (xp_reward >= 0),
  created_at timestamptz not null default now(),
  unique (period_type, period_start, category, rank),
  unique (user_id, period_type, period_start, category)
);

create index if not exists achievement_awards_user_idx
on public.achievement_awards (user_id, period_start desc);

create table if not exists public.monthly_highlight_snapshots (
  id uuid primary key default gen_random_uuid(),
  month_start date not null,
  post_id uuid not null references public.posts(id) on delete cascade,
  rank integer not null check (rank between 1 and 50),
  likes_count integer not null default 0 check (likes_count >= 0),
  created_at timestamptz not null default now(),
  unique (month_start, rank),
  unique (month_start, post_id)
);

create index if not exists monthly_highlight_snapshots_month_idx
on public.monthly_highlight_snapshots (month_start desc, rank);

alter table public.notifications
  drop constraint if exists notifications_type_check;

alter table public.notifications
  add constraint notifications_type_check check (
    type in ('like', 'comment', 'follow', 'achievement', 'event', 'boost', 'system')
  );

alter table public.car_events enable row level security;
alter table public.boost_requests enable row level security;
alter table public.achievement_awards enable row level security;
alter table public.monthly_highlight_snapshots enable row level security;

revoke all on public.car_events from anon, authenticated;
revoke all on public.boost_requests from anon, authenticated;
revoke all on public.achievement_awards from anon, authenticated;
revoke all on public.monthly_highlight_snapshots from anon, authenticated;

grant select on public.car_events to anon, authenticated;
grant insert on public.car_events to authenticated;
grant update (
  title,
  description,
  city,
  state,
  address_hint,
  schedule_type,
  starts_at,
  ends_at,
  recurrence_note,
  signup_url,
  whatsapp_url,
  status
) on public.car_events to authenticated;

grant select on public.boost_requests to anon, authenticated;
grant insert on public.boost_requests to authenticated;

grant select on public.achievement_awards to anon, authenticated;
grant select on public.monthly_highlight_snapshots to anon, authenticated;

drop policy if exists "car_events_select_active" on public.car_events;
create policy "car_events_select_active"
on public.car_events
for select
using (status = 'active' or user_id = auth.uid());

drop policy if exists "car_events_insert_own" on public.car_events;
create policy "car_events_insert_own"
on public.car_events
for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "car_events_update_own" on public.car_events;
create policy "car_events_update_own"
on public.car_events
for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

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

drop policy if exists "achievement_awards_select_public" on public.achievement_awards;
create policy "achievement_awards_select_public"
on public.achievement_awards
for select
using (true);

drop policy if exists "monthly_highlights_select_public" on public.monthly_highlight_snapshots;
create policy "monthly_highlights_select_public"
on public.monthly_highlight_snapshots
for select
using (true);

create or replace function public.refresh_previous_month_highlights()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  target_month date := date_trunc('month', now() - interval '1 month')::date;
begin
  delete from public.monthly_highlight_snapshots
  where month_start = target_month;

  insert into public.monthly_highlight_snapshots (
    month_start,
    post_id,
    rank,
    likes_count
  )
  select
    target_month,
    ranked.id,
    ranked.rank,
    ranked.likes_count
  from (
    select
      p.id,
      p.likes_count,
      row_number() over (
        order by p.likes_count desc, p.created_at desc
      ) as rank
    from public.posts p
    where p.status = 'active'
      and p.created_at >= target_month
      and p.created_at < (target_month + interval '1 month')
    limit 50
  ) ranked;
end;
$$;
