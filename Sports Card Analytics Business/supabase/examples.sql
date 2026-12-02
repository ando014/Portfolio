-- Run after the seed. Expected row counts are 0, 2, 1, and 0.
select * from public.search_cards('football', 2023, 'yankees', 'aaron-judge');
select * from public.search_cards('baseball', 2023, 'yankees', 'aaron-judge');
select * from public.search_cards('football', 2023, 'chiefs', 'patrick-mahomes');
select * from public.search_cards('baseball', 2023, 'yankees', 'shohei-ohtani');

-- Signed-in collection query. USD acquisition cost per copy is sortable.
select i.id, i.quantity, i.acquisition_amount_each, c.title, s.sport, s.release_year
from public.collection_items i
join public.card_variants v on v.id = i.variant_id
join public.checklist_entries e on e.id = v.checklist_entry_id
join public.cards c on c.id = e.card_id
join public.card_sets s on s.slug = e.set_slug
where i.acquisition_currency = 'USD' and s.sport = 'baseball' and s.release_year = 2023
order by i.acquisition_amount_each desc, i.id;

-- Signed-in users see only their own tracked sets.
select * from public.collection_set_progress order by set_slug;

-- Baseball pilot. Exact/prefix and fuzzy player lookup.
select * from public.find_players('Aaron Jud');
select * from public.find_players('Aaron Jduge');

-- Demo sales are intentionally unpublished. Expected result is zero rows.
select comp.*
from public.checklist_entries e
join public.card_variants v on v.checklist_entry_id = e.id
cross join lateral public.recent_card_sales(v.id, 'USD', null, 'nm') comp
where e.set_slug = '2023-topps-demo' and e.card_number = 'DEMO-1' and v.is_base;
