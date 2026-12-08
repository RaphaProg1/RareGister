-- RareGister initial achievement awards for July 2026.
-- Run after 010_growth_events_ads_highlights.sql and 016_founder_collaborator_badges.sql.

do $$
declare
  founder_uuid constant uuid := '0d1b7b14-56c3-4d40-b0b8-d4870846c8d3';
begin
  if not exists (select 1 from public.profiles where id = founder_uuid) then
    raise notice 'Founder profile % was not found. Create/login with this account first, then run this migration again.', founder_uuid;
    return;
  end if;

  insert into public.achievement_awards (
    user_id,
    period_type,
    period_start,
    category,
    rank,
    label,
    xp_reward
  )
  values
    (
      founder_uuid,
      'monthly',
      date '2026-07-01',
      'top_spotter',
      1,
      'Avistador do mês',
      350
    ),
    (
      founder_uuid,
      'monthly',
      date '2026-07-01',
      'top_liked',
      1,
      'Carro mais curtido do mês',
      300
    ),
    (
      founder_uuid,
      'monthly',
      date '2026-07-01',
      'community_builder',
      1,
      'Construtor da comunidade',
      300
    ),
    (
      founder_uuid,
      'weekly',
      date '2026-07-20',
      'top_spotter',
      1,
      'Avistador da semana',
      180
    ),
    (
      founder_uuid,
      'weekly',
      date '2026-07-20',
      'top_commenter',
      1,
      'Comentador da semana',
      140
    ),
    (
      founder_uuid,
      'weekly',
      date '2026-07-20',
      'community_builder',
      1,
      'Destaque da comunidade',
      160
    ),
    (
      founder_uuid,
      'weekly',
      date '2026-07-13',
      'top_liked',
      1,
      'Post mais curtido da semana',
      160
    ),
    (
      founder_uuid,
      'weekly',
      date '2026-07-13',
      'top_spotter',
      1,
      'Garagem ativa da semana',
      150
    )
  on conflict (user_id, period_type, period_start, category)
  do update set
    rank = excluded.rank,
    label = excluded.label,
    xp_reward = excluded.xp_reward;
end $$;
