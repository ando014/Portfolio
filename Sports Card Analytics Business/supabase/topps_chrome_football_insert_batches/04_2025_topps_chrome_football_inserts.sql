-- Football inserts batch 4 of 16. Run the whole file at once.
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
    (2025, 'Legends of the Gridiron', 'LOG-1', 'kurt-warner', 'Kurt Warner', 'St. Louis Rams', false)
    (2025, 'Legends of the Gridiron', 'LOG-2', 'michael-vick', 'Michael Vick', 'Atlanta Falcons', false)
    (2025, 'Legends of the Gridiron', 'LOG-3', 'doug-flutie', 'Doug Flutie', 'Buffalo Bills', false)
    (2025, 'Legends of the Gridiron', 'LOG-4', 'jim-kelly', 'Jim Kelly', 'Buffalo Bills', false)
    (2025, 'Legends of the Gridiron', 'LOG-5', 'jim-mcmahon', 'Jim McMahon', 'Chicago Bears', false)
    (2025, 'Legends of the Gridiron', 'LOG-6', 'boomer-esiason', 'Boomer Esiason', 'Cincinnati Bengals', false)
    (2025, 'Legends of the Gridiron', 'LOG-7', 'troy-aikman', 'Troy Aikman', 'Dallas Cowboys', false)
    (2025, 'Legends of the Gridiron', 'LOG-8', 'joe-montana', 'Joe Montana', 'San Francisco 49ers', false)
    (2025, 'Legends of the Gridiron', 'LOG-9', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2025, 'Legends of the Gridiron', 'LOG-10', 'peyton-manning', 'Peyton Manning', 'Indianapolis Colts', false)
    (2025, 'Legends of the Gridiron', 'LOG-11', 'barry-sanders', 'Barry Sanders', 'Detroit Lions', false)
    (2025, 'Legends of the Gridiron', 'LOG-12', 'earl-campbell', 'Earl Campbell', 'Houston Oilers', false)
    (2025, 'Legends of the Gridiron', 'LOG-13', 'eric-dickerson', 'Eric Dickerson', 'Los Angeles Rams', false)
    (2025, 'Legends of the Gridiron', 'LOG-14', 'ricky-williams', 'Ricky Williams', 'Miami Dolphins', false)
    (2025, 'Legends of the Gridiron', 'LOG-15', 'adrian-peterson', 'Adrian Peterson', 'Minnesota Vikings', false)
    (2025, 'Legends of the Gridiron', 'LOG-16', 'emmitt-smith', 'Emmitt Smith', 'Dallas Cowboys', false)
    (2025, 'Legends of the Gridiron', 'LOG-17', 'bo-jackson', 'Bo Jackson', 'Los Angeles Raiders', false)
    (2025, 'Legends of the Gridiron', 'LOG-18', 'frank-gore', 'Frank Gore', 'San Francisco 49ers', false)
    (2025, 'Legends of the Gridiron', 'LOG-19', 'art-monk', 'Art Monk', 'Washington Redskins', false)
    (2025, 'Legends of the Gridiron', 'LOG-20', 'terrell-owens', 'Terrell Owens', 'Philadelphia Eagles', false)
    (2025, 'Legends of the Gridiron', 'LOG-21', 'jerry-rice', 'Jerry Rice', 'San Francisco 49ers', false)
    (2025, 'Legends of the Gridiron', 'LOG-22', 'tim-brown', 'Tim Brown', 'Oakland Raiders', false)
    (2025, 'Legends of the Gridiron', 'LOG-23', 'keyshawn-johnson', 'Keyshawn Johnson', 'New York Jets', false)
    (2025, 'Legends of the Gridiron', 'LOG-24', 'julian-edelman', 'Julian Edelman', 'New England Patriots', false)
    (2025, 'Legends of the Gridiron', 'LOG-25', 'randy-moss', 'Randy Moss', 'Minnesota Vikings', false)
    (2025, 'Legends of the Gridiron', 'LOG-26', 'isaac-bruce', 'Isaac Bruce', 'St. Louis Rams', false)
    (2025, 'Legends of the Gridiron', 'LOG-27', 'sterling-sharpe', 'Sterling Sharpe', 'Green Bay Packers', false)
    (2025, 'Legends of the Gridiron', 'LOG-28', 'chad-johnson', 'Chad Johnson', 'Cincinnati Bengals', false)
    (2025, 'Legends of the Gridiron', 'LOG-29', 'rob-gronkowski', 'Rob Gronkowski', 'New England Patriots', false)
    (2025, 'Legends of the Gridiron', 'LOG-30', 'delanie-walker', 'Delanie Walker', 'Tennessee Titans', false)
    (2025, 'Legends of the Gridiron', 'LOG-31', 'jason-witten', 'Jason Witten', 'Dallas Cowboys', false)
    (2025, 'Legends of the Gridiron', 'LOG-32', 'antonio-gates', 'Antonio Gates', 'San Diego Chargers', false)
    (2025, 'Legends of the Gridiron', 'LOG-33', 'troy-polamalu', 'Troy Polamalu', 'Pittsburgh Steelers', false)
    (2025, 'Legends of the Gridiron', 'LOG-34', 'kam-chancellor', 'Kam Chancellor', 'Seattle Seahawks', false)
    (2025, 'Legends of the Gridiron', 'LOG-35', 'deangelo-hall', 'DeAngelo Hall', 'Washington Redskins', false)
    (2025, 'Legends of the Gridiron', 'LOG-36', 'richard-sherman', 'Richard Sherman', 'Seattle Seahawks', false)
    (2025, 'Legends of the Gridiron', 'LOG-37', 'devin-hester', 'Devin Hester', 'Chicago Bears', false)
    (2025, 'Legends of the Gridiron', 'LOG-38', 'brian-dawkins', 'Brian Dawkins', 'Philadelphia Eagles', false)
    (2025, 'Legends of the Gridiron', 'LOG-39', 'ray-lewis', 'Ray Lewis', 'Baltimore Ravens', false)
    (2025, 'Legends of the Gridiron', 'LOG-40', 'aaron-donald', 'Aaron Donald', 'Los Angeles Rams', false)
    (2025, 'Let''s Go', 'LG-1', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Let''s Go', 'LG-2', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Let''s Go', 'LG-3', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Let''s Go', 'LG-4', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Let''s Go', 'LG-5', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Lightning Leaders', 'LL-1', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Lightning Leaders', 'LL-2', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2025, 'Lightning Leaders', 'LL-3', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2025, 'Lightning Leaders', 'LL-4', 'geno-smith', 'Geno Smith', 'Las Vegas Raiders', false)
    (2025, 'Lightning Leaders', 'LL-5', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Lightning Leaders', 'LL-6', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Lightning Leaders', 'LL-7', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2025, 'Lightning Leaders', 'LL-8', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Lightning Leaders', 'LL-9', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Lightning Leaders', 'LL-10', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2025, 'Lightning Leaders', 'LL-11', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Lightning Leaders', 'LL-12', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Lightning Leaders', 'LL-13', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2025, 'Lightning Leaders', 'LL-14', 'drake-london', 'Drake London', 'Atlanta Falcons', false)
    (2025, 'Lightning Leaders', 'LL-15', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2025, 'Lightning Leaders', 'LL-16', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'Lightning Leaders', 'LL-17', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2025, 'Lightning Leaders', 'LL-18', 'myles-garrett', 'Myles Garrett', 'Cleveland Browns', false)
    (2025, 'Lightning Leaders', 'LL-19', 'trey-hendrickson', 'Trey Hendrickson', 'Cincinnati Bengals', false)
    (2025, 'Lightning Leaders', 'LL-20', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2025, 'NFL Honors Gold Shield Autographs', 'GSA-JA', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'NFL Honors Gold Shield Autographs', 'GSA-JD', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'NFL Honors Gold Shield Autographs', 'GSA-JV', 'jared-verse', 'Jared Verse', 'Los Angeles Rams', false)
    (2025, 'NFL Honors Gold Shield Autographs', 'GSA-PSII', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2025, 'NFL Honors Gold Shield Autographs', 'GSA-SB', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'NFL Honors Gold Shield Relics', 'HGS-JA', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'NFL Honors Gold Shield Relics', 'HGS-JD', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'NFL Honors Gold Shield Relics', 'HGS-JV', 'jared-verse', 'Jared Verse', 'Los Angeles Rams', false)
    (2025, 'NFL Honors Gold Shield Relics', 'HGS-PSII', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2025, 'NFL Honors Gold Shield Relics', 'HGS-SB', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Power Players', 'PP-1', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Power Players', 'PP-2', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Power Players', 'PP-3', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Power Players', 'PP-4', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Power Players', 'PP-6', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Power Players', 'PP-7', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Power Players', 'PP-8', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Power Players', 'PP-9', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Power Players', 'PP-10', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, 'Power Players', 'PP-11', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Power Players', 'PP-12', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Power Players', 'PP-13', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Power Players', 'PP-14', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Power Players', 'PP-15', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2025, 'Power Players', 'PP-16', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2025, 'Power Players', 'PP-17', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Power Players', 'PP-18', 'bucky-irving', 'Bucky Irving', 'Tampa Bay Buccaneers', false)
    (2025, 'Power Players', 'PP-19', 'chase-brown', 'Chase Brown', 'Cincinnati Bengals', false)
    (2025, 'Power Players', 'PP-20', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2025, 'Power Players', 'PP-21', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Power Players', 'PP-22', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Power Players', 'PP-23', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'Power Players', 'PP-24', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Power Players', 'PP-25', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2025, 'Power Players', 'PP-26', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2025, 'Power Players', 'PP-27', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2025, 'Power Players', 'PP-28', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Power Players', 'PP-29', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Power Players', 'PP-30', 'nico-collins', 'Nico Collins', 'Houston Texans', false)
    (2025, 'Power Players', 'PP-31', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'Power Players', 'PP-32', 'trey-mcbride', 'Trey McBride', 'Arizona Cardinals', false)
    (2025, 'Power Players', 'PP-33', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2025, 'Power Players', 'PP-34', 'travis-kelce', 'Travis Kelce', 'Kansas City Chiefs', false)
    (2025, 'Power Players', 'PP-35', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Power Players', 'PP-36', 'tj-hockenson', 'T.J. Hockenson', 'Minnesota Vikings', false)
    (2025, 'Power Players', 'PP-37', 'maxx-crosby', 'Maxx Crosby', 'Las Vegas Raiders', false)
    (2025, 'Power Players', 'PP-38', 'aidan-hutchinson', 'Aidan Hutchinson', 'Detroit Lions', false)
    (2025, 'Power Players', 'PP-39', 'tj-watt', 'T.J. Watt', 'Pittsburgh Steelers', false)
    (2025, 'Power Players', 'PP-40', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2025, 'Power Players', 'PP-5', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Radiating Rookies', 'RR-1', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Radiating Rookies', 'RR-2', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Radiating Rookies', 'RR-3', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Radiating Rookies', 'RR-4', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Radiating Rookies', 'RR-5', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Radiating Rookies', 'RR-6', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, 'Radiating Rookies', 'RR-7', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Radiating Rookies', 'RR-8', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Radiating Rookies', 'RR-9', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2025, 'Radiating Rookies', 'RR-10', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Radiating Rookies', 'RR-11', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2025, 'Radiating Rookies', 'RR-12', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Radiating Rookies', 'RR-13', 'shedeur-sanders', 'Shedeur Sanders', 'Cleveland Browns', false)
    (2025, 'Radiating Rookies', 'RR-14', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2025, 'Radiating Rookies', 'RR-15', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2025, 'Radiating Rookies', 'RR-16', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'Radiating Rookies', 'RR-17', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Radiating Rookies', 'RR-18', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2025, 'Radiating Rookies', 'RR-19', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2025, 'Radiating Rookies', 'RR-20', 'jack-bech', 'Jack Bech', 'Las Vegas Raiders', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2025, 'Legends of the Gridiron', 'Standard', null, true, false)
    (2025, 'Legends of the Gridiron', 'Refractor', null, false, false)
    (2025, 'Legends of the Gridiron', 'X-Fractor', null, false, false)
    (2025, 'Legends of the Gridiron', 'Yellow Refractor', 275, false, false)
    (2025, 'Legends of the Gridiron', 'Pink Refractor', 250, false, false)
    (2025, 'Legends of the Gridiron', 'Aqua Refractor', 199, false, false)
    (2025, 'Legends of the Gridiron', 'Blue Refractor', 150, false, false)
    (2025, 'Legends of the Gridiron', 'Green Refractor', 99, false, false)
    (2025, 'Legends of the Gridiron', 'Gold Refractor', 50, false, false)
    (2025, 'Legends of the Gridiron', 'Orange Refractor', 25, false, false)
    (2025, 'Legends of the Gridiron', 'Red Refractor', 5, false, false)
    (2025, 'Legends of the Gridiron', 'SuperFractor', 1, false, false)
    (2025, 'Let''s Go', 'Standard', null, true, false)
    (2025, 'Let''s Go', 'SuperFractor', 1, false, false)
    (2025, 'Lightning Leaders', 'Standard', null, true, false)
    (2025, 'Lightning Leaders', 'SuperFractor', 1, false, false)
    (2025, 'NFL Honors Gold Shield Autographs', 'Standard Autograph', 1, true, true)
    (2025, 'NFL Honors Gold Shield Relics', 'Standard', 3, true, false)
    (2025, 'Power Players', 'Standard', null, true, false)
    (2025, 'Power Players', 'Refractor', null, false, false)
    (2025, 'Power Players', 'X-Fractor', null, false, false)
    (2025, 'Power Players', 'Yellow Refractor', 275, false, false)
    (2025, 'Power Players', 'Pink Refractor', 250, false, false)
    (2025, 'Power Players', 'Aqua Refractor', 199, false, false)
    (2025, 'Power Players', 'Blue Refractor', 150, false, false)
    (2025, 'Power Players', 'Green Refractor', 99, false, false)
    (2025, 'Power Players', 'Gold Refractor', 50, false, false)
    (2025, 'Power Players', 'Orange Refractor', 25, false, false)
    (2025, 'Power Players', 'Red Refractor', 5, false, false)
    (2025, 'Power Players', 'SuperFractor', 1, false, false)
    (2025, 'Radiating Rookies', 'Standard', null, true, false)
    (2025, 'Radiating Rookies', 'SuperFractor', 1, false, false);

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
