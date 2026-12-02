-- Football inserts batch 16 of 16. Run the whole file at once.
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
    (2026, 'Serenity', 'SY-1', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Serenity', 'SY-2', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Serenity', 'SY-3', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2026, 'Serenity', 'SY-4', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Serenity', 'SY-5', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Serenity', 'SY-6', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Serenity', 'SY-7', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, 'Serenity', 'SY-8', 'kc-concepcion', 'KC Concepcion', 'Cleveland Browns', false)
    (2026, 'Serenity', 'SY-9', 'caleb-downs', 'Caleb Downs', 'Dallas Cowboys', false)
    (2026, 'Serenity', 'SY-10', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Serenity', 'SY-11', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2026, 'Serenity', 'SY-12', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2026, 'Serenity', 'SY-13', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2026, 'Serenity', 'SY-14', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2026, 'Serenity', 'SY-15', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Serenity', 'SY-16', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Serenity', 'SY-17', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2026, 'Serenity', 'SY-18', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Serenity', 'SY-19', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2026, 'Serenity', 'SY-20', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Serenity', 'SY-21', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, 'Serenity', 'SY-22', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2026, 'Serenity', 'SY-23', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, 'Serenity', 'SY-24', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Serenity', 'SY-25', 'sonny-styles', 'Sonny Styles', 'Washington Commanders', false)
    (2026, 'Shadow Etch', 'SE-1', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Shadow Etch', 'SE-2', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Shadow Etch', 'SE-3', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Shadow Etch', 'SE-4', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, 'Shadow Etch', 'SE-5', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Shadow Etch', 'SE-6', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Shadow Etch', 'SE-7', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, 'Shadow Etch', 'SE-8', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2026, 'Shadow Etch', 'SE-9', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Shadow Etch', 'SE-10', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Shadow Etch', 'SE-11', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Shadow Etch', 'SE-12', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Shadow Etch', 'SE-13', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Shadow Etch', 'SE-14', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Shadow Etch', 'SE-15', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Super Bowl at Night', 'SBN-1', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Super Bowl at Night', 'SBN-2', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2026, 'Super Bowl at Night', 'SBN-3', 'rhamondre-stevenson', 'Rhamondre Stevenson', 'New England Patriots', false)
    (2026, 'Super Bowl at Night', 'SBN-4', 'mack-hollins', 'Mack Hollins', 'New England Patriots', false)
    (2026, 'Super Bowl at Night', 'SBN-5', 'hunter-henry', 'Hunter Henry', 'New England Patriots', false)
    (2026, 'Super Bowl at Night', 'SBN-6', 'robert-spillane', 'Robert Spillane', 'New England Patriots', false)
    (2026, 'Super Bowl at Night', 'SBN-7', 'christian-gonzalez', 'Christian Gonzalez', 'New England Patriots', false)
    (2026, 'Super Bowl at Night', 'SBN-8', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2026, 'Super Bowl at Night', 'SBN-9', 'kenneth-walker-iii', 'Kenneth Walker III', 'Seattle Seahawks', false)
    (2026, 'Super Bowl at Night', 'SBN-10', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Super Bowl at Night', 'SBN-11', 'cooper-kupp', 'Cooper Kupp', 'Seattle Seahawks', false)
    (2026, 'Super Bowl at Night', 'SBN-12', 'aj-barner', 'AJ Barner', 'Seattle Seahawks', false)
    (2026, 'Super Bowl at Night', 'SBN-13', 'uchenna-nwosu', 'Uchenna Nwosu', 'Seattle Seahawks', false)
    (2026, 'Super Bowl at Night', 'SBN-14', 'devon-witherspoon', 'Devon Witherspoon', 'Seattle Seahawks', false)
    (2026, 'Super Bowl at Night', 'SBN-15', 'nick-emmanwori', 'Nick Emmanwori', 'Seattle Seahawks', false)
    (2026, 'Tecmo Autographs', 'TA-AM', 'art-monk', 'Art Monk', 'Washington Commanders', false)
    (2026, 'Tecmo Autographs', 'TA-CB', 'cornelius-bennett', 'Cornelius Bennett', 'Buffalo Bills', false)
    (2026, 'Tecmo Autographs', 'TA-CO', 'christian-okoye', 'Christian Okoye', 'Kansas City Chiefs', false)
    (2026, 'Tecmo Autographs', 'TA-DH', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Tecmo Autographs', 'TA-DM', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Tecmo Autographs', 'TA-JB', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Tecmo Autographs', 'TA-JJ', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2026, 'Tecmo Autographs', 'TA-JR', 'jerry-rice', 'Jerry Rice', 'San Francisco 49ers', false)
    (2026, 'Tecmo Autographs', 'TA-MG', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false)
    (2026, 'Tecmo Autographs', 'TA-RW', 'rod-woodson', 'Rod Woodson', 'Pittsburgh Steelers', false)
    (2026, 'Tecmo Autographs', 'TA-SS', 'sterling-sharpe', 'Sterling Sharpe', 'Green Bay Packers', false)
    (2026, 'Tecmo Autographs', 'TA-TA', 'troy-aikman', 'Troy Aikman', 'Dallas Cowboys', false)
    (2026, 'Tecmo Autographs', 'TA-WM', 'warren-moon', 'Warren Moon', 'Tennessee Titans', false)
    (2026, 'Tecmo Autographs', 'TA-WP', 'william-perry', 'William Perry', 'Chicago Bears', false)
    (2026, 'Tecmo', 'TECMO-1', 'troy-aikman', 'Troy Aikman', 'Dallas Cowboys', false)
    (2026, 'Tecmo', 'TECMO-2', 'warren-moon', 'Warren Moon', 'Tennessee Titans', false)
    (2026, 'Tecmo', 'TECMO-3', 'qb-bills', 'QB Bills', 'Buffalo Bills', false)
    (2026, 'Tecmo', 'TECMO-4', 'christian-okoye', 'Christian Okoye', 'Kansas City Chiefs', false)
    (2026, 'Tecmo', 'TECMO-5', 'jerry-rice', 'Jerry Rice', 'San Francisco 49ers', false)
    (2026, 'Tecmo', 'TECMO-6', 'sterling-sharpe', 'Sterling Sharpe', 'Green Bay Packers', false)
    (2026, 'Tecmo', 'TECMO-7', 'art-monk', 'Art Monk', 'Washington Commanders', false)
    (2026, 'Tecmo', 'TECMO-8', 'william-perry', 'William Perry', 'Chicago Bears', false)
    (2026, 'Tecmo', 'TECMO-9', 'cornelius-bennett', 'Cornelius Bennett', 'Buffalo Bills', false)
    (2026, 'Tecmo', 'TECMO-10', 'rod-woodson', 'Rod Woodson', 'Pittsburgh Steelers', false)
    (2026, 'Tecmo', 'TECMO-11', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Tecmo', 'TECMO-12', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Tecmo', 'TECMO-13', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2026, 'Tecmo', 'TECMO-14', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Tecmo', 'TECMO-15', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false)
    (2026, 'Tecmo', 'TECMO-16', 'qb-eagles', 'QB Eagles', 'Philadelphia Eagles', false)
    (2026, 'Tecmo', 'TECMO-17', 'qb-browns', 'QB Browns', 'Cleveland Browns', false)
    (2026, 'Touchdown Theory', 'TT-1', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Touchdown Theory', 'TT-2', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2026, 'Touchdown Theory', 'TT-3', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Touchdown Theory', 'TT-4', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Touchdown Theory', 'TT-5', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Touchdown Theory', 'TT-6', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Touchdown Theory', 'TT-7', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Touchdown Theory', 'TT-8', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Touchdown Theory', 'TT-9', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, 'Touchdown Theory', 'TT-10', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2026, 'Touchdown Theory', 'TT-11', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2026, 'Touchdown Theory', 'TT-12', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2026, 'Touchdown Theory', 'TT-13', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Touchdown Theory', 'TT-14', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Touchdown Theory', 'TT-15', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Touchdown Theory', 'TT-16', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Touchdown Theory', 'TT-17', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Touchdown Theory', 'TT-18', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Touchdown Theory', 'TT-19', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, 'Touchdown Theory', 'TT-20', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2026, 'Touchdown Theory', 'TT-21', 'aaron-rodgers', 'Aaron Rodgers', 'Pittsburgh Steelers', false)
    (2026, 'Touchdown Theory', 'TT-22', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Touchdown Theory', 'TT-23', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2026, 'Touchdown Theory', 'TT-24', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2026, 'Touchdown Theory', 'TT-25', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2026, 'Ultra Violet', 'UV-1', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Ultra Violet', 'UV-2', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Ultra Violet', 'UV-3', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Ultra Violet', 'UV-4', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Ultra Violet', 'UV-5', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Ultra Violet', 'UV-6', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Ultra Violet', 'UV-7', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2026, 'Ultra Violet', 'UV-8', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2026, 'Ultra Violet', 'UV-9', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2026, 'Ultra Violet', 'UV-10', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Ultra Violet', 'UV-11', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2026, 'Ultra Violet', 'UV-12', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false)
    (2026, 'Ultra Violet', 'UV-13', 'micah-parsons', 'Micah Parsons', 'Green Bay Packers', false)
    (2026, 'Ultra Violet', 'UV-14', 'tom-brady', 'Tom Brady', 'Tampa Bay Buccaneers', false)
    (2026, 'Ultra Violet', 'UV-15', 'sean-taylor', 'Sean Taylor', 'Washington Commanders', false)
    (2026, 'Ultra Violet', 'UV-16', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Ultra Violet', 'UV-17', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Ultra Violet', 'UV-18', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Ultra Violet', 'UV-19', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Ultra Violet', 'UV-20', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Vibes', 'V-1', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Vibes', 'V-2', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Vibes', 'V-3', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2026, 'Vibes', 'V-4', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Vibes', 'V-5', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Vibes', 'V-6', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Vibes', 'V-7', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Vibes', 'V-8', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false)
    (2026, 'Vibes', 'V-9', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2026, 'Vibes', 'V-10', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Vibes', 'V-11', 'micah-parsons', 'Micah Parsons', 'Green Bay Packers', false)
    (2026, 'Vibes', 'V-12', 'peyton-manning', 'Peyton Manning', 'Indianapolis Colts', false)
    (2026, 'Vibes', 'V-13', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2026, 'Vibes', 'V-14', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Vibes', 'V-15', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Vibes', 'V-16', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Vibes', 'V-17', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Vibes', 'V-18', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2026, 'Vibes', 'V-19', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2026, 'Vibes', 'V-20', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Vibes', 'V-21', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Vibes', 'V-22', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Vibes', 'V-23', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2026, 'Vibes', 'V-24', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Vibes', 'V-25', 'aaron-rodgers', 'Aaron Rodgers', 'Pittsburgh Steelers', false)
    (2026, 'Vibes', 'V-26', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Vibes', 'V-27', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Vibes', 'V-28', 'tom-brady', 'Tom Brady', 'Tampa Bay Buccaneers', false)
    (2026, 'Vibes', 'V-29', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Vibes', 'V-30', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2026, 'Serenity', 'Standard', null, true, false)
    (2026, 'Serenity', 'X-Fractor', null, false, false)
    (2026, 'Serenity', 'Refractor', null, false, false)
    (2026, 'Serenity', 'RayWave Refractor', null, false, false)
    (2026, 'Serenity', 'Yellow Refractor', 275, false, false)
    (2026, 'Serenity', 'Pink Refractor', 250, false, false)
    (2026, 'Serenity', 'Aqua Refractor', 199, false, false)
    (2026, 'Serenity', 'Blue Refractor', 150, false, false)
    (2026, 'Serenity', 'Green Refractor', 99, false, false)
    (2026, 'Serenity', 'Gold Refractor', 50, false, false)
    (2026, 'Serenity', 'Orange Refractor', 25, false, false)
    (2026, 'Serenity', 'Red Refractor', 5, false, false)
    (2026, 'Serenity', 'SuperFractor', 1, false, false)
    (2026, 'Shadow Etch', 'Standard', null, true, false)
    (2026, 'Shadow Etch', 'Gold Refractor', 50, false, false)
    (2026, 'Shadow Etch', 'Orange Refractor', 25, false, false)
    (2026, 'Shadow Etch', 'Black Refractor', 10, false, false)
    (2026, 'Shadow Etch', 'Red Refractor', 5, false, false)
    (2026, 'Shadow Etch', 'SuperFractor', 1, false, false)
    (2026, 'Super Bowl at Night', 'Standard', null, true, false)
    (2026, 'Tecmo Autographs', 'Standard Autograph', 10, true, true)
    (2026, 'Tecmo Autographs', 'SuperFractor', 1, false, true)
    (2026, 'Tecmo', 'Standard', null, true, false)
    (2026, 'Tecmo', 'SuperFractor', 1, false, false)
    (2026, 'Touchdown Theory', 'Standard', null, true, false)
    (2026, 'Touchdown Theory', 'X-Fractor', null, false, false)
    (2026, 'Touchdown Theory', 'Refractor', null, false, false)
    (2026, 'Touchdown Theory', 'RayWave Refractor', null, false, false)
    (2026, 'Touchdown Theory', 'Yellow Refractor', 275, false, false)
    (2026, 'Touchdown Theory', 'Pink Refractor', 250, false, false)
    (2026, 'Touchdown Theory', 'Aqua Refractor', 199, false, false)
    (2026, 'Touchdown Theory', 'Blue Refractor', 150, false, false)
    (2026, 'Touchdown Theory', 'Green Refractor', 99, false, false)
    (2026, 'Touchdown Theory', 'Gold Refractor', 50, false, false)
    (2026, 'Touchdown Theory', 'Orange Refractor', 25, false, false)
    (2026, 'Touchdown Theory', 'Red Refractor', 5, false, false)
    (2026, 'Touchdown Theory', 'SuperFractor', 1, false, false)
    (2026, 'Ultra Violet', 'Standard', null, true, false)
    (2026, 'Ultra Violet', 'SuperFractor', 1, false, false)
    (2026, 'Vibes', 'Standard', null, true, false)
    (2026, 'Vibes', 'SuperFractor', 1, false, false);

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
