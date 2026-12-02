-- Football inserts batch 11 of 16. Run the whole file at once.
-- Run the entire statement after the Card Scout football base import.
-- Sources: https://www.checklistinsider.com/2025-topps-chrome-football
-- https://www.hobbymonitor.com/release/2026-topps-chrome-football-checklist
-- NNO identifiers are internal catalog keys for unnumbered redemptions.
-- HG-3 is omitted because its subject is listed as TBA.
do $inserts$
declare
  item record;
  subject record;
  import_year integer;
  product text;
  entry_key bigint;
  card_key bigint;
  team_key text;
  player_key text;
  expected_cards integer;
  actual_variants integer;
  expected_variants integer;
begin
  perform pg_advisory_xact_lock(hashtext('card-scout-topps-chrome-football'));
  foreach import_year in array array[2025, 2026] loop
    product := import_year || '-topps-chrome-football';
    if (select count(*) from public.checklist_entries e
        where e.set_slug = product and e.sport = 'football'
          and e.checklist_group = 'Base' and e.required_for_completion) <> 400 then
      raise exception 'Run the base checklist import for % first', product;
    end if;
  end loop;

  create temp table pg_temp.chrome_insert_subjects (
    edition integer, group_name text, card_number text, player_slug text,
    player_name text, team_name text, is_buyback boolean
  ) on commit drop;
  insert into pg_temp.chrome_insert_subjects values
    (2026, 'Class of 26 Autographs', 'CO26-AV', 'adam-vinatieri', 'Adam Vinatieri', 'New England Patriots', false)
    (2026, 'Class of 26 Autographs', 'CO26-DB', 'drew-brees', 'Drew Brees', 'New Orleans Saints', false)
    (2026, 'Class of 26 Autographs', 'CO26-LF', 'larry-fitzgerald', 'Larry Fitzgerald', 'Arizona Cardinals', false)
    (2026, 'Class of 26 Autographs', 'CO26-LK', 'luke-kuechly', 'Luke Kuechly', 'Carolina Panthers', false)
    (2026, 'Class of 26 Autographs', 'CO26-RC', 'roger-craig', 'Roger Craig', 'San Francisco 49ers', false)
    (2026, 'Day 1', 'DAY1-1', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Day 1', 'DAY1-2', 'kc-concepcion', 'KC Concepcion', 'Cleveland Browns', false)
    (2026, 'Day 1', 'DAY1-3', 'caleb-downs', 'Caleb Downs', 'Dallas Cowboys', false)
    (2026, 'Day 1', 'DAY1-4', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Day 1', 'DAY1-5', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Day 1', 'DAY1-6', 'arvell-reese', 'Arvell Reese', 'New York Giants', false)
    (2026, 'Day 1', 'DAY1-7', 'david-bailey', 'David Bailey', 'New York Jets', false)
    (2026, 'Day 1', 'DAY1-8', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Day 1', 'DAY1-9', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Day 1', 'DAY1-10', 'sonny-styles', 'Sonny Styles', 'Washington Commanders', false)
    (2026, 'Destiny', 'D-1', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Destiny', 'D-2', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Destiny', 'D-3', 'zachariah-branch', 'Zachariah Branch', 'Atlanta Falcons', false)
    (2026, 'Destiny', 'D-4', 'jakobi-lane', 'Ja''Kobi Lane', 'Baltimore Ravens', false)
    (2026, 'Destiny', 'D-5', 'elijah-sarratt', 'Elijah Sarratt', 'Baltimore Ravens', false)
    (2026, 'Destiny', 'D-6', 'skyler-bell', 'Skyler Bell', 'Buffalo Bills', false)
    (2026, 'Destiny', 'D-7', 'chris-brazzell-ii', 'Chris Brazzell II', 'Carolina Panthers', false)
    (2026, 'Destiny', 'D-8', 'zavion-thomas', 'Zavion Thomas', 'Chicago Bears', false)
    (2026, 'Destiny', 'D-9', 'taylen-green', 'Taylen Green', 'Cleveland Browns', false)
    (2026, 'Destiny', 'D-10', 'denzel-boston', 'Denzel Boston', 'Cleveland Browns', false)
    (2026, 'Destiny', 'D-11', 'kc-concepcion', 'KC Concepcion', 'Cleveland Browns', false)
    (2026, 'Destiny', 'D-12', 'caleb-downs', 'Caleb Downs', 'Dallas Cowboys', false)
    (2026, 'Destiny', 'D-13', 'jonah-coleman', 'Jonah Coleman', 'Denver Broncos', false)
    (2026, 'Destiny', 'D-14', 'garrett-nussmeier', 'Garrett Nussmeier', 'Kansas City Chiefs', false)
    (2026, 'Destiny', 'D-15', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Destiny', 'D-16', 'mike-washington-jr', 'Mike Washington Jr.', 'Las Vegas Raiders', false)
    (2026, 'Destiny', 'D-17', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Destiny', 'D-18', 'caleb-douglas', 'Caleb Douglas', 'Miami Dolphins', false)
    (2026, 'Destiny', 'D-19', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Destiny', 'D-20', 'arvell-reese', 'Arvell Reese', 'New York Giants', false)
    (2026, 'Destiny', 'D-21', 'cade-klubnik', 'Cade Klubnik', 'New York Jets', false)
    (2026, 'Destiny', 'D-22', 'omar-cooper-jr', 'Omar Cooper Jr.', 'New York Jets', false)
    (2026, 'Destiny', 'D-23', 'kenyon-sadiq', 'Kenyon Sadiq', 'New York Jets', false)
    (2026, 'Destiny', 'D-24', 'david-bailey', 'David Bailey', 'New York Jets', false)
    (2026, 'Destiny', 'D-25', 'cole-payton', 'Cole Payton', 'Philadelphia Eagles', false)
    (2026, 'Destiny', 'D-26', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Destiny', 'D-27', 'eli-stowers', 'Eli Stowers', 'Philadelphia Eagles', false)
    (2026, 'Destiny', 'D-28', 'drew-allar', 'Drew Allar', 'Pittsburgh Steelers', false)
    (2026, 'Destiny', 'D-29', 'germie-bernard', 'Germie Bernard', 'Pittsburgh Steelers', false)
    (2026, 'Destiny', 'D-30', 'dezhaun-stribling', 'De''Zhaun Stribling', 'San Francisco 49ers', false)
    (2026, 'Destiny', 'D-31', 'jadarian-price', 'Jadarian Price', 'Seattle Seahawks', false)
    (2026, 'Destiny', 'D-32', 'nick-singleton', 'Nick Singleton', 'Tennessee Titans', false)
    (2026, 'Destiny', 'D-33', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Destiny', 'D-34', 'antonio-williams', 'Antonio Williams', 'Washington Commanders', false)
    (2026, 'Destiny', 'D-35', 'sonny-styles', 'Sonny Styles', 'Washington Commanders', false)
    (2026, 'Dual Autographs', 'DA-BC', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, 'Dual Autographs', 'DA-BC', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Dual Autographs', 'DA-BL', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Dual Autographs', 'DA-BL', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Dual Autographs', 'DA-CB', 'denzel-boston', 'Denzel Boston', 'Cleveland Browns', false)
    (2026, 'Dual Autographs', 'DA-CB', 'kc-concepcion', 'KC Concepcion', 'Cleveland Browns', false)
    (2026, 'Dual Autographs', 'DA-DSN', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Dual Autographs', 'DA-DSN', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2026, 'Dual Autographs', 'DA-GS', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2026, 'Dual Autographs', 'DA-GS', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2026, 'Dual Autographs', 'DA-HB', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2026, 'Dual Autographs', 'DA-HB', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2026, 'Dual Autographs', 'DA-MB', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Dual Autographs', 'DA-MB', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2026, 'Dual Autographs', 'DA-MS', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Dual Autographs', 'DA-MS', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Dual Autographs', 'DA-NE', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Dual Autographs', 'DA-NE', 'john-elway', 'John Elway', 'Denver Broncos', false)
    (2026, 'Dual Autographs', 'DA-PR', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Dual Autographs', 'DA-PR', 'tony-romo', 'Tony Romo', 'Dallas Cowboys', false)
    (2026, 'Dual Autographs', 'DA-PY', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Dual Autographs', 'DA-PY', 'steve-young', 'Steve Young', 'San Francisco 49ers', false)
    (2026, 'Dual Autographs', 'DA-RD', 'arvell-reese', 'Arvell Reese', 'New York Giants', false)
    (2026, 'Dual Autographs', 'DA-RD', 'caleb-downs', 'Caleb Downs', 'Dallas Cowboys', false)
    (2026, 'Dual Autographs', 'DA-SB', 'drew-brees', 'Drew Brees', 'New Orleans Saints', false)
    (2026, 'Dual Autographs', 'DA-SB', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Dual Autographs', 'DA-TT', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Dual Autographs', 'DA-TT', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Dual Autographs', 'DA-WH', 'breece-hall', 'Breece Hall', 'New York Jets', false)
    (2026, 'Dual Autographs', 'DA-WH', 'garrett-wilson', 'Garrett Wilson', 'New York Jets', false)
    (2026, 'Dual Autographs', 'DA-YM', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Dual Autographs', 'DA-YM', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Fanatical', 'FAN-1', 'marvin-harrison-jr', 'Marvin Harrison Jr.', 'Arizona Cardinals', false)
    (2026, 'Fanatical', 'FAN-2', 'kyle-pitts', 'Kyle Pitts Sr.', 'Atlanta Falcons', false)
    (2026, 'Fanatical', 'FAN-3', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Fanatical', 'FAN-4', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Fanatical', 'FAN-5', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Fanatical', 'FAN-6', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Fanatical', 'FAN-7', 'shedeur-sanders', 'Shedeur Sanders', 'Cleveland Browns', false)
    (2026, 'Fanatical', 'FAN-8', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Fanatical', 'FAN-9', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2026, 'Fanatical', 'FAN-10', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2026, 'Fanatical', 'FAN-11', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2026, 'Fanatical', 'FAN-12', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2026, 'Fanatical', 'FAN-13', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2026, 'Fanatical', 'FAN-14', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Fanatical', 'FAN-15', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2026, 'Fanatical', 'FAN-16', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Fanatical', 'FAN-17', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2026, 'Fanatical', 'FAN-18', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Fanatical', 'FAN-19', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2026, 'Fanatical', 'FAN-20', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2026, 'Fanatical', 'FAN-21', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2026, 'Fanatical', 'FAN-22', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2026, 'Fanatical', 'FAN-23', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Fanatical', 'FAN-24', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Fanatical', 'FAN-25', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2026, 'Class of 26 Autographs', 'Standard Autograph', 50, true, true)
    (2026, 'Class of 26 Autographs', 'SuperFractor', 1, false, true)
    (2026, 'Day 1', 'Standard', null, true, false)
    (2026, 'Day 1', 'SuperFractor', 1, false, false)
    (2026, 'Destiny', 'Standard', null, true, false)
    (2026, 'Destiny', 'Refractor', null, false, false)
    (2026, 'Destiny', 'X-Fractor', null, false, false)
    (2026, 'Destiny', 'Yellow Refractor', 275, false, false)
    (2026, 'Destiny', 'Pink Refractor', 250, false, false)
    (2026, 'Destiny', 'Aqua Refractor', 199, false, false)
    (2026, 'Destiny', 'Blue Refractor', 150, false, false)
    (2026, 'Destiny', 'Green Refractor', 99, false, false)
    (2026, 'Destiny', 'Gold Refractor', 50, false, false)
    (2026, 'Destiny', 'Orange Refractor', 25, false, false)
    (2026, 'Destiny', 'Red Refractor', 5, false, false)
    (2026, 'Destiny', 'SuperFractor', 1, false, false)
    (2026, 'Dual Autographs', 'Standard Autograph', 99, true, true)
    (2026, 'Dual Autographs', 'Gold Refractor', 50, false, true)
    (2026, 'Dual Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2026, 'Dual Autographs', 'Orange Refractor', 25, false, true)
    (2026, 'Dual Autographs', 'Black Geometric Refractor', 10, false, true)
    (2026, 'Dual Autographs', 'Black Refractor', 10, false, true)
    (2026, 'Dual Autographs', 'Red Refractor', 5, false, true)
    (2026, 'Dual Autographs', 'Red Geometric Refractor', 5, false, true)
    (2026, 'Dual Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2026, 'Dual Autographs', 'SuperFractor', 1, false, true)
    (2026, 'Fanatical', 'Standard', null, true, false);

  for item in
    select distinct s.team_name
    from pg_temp.chrome_insert_subjects s
    where s.team_name is not null
    order by s.team_name
  loop
    select t.slug into team_key from public.teams t
    where t.sport = 'football' and t.league = 'NFL' and lower(t.name) = lower(item.team_name)
    order by t.slug limit 1;

    if team_key is null then
      team_key := 'nfl-' || trim(both '-' from regexp_replace(lower(item.team_name), '[^a-z0-9]+', '-', 'g'));
      insert into public.teams (slug, sport, league, name)
      values (team_key, 'football', 'NFL', item.team_name)
      on conflict (slug) do nothing;
      if not exists (
        select 1 from public.teams t where t.slug = team_key and t.sport = 'football'
          and t.league = 'NFL' and lower(t.name) = lower(item.team_name)
      ) then
        raise exception 'Team slug collision for %', item.team_name;
      end if;
    end if;
  end loop;

  for item in
    select s.edition, s.group_name, s.card_number, s.is_buyback,
      coalesce(string_agg(distinct s.player_name, ' / ' order by s.player_name),
               max(s.team_name) || ' ' || s.group_name) as title
    from pg_temp.chrome_insert_subjects s
    group by s.edition, s.group_name, s.card_number, s.is_buyback
    order by s.edition, s.group_name, s.card_number
  loop
    product := item.edition || '-topps-chrome-football';
    select e.id, e.card_id into entry_key, card_key from public.checklist_entries e
    where e.set_slug = product and e.card_number = item.card_number
      and e.checklist_group = case when item.is_buyback then 'Base' else item.group_name end
      and e.required_for_completion = item.is_buyback;

    if entry_key is null then
      if item.is_buyback then
        raise exception 'Missing base checklist entry for % buyback #%', product, item.card_number;
      end if;
      insert into public.cards (sport, title)
      values ('football', item.title) returning id into card_key;
      insert into public.checklist_entries
        (sport, set_slug, card_id, card_number, required_for_completion, checklist_group)
      values ('football', product, card_key, item.card_number, false, item.group_name)
      returning id into entry_key;
    end if;

    if not item.is_buyback then
      for subject in
        select distinct s.player_slug, s.player_name, s.team_name
        from pg_temp.chrome_insert_subjects s
        where s.edition = item.edition and s.group_name = item.group_name
          and s.card_number = item.card_number and s.player_slug is not null
      loop
        select p.slug into player_key from public.players p
        where p.sport = 'football'
          and (p.slug = subject.player_slug or lower(p.name) = lower(subject.player_name))
        order by (p.slug = subject.player_slug) desc, p.slug limit 1;

        if player_key is null then
          player_key := subject.player_slug;
          if exists (select 1 from public.players p where p.slug = player_key) then
            player_key := 'nfl-' || player_key;
          end if;
          insert into public.players (slug, sport, name)
          values (player_key, 'football', subject.player_name);
        end if;

        team_key := null;
        if subject.team_name is not null then
          select t.slug into strict team_key from (
            select candidate.slug from public.teams candidate
            where candidate.sport = 'football' and candidate.league = 'NFL'
              and lower(candidate.name) = lower(subject.team_name)
            order by candidate.slug limit 1
          ) t;
        end if;
        insert into public.card_subjects (sport, card_id, player, depicted_team)
        values ('football', card_key, player_key, team_key)
        on conflict (card_id, player) do nothing;
      end loop;
    end if;

    insert into public.card_variants (checklist_entry_id, name, is_base, print_run, is_autographed)
    select entry_key, r.variant_name, r.is_standard, r.print_run, r.signed
    from pg_temp.chrome_insert_rules r
    where r.edition = item.edition and r.group_name = item.group_name
    on conflict (checklist_entry_id, name) do nothing;
  end loop;

  foreach import_year in array array[2025, 2026] loop
    product := import_year || '-topps-chrome-football';
    select count(distinct s.card_number), count(*) into expected_cards, expected_variants
    from (select distinct c.edition, c.group_name, c.card_number from pg_temp.chrome_insert_subjects c) s
    join pg_temp.chrome_insert_rules r using (edition, group_name)
    where s.edition = import_year;

    select count(*) into actual_variants
    from (select distinct c.edition, c.group_name, c.card_number from pg_temp.chrome_insert_subjects c) s
    join pg_temp.chrome_insert_rules r using (edition, group_name)
    join public.checklist_entries e on e.set_slug = product and e.card_number = s.card_number
    join public.card_variants v on v.checklist_entry_id = e.id and v.name = r.variant_name
    where s.edition = import_year;
    if actual_variants <> expected_variants then
      raise exception 'Expected % versions for %, found %', expected_variants, product, actual_variants;
    end if;
    raise notice '%: verified % catalog card numbers and % versions', product, expected_cards, actual_variants;
  end loop;
end;
$inserts$;
