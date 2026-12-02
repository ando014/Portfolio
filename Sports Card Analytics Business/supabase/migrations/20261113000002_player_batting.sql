begin;
create table public.mlb_season_batting (
  player text not null references public.players(slug),
  season integer not null check (season between 1876 and 2200),
  games integer not null check (games >= 0),
  home_runs integer not null check (home_runs >= 0),
  runs_batted_in integer not null check (runs_batted_in >= 0),
  batting_average numeric(4,3) not null check (batting_average between 0 and 1),
  ops numeric(5,3) not null check (ops between 0 and 5),
  source_url text not null check (source_url ~ '^https://[^[:space:]]+$'),
  primary key (player, season)
);
alter table public.mlb_season_batting enable row level security;
revoke all on public.mlb_season_batting from public, anon, authenticated;
grant select on public.mlb_season_batting to anon, authenticated;
grant select, insert, update, delete on public.mlb_season_batting to service_role;
create policy public_batting_read on public.mlb_season_batting
  for select to anon, authenticated using (true);

insert into public.mlb_season_batting
  (player, season, games, home_runs, runs_batted_in, batting_average, ops, source_url)
values ('wyatt-langford', 2024, 134, 16, 74, .253, .740,
        'https://baseballsavant.mlb.com/savant-player/wyatt-langford-694671');

commit;

select * from public.mlb_season_batting where player = 'wyatt-langford';
