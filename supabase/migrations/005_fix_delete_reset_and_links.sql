-- RareGister delete helper and app link support notes
-- Execute after 004_fix_social_action_triggers.sql.

drop policy if exists "posts_select_own_any_status" on public.posts;
create policy "posts_select_own_any_status"
on public.posts
for select
to authenticated
using (user_id = auth.uid());

create or replace function public.delete_own_post(post_uuid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  owner_id uuid;
begin
  select user_id
  into owner_id
  from public.posts
  where id = post_uuid;

  if owner_id is null then
    raise exception 'Publicacao nao encontrada.';
  end if;

  if owner_id <> auth.uid() then
    raise exception 'Voce nao pode apagar publicacao de outro usuario.';
  end if;

  update public.posts
  set status = 'deleted'
  where id = post_uuid;
end;
$$;

revoke all on function public.delete_own_post(uuid) from public;
grant execute on function public.delete_own_post(uuid) to authenticated;
