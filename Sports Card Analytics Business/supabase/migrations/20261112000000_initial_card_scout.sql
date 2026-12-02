begin;

create table public.sports (
  slug text primary key,
  name text not null unique
);
create table public.teams (
  slug text primary key,
  sport text not null references public.sports,
  league text not null,
  name text not null,
  unique (sport, slug)
);
create table public.players (
  slug text primary key,
  sport text not null references public.sports,
  name text not null,
  unique (sport, slug)
);
create table public.player_team_history (
  id bigint generated always as identity primary key,
  sport text not null,
  player text not null,
  team text not null,
  started_on date not null,
  ended_on date,
  foreign key (sport, player) references public.players (sport, slug),
  foreign key (sport, team) references public.teams (sport, slug),
  unique (player, team, started_on),
  check (ended_on >= started_on)
);
create table public.manufacturers (
  slug text primary key,
  name text not null unique
);
create table public.card_sets (
  slug text primary key,
  sport text not null references public.sports,
  manufacturer text not null references public.manufacturers,
  release_year integer not null check (release_year between 1800 and 2200),
  name text not null,
  unique (sport, manufacturer, release_year, name),
  unique (sport, slug)
);
create table public.cards (
  id bigint generated always as identity primary key,
  sport text not null references public.sports,
  title text not null,
  unique (sport, id)
);
create table public.card_subjects (
  sport text not null,
  card_id bigint not null,
  player text not null,
  depicted_team text,
  primary key (card_id, player),
  foreign key (sport, card_id) references public.cards (sport, id),
  foreign key (sport, player) references public.players (sport, slug),
  foreign key (sport, depicted_team) references public.teams (sport, slug)
);
create table public.checklist_entries (
  id bigint generated always as identity primary key,
  sport text not null,
  set_slug text not null,
  card_id bigint not null,
  card_number text not null check (btrim(card_number) <> ''),
  required_for_completion boolean not null default true,
  foreign key (sport, set_slug) references public.card_sets (sport, slug),
  foreign key (sport, card_id) references public.cards (sport, id),
  unique (set_slug, card_number)
);
create table public.card_variants (
  id bigint generated always as identity primary key,
  checklist_entry_id bigint not null references public.checklist_entries,
  name text not null check (btrim(name) <> ''),
  is_base boolean not null default false,
  print_run integer check (print_run > 0),
  unique (checklist_entry_id, name)
);
create unique index card_variants_one_base
  on public.card_variants (checklist_entry_id) where is_base;

create table public.raw_conditions (
  code text primary key,
  label text not null unique
);
create table public.grades (
  id bigint generated always as identity primary key,
  grader text not null,
  grade_label text not null,
  unique (grader, grade_label)
);
create table public.price_observations (
  id bigint generated always as identity primary key,
  variant_id bigint not null references public.card_variants,
  grade_id bigint references public.grades,
  raw_condition text references public.raw_conditions,
  kind text not null check (kind in ('sale', 'asking_price', 'estimate')),
  source text not null,
  source_reference text,
  observed_at timestamptz not null,
  amount numeric(14,2) not null check (amount >= 0 and amount <> 'NaN'::numeric),
  currency text not null check (currency ~ '^[A-Z]{3}$'),
  check (num_nonnulls(grade_id, raw_condition) <= 1),
  unique (source, source_reference)
);
create table public.collection_items (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  variant_id bigint not null references public.card_variants,
  grade_id bigint references public.grades,
  raw_condition text references public.raw_conditions,
  quantity integer not null default 1 check (quantity > 0),
  acquisition_amount_each numeric(14,2)
    check (acquisition_amount_each >= 0 and acquisition_amount_each <> 'NaN'::numeric),
  acquisition_currency text check (acquisition_currency ~ '^[A-Z]{3}$'),
  added_at timestamptz not null default now(),
  check (num_nonnulls(grade_id, raw_condition) <= 1),
  check ((acquisition_amount_each is null) = (acquisition_currency is null))
);
create table public.collection_set_targets (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  set_slug text not null references public.card_sets,
  base_only boolean not null default true,
  primary key (user_id, set_slug)
);

