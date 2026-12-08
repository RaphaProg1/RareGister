-- Execute after 011_ads_media_links.sql.
--
-- Admin owner: raphael.palhares1006@gmail.com

alter table public.profiles
  add column if not exists is_admin boolean not null default false,
  add column if not exists is_verified boolean not null default false;

create or replace function public.raregister_admin_user_id()
returns uuid
language sql
stable
as $$
  select nullif(
    '0d1b7b14-56c3-4d40-b0b8-d4870846c8d3',
    '00000000-0000-0000-0000-000000000000'
  )::uuid;
$$;

create or replace function public.apply_raregister_admin_flags()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  admin_id uuid := public.raregister_admin_user_id();
begin
  if admin_id is null then
    return;
  end if;

  update public.profiles
  set
    is_admin = true,
    is_verified = true,
    updated_at = now()
  where id = admin_id;
end;
$$;

select public.apply_raregister_admin_flags();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  raw_username text;
  safe_username text;
  admin_id uuid := public.raregister_admin_user_id();
begin
  raw_username := coalesce(
    nullif(new.raw_user_meta_data->>'username', ''),
    'driver_' || substr(new.id::text, 1, 8)
  );

  safe_username := lower(regexp_replace(raw_username, '[^a-zA-Z0-9_\.]', '_', 'g'));
  safe_username := substr(safe_username, 1, 24);

  if char_length(safe_username) < 3 then
    safe_username := 'driver_' || substr(new.id::text, 1, 8);
  end if;

  if exists (select 1 from public.profiles where username = safe_username::citext) then
    safe_username := substr('driver_' || replace(new.id::text, '-', ''), 1, 24);
  end if;

  insert into public.profiles (id, username, display_name, is_admin, is_verified)
  values (
    new.id,
    safe_username,
    substr(
      coalesce(nullif(new.raw_user_meta_data->>'display_name', ''), 'Novo motorista'),
      1,
      60
    ),
    admin_id is not null and new.id = admin_id,
    admin_id is not null and new.id = admin_id
  )
  on conflict (id) do nothing;

  if admin_id is not null and admin_id <> new.id then
    insert into public.follows (follower_id, following_id)
    select new.id, admin_id
    where exists (select 1 from public.profiles where id = admin_id)
    on conflict do nothing;
  end if;

  return new;
end;
$$;

alter table public.boost_requests
  add column if not exists title text not null default 'Anúncio RareGister',
  add column if not exists body text not null default '',
  add column if not exists media_url text,
  add column if not exists media_type text not null default 'image',
  add column if not exists target_url text not null default 'https://raregister.netlify.app',
  add column if not exists cta_label text not null default 'Saiba mais',
  add column if not exists impressions_count integer not null default 0,
  add column if not exists clicks_count integer not null default 0;

drop policy if exists "boost_requests_insert_own" on public.boost_requests;
create policy "boost_requests_insert_own"
on public.boost_requests
for insert
to authenticated
with check (
  user_id = auth.uid()
  and plan_amount = 0
  and visibility_weight = 0
  and status = 'active'
  and char_length(trim(title)) between 3 and 90
  and char_length(body) <= 220
  and (media_url is null or media_url ~ '^https?://')
  and media_type in ('image', 'video')
  and target_url ~ '^https?://'
  and char_length(trim(cta_label)) between 2 and 24
);

-- Optional backfill: after replacing the admin UUID above, this makes existing
-- profiles follow the admin too.
insert into public.follows (follower_id, following_id)
select p.id, public.raregister_admin_user_id()
from public.profiles p
where public.raregister_admin_user_id() is not null
  and p.id <> public.raregister_admin_user_id()
on conflict do nothing;

create or replace function public.cleanup_expired_stories()
returns integer
language plpgsql
security definer
set search_path = public, storage
as $$
declare
  expired_paths text[];
  deleted_count integer := 0;
begin
  select coalesce(array_agg(image_path), '{}'), count(*)
  into expired_paths, deleted_count
  from public.stories
  where expires_at <= now();

  if deleted_count = 0 then
    return 0;
  end if;

  delete from storage.objects
  where bucket_id = 'stories'
    and name = any(expired_paths);

  delete from public.stories
  where expires_at <= now();

  return deleted_count;
