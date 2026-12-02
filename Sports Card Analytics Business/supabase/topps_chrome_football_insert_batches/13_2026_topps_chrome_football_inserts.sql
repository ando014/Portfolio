-- Football inserts batch 13 of 16. Run the whole file at once.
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
    (2026, 'Glass Canvas', 'GC-1', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Glass Canvas', 'GC-2', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2026, 'Glass Canvas', 'GC-3', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Glass Canvas', 'GC-4', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Glass Canvas', 'GC-5', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Glass Canvas', 'GC-6', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Glass Canvas', 'GC-7', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Glass Canvas', 'GC-8', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Glass Canvas', 'GC-9', 'peyton-manning', 'Peyton Manning', 'Denver Broncos', false)
    (2026, 'Glass Canvas', 'GC-10', 'barry-sanders', 'Barry Sanders', 'Detroit Lions', false)
    (2026, 'Glass Canvas', 'GC-11', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2026, 'Glass Canvas', 'GC-12', 'travis-kelce', 'Travis Kelce', 'Kansas City Chiefs', false)
    (2026, 'Glass Canvas', 'GC-13', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Glass Canvas', 'GC-14', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Glass Canvas', 'GC-15', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Glass Canvas', 'GC-16', 'dan-marino', 'Dan Marino', 'Miami Dolphins', false)
    (2026, 'Glass Canvas', 'GC-17', 'randy-moss', 'Randy Moss', 'Minnesota Vikings', false)
    (2026, 'Glass Canvas', 'GC-18', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2026, 'Glass Canvas', 'GC-19', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Glass Canvas', 'GC-20', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, 'Glass Canvas', 'GC-21', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2026, 'Glass Canvas', 'GC-22', 'jerry-rice', 'Jerry Rice', 'San Francisco 49ers', false)
    (2026, 'Glass Canvas', 'GC-23', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Glass Canvas', 'GC-24', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2026, 'Glass Canvas', 'GC-25', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Gold Shield Autograph', 'GSA-CS', 'carson-schwesinger', 'Carson Schwesinger', 'Cleveland Browns', false)
    (2026, 'Gold Shield Autograph', 'GSA-JS', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Gold Shield Autograph', 'GSA-MG', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false)
    (2026, 'Gold Shield Autograph', 'GSA-MS', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Gold Shield Autograph', 'GSA-TM', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Gold Shield', 'GS-CS', 'carson-schwesinger', 'Carson Schwesinger', 'Cleveland Browns', false)
    (2026, 'Gold Shield', 'GS-JS', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Gold Shield', 'GS-MG', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false)
    (2026, 'Gold Shield', 'GS-MS', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Gold Shield', 'GS-TM', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Gridlock', 'GRID-1', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Gridlock', 'GRID-2', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2026, 'Gridlock', 'GRID-3', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2026, 'Gridlock', 'GRID-4', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Gridlock', 'GRID-5', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2026, 'Gridlock', 'GRID-6', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, 'Gridlock', 'GRID-7', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2026, 'Gridlock', 'GRID-8', 'george-pickens', 'George Pickens', 'Dallas Cowboys', false)
    (2026, 'Gridlock', 'GRID-9', 'jaylen-waddle', 'Jaylen Waddle', 'Denver Broncos', false)
    (2026, 'Gridlock', 'GRID-10', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2026, 'Gridlock', 'GRID-11', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2026, 'Gridlock', 'GRID-12', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2026, 'Gridlock', 'GRID-13', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2026, 'Gridlock', 'GRID-14', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2026, 'Gridlock', 'GRID-15', 'kenneth-walker-iii', 'Kenneth Walker III', 'Kansas City Chiefs', false)
    (2026, 'Gridlock', 'GRID-16', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Gridlock', 'GRID-17', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2026, 'Gridlock', 'GRID-18', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2026, 'Gridlock', 'GRID-19', 'kyler-murray', 'Kyler Murray', 'Minnesota Vikings', false)
    (2026, 'Gridlock', 'GRID-20', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2026, 'Gridlock', 'GRID-21', 'chris-olave', 'Chris Olave', 'New Orleans Saints', false)
    (2026, 'Gridlock', 'GRID-22', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2026, 'Gridlock', 'GRID-23', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2026, 'Gridlock', 'GRID-24', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2026, 'Gridlock', 'GRID-25', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-AM', 'anthony-munoz', 'Anthony Muñoz', 'Cincinnati Bengals', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-AMO', 'art-monk', 'Art Monk', 'Washington Commanders', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-BD', 'brian-dawkins', 'Brian Dawkins', 'Philadelphia Eagles', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-BM', 'bruce-matthews', 'Bruce Matthews', 'Tennessee Titans', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-CC', 'cris-carter', 'Cris Carter', 'Minnesota Vikings', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-DF', 'dan-fouts', 'Dan Fouts', 'Los Angeles Chargers', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-DM', 'dan-marino', 'Dan Marino', 'Miami Dolphins', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-DS', 'deion-sanders', 'Deion Sanders', 'Atlanta Falcons', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-EJ', 'edgerrin-james', 'Edgerrin James', 'Indianapolis Colts', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-JB', 'jerome-bettis', 'Jerome Bettis', 'Pittsburgh Steelers', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-JK', 'jim-kelly', 'Jim Kelly', 'Buffalo Bills', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-JL', 'james-lofton', 'James Lofton', 'Green Bay Packers', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-JM', 'joe-montana', 'Joe Montana', 'San Francisco 49ers', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-JO', 'jonathan-ogden', 'Jonathan Ogden', 'Baltimore Ravens', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-KW', 'kurt-warner', 'Kurt Warner', 'Los Angeles Rams', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-LT', 'lawrence-taylor', 'Lawrence Taylor', 'New York Giants', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-MI', 'michael-irvin', 'Michael Irvin', 'Dallas Cowboys', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-MS', 'mike-singletary', 'Mike Singletary', 'Chicago Bears', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-ON', 'ozzie-newsome', 'Ozzie Newsome', 'Cleveland Browns', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-SL', 'steve-largent', 'Steve Largent', 'Seattle Seahawks', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-TB', 'tony-boselli', 'Tony Boselli', 'Jacksonville Jaguars', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-TBR', 'tim-brown', 'Tim Brown', 'Las Vegas Raiders', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-TD', 'terrell-davis', 'Terrell Davis', 'Denver Broncos', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-TL', 'ty-law', 'Ty Law', 'New England Patriots', false)
    (2026, 'Hall of Chrome Autographs', 'HOC-WS', 'warren-sapp', 'Warren Sapp', 'Tampa Bay Buccaneers', false)
    (2026, 'Helix', 'HX-1', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Helix', 'HX-2', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Helix', 'HX-3', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Helix', 'HX-4', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Helix', 'HX-5', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2026, 'Helix', 'HX-6', 'brett-favre', 'Brett Favre', 'Green Bay Packers', false)
    (2026, 'Helix', 'HX-7', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Helix', 'HX-8', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Helix', 'HX-9', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Helix', 'HX-10', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Helix', 'HX-11', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Helix', 'HX-12', 'jerry-rice', 'Jerry Rice', 'San Francisco 49ers', false)
    (2026, 'Helix', 'HX-13', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2026, 'Helix', 'HX-14', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2026, 'Helix', 'HX-15', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Instinct', 'INS-1', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Instinct', 'INS-2', 'kyle-pitts', 'Kyle Pitts Sr.', 'Atlanta Falcons', false)
    (2026, 'Instinct', 'INS-3', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Instinct', 'INS-4', 'james-cook', 'James Cook', 'Buffalo Bills', false)
    (2026, 'Instinct', 'INS-5', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Instinct', 'INS-6', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2026, 'Instinct', 'INS-7', 'tee-higgins', 'Tee Higgins', 'Cincinnati Bengals', false)
    (2026, 'Instinct', 'INS-8', 'kc-concepcion', 'KC Concepcion', 'Cleveland Browns', false)
    (2026, 'Instinct', 'INS-9', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2026, 'Instinct', 'INS-10', 'caleb-downs', 'Caleb Downs', 'Dallas Cowboys', false)
    (2026, 'Instinct', 'INS-11', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Instinct', 'INS-12', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, 'Instinct', 'INS-13', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2026, 'Instinct', 'INS-14', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2026, 'Instinct', 'INS-15', 'micah-parsons', 'Micah Parsons', 'Green Bay Packers', false)
    (2026, 'Instinct', 'INS-16', 'nico-collins', 'Nico Collins', 'Houston Texans', false)
    (2026, 'Instinct', 'INS-17', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2026, 'Instinct', 'INS-18', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2026, 'Instinct', 'INS-19', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Instinct', 'INS-20', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Instinct', 'INS-21', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2026, 'Instinct', 'INS-22', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2026, 'Instinct', 'INS-23', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Instinct', 'INS-24', 'kyren-williams', 'Kyren Williams', 'Los Angeles Rams', false)
    (2026, 'Instinct', 'INS-25', 'malik-willis', 'Malik Willis', 'Miami Dolphins', false)
    (2026, 'Instinct', 'INS-26', 'aaron-jones-sr', 'Aaron Jones Sr.', 'Minnesota Vikings', false)
    (2026, 'Instinct', 'INS-27', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2026, 'Instinct', 'INS-28', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Instinct', 'INS-29', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2026, 'Instinct', 'INS-30', 'breece-hall', 'Breece Hall', 'New York Jets', false)
    (2026, 'Instinct', 'INS-31', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2026, 'Instinct', 'INS-32', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Instinct', 'INS-33', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Instinct', 'INS-34', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2026, 'Instinct', 'INS-35', 'jadarian-price', 'Jadarian Price', 'Seattle Seahawks', false)
    (2026, 'Instinct', 'INS-36', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2026, 'Instinct', 'INS-37', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, 'Instinct', 'INS-38', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2026, 'Instinct', 'INS-39', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Instinct', 'INS-40', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2026, 'Kaiju', 'KAI-1', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2026, 'Kaiju', 'KAI-2', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Kaiju', 'KAI-3', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Kaiju', 'KAI-4', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Kaiju', 'KAI-5', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Kaiju', 'KAI-6', 'tom-brady', 'Tom Brady', 'Tampa Bay Buccaneers', false)
    (2026, 'Kaiju', 'KAI-7', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2026, 'Kaiju', 'KAI-8', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false)
    (2026, 'Kaiju', 'KAI-9', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Kaiju', 'KAI-10', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Lightning Leaders', 'LL-1', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Lightning Leaders', 'LL-2', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Lightning Leaders', 'LL-3', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Lightning Leaders', 'LL-4', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Lightning Leaders', 'LL-5', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2026, 'Lightning Leaders', 'LL-6', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Lightning Leaders', 'LL-7', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2026, 'Lightning Leaders', 'LL-8', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2026, 'Lightning Leaders', 'LL-9', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2026, 'Lightning Leaders', 'LL-10', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Lightning Leaders', 'LL-11', 'maxx-crosby', 'Maxx Crosby', 'Las Vegas Raiders', false)
    (2026, 'Lightning Leaders', 'LL-12', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Lightning Leaders', 'LL-13', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2026, 'Lightning Leaders', 'LL-14', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Lightning Leaders', 'LL-15', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, 'Lightning Leaders', 'LL-16', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2026, 'Lightning Leaders', 'LL-17', 'tj-watt', 'T.J. Watt', 'Pittsburgh Steelers', false)
    (2026, 'Lightning Leaders', 'LL-18', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2026, 'Lightning Leaders', 'LL-19', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Lightning Leaders', 'LL-20', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2026, 'Lombardi Trophy', 'LT-1', null, null, 'Seattle Seahawks', false)
    (2026, 'Madden 99 Club', 'M99-1', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Madden 99 Club', 'M99-2', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Madden 99 Club', 'M99-3', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, 'Madden 99 Club', 'M99-4', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Madden 99 Club', 'M99-5', 'trey-mcbride', 'Trey McBride', 'Arizona Cardinals', false)
    (2026, 'Madden 99 Club', 'M99-6', 'myles-garrett', 'Myles Garrett', 'Los Angeles Rams', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2026, 'Glass Canvas', 'Standard', null, true, false)
    (2026, 'Glass Canvas', 'SuperFractor', 1, false, false)
    (2026, 'Gold Shield Autograph', 'Standard Autograph', 1, true, true)
    (2026, 'Gold Shield', 'Standard', 3, true, false)
    (2026, 'Gridlock', 'Standard', null, true, false)
    (2026, 'Gridlock', 'Refractor', null, false, false)
    (2026, 'Gridlock', 'Pink Refractor', 250, false, false)
    (2026, 'Gridlock', 'Yellow Refractor', 275, false, false)
    (2026, 'Gridlock', 'Aqua Refractor', 199, false, false)
    (2026, 'Gridlock', 'Blue Refractor', 150, false, false)
    (2026, 'Gridlock', 'Green Refractor', 99, false, false)
    (2026, 'Gridlock', 'Purple Refractor', 75, false, false)
    (2026, 'Gridlock', 'Gold Refractor', 50, false, false)
    (2026, 'Gridlock', 'Orange Refractor', 25, false, false)
    (2026, 'Gridlock', 'Black Refractor', 10, false, false)
    (2026, 'Gridlock', 'Red Refractor', 5, false, false)
    (2026, 'Gridlock', 'SuperFractor', 1, false, false)
    (2026, 'Hall of Chrome Autographs', 'Standard Autograph', 99, true, true)
    (2026, 'Hall of Chrome Autographs', 'Gold Refractor', 50, false, true)
    (2026, 'Hall of Chrome Autographs', 'Orange Refractor', 25, false, true)
    (2026, 'Hall of Chrome Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2026, 'Hall of Chrome Autographs', 'Black Geometric Refractor', 10, false, true)
    (2026, 'Hall of Chrome Autographs', 'Black Refractor', 10, false, true)
    (2026, 'Hall of Chrome Autographs', 'Red Refractor', 5, false, true)
    (2026, 'Hall of Chrome Autographs', 'Red Geometric Refractor', 5, false, true)
    (2026, 'Hall of Chrome Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2026, 'Hall of Chrome Autographs', 'SuperFractor', 1, false, true)
    (2026, 'Helix', 'Standard', null, true, false)
    (2026, 'Helix', 'SuperFractor', 1, false, false)
    (2026, 'Instinct', 'Standard', null, true, false)
    (2026, 'Instinct', 'X-Fractor', null, false, false)
    (2026, 'Instinct', 'Refractor', null, false, false)
    (2026, 'Instinct', 'Yellow Refractor', 275, false, false)
    (2026, 'Instinct', 'Pink Refractor', 250, false, false)
    (2026, 'Instinct', 'Aqua Refractor', 199, false, false)
    (2026, 'Instinct', 'Blue Refractor', 150, false, false)
    (2026, 'Instinct', 'Green Refractor', 99, false, false)
    (2026, 'Instinct', 'Gold Refractor', 50, false, false)
    (2026, 'Instinct', 'Orange Refractor', 25, false, false)
    (2026, 'Instinct', 'Red Refractor', 5, false, false)
    (2026, 'Instinct', 'SuperFractor', 1, false, false)
    (2026, 'Kaiju', 'Standard', null, true, false)
    (2026, 'Kaiju', 'SuperFractor', 1, false, false)
    (2026, 'Lightning Leaders', 'Standard', null, true, false)
    (2026, 'Lightning Leaders', 'SuperFractor', 1, false, false)
    (2026, 'Lombardi Trophy', 'Standard', null, true, false)
    (2026, 'Madden 99 Club', 'Standard', 99, true, false)
    (2026, 'Madden 99 Club', 'SuperFractor', 1, false, false);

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
