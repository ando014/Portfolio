-- Apply after the Chrome Base and expansion imports.
-- 2025 USC312 and USC337 are the printed numbers in the Topps checklist.
-- https://www.sportscollectorsdaily.com/wp-content/uploads/2025/11/2025_Topps_Chrome_Update_Series_Baseball_Checklist.pdf
-- Suffixed card numbers are catalog IDs for products with reused printed numbers.
do $$
declare
  item record;
  entry_key bigint;
  card_key bigint;
begin
  perform pg_advisory_xact_lock(hashtext('chrome-catalog-followup'));
  create temporary table chrome_followup (
    product text, number text, group_name text, player_slug text, player_name text,
    variant_name text, print_run integer, signed boolean,
    primary key (product, number)
  ) on commit drop;
  insert into pg_temp.chrome_followup values
  ('2025-topps-chrome-baseball', '1-BUYBACK-AUTO', '2024 Topps Chrome MVP Buybacks Autographs', 'aaron-judge', 'Aaron Judge', 'Standard Autograph', 24, true),
  ('2025-topps-chrome-baseball', '50-BUYBACK-AUTO', '2024 Topps Chrome MVP Buybacks Autographs', 'shohei-ohtani', 'Shohei Ohtani', 'Standard Autograph', 24, true),
  ('2025-topps-chrome-baseball', 'GOLDA-AJ', 'Gold Logoman Autograph Relics Redemption', 'aaron-judge', 'Aaron Judge', 'Standard Autograph', 1, true),
  ('2025-topps-chrome-baseball', 'GOLDA-CS', 'Gold Logoman Autograph Relics Redemption', 'chris-sale', 'Chris Sale', 'Standard Autograph', 1, true),
  ('2025-topps-chrome-baseball', 'GOLDA-PS', 'Gold Logoman Autograph Relics Redemption', 'paul-skenes', 'Paul Skenes', 'Standard Autograph', 1, true),
  ('2025-topps-chrome-baseball', 'GOLDA-SO', 'Gold Logoman Autograph Relics Redemption', 'shohei-ohtani', 'Shohei Ohtani', 'Standard Autograph', 1, true),
  ('2025-topps-chrome-baseball', 'GOLDA-TS', 'Gold Logoman Autograph Relics Redemption', 'tarik-skubal', 'Tarik Skubal', 'Standard Autograph', 1, true),
  ('2025-topps-chrome-baseball', 'GOLD-AJ', 'Gold Logoman Relics Redemption', 'aaron-judge', 'Aaron Judge', 'Standard', 4, false),
  ('2025-topps-chrome-baseball', 'GOLD-CS', 'Gold Logoman Relics Redemption', 'chris-sale', 'Chris Sale', 'Standard', 4, false),
  ('2025-topps-chrome-baseball', 'GOLD-PS', 'Gold Logoman Relics Redemption', 'paul-skenes', 'Paul Skenes', 'Standard', 4, false),
  ('2025-topps-chrome-baseball', 'GOLD-SO', 'Gold Logoman Relics Redemption', 'shohei-ohtani', 'Shohei Ohtani', 'Standard', 4, false),
  ('2025-topps-chrome-baseball', 'GOLD-TS', 'Gold Logoman Relics Redemption', 'tarik-skubal', 'Tarik Skubal', 'Standard', 4, false),
  ('2025-topps-chrome-baseball', '1-BUYBACK', '2024 Topps Chrome MVP Buybacks', 'aaron-judge', 'Aaron Judge', 'Refractor', 199, false),
  ('2025-topps-chrome-baseball', '50-BUYBACK', '2024 Topps Chrome MVP Buybacks', 'shohei-ohtani', 'Shohei Ohtani', 'Refractor', 199, false),
  ('2025-topps-chrome-update-baseball', 'RA-BA-LAVA', 'Rookie Lava Lamp Autographs', 'braxton-ashcraft', 'Braxton Ashcraft', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'RA-CH-LAVA', 'Rookie Lava Lamp Autographs', 'cade-horton', 'Cade Horton', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'RA-DH-LAVA', 'Rookie Lava Lamp Autographs', 'dj-herz', 'DJ Herz', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'RA-DO-LAVA', 'Rookie Lava Lamp Autographs', 'chase-dollander', 'Chase Dollander', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'RA-DR-LAVA', 'Rookie Lava Lamp Autographs', 'dalton-rushing', 'Dalton Rushing', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'RA-GC-LAVA', 'Rookie Lava Lamp Autographs', 'griffin-conine', 'Griffin Conine', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'RA-JWE-LAVA', 'Rookie Lava Lamp Autographs', 'jamie-westbrook', 'Jamie Westbrook', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'RA-KM-LAVA', 'Rookie Lava Lamp Autographs', 'keider-montero', 'Keider Montero', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'RA-MB-LAVA', 'Rookie Lava Lamp Autographs', 'moises-ballesteros', 'Moisés Ballesteros', 'Standard Autograph', null, true),
  ('2026-topps-chrome-baseball', '1-BUYBACK-AUTO', '2025 Chrome MVP Buybacks Autographs', 'shohei-ohtani', 'Shohei Ohtani', 'Standard Autograph', null, true),
  ('2026-topps-chrome-baseball', '99-BUYBACK-AUTO', '2025 Chrome MVP Buybacks Autographs', 'aaron-judge', 'Aaron Judge', 'Standard Autograph', null, true),
  ('2026-topps-chrome-baseball', '1-BUYBACK', '2025 Chrome MVP Buybacks', 'shohei-ohtani', 'Shohei Ohtani', 'Standard', null, false),
  ('2026-topps-chrome-baseball', '99-BUYBACK', '2025 Chrome MVP Buybacks', 'aaron-judge', 'Aaron Judge', 'Standard', null, false),
  ('2026-topps-chrome-baseball', 'CC-1-2026', 'Class of 2026 Cooperstown Calls', 'andruw-jones', 'Andruw Jones', 'Standard', null, false),
  ('2026-topps-chrome-baseball', 'CC-2-2026', 'Class of 2026 Cooperstown Calls', 'carlos-beltran', 'Carlos Beltrán', 'Standard', null, false),
  ('2026-topps-chrome-baseball', 'CC-3-2026', 'Class of 2026 Cooperstown Calls', 'jeff-kent', 'Jeff Kent', 'Standard', null, false),
  ('2026-topps-chrome-update-baseball', 'RA-BBE-LAVA', 'Rookie Lava Lamp Autographs', 'brendan-beck', 'Brendan Beck', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-BM-LAVA', 'Rookie Lava Lamp Autographs', 'brice-matthews', 'Brice Matthews', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-CBE-LAVA', 'Rookie Lava Lamp Autographs', 'carson-benge', 'Carson Benge', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-CP-LAVA', 'Rookie Lava Lamp Autographs', 'connor-prielipp', 'Connor Prielipp', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-CRW-LAVA', 'Rookie Lava Lamp Autographs', 'justin-crawford', 'Justin Crawford', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-DF-LAVA', 'Rookie Lava Lamp Autographs', 'dax-fulton', 'Dax Fulton', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-DGI-LAVA', 'Rookie Lava Lamp Autographs', 'drew-gilbert', 'Drew Gilbert', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-GE-LAVA', 'Rookie Lava Lamp Autographs', 'george-valera', 'George Valera', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-GK-LAVA', 'Rookie Lava Lamp Autographs', 'george-klassen', 'George Klassen', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-HL-LAVA', 'Rookie Lava Lamp Autographs', 'hao-yu-lee', 'Hao-Yu Lee', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-JQ-LAVA', 'Rookie Lava Lamp Autographs', 'jeferson-quero', 'Jeferson Quero', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-JR-LAVA', 'Rookie Lava Lamp Autographs', 'jesus-rodriguez', 'Jesus Rodriguez', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-KR-LAVA', 'Rookie Lava Lamp Autographs', 'kendry-rojas', 'Kendry Rojas', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-MCK-LAVA', 'Rookie Lava Lamp Autographs', 'joe-mack', 'Joe Mack', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-TB-LAVA', 'Rookie Lava Lamp Autographs', 'travis-bazzana', 'Travis Bazzana', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-TG-LAVA', 'Rookie Lava Lamp Autographs', 'trey-gibson', 'Trey Gibson', 'Standard Autograph', null, true),
  ('2026-topps-chrome-update-baseball', 'RA-YP-LAVA', 'Rookie Lava Lamp Autographs', 'yohendrick-pinango', 'Yohendrick Piñango', 'Standard Autograph', null, true),
  ('2025-topps-chrome-update-baseball', 'USC312', 'Base Image Variations', 'hyeseong-kim', 'Hyeseong Kim', 'Image Variation Refractor', null, false),
  ('2025-topps-chrome-update-baseball', 'USC337', 'Base Image Variations', 'chase-meidroth', 'Chase Meidroth', 'Image Variation Refractor', null, false),
  ('2024-topps-chrome-baseball', '17-BUYBACK', '2023 Chrome MVP Buyback Refractors', 'shohei-ohtani', 'Shohei Ohtani', 'Refractor', 199, false),
  ('2024-topps-chrome-baseball', '39-BUYBACK', '2023 Chrome MVP Buyback Refractors', 'ronald-acuna-jr', 'Ronald Acuña Jr.', 'Refractor', 199, false),
  ('2024-topps-chrome-baseball', '39-BUYBACK-AUTO', '2023 Chrome MVP Buyback Autographs', 'ronald-acuna-jr', 'Ronald Acuña Jr.', 'Standard Autograph', 23, true);

  if exists (
    select 1 from pg_temp.chrome_followup f
    where not exists (select 1 from public.card_sets s where s.slug = f.product)
  ) then
    raise exception 'Import the Base checklists before running this supplement';
  end if;

  insert into public.players (slug, sport, name)
  select distinct on (player_slug) player_slug, 'baseball', player_name
  from pg_temp.chrome_followup order by player_slug, player_name
  on conflict (slug) do nothing;

  for item in select * from pg_temp.chrome_followup loop
    select id, card_id into entry_key, card_key from public.checklist_entries
    where set_slug = item.product and card_number = item.number;
    if entry_key is null then
      insert into public.cards (sport, title)
      values ('baseball', item.player_name) returning id into card_key;
      insert into public.card_subjects (sport, card_id, player)
      values ('baseball', card_key, item.player_slug);
      insert into public.checklist_entries
        (sport, set_slug, card_id, card_number, required_for_completion, checklist_group)
      values ('baseball', item.product, card_key, item.number, false, item.group_name)
      returning id into entry_key;
    elsif not exists (
      select 1 from public.checklist_entries e join public.card_subjects s on s.card_id = e.card_id
      where e.id = entry_key and s.player = item.player_slug
        and e.checklist_group = item.group_name and not e.required_for_completion
    ) then
      raise exception 'Existing % card % conflicts with this import', item.product, item.number;
    end if;
    insert into public.card_variants (checklist_entry_id, name, is_base, print_run, is_autographed)
    values (entry_key, item.variant_name, true, item.print_run, item.signed)
    on conflict (checklist_entry_id, name) do nothing;
  end loop;

  insert into public.card_variants (checklist_entry_id, name, print_run)
  select e.id, r.variant, r.print_run from (values
  ('2025-topps-chrome-update-baseball', 'USC312', 'Image Variation Green Refractor', 99),
  ('2025-topps-chrome-update-baseball', 'USC312', 'Image Variation Gold Refractor', 50),
  ('2025-topps-chrome-update-baseball', 'USC312', 'Image Variation Orange Refractor', 25),
  ('2025-topps-chrome-update-baseball', 'USC312', 'Image Variation Black Refractor', 10),
  ('2025-topps-chrome-update-baseball', 'USC312', 'Image Variation Red Refractor', 5),
  ('2025-topps-chrome-update-baseball', 'USC312', 'Image Variation Superfractor', 1),
  ('2025-topps-chrome-update-baseball', 'USC337', 'Image Variation Green Refractor', 99),
  ('2025-topps-chrome-update-baseball', 'USC337', 'Image Variation Gold Refractor', 50),
  ('2025-topps-chrome-update-baseball', 'USC337', 'Image Variation Orange Refractor', 25),
  ('2025-topps-chrome-update-baseball', 'USC337', 'Image Variation Black Refractor', 10),
  ('2025-topps-chrome-update-baseball', 'USC337', 'Image Variation Red Refractor', 5),
  ('2025-topps-chrome-update-baseball', 'USC337', 'Image Variation Superfractor', 1),
  ('2024-topps-chrome-baseball', '17-BUYBACK', 'Prism Refractor', 150),
  ('2024-topps-chrome-baseball', '17-BUYBACK', 'X-Fractor', 99),
  ('2024-topps-chrome-baseball', '17-BUYBACK', 'Negative Refractor', 50),
  ('2024-topps-chrome-baseball', '39-BUYBACK', 'Prism Refractor', 150),
  ('2024-topps-chrome-baseball', '39-BUYBACK', 'X-Fractor', 99),
  ('2024-topps-chrome-baseball', '39-BUYBACK', 'Negative Refractor', 50),
  ('2025-topps-chrome-baseball', '1-BUYBACK', 'Prism Refractor', 150),
  ('2025-topps-chrome-baseball', '1-BUYBACK', 'X-Fractor', 99),
  ('2025-topps-chrome-baseball', '1-BUYBACK', 'Negative Refractor', 50),
  ('2025-topps-chrome-baseball', '50-BUYBACK', 'Prism Refractor', 150),
  ('2025-topps-chrome-baseball', '50-BUYBACK', 'X-Fractor', 99),
  ('2025-topps-chrome-baseball', '50-BUYBACK', 'Negative Refractor', 50)
  ) r(product, number, variant, print_run)
  join public.checklist_entries e on e.set_slug = r.product and e.card_number = r.number
  on conflict (checklist_entry_id, name) do nothing;

  -- https://baseballcardpedia.com/index.php/2026_Topps_Chrome_Update
  insert into public.card_variants (checklist_entry_id, name, print_run)
  select e.id, r.variant, r.print_run
  from public.checklist_entries e
  join (values
    ('Major League Minis', 'Black Refractor', 10),
    ('Major League Minis', 'Red Refractor', 5),
    ('Topps Chrome Expose', 'Black Refractor', 10),
    ('Topps Chrome Expose', 'Red Refractor', 5),
    ('Radiating Rookies', 'Superfractor', 1),
    ('Alter Ego Super Heroes', 'Superfractor', 1),
    ('Glass Canvas', 'Superfractor', 1)
  ) r(group_name, variant, print_run) on r.group_name = e.checklist_group
  where e.set_slug = '2026-topps-chrome-update-baseball'
  on conflict (checklist_entry_id, name) do nothing;

  raise notice 'Checked % optional checklist entries', (select count(*) from pg_temp.chrome_followup);
end;
$$;

select set_slug, card_number, checklist_group
from public.checklist_entries
where set_slug = '2025-topps-chrome-update-baseball'
  and card_number in ('USC312', 'USC337')
order by card_number;
