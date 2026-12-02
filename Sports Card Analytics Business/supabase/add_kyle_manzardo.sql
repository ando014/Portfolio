-- 2026 Topps Chrome Baseball, card 117. Only this checklist entry is imported.
begin;

insert into public.sports (slug, name) values ('baseball', 'Baseball')
on conflict (slug) do nothing;
insert into public.teams (slug, sport, league, name)
values ('cleveland-guardians', 'baseball', 'MLB', 'Cleveland Guardians')
on conflict (slug) do nothing;
insert into public.players (slug, sport, name)
values ('kyle-manzardo', 'baseball', 'Kyle Manzardo')
on conflict (slug) do nothing;
insert into public.manufacturers (slug, name) values ('topps', 'Topps')
on conflict (slug) do nothing;
insert into public.card_sets (slug, sport, manufacturer, release_year, name)
values ('2026-topps-chrome-baseball', 'baseball', 'topps', 2026, 'Topps Chrome Baseball')
on conflict (slug) do nothing;
do $$
declare
  entry_id bigint;
  catalog_card_id bigint;
begin
  perform pg_advisory_xact_lock(hashtext('card-scout:2026-topps-chrome-baseball:117'));
  select e.id, e.card_id into entry_id, catalog_card_id
  from public.checklist_entries e
  where e.set_slug = '2026-topps-chrome-baseball' and e.card_number = '117';

  if entry_id is null then
    insert into public.cards (sport, title)
    values ('baseball', 'Kyle Manzardo') returning id into catalog_card_id;

    insert into public.card_subjects (sport, card_id, player, depicted_team)
    values ('baseball', catalog_card_id, 'kyle-manzardo', 'cleveland-guardians');

    insert into public.checklist_entries (sport, set_slug, card_id, card_number)
    values ('baseball', '2026-topps-chrome-baseball', catalog_card_id, '117')
    returning id into entry_id;
  elsif not exists (
    select 1 from public.card_subjects
    where card_id = catalog_card_id and player = 'kyle-manzardo' and depicted_team = 'cleveland-guardians'
  ) then
    raise exception 'Existing Topps Chrome #117 has a different player or team';
  end if;

  if not exists (
    select 1 from public.card_variants where checklist_entry_id = entry_id and is_base
  ) then
    insert into public.card_variants (checklist_entry_id, name, is_base)
    values (entry_id, 'Base', true);
  end if;
  insert into public.card_variants (checklist_entry_id, name, is_base, print_run)
  values (entry_id, 'Aqua Refractor', false, 199)
  on conflict (checklist_entry_id, name) do nothing;

  if not exists (
    select 1 from public.card_variants
    where checklist_entry_id = entry_id and name = 'Aqua Refractor'
      and not is_base and print_run = 199
  ) then
    raise exception 'Existing Aqua Refractor has conflicting variant details';
  end if;
end;
$$;

commit;

select s.card_title, s.release_year, s.set_name, s.card_number, v.name as variant, v.print_run
from public.search_cards('baseball', 2026, 'cleveland-guardians', 'kyle-manzardo') s
join public.card_variants v on v.checklist_entry_id = s.checklist_entry_id
where s.set_slug = '2026-topps-chrome-baseball' and s.card_number = '117'
order by v.is_base desc, v.name;