end;
$$;

create or replace function public.is_raregister_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(auth.uid() = public.raregister_admin_user_id(), false)
    or exists (
      select 1
      from public.profiles
      where id = auth.uid()
        and is_admin = true
    );
$$;

revoke all on function public.is_raregister_admin() from public;
grant execute on function public.is_raregister_admin() to authenticated;

drop policy if exists "reports_select_own" on public.reports;
drop policy if exists "reports_select_own_or_admin" on public.reports;
create policy "reports_select_own_or_admin"
on public.reports
for select
to authenticated
using (user_id = auth.uid() or public.is_raregister_admin());

drop policy if exists "posts_select_admin_any_status" on public.posts;
create policy "posts_select_admin_any_status"
on public.posts
for select
to authenticated
using (public.is_raregister_admin());

drop policy if exists "boost_requests_select_admin_all" on public.boost_requests;
create policy "boost_requests_select_admin_all"
on public.boost_requests
for select
to authenticated
using (public.is_raregister_admin());

drop policy if exists "car_events_select_admin_all" on public.car_events;
create policy "car_events_select_admin_all"
on public.car_events
for select
to authenticated
using (public.is_raregister_admin());

create or replace function public.admin_review_report(
  report_uuid uuid,
  hide_post boolean default false
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  target_post_id uuid;
begin
  if not public.is_raregister_admin() then
    raise exception 'Apenas administradores podem revisar denúncias.'
      using errcode = '42501';
  end if;

  select post_id
  into target_post_id
  from public.reports
  where id = report_uuid;

  if target_post_id is null then
    raise exception 'Denúncia não encontrada.'
      using errcode = 'P0002';
  end if;

  update public.reports
  set status = 'reviewed'
  where id = report_uuid;

  if hide_post then
    update public.posts
    set status = 'deleted', updated_at = now()
    where id = target_post_id;
  end if;
end;
$$;

create or replace function public.admin_dismiss_report(report_uuid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_raregister_admin() then
    raise exception 'Apenas administradores podem dispensar denúncias.'
      using errcode = '42501';
  end if;

  update public.reports
  set status = 'dismissed'
  where id = report_uuid;

  if not found then
    raise exception 'Denúncia não encontrada.'
      using errcode = 'P0002';
  end if;
end;
$$;

create or replace function public.admin_reject_boost(boost_uuid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_raregister_admin() then
    raise exception 'Apenas administradores podem recusar anúncios.'
      using errcode = '42501';
  end if;

  update public.boost_requests
  set status = 'rejected', updated_at = now()
  where id = boost_uuid;

  if not found then
    raise exception 'Anúncio não encontrado.'
      using errcode = 'P0002';
  end if;
end;
$$;

create or replace function public.admin_expire_boost(boost_uuid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_raregister_admin() then
    raise exception 'Apenas administradores podem expirar anúncios.'
      using errcode = '42501';
  end if;

  update public.boost_requests
  set status = 'expired', expires_at = now(), updated_at = now()
  where id = boost_uuid;

  if not found then
    raise exception 'Anúncio não encontrado.'
      using errcode = 'P0002';
  end if;
end;
$$;

create or replace function public.admin_cancel_event(event_uuid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_raregister_admin() then
    raise exception 'Apenas administradores podem cancelar eventos.'
      using errcode = '42501';
  end if;

  update public.car_events
  set status = 'cancelled', updated_at = now()
  where id = event_uuid;

  if not found then
    raise exception 'Evento não encontrado.'
      using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.admin_review_report(uuid, boolean) from public;
revoke all on function public.admin_dismiss_report(uuid) from public;
revoke all on function public.admin_reject_boost(uuid) from public;
revoke all on function public.admin_expire_boost(uuid) from public;
revoke all on function public.admin_cancel_event(uuid) from public;

grant execute on function public.admin_review_report(uuid, boolean) to authenticated;
grant execute on function public.admin_dismiss_report(uuid) to authenticated;
grant execute on function public.admin_reject_boost(uuid) to authenticated;
grant execute on function public.admin_expire_boost(uuid) to authenticated;
grant execute on function public.admin_cancel_event(uuid) to authenticated;
