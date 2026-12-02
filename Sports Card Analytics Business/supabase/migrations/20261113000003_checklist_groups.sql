begin;

alter table public.checklist_entries
  add column checklist_group text not null default 'Base'
    check (btrim(checklist_group) <> '');
alter table public.card_variants
  add column designation text check (designation in ('SP', 'SSP'));

-- Display existing demo inserts outside the Base group.
update public.checklist_entries
set checklist_group = 'Demo Inserts'
where set_slug = '2023-topps-demo' and card_number = 'DEMO-DUO';

do $$
declare
  base_entry bigint;
  autograph_card bigint;
  autograph_entry bigint;
begin
  select id into strict base_entry
  from public.checklist_entries
  where set_slug = '2024-topps-chrome-baseball' and card_number = '122';

  insert into public.card_variants (checklist_entry_id, name, is_base)
  values (base_entry, 'Refractor', false)
  on conflict (checklist_entry_id, name) do nothing;

  insert into public.cards (sport, title)
  values ('baseball', 'Wyatt Langford')
  returning id into autograph_card;

  insert into public.card_subjects (sport, card_id, player, depicted_team)
  values ('baseball', autograph_card, 'wyatt-langford', 'rangers');

  insert into public.checklist_entries
    (sport, set_slug, card_id, card_number, required_for_completion, checklist_group)
  values
    ('baseball', '2024-topps-chrome-baseball', autograph_card, 'RA-WL', false, 'Rookie Autographs')
  returning id into autograph_entry;

  -- is_base marks the standard version of this checklist entry.
  insert into public.card_variants (checklist_entry_id, name, is_base)
  values (autograph_entry, 'Standard Autograph', true);
end;
$$;

create function public.search_grouped_cards(
  p_sport text default null,
  p_player text default null
)
returns table (
  checklist_entry_id bigint, sport text, release_year integer,
  set_slug text, set_name text, card_number text, card_title text,
  checklist_group text
)
language sql stable security invoker
set search_path = ''
as $$
  select c.*, e.checklist_group
  from public.search_cards(p_sport, null, null, p_player) c
  join public.checklist_entries e on e.id = c.checklist_entry_id
  order by c.release_year desc, c.set_slug, e.card_number_sort asc nulls last, c.card_number, e.id;
$$;

revoke all on function public.search_grouped_cards(text, text) from public;
grant execute on function public.search_grouped_cards(text, text) to anon, authenticated, service_role;

commit;

select e.card_number, e.checklist_group, v.name as variant, e.required_for_completion
from public.checklist_entries e
join public.card_variants v on v.checklist_entry_id = e.id
where e.set_slug = '2024-topps-chrome-baseball' and e.card_number in ('122', 'RA-WL')
order by e.card_number, v.is_base desc, v.name;
