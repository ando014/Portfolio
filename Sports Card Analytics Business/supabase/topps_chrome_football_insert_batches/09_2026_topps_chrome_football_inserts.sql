-- Football inserts batch 9 of 16. Run the whole file at once.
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
    (2026, '1991 Topps Autographs', '91A-BB', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2026, '1991 Topps Autographs', '91A-BN', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, '1991 Topps Autographs', '91A-BY', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, '1991 Topps Autographs', '91A-CM', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2026, '1991 Topps Autographs', '91A-CT', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, '1991 Topps Autographs', '91A-CW', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, '1991 Topps Autographs', '91A-CWA', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2026, '1991 Topps Autographs', '91A-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, '1991 Topps Autographs', '91A-FM', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, '1991 Topps Autographs', '91A-GW', 'garrett-wilson', 'Garrett Wilson', 'New York Jets', false)
    (2026, '1991 Topps Autographs', '91A-JC', 'james-cook', 'James Cook', 'Buffalo Bills', false)
    (2026, '1991 Topps Autographs', '91A-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, '1991 Topps Autographs', '91A-JDA', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2026, '1991 Topps Autographs', '91A-JG', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, '1991 Topps Autographs', '91A-JLO', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, '1991 Topps Autographs', '91A-JMC', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, '1991 Topps Autographs', '91A-JT', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, '1991 Topps Autographs', '91A-QJ', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2026, '1991 Topps Autographs', '91A-SD', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2026, '1991 Topps Autographs', '91A-TS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, '1991 Topps Autographs', '91A-TYS', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, '1991 Topps Autographs', '91A-XW', 'xavier-worthy', 'Xavier Worthy', 'Kansas City Chiefs', false)
    (2026, '1991 Topps', '1991-1', 'james-cook', 'James Cook', 'Buffalo Bills', false)
    (2026, '1991 Topps', '1991-2', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, '1991 Topps', '1991-3', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, '1991 Topps', '1991-4', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, '1991 Topps', '1991-5', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2026, '1991 Topps', '1991-6', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, '1991 Topps', '1991-7', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, '1991 Topps', '1991-8', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2026, '1991 Topps', '1991-9', 'xavier-worthy', 'Xavier Worthy', 'Kansas City Chiefs', false)
    (2026, '1991 Topps', '1991-10', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2026, '1991 Topps', '1991-11', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, '1991 Topps', '1991-12', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, '1991 Topps', '1991-13', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, '1991 Topps', '1991-14', 'garrett-wilson', 'Garrett Wilson', 'New York Jets', false)
    (2026, '1991 Topps', '1991-15', 'dk-metcalf', 'DK Metcalf', 'Pittsburgh Steelers', false)
    (2026, '1991 Topps', '1991-16', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2026, '1991 Topps', '1991-17', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2026, '1991 Topps', '1991-18', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, '1991 Topps', '1991-19', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2026, '1991 Topps', '1991-20', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2026, '1991 Topps', '1991-21', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, '1991 Topps', '1991-22', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, '1991 Topps', '1991-23', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, '1991 Topps', '1991-24', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, '1991 Topps', '1991-25', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, '2016 Topps Chrome', '2016-1', 'jared-goff', 'Jared Goff', 'Los Angeles Rams', false)
    (2026, '2016 Topps Chrome', '2016-2', 'chris-jones', 'Chris Jones', 'Kansas City Chiefs', false)
    (2026, '2016 Topps Chrome', '2016-3', 'derrick-henry', 'Derrick Henry', 'Tennessee Titans', false)
    (2026, '2016 Topps Chrome', '2016-4', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, '2016 Topps Chrome', '2016-5', 'tyreek-hill', 'Tyreek Hill', 'Kansas City Chiefs', false)
    (2026, '2017 Topps Chrome', '2017-1', 'myles-garrett', 'Myles Garrett', 'Cleveland Browns', false)
    (2026, '2017 Topps Chrome', '2017-2', 'christian-mccaffrey', 'Christian McCaffrey', 'Carolina Panthers', false)
    (2026, '2017 Topps Chrome', '2017-3', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, '2017 Topps Chrome', '2017-4', 'tj-watt', 'T.J. Watt', 'Pittsburgh Steelers', false)
    (2026, '2017 Topps Chrome', '2017-5', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2026, '2018 Topps Chrome', '2018-1', 'baker-mayfield', 'Baker Mayfield', 'Cleveland Browns', false)
    (2026, '2018 Topps Chrome', '2018-2', 'saquon-barkley', 'Saquon Barkley', 'New York Giants', false)
    (2026, '2018 Topps Chrome', '2018-3', 'sam-darnold', 'Sam Darnold', 'New York Jets', false)
    (2026, '2018 Topps Chrome', '2018-4', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, '2018 Topps Chrome', '2018-5', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2026, '2025 Base MVP Buyback', '174', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', true)
    (2026, 'Activators', 'A-1', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Activators', 'A-2', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2026, 'Activators', 'A-3', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2026, 'Activators', 'A-4', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Activators', 'A-5', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Activators', 'A-6', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2026, 'Activators', 'A-7', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Activators', 'A-8', 'denzel-boston', 'Denzel Boston', 'Cleveland Browns', false)
    (2026, 'Activators', 'A-9', 'george-pickens', 'George Pickens', 'Dallas Cowboys', false)
    (2026, 'Activators', 'A-10', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Activators', 'A-11', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, 'Activators', 'A-12', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2026, 'Activators', 'A-13', 'nico-collins', 'Nico Collins', 'Houston Texans', false)
    (2026, 'Activators', 'A-14', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2026, 'Activators', 'A-15', 'xavier-worthy', 'Xavier Worthy', 'Kansas City Chiefs', false)
    (2026, 'Activators', 'A-16', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Activators', 'A-17', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Activators', 'A-18', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Activators', 'A-19', 'jordan-addison', 'Jordan Addison', 'Minnesota Vikings', false)
    (2026, 'Activators', 'A-20', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Activators', 'A-21', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Activators', 'A-22', 'arvell-reese', 'Arvell Reese', 'New York Giants', false)
    (2026, 'Activators', 'A-23', 'david-bailey', 'David Bailey', 'New York Jets', false)
    (2026, 'Activators', 'A-24', 'devonta-smith', 'DeVonta Smith', 'Philadelphia Eagles', false)
    (2026, 'Activators', 'A-25', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2026, 'All Chrome Team', 'ACT-1', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'All Chrome Team', 'ACT-2', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'All Chrome Team', 'ACT-3', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'All Chrome Team', 'ACT-4', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2026, 'All Chrome Team', 'ACT-5', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2026, 'All Chrome Team', 'ACT-6', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2026, 'All Chrome Team', 'ACT-7', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2026, 'All Chrome Team', 'ACT-8', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, 'All Chrome Team', 'ACT-9', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2026, 'All Chrome Team', 'ACT-10', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2026, 'All Chrome Team', 'ACT-11', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'All Chrome Team', 'ACT-12', 'trey-mcbride', 'Trey McBride', 'Arizona Cardinals', false)
    (2026, 'All Chrome Team', 'ACT-13', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2026, 'All Chrome Team', 'ACT-14', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2026, 'All Chrome Team', 'ACT-15', 'quinn-meinerz', 'Quinn Meinerz', 'Denver Broncos', false)
    (2026, 'All Chrome Team', 'ACT-16', 'trent-williams', 'Trent Williams', 'San Francisco 49ers', false)
    (2026, 'All Chrome Team', 'ACT-17', 'creed-humphrey', 'Creed Humphrey', 'Kansas City Chiefs', false)
    (2026, 'All Chrome Team', 'ACT-18', 'quinnen-williams', 'Quinnen Williams', 'Dallas Cowboys', false)
    (2026, 'All Chrome Team', 'ACT-19', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false)
    (2026, 'All Chrome Team', 'ACT-20', 'will-anderson-jr', 'Will Anderson Jr.', 'Houston Texans', false)
    (2026, 'All Chrome Team', 'ACT-21', 'micah-parsons', 'Micah Parsons', 'Green Bay Packers', false)
    (2026, 'All Chrome Team', 'ACT-22', 'sauce-gardner', 'Sauce Gardner', 'Indianapolis Colts', false)
    (2026, 'All Chrome Team', 'ACT-23', 'devon-witherspoon', 'Devon Witherspoon', 'Seattle Seahawks', false)
    (2026, 'All Chrome Team', 'ACT-24', 'kyle-hamilton', 'Kyle Hamilton', 'Baltimore Ravens', false)
    (2026, 'All Chrome Team', 'ACT-25', 'brandon-aubrey', 'Brandon Aubrey', 'Dallas Cowboys', false)
    (2026, 'Ball of Duty', 'BD-1', 'marvin-harrison-jr', 'Marvin Harrison Jr.', 'Arizona Cardinals', false)
    (2026, 'Ball of Duty', 'BD-2', 'zachariah-branch', 'Zachariah Branch', 'Atlanta Falcons', false)
    (2026, 'Ball of Duty', 'BD-3', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2026, 'Ball of Duty', 'BD-4', 'james-cook', 'James Cook', 'Buffalo Bills', false)
    (2026, 'Ball of Duty', 'BD-5', 'chris-brazzell-ii', 'Chris Brazzell II', 'Carolina Panthers', false)
    (2026, 'Ball of Duty', 'BD-6', 'denzel-boston', 'Denzel Boston', 'Cleveland Browns', false)
    (2026, 'Ball of Duty', 'BD-7', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Ball of Duty', 'BD-8', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, 'Ball of Duty', 'BD-9', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2026, 'Ball of Duty', 'BD-10', 'woody-marks', 'Woody Marks', 'Houston Texans', false)
    (2026, 'Ball of Duty', 'BD-11', 'daniel-jones', 'Daniel Jones', 'Indianapolis Colts', false)
    (2026, 'Ball of Duty', 'BD-12', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2026, 'Ball of Duty', 'BD-13', 'kenneth-walker-iii', 'Kenneth Walker III', 'Kansas City Chiefs', false)
    (2026, 'Ball of Duty', 'BD-14', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Ball of Duty', 'BD-15', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2026, 'Ball of Duty', 'BD-16', 'kyren-williams', 'Kyren Williams', 'Los Angeles Rams', false)
    (2026, 'Ball of Duty', 'BD-17', 'malik-willis', 'Malik Willis', 'Miami Dolphins', false)
    (2026, 'Ball of Duty', 'BD-18', 'aaron-jones-sr', 'Aaron Jones Sr.', 'Minnesota Vikings', false)
    (2026, 'Ball of Duty', 'BD-19', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2026, 'Ball of Duty', 'BD-20', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Ball of Duty', 'BD-21', 'arvell-reese', 'Arvell Reese', 'New York Giants', false)
    (2026, 'Ball of Duty', 'BD-22', 'david-bailey', 'David Bailey', 'New York Jets', false)
    (2026, 'Ball of Duty', 'BD-23', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Ball of Duty', 'BD-24', 'bucky-irving', 'Bucky Irving', 'Tampa Bay Buccaneers', false)
    (2026, 'Ball of Duty', 'BD-25', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2026, '1991 Topps Autographs', 'Standard Autograph', 99, true, true)
    (2026, '1991 Topps Autographs', 'Gold Refractor', 50, false, true)
    (2026, '1991 Topps Autographs', 'Orange Refractor', 25, false, true)
    (2026, '1991 Topps Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2026, '1991 Topps Autographs', 'Black Geometric Refractor', 10, false, true)
    (2026, '1991 Topps Autographs', 'Black Refractor', 10, false, true)
    (2026, '1991 Topps Autographs', 'Red Refractor', 5, false, true)
    (2026, '1991 Topps Autographs', 'Red Geometric Refractor', 5, false, true)
    (2026, '1991 Topps Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2026, '1991 Topps Autographs', 'SuperFractor', 1, false, true)
    (2026, '1991 Topps', 'Standard', null, true, false)
    (2026, '1991 Topps', 'Refractor', null, false, false)
    (2026, '1991 Topps', 'Pink Refractor', 250, false, false)
    (2026, '1991 Topps', 'Yellow Refractor', 275, false, false)
    (2026, '1991 Topps', 'Aqua Refractor', 199, false, false)
    (2026, '1991 Topps', 'Blue Refractor', 150, false, false)
    (2026, '1991 Topps', 'Green Refractor', 99, false, false)
    (2026, '1991 Topps', 'Purple Refractor', 75, false, false)
    (2026, '1991 Topps', 'Gold Refractor', 50, false, false)
    (2026, '1991 Topps', 'Orange Refractor', 25, false, false)
    (2026, '1991 Topps', 'Black Refractor', 10, false, false)
    (2026, '1991 Topps', 'Red Refractor', 5, false, false)
    (2026, '1991 Topps', 'SuperFractor', 1, false, false)
    (2026, '2016 Topps Chrome', 'Standard', null, true, false)
    (2026, '2016 Topps Chrome', 'Green Refractor', 99, false, false)
    (2026, '2016 Topps Chrome', 'Gold Refractor', 50, false, false)
    (2026, '2016 Topps Chrome', 'White Refractor', 30, false, false)
    (2026, '2016 Topps Chrome', 'Orange Refractor', 25, false, false)
    (2026, '2016 Topps Chrome', 'Black Refractor', 10, false, false)
    (2026, '2016 Topps Chrome', 'Red Refractor', 5, false, false)
    (2026, '2016 Topps Chrome', 'SuperFractor', 1, false, false)
    (2026, '2017 Topps Chrome', 'Standard', null, true, false)
    (2026, '2017 Topps Chrome', 'Green Refractor', 99, false, false)
    (2026, '2017 Topps Chrome', 'Gold Refractor', 50, false, false)
    (2026, '2017 Topps Chrome', 'White Refractor', 30, false, false)
    (2026, '2017 Topps Chrome', 'Orange Refractor', 25, false, false)
    (2026, '2017 Topps Chrome', 'Black Refractor', 10, false, false)
    (2026, '2017 Topps Chrome', 'Red Refractor', 5, false, false)
    (2026, '2017 Topps Chrome', 'SuperFractor', 1, false, false)
    (2026, '2018 Topps Chrome', 'Standard', null, true, false)
    (2026, '2018 Topps Chrome', 'Green Refractor', 99, false, false)
    (2026, '2018 Topps Chrome', 'Gold Refractor', 50, false, false)
    (2026, '2018 Topps Chrome', 'White Refractor', 30, false, false)
    (2026, '2018 Topps Chrome', 'Orange Refractor', 25, false, false)
    (2026, '2018 Topps Chrome', 'Black Refractor', 10, false, false)
    (2026, '2018 Topps Chrome', 'Red Refractor', 5, false, false)
    (2026, '2018 Topps Chrome', 'SuperFractor', 1, false, false)
    (2026, '2025 Base MVP Buyback', 'MVP Buyback', 199, false, false)
    (2026, '2025 Base MVP Buyback', 'MVP Buyback - Prism Refractor', 150, false, false)
    (2026, '2025 Base MVP Buyback', 'MVP Buyback - X-Fractor', 99, false, false)
    (2026, '2025 Base MVP Buyback', 'MVP Buyback - Football Leather Refractor', 50, false, false)
    (2026, 'Activators', 'Standard', null, true, false)
    (2026, 'Activators', 'Refractor', null, false, false)
    (2026, 'Activators', 'X-Fractor', null, false, false)
    (2026, 'Activators', 'RayWave Refractor', null, false, false)
    (2026, 'Activators', 'Yellow Refractor', 275, false, false)
    (2026, 'Activators', 'Pink Refractor', 250, false, false)
    (2026, 'Activators', 'Aqua Refractor', 199, false, false)
    (2026, 'Activators', 'Blue Refractor', 150, false, false)
    (2026, 'Activators', 'Green Refractor', 99, false, false)
    (2026, 'Activators', 'Gold Refractor', 50, false, false)
    (2026, 'Activators', 'Orange Refractor', 25, false, false)
    (2026, 'Activators', 'Red Refractor', 5, false, false)
    (2026, 'Activators', 'SuperFractor', 1, false, false)
    (2026, 'All Chrome Team', 'Standard', null, true, false)
    (2026, 'All Chrome Team', 'Refractor', null, false, false)
    (2026, 'All Chrome Team', 'X-Fractor', null, false, false)
    (2026, 'All Chrome Team', 'Pink Refractor', 250, false, false)
    (2026, 'All Chrome Team', 'Yellow Refractor', 275, false, false)
    (2026, 'All Chrome Team', 'Aqua Refractor', 199, false, false)
    (2026, 'All Chrome Team', 'Blue Refractor', 150, false, false)
    (2026, 'All Chrome Team', 'Green Refractor', 99, false, false)
    (2026, 'All Chrome Team', 'Gold Refractor', 50, false, false)
    (2026, 'All Chrome Team', 'Orange Refractor', 25, false, false)
    (2026, 'All Chrome Team', 'Red Refractor', 5, false, false)
    (2026, 'All Chrome Team', 'SuperFractor', 1, false, false)
    (2026, 'Ball of Duty', 'Standard', null, true, false)
    (2026, 'Ball of Duty', 'RayWave Refractor', null, false, false)
    (2026, 'Ball of Duty', 'X-Fractor', null, false, false)
    (2026, 'Ball of Duty', 'Refractor', null, false, false)
    (2026, 'Ball of Duty', 'Yellow Refractor', 275, false, false)
    (2026, 'Ball of Duty', 'Pink Refractor', 250, false, false)
    (2026, 'Ball of Duty', 'Aqua Refractor', 199, false, false)
    (2026, 'Ball of Duty', 'Blue Refractor', 150, false, false)
    (2026, 'Ball of Duty', 'Green Refractor', 99, false, false)
    (2026, 'Ball of Duty', 'Gold Refractor', 50, false, false)
    (2026, 'Ball of Duty', 'Orange Refractor', 25, false, false)
    (2026, 'Ball of Duty', 'Red Refractor', 5, false, false)
    (2026, 'Ball of Duty', 'SuperFractor', 1, false, false);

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
