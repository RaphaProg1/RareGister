-- RareGister ads owner actions.
-- Execute after 012_admin_verified_free_ads.sql.

grant update (
  business_name,
  category,
  title,
  body,
  media_url,
  media_type,
  target_url,
  cta_label,
  plan_amount,
  visibility_weight,
  status
) on public.boost_requests to authenticated;

grant delete on public.boost_requests to authenticated;

drop policy if exists "boost_requests_update_own_free" on public.boost_requests;
create policy "boost_requests_update_own_free"
on public.boost_requests
for update
to authenticated
using (user_id = auth.uid())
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

drop policy if exists "boost_requests_delete_own" on public.boost_requests;
create policy "boost_requests_delete_own"
on public.boost_requests
for delete
to authenticated
using (user_id = auth.uid());
