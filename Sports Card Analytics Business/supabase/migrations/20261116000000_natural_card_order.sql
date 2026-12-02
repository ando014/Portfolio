begin;

alter table public.checklist_entries
  add column card_number_prefix text generated always as (
    regexp_replace(upper(card_number), '[0-9]{1,40}$', '')
  ) stored,
  add column card_number_suffix numeric generated always as (
    substring(card_number from '([0-9]{1,40})$')::numeric
  ) stored;

create index checklist_entries_natural_order on public.checklist_entries
  (set_slug, card_number_prefix, card_number_suffix, card_number, id);

create or replace function public.search_grouped_cards(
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
  order by c.release_year desc, c.set_slug, e.card_number_prefix,
           e.card_number_suffix nulls last, c.card_number, e.id;
$$;

commit;
