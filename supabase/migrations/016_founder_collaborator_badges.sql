-- RareGister founder and collaborator badges
-- Execute after 015_direct_message_attachments.sql.

alter table public.profiles
  add column if not exists is_founder boolean not null default false,
  add column if not exists is_collaborator boolean not null default false;

create index if not exists profiles_special_badges_idx
on public.profiles (is_founder, is_collaborator)
where is_founder = true or is_collaborator = true;

create or replace function public.apply_raregister_admin_flags()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  admin_id uuid := public.raregister_admin_user_id();
begin
  update public.profiles
  set
    is_founder = false,
    updated_at = now()
  where is_founder = true
    and (admin_id is null or id <> admin_id);

  if admin_id is null then
    return;
  end if;

  update public.profiles
  set
    is_admin = true,
    is_verified = true,
    is_founder = true,
    updated_at = now()
  where id = admin_id;
end;
$$;

select public.apply_raregister_admin_flags();

create or replace function public.enforce_founder_badge()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  admin_id uuid := public.raregister_admin_user_id();
begin
  if admin_id is null or new.id <> admin_id then
    new.is_founder := false;
  else
    new.is_founder := true;
    new.is_admin := true;
    new.is_verified := true;
  end if;

  return new;
end;
$$;

drop trigger if exists profiles_enforce_founder_badge on public.profiles;
create trigger profiles_enforce_founder_badge
before insert or update of id, is_founder, is_admin, is_verified
on public.profiles
for each row execute function public.enforce_founder_badge();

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

  insert into public.profiles (
    id,
    username,
    display_name,
    is_admin,
    is_verified,
    is_founder,
    is_collaborator
  )
  values (
    new.id,
    safe_username,
    substr(
      coalesce(nullif(new.raw_user_meta_data->>'display_name', ''), 'Novo motorista'),
      1,
      60
    ),
    admin_id is not null and new.id = admin_id,
    admin_id is not null and new.id = admin_id,
    admin_id is not null and new.id = admin_id,
    false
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

create or replace function public.admin_set_collaborator(
  target_uuid uuid,
  enabled boolean
)
returns public.profiles
language plpgsql
security definer
set search_path = public
as $$
declare
  updated_profile public.profiles;
begin
  if not public.is_raregister_admin() then
    raise exception 'Apenas administradores podem alterar selo de colaborador.'
      using errcode = '42501';
  end if;

  if target_uuid = public.raregister_admin_user_id() then
    raise exception 'O fundador não usa o selo de colaborador.'
      using errcode = '23514';
  end if;

  update public.profiles
  set
    is_collaborator = enabled,
    is_verified = case when enabled then true else is_verified end,
    updated_at = now()
  where id = target_uuid
  returning * into updated_profile;

  if updated_profile.id is null then
    raise exception 'Usuário não encontrado.'
      using errcode = 'P0002';
  end if;

  return updated_profile;
end;
$$;

revoke all on function public.admin_set_collaborator(uuid, boolean) from public;
grant execute on function public.admin_set_collaborator(uuid, boolean) to authenticated;

select public.apply_raregister_admin_flags();
