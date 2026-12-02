-- Football inserts batch 10 of 21. Run this whole file at once.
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
    (2025, 'Tecmo Super Bowl Autographs', 'TA-AJ', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-BB', 'brian-bosworth', 'Brian Bosworth', 'Seattle Seahawks', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-BJ', 'bo-jackson', 'Bo Jackson', 'Los Angeles Raiders', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-CW', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-DM', 'dan-marino', 'Dan Marino', 'Miami Dolphins', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-JA', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-JD', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-JDA', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-JE', 'john-elway', 'John Elway', 'Denver Broncos', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-JH', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-JM', 'joe-montana', 'Joe Montana', 'San Francisco 49ers', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-MA', 'marcus-allen', 'Marcus Allen', 'Los Angeles Raiders', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-MG', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-PS', 'phil-simms', 'Phil Simms', 'New York Giants', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-RW', 'randy-white', 'Randy White', 'Dallas Cowboys', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-SB', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-TB', 'tim-brown', 'Tim Brown', 'Los Angeles Raiders', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-TD', 'tony-dorsett', 'Tony Dorsett', 'Denver Broncos', false)
    (2025, 'Tecmo Super Bowl Autographs', 'TA-TH', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-1', 'bo-jackson', 'Bo Jackson', 'Los Angeles Raiders', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-2', 'marcus-allen', 'Marcus Allen', 'Los Angeles Raiders', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-3', 'tim-brown', 'Tim Brown', 'Los Angeles Raiders', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-4', 'walter-payton', 'Walter Payton', 'Chicago Bears', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-6', 'phil-simms', 'Phil Simms', 'New York Giants', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-7', 'joe-montana', 'Joe Montana', 'San Francisco 49ers', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-8', 'roger-craig', 'Roger Craig', 'San Francisco 49ers', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-10', 'dan-marino', 'Dan Marino', 'Miami Dolphins', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-11', 'john-elway', 'John Elway', 'Denver Broncos', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-12', 'tony-dorsett', 'Tony Dorsett', 'Denver Broncos', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-13', 'brian-bosworth', 'Brian Bosworth', 'Seattle Seahawks', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-14', 'lawrence-taylor', 'Lawrence Taylor', 'New York Giants', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-15', 'randy-white', 'Randy White', 'Dallas Cowboys', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-16', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-17', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-18', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-19', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-20', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-21', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-22', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-23', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-24', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Tecmo Super Bowl', 'TECMO-25', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Ultraviolet', 'UV-1', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Ultraviolet', 'UV-2', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Ultraviolet', 'UV-3', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Ultraviolet', 'UV-4', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2025, 'Ultraviolet', 'UV-5', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Ultraviolet', 'UV-6', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2025, 'Ultraviolet', 'UV-7', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Ultraviolet', 'UV-8', 'peyton-manning', 'Peyton Manning', 'Indianapolis Colts', false)
    (2025, 'Ultraviolet', 'UV-9', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Ultraviolet', 'UV-10', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, 'Ultraviolet', 'UV-11', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Ultraviolet', 'UV-12', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2025, 'Ultraviolet', 'UV-13', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Ultraviolet', 'UV-14', 'jj-mccarthy', 'J.J. McCarthy', 'Minnesota Vikings', false)
    (2025, 'Ultraviolet', 'UV-15', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Ultraviolet', 'UV-16', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Ultraviolet', 'UV-17', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Ultraviolet', 'UV-18', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Ultraviolet', 'UV-19', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Ultraviolet', 'UV-20', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Urban Legends', 'UL-1', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Urban Legends', 'UL-2', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Urban Legends', 'UL-3', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Urban Legends', 'UL-4', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Urban Legends', 'UL-5', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2025, 'Urban Legends', 'UL-6', 'drake-london', 'Drake London', 'Atlanta Falcons', false)
    (2025, 'Urban Legends', 'UL-7', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2025, 'Urban Legends', 'UL-8', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Urban Legends', 'UL-9', 'nico-collins', 'Nico Collins', 'Houston Texans', false)
    (2025, 'Urban Legends', 'UL-10', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2025, 'Urban Legends', 'UL-11', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Urban Legends', 'UL-12', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Urban Legends', 'UL-13', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2025, 'Urban Legends', 'UL-14', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Urban Legends', 'UL-15', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2025, 'Urban Legends', 'UL-16', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Urban Legends', 'UL-17', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Urban Legends', 'UL-18', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Urban Legends', 'UL-19', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Urban Legends', 'UL-20', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Urban Legends', 'UL-21', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Urban Legends', 'UL-22', 'rome-odunze', 'Rome Odunze', 'Chicago Bears', false)
    (2025, 'Urban Legends', 'UL-23', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Urban Legends', 'UL-24', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Urban Legends', 'UL-25', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Urban Legends', 'UL-26', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, 'Urban Legends', 'UL-27', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Urban Legends', 'UL-28', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Urban Legends', 'UL-29', 'terrell-owens', 'Terrell Owens', 'Dallas Cowboys', false)
    (2025, 'Urban Legends', 'UL-30', 'walter-payton', 'Walter Payton', 'Chicago Bears', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2025, 'Tecmo Super Bowl Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Tecmo Super Bowl Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Tecmo Super Bowl', 'Standard', null, true, false)
    (2025, 'Tecmo Super Bowl', 'SuperFractor', 1, false, false)
    (2025, 'Ultraviolet', 'Standard', null, true, false)
    (2025, 'Ultraviolet', 'SuperFractor', 1, false, false)
    (2025, 'Urban Legends', 'Standard', null, true, false)
    (2025, 'Urban Legends', 'SuperFractor', 1, false, false);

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