create index card_sets_sport_year on public.card_sets (sport, release_year);
create index card_sets_year on public.card_sets (release_year);
create index card_subjects_player_team on public.card_subjects (player, depicted_team, card_id);
create index card_subjects_team on public.card_subjects (depicted_team, card_id);
create index checklist_entries_card on public.checklist_entries (card_id);
create index price_observations_variant_time on public.price_observations (variant_id, observed_at desc);
create index collection_items_owner_variant on public.collection_items (user_id, variant_id);
create index collection_items_owner_cost on public.collection_items
  (user_id, acquisition_currency, acquisition_amount_each);

create view public.collection_set_progress
with (security_invoker = true) as
select t.user_id, t.set_slug, t.base_only,
       count(e.id) as required_cards,
       count(e.id) filter (where owned.has_card) as owned_cards,
       count(e.id) > 0 and count(e.id) = count(e.id) filter (where owned.has_card) as is_complete
from public.collection_set_targets t
left join public.checklist_entries e
  on e.set_slug = t.set_slug and e.required_for_completion
left join lateral (
  select exists (
    select 1
    from public.collection_items i
    join public.card_variants v on v.id = i.variant_id
    where i.user_id = t.user_id and v.checklist_entry_id = e.id
      and (not t.base_only or v.is_base)
  ) as has_card
) owned on true
group by t.user_id, t.set_slug, t.base_only;

create function public.search_cards(
  p_sport text default null,
  p_year integer default null,
  p_team text default null,
  p_player text default null
)
returns table (
  checklist_entry_id bigint, sport text, release_year integer,
  set_slug text, set_name text, card_number text, card_title text
)
language sql stable security invoker
set search_path = ''
as $$
  select e.id, s.sport, s.release_year, s.slug, s.name, e.card_number, c.title
  from public.card_sets s
  join public.checklist_entries e on e.set_slug = s.slug
  join public.cards c on c.id = e.card_id
  where (p_sport is null or s.sport = p_sport)
    and (p_year is null or s.release_year = p_year)
    and (
      (p_team is null and p_player is null)
      or exists (
        select 1 from public.card_subjects cs
        where cs.card_id = c.id
          and (p_team is null or cs.depicted_team = p_team)
          and (p_player is null or cs.player = p_player)
      )
    )
  order by s.release_year desc, s.slug, e.card_number, e.id;
$$;

-- Catalog reads are public. Only trusted server roles maintain catalog and prices.
do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'sports', 'teams', 'players', 'player_team_history', 'manufacturers',
    'card_sets', 'cards', 'card_subjects', 'checklist_entries', 'card_variants',
    'raw_conditions', 'grades', 'price_observations'
  ] loop
    execute format('alter table public.%I enable row level security', table_name);
    execute format('revoke all on public.%I from public, anon, authenticated', table_name);
    execute format('grant select on public.%I to anon, authenticated', table_name);
    execute format('grant select, insert, update, delete on public.%I to service_role', table_name);
    execute format('create policy catalog_read on public.%I for select to anon, authenticated using (true)', table_name);
  end loop;
  foreach table_name in array array['collection_items', 'collection_set_targets'] loop
    execute format('alter table public.%I enable row level security', table_name);
    execute format('revoke all on public.%I from public, anon, authenticated', table_name);
    execute format('grant select, insert, update, delete on public.%I to authenticated, service_role', table_name);
    execute format(
      'create policy owner_access on public.%I for all to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id)',
      table_name
    );
  end loop;
end;
$$;

grant usage on sequence public.collection_items_id_seq to authenticated;
grant usage on sequence public.player_team_history_id_seq, public.cards_id_seq,
  public.checklist_entries_id_seq, public.card_variants_id_seq, public.grades_id_seq,
  public.price_observations_id_seq, public.collection_items_id_seq to service_role;
revoke all on public.collection_set_progress from public, anon, authenticated;
grant select on public.collection_set_progress to authenticated, service_role;
revoke all on function public.search_cards(text, integer, text, text) from public;
grant execute on function public.search_cards(text, integer, text, text) to anon, authenticated, service_role;

commit;
