-- 2024 Topps Chrome Baseball official base checklist, card 122.
begin;

insert into public.sports (slug, name) values ('baseball', 'Baseball')
on conflict (slug) do nothing;
insert into public.teams (slug, sport, league, name)
values ('rangers', 'baseball', 'MLB', 'Texas Rangers')
on conflict (slug) do nothing;
insert into public.players (slug, sport, name)
values ('wyatt-langford', 'baseball', 'Wyatt Langford')
on conflict (slug) do nothing;
insert into public.manufacturers (slug, name) values ('topps', 'Topps')
on conflict (slug) do nothing;
insert into public.card_sets (slug, sport, manufacturer, release_year, name)
values ('2024-topps-chrome-baseball', 'baseball', 'topps', 2024, 'Topps Chrome Baseball')
on conflict (slug) do nothing;
insert into public.grades (grader, grade_label) values ('PSA', '10')
on conflict (grader, grade_label) do nothing;

do $$
declare
  entry_id bigint;
  catalog_card_id bigint;
begin
  perform pg_advisory_xact_lock(hashtext('card-scout:2024-topps-chrome-baseball:122'));
  select e.id, e.card_id into entry_id, catalog_card_id
  from public.checklist_entries e
  where e.set_slug = '2024-topps-chrome-baseball' and e.card_number = '122';

  if entry_id is null then
    insert into public.cards (sport, title)
    values ('baseball', 'Wyatt Langford') returning id into catalog_card_id;

    insert into public.card_subjects (sport, card_id, player, depicted_team)
    values ('baseball', catalog_card_id, 'wyatt-langford', 'rangers');

    insert into public.checklist_entries (sport, set_slug, card_id, card_number)
    values ('baseball', '2024-topps-chrome-baseball', catalog_card_id, '122')
    returning id into entry_id;
  elsif not exists (
    select 1 from public.card_subjects
    where card_id = catalog_card_id and player = 'wyatt-langford' and depicted_team = 'rangers'
  ) then
    raise exception 'Existing Topps Chrome #122 has a different player or team';
  end if;

  if not exists (
    select 1 from public.card_variants where checklist_entry_id = entry_id and is_base
  ) then
    insert into public.card_variants (checklist_entry_id, name, is_base)
    values (entry_id, 'Base', true);
  end if;
end;
$$;

commit;

select s.card_title, s.release_year, s.set_name, s.card_number, v.name as variant
from public.search_cards('baseball', 2024, 'rangers', 'wyatt-langford') s
join public.card_variants v on v.checklist_entry_id = s.checklist_entry_id
where s.set_slug = '2024-topps-chrome-baseball' and s.card_number = '122' and v.is_base;
