begin;

create schema if not exists extensions;
create extension if not exists pg_trgm with schema extensions;

create table public.player_aliases (
  player text not null references public.players (slug) on delete cascade,
  name text not null check (btrim(name) <> ''),
  primary key (player, name)
);
alter table public.player_aliases enable row level security;
revoke all on public.player_aliases from public, anon, authenticated;
grant select on public.player_aliases to anon, authenticated;
grant select, insert, update, delete on public.player_aliases to service_role;
create policy catalog_read on public.player_aliases for select to anon, authenticated using (true);

grant usage on schema extensions to anon, authenticated, service_role;

create index players_name_trgm on public.players
  using gin (lower(name) extensions.gin_trgm_ops);
create index player_aliases_name_trgm on public.player_aliases
  using gin (lower(name) extensions.gin_trgm_ops);

create function public.find_players(p_query text, p_sport text default 'baseball')
returns table (player_slug text, player_name text, sport text)
language sql stable security invoker
set search_path = ''
as $$
  with query as (
    select nullif(lower(btrim(p_query)), '') as term
  ), names as (
    select slug as player, name from public.players
    union all
    select player, name from public.player_aliases
  ), matches as (
    select n.player, max(case
      when lower(n.name) = q.term then 3::real
      when starts_with(lower(n.name), q.term) then 2::real
      else extensions.similarity(lower(n.name), q.term)
    end) as score
    from names n cross join query q
    where starts_with(lower(n.name), q.term)
       or (length(q.term) >= 3 and lower(n.name) operator(extensions.%) q.term)
    group by n.player
  )
  select p.slug, p.name, p.sport
  from matches m join public.players p on p.slug = m.player
  where p_sport is null or p.sport = p_sport
  order by m.score desc, p.name, p.slug
  limit 20;
$$;

alter table public.price_observations
  add column verified_at timestamptz,
  add column source_url text,
  add constraint verified_sale_has_source check (
    verified_at is null or (
      kind = 'sale' and verified_at >= observed_at
      and nullif(btrim(source_reference), '') is not null
      and source_url is not null and source_url ~ '^https?://[^[:space:]]+$'
    )
  );

-- Client-facing price data is limited to sales reviewed for publication.
drop policy catalog_read on public.price_observations;
create policy published_sales on public.price_observations
  for select to anon, authenticated using (verified_at is not null);

create index verified_sales_comps on public.price_observations
  (variant_id, currency, grade_id, raw_condition, observed_at desc, id desc)
  where verified_at is not null;

create function public.recent_card_sales(
  p_variant_id bigint,
  p_currency text,
  p_grade_id bigint default null,
  p_raw_condition text default null
)
returns table (
  sale_id bigint, sold_at timestamptz, amount numeric,
  currency text, source text, source_url text
)
language sql stable security invoker
set search_path = ''
as $$
  select o.id, o.observed_at, o.amount, o.currency, o.source, o.source_url
  from public.price_observations o
  where o.variant_id = p_variant_id and o.currency = p_currency
    and o.verified_at is not null
    and o.grade_id is not distinct from p_grade_id
    and o.raw_condition is not distinct from p_raw_condition
  order by o.observed_at desc, o.id desc
  limit 20;
$$;

revoke all on function public.find_players(text, text) from public;
revoke all on function public.recent_card_sales(bigint, text, bigint, text) from public;
grant execute on function public.find_players(text, text),
  public.recent_card_sales(bigint, text, bigint, text) to anon, authenticated, service_role;

commit;

