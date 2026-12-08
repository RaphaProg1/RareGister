-- RareGister sales fields
-- Execute after 008_fix_direct_messages_permissions.sql.

alter table public.posts
  add column if not exists is_for_sale boolean not null default false,
  add column if not exists sale_phone text,
  add column if not exists is_sold boolean not null default false;

alter table public.posts
  drop constraint if exists posts_sale_phone_format;

alter table public.posts
  drop constraint if exists posts_sale_state_consistency;

alter table public.posts
  add constraint posts_sale_phone_format check (
    sale_phone is null
    or sale_phone ~ '^[0-9]{10,13}$'
  );

alter table public.posts
  add constraint posts_sale_state_consistency check (
    (
      is_for_sale = false
      and sale_phone is null
      and is_sold = false
    )
    or (
      is_for_sale = true
      and sale_phone is not null
    )
  );

create index if not exists posts_for_sale_idx
on public.posts (is_for_sale, is_sold, created_at desc)
where status = 'active';

grant update (make, model, year, category, rarity, description, city, state, status, is_for_sale, sale_phone, is_sold)
on public.posts to authenticated;
