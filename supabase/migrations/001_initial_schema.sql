-- RareGister initial schema
-- Execute first.

create extension if not exists "pgcrypto";
create extension if not exists "citext";

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username citext not null unique,
  display_name text not null,
  bio text,
  avatar_url text,
  city text,
  state text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  level integer not null default 1 check (level >= 1),
  xp integer not null default 0 check (xp >= 0),
  posts_count integer not null default 0 check (posts_count >= 0),
  followers_count integer not null default 0 check (followers_count >= 0),
  following_count integer not null default 0 check (following_count >= 0),
  spots_count integer not null default 0 check (spots_count >= 0),
  constraint profiles_username_format check (
    username::text = lower(username::text)
    and username::text ~ '^[a-z0-9_\.]{3,24}$'
  ),
  constraint profiles_text_limits check (
    char_length(display_name) between 1 and 60
    and coalesce(char_length(bio), 0) <= 180
    and coalesce(char_length(city), 0) <= 60
    and coalesce(char_length(state), 0) <= 2
  )
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  make text not null,
  model text not null,
  year integer check (
    year is null or year between 1886 and extract(year from now())::int + 1
  ),
  category text not null check (
    category in (
      'Classico',
      'Esportivo',
      'Supercarro',
      'Hipercarro',
      'JDM',
      'Muscle',
      'Luxo',
      'Modificado',
      'Off-road',
      'Prototipo',
      'Outro'
    )
  ),
  rarity text not null check (
    rarity in ('Comum', 'Incomum', 'Raro', 'Muito raro', 'Lendario')
  ),
  description text,
  city text,
  state text,
  latitude double precision,
  longitude double precision,
  status text not null default 'active' check (status in ('active', 'deleted')),
  likes_count integer not null default 0 check (likes_count >= 0),
  comments_count integer not null default 0 check (comments_count >= 0),
  saves_count integer not null default 0 check (saves_count >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint posts_text_limits check (
    char_length(make) between 1 and 40
    and char_length(model) between 1 and 50
    and coalesce(char_length(description), 0) <= 500
    and coalesce(char_length(city), 0) <= 60
    and coalesce(char_length(state), 0) <= 2
  ),
  constraint posts_approximate_coordinates check (
    (latitude is null and longitude is null)
    or (
      latitude between -90 and 90
      and longitude between -180 and 180
    )
  )
);

create table if not exists public.post_images (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  path text not null unique,
  url text not null,
  position integer not null default 0 check (position >= 0 and position < 6),
  created_at timestamptz not null default now()
);

create table if not exists public.likes (
  user_id uuid not null references public.profiles(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, post_id)
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 280),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.saved_posts (
  user_id uuid not null references public.profiles(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, post_id)
);

create table if not exists public.follows (
  follower_id uuid not null references public.profiles(id) on delete cascade,
  following_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (follower_id, following_id),
  constraint follows_cannot_follow_self check (follower_id <> following_id)
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  actor_id uuid references public.profiles(id) on delete set null,
  type text not null check (type in ('like', 'comment', 'follow')),
  title text not null,
  body text not null,
  related_post_id uuid references public.posts(id) on delete cascade,
  related_user_id uuid references public.profiles(id) on delete cascade,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  reason text not null check (char_length(reason) between 3 and 400),
  status text not null default 'open' check (status in ('open', 'reviewed', 'dismissed')),
  created_at timestamptz not null default now(),
  unique (user_id, post_id)
);

create index if not exists profiles_username_idx on public.profiles (username);
create index if not exists posts_recent_idx on public.posts (created_at desc) where status = 'active';
create index if not exists posts_user_recent_idx on public.posts (user_id, created_at desc) where status = 'active';
create index if not exists posts_category_idx on public.posts (category, created_at desc) where status = 'active';
create index if not exists posts_rarity_idx on public.posts (rarity, created_at desc) where status = 'active';
create index if not exists posts_location_idx on public.posts (latitude, longitude) where latitude is not null and status = 'active';
create index if not exists post_images_post_idx on public.post_images (post_id, position);
create index if not exists likes_post_idx on public.likes (post_id, created_at desc);
create index if not exists comments_post_idx on public.comments (post_id, created_at);
create index if not exists saved_posts_user_idx on public.saved_posts (user_id, created_at desc);
create index if not exists follows_follower_idx on public.follows (follower_id, created_at desc);
create index if not exists follows_following_idx on public.follows (following_id, created_at desc);
create index if not exists notifications_user_idx on public.notifications (user_id, is_read, created_at desc);
create index if not exists reports_user_idx on public.reports (user_id, created_at desc);
create index if not exists reports_post_idx on public.reports (post_id, created_at desc);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists posts_set_updated_at on public.posts;
create trigger posts_set_updated_at
before update on public.posts
for each row execute function public.set_updated_at();

drop trigger if exists comments_set_updated_at on public.comments;
create trigger comments_set_updated_at
before update on public.comments
for each row execute function public.set_updated_at();

create or replace function public.calculate_level(total_xp integer)
returns integer
language sql
immutable
as $$
  select greatest(1, floor(sqrt(greatest(total_xp, 0) / 250.0))::int + 1);
$$;

create or replace function public.add_profile_xp(target_user uuid, amount integer)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.profiles
  set
    xp = xp + greatest(amount, 0),
    level = public.calculate_level(xp + greatest(amount, 0))
  where id = target_user;
end;
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  raw_username text;
  safe_username text;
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

  insert into public.profiles (id, username, display_name)
  values (
    new.id,
    safe_username,
    substr(
      coalesce(nullif(new.raw_user_meta_data->>'display_name', ''), 'Novo motorista'),
      1,
      60
    )
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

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
    set likes_count = (select count(*) from public.likes where post_id = target_post_id)
    where id = target_post_id;

    if tg_op = 'INSERT' then
      perform public.add_profile_xp(
        (select user_id from public.posts where id = target_post_id),
        5
      );
    end if;
  elsif tg_table_name = 'comments' then
    update public.posts
    set comments_count = (select count(*) from public.comments where post_id = target_post_id)
    where id = target_post_id;
  elsif tg_table_name = 'saved_posts' then
    update public.posts
    set saves_count = (select count(*) from public.saved_posts where post_id = target_post_id)
    where id = target_post_id;
  end if;

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

drop trigger if exists likes_sync_post_counters on public.likes;
create trigger likes_sync_post_counters
after insert or delete on public.likes
for each row execute function public.sync_post_counters();

drop trigger if exists comments_sync_post_counters on public.comments;
create trigger comments_sync_post_counters
after insert or delete on public.comments
for each row execute function public.sync_post_counters();

drop trigger if exists saved_posts_sync_post_counters on public.saved_posts;
create trigger saved_posts_sync_post_counters
after insert or delete on public.saved_posts
for each row execute function public.sync_post_counters();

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

drop trigger if exists posts_sync_profile_counters on public.posts;
create trigger posts_sync_profile_counters
after insert or update of status or delete on public.posts
for each row execute function public.sync_profile_counters();

drop trigger if exists follows_sync_profile_counters on public.follows;
create trigger follows_sync_profile_counters
after insert or delete on public.follows
for each row execute function public.sync_profile_counters();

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

drop trigger if exists likes_create_notification on public.likes;
create trigger likes_create_notification
after insert on public.likes
for each row execute function public.create_social_notification();

drop trigger if exists comments_create_notification on public.comments;
create trigger comments_create_notification
after insert on public.comments
for each row execute function public.create_social_notification();

drop trigger if exists follows_create_notification on public.follows;
create trigger follows_create_notification
after insert on public.follows
for each row execute function public.create_social_notification();
