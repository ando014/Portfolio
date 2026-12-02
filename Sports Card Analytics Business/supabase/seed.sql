-- Demo fixtures only. Prices are synthetic.
begin;
insert into public.sports values ('baseball', 'Baseball'), ('football', 'Football');
insert into public.teams values
  ('yankees', 'baseball', 'MLB', 'New York Yankees'),
  ('angels', 'baseball', 'MLB', 'Los Angeles Angels'),
  ('chiefs', 'football', 'NFL', 'Kansas City Chiefs'),
  ('eagles', 'football', 'NFL', 'Philadelphia Eagles');
insert into public.players values
  ('aaron-judge', 'baseball', 'Aaron Judge'),
  ('shohei-ohtani', 'baseball', 'Shohei Ohtani'),
  ('patrick-mahomes', 'football', 'Patrick Mahomes'),
  ('jalen-hurts', 'football', 'Jalen Hurts');
insert into public.player_team_history (sport, player, team, started_on, ended_on) values
  ('baseball', 'aaron-judge', 'yankees', '2016-08-13', null),
  ('baseball', 'shohei-ohtani', 'angels', '2018-03-29', '2023-10-01'),
  ('football', 'patrick-mahomes', 'chiefs', '2017-09-07', null),
  ('football', 'jalen-hurts', 'eagles', '2020-09-13', null);
insert into public.manufacturers values ('topps', 'Topps'), ('panini', 'Panini');
insert into public.card_sets (slug, sport, manufacturer, release_year, name) values
  ('2023-topps-demo', 'baseball', 'topps', 2023, 'Topps Baseball Demo'),
  ('2023-prizm-demo', 'football', 'panini', 2023, 'Panini Prizm Football Demo');
insert into public.cards (sport, title) values
  ('baseball', 'Aaron Judge'),
  ('baseball', 'Shohei Ohtani'),
  ('baseball', 'Aaron Judge / Shohei Ohtani'),
  ('football', 'Patrick Mahomes'),
  ('football', 'Jalen Hurts');
insert into public.card_subjects (sport, card_id, player, depicted_team)
select c.sport, c.id, d.player, d.team
from public.cards c
join (values
  ('Aaron Judge', 'aaron-judge', 'yankees'),
  ('Shohei Ohtani', 'shohei-ohtani', 'angels'),
  ('Aaron Judge / Shohei Ohtani', 'aaron-judge', 'yankees'),
  ('Aaron Judge / Shohei Ohtani', 'shohei-ohtani', 'angels'),
  ('Patrick Mahomes', 'patrick-mahomes', 'chiefs'),
  ('Jalen Hurts', 'jalen-hurts', 'eagles')
) d(title, player, team) on d.title = c.title;
insert into public.checklist_entries (sport, set_slug, card_id, card_number, required_for_completion)
select c.sport, d.set_slug, c.id, d.card_number, d.required
from public.cards c
join (values
  ('Aaron Judge', '2023-topps-demo', 'DEMO-1', true),
  ('Shohei Ohtani', '2023-topps-demo', 'DEMO-2', true),
  ('Aaron Judge / Shohei Ohtani', '2023-topps-demo', 'DEMO-DUO', false),
  ('Patrick Mahomes', '2023-prizm-demo', 'DEMO-1', true),
  ('Jalen Hurts', '2023-prizm-demo', 'DEMO-2', true)
) d(title, set_slug, card_number, required) on d.title = c.title;
insert into public.card_variants (checklist_entry_id, name, is_base)
select id, 'Base', true from public.checklist_entries
where set_slug in ('2023-topps-demo', '2023-prizm-demo');
insert into public.card_variants (checklist_entry_id, name, print_run)
select id, 'Gold', 50 from public.checklist_entries
where set_slug = '2023-topps-demo' and card_number = 'DEMO-1';

insert into public.raw_conditions values ('nm', 'Near Mint'), ('ex', 'Excellent');
insert into public.grades (grader, grade_label) values ('PSA', '10'), ('SGC', '9.5');
insert into public.price_observations
  (variant_id, grade_id, raw_condition, kind, source, source_reference, observed_at, amount, currency)
select v.id, g.id, d.raw_condition, d.kind, 'Synthetic fixture', d.reference,
       d.observed_at::timestamptz, d.amount, 'USD'
from (values
  ('Base', null, 'nm', 'sale', 'demo-sale-1', '2023-09-01T12:00:00Z', 4.50),
  ('Base', null, 'nm', 'sale', 'demo-sale-2', '2023-10-01T12:00:00Z', 5.25),
  ('Gold', '10', null, 'asking_price', 'demo-ask-1', '2023-10-15T12:00:00Z', 175.00)
) d(variant, grade, raw_condition, kind, reference, observed_at, amount)
join public.checklist_entries e on e.set_slug = '2023-topps-demo' and e.card_number = 'DEMO-1'
join public.card_variants v on v.checklist_entry_id = e.id and v.name = d.variant
left join public.grades g on g.grader = 'PSA' and g.grade_label = d.grade;
commit;
