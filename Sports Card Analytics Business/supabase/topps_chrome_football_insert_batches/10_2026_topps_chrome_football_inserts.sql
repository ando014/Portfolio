-- Football inserts batch 10 of 16. Run the whole file at once.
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
    (2026, 'Base Variation Autographs', 'BVA-AJ', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2026, 'Base Variation Autographs', 'BVA-AJS', 'aaron-jones-sr', 'Aaron Jones Sr.', 'Minnesota Vikings', false)
    (2026, 'Base Variation Autographs', 'BVA-AP', 'alec-pierce', 'Alec Pierce', 'Indianapolis Colts', false)
    (2026, 'Base Variation Autographs', 'BVA-BB', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2026, 'Base Variation Autographs', 'BVA-BH', 'breece-hall', 'Breece Hall', 'New York Jets', false)
    (2026, 'Base Variation Autographs', 'BVA-BN', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Base Variation Autographs', 'BVA-BPU', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Base Variation Autographs', 'BVA-BT', 'bhayshul-tuten', 'Bhayshul Tuten', 'Jacksonville Jaguars', false)
    (2026, 'Base Variation Autographs', 'BVA-BTJ', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2026, 'Base Variation Autographs', 'BVA-BY', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Base Variation Autographs', 'BVA-CB', 'chase-brown', 'Chase Brown', 'Cincinnati Bengals', false)
    (2026, 'Base Variation Autographs', 'BVA-CDL', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2026, 'Base Variation Autographs', 'BVA-CL', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2026, 'Base Variation Autographs', 'BVA-CM', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2026, 'Base Variation Autographs', 'BVA-CO', 'chris-olave', 'Chris Olave', 'New Orleans Saints', false)
    (2026, 'Base Variation Autographs', 'BVA-CR', 'chop-robinson', 'Chop Robinson', 'Miami Dolphins', false)
    (2026, 'Base Variation Autographs', 'BVA-CRI', 'calvin-ridley', 'Calvin Ridley', 'Tennessee Titans', false)
    (2026, 'Base Variation Autographs', 'BVA-CS', 'carson-schwesinger', 'Carson Schwesinger', 'Cleveland Browns', false)
    (2026, 'Base Variation Autographs', 'BVA-CW', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Base Variation Autographs', 'BVA-CWA', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2026, 'Base Variation Autographs', 'BVA-DA', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2026, 'Base Variation Autographs', 'BVA-DH', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Base Variation Autographs', 'BVA-DJO', 'daniel-jones', 'Daniel Jones', 'Indianapolis Colts', false)
    (2026, 'Base Variation Autographs', 'BVA-DK', 'dawson-knox', 'Dawson Knox', 'Buffalo Bills', false)
    (2026, 'Base Variation Autographs', 'BVA-DL', 'drake-london', 'Drake London', 'Atlanta Falcons', false)
    (2026, 'Base Variation Autographs', 'BVA-DM', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Base Variation Autographs', 'BVA-DP', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Base Variation Autographs', 'BVA-DT', 'donte-thornton-jr', 'Dont''e Thornton Jr.', 'Las Vegas Raiders', false)
    (2026, 'Base Variation Autographs', 'BVA-EAY', 'elic-ayomanor', 'Elic Ayomanor', 'Tennessee Titans', false)
    (2026, 'Base Variation Autographs', 'BVA-EC', 'edgerrin-cooper', 'Edgerrin Cooper', 'Green Bay Packers', false)
    (2026, 'Base Variation Autographs', 'BVA-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, 'Base Variation Autographs', 'BVA-FW', 'fred-warner', 'Fred Warner', 'San Francisco 49ers', false)
    (2026, 'Base Variation Autographs', 'BVA-JA', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Base Variation Autographs', 'BVA-JAD', 'jordan-addison', 'Jordan Addison', 'Minnesota Vikings', false)
    (2026, 'Base Variation Autographs', 'BVA-JB', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Base Variation Autographs', 'BVA-JC', 'jacory-croskey-merritt', 'Jacory Croskey-Merritt', 'Washington Commanders', false)
    (2026, 'Base Variation Autographs', 'BVA-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, 'Base Variation Autographs', 'BVA-JDA', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2026, 'Base Variation Autographs', 'BVA-JG', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2026, 'Base Variation Autographs', 'BVA-JGO', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, 'Base Variation Autographs', 'BVA-JHE', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Base Variation Autographs', 'BVA-JHI', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2026, 'Base Variation Autographs', 'BVA-JHU', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2026, 'Base Variation Autographs', 'BVA-JJ', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2026, 'Base Variation Autographs', 'BVA-JSN', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Base Variation Autographs', 'BVA-JVW', 'javonte-williams', 'Javonte Williams', 'Dallas Cowboys', false)
    (2026, 'Base Variation Autographs', 'BVA-JW', 'jalon-walker', 'Jalon Walker', 'Atlanta Falcons', false)
    (2026, 'Base Variation Autographs', 'BVA-KC', 'keon-coleman', 'Keon Coleman', 'Buffalo Bills', false)
    (2026, 'Base Variation Autographs', 'BVA-KH', 'kyle-hamilton', 'Kyle Hamilton', 'Baltimore Ravens', false)
    (2026, 'Base Variation Autographs', 'BVA-KJ', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2026, 'Base Variation Autographs', 'BVA-KJU', 'kyle-juszczyk', 'Kyle Juszczyk', 'San Francisco 49ers', false)
    (2026, 'Base Variation Autographs', 'BVA-KL', 'kamari-lassiter', 'Kamari Lassiter', 'Houston Texans', false)
    (2026, 'Base Variation Autographs', 'BVA-KW', 'kyren-williams', 'Kyren Williams', 'Los Angeles Rams', false)
    (2026, 'Base Variation Autographs', 'BVA-KWA', 'kenneth-walker-iii', 'Kenneth Walker III', 'Kansas City Chiefs', false)
    (2026, 'Base Variation Autographs', 'BVA-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2026, 'Base Variation Autographs', 'BVA-LM', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2026, 'Base Variation Autographs', 'BVA-MG', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2026, 'Base Variation Autographs', 'BVA-MN', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2026, 'Base Variation Autographs', 'BVA-MST', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Base Variation Autographs', 'BVA-MW', 'michael-wilson', 'Michael Wilson', 'Arizona Cardinals', false)
    (2026, 'Base Variation Autographs', 'BVA-OH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2026, 'Base Variation Autographs', 'BVA-PM', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Base Variation Autographs', 'BVA-PN', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2026, 'Base Variation Autographs', 'BVA-PS', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2026, 'Base Variation Autographs', 'BVA-QJ', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2026, 'Base Variation Autographs', 'BVA-RH', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2026, 'Base Variation Autographs', 'BVA-RS', 'roquan-smith', 'Roquan Smith', 'Baltimore Ravens', false)
    (2026, 'Base Variation Autographs', 'BVA-SB', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2026, 'Base Variation Autographs', 'BVA-THI', 'taysom-hill', 'Taysom Hill', 'New Orleans Saints', false)
    (2026, 'Base Variation Autographs', 'BVA-TJW', 'tj-watt', 'T.J. Watt', 'Pittsburgh Steelers', false)
    (2026, 'Base Variation Autographs', 'BVA-TLW', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2026, 'Base Variation Autographs', 'BVA-TMC', 'terry-mclaurin', 'Terry McLaurin', 'Washington Commanders', false)
    (2026, 'Base Variation Autographs', 'BVA-TMM', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Base Variation Autographs', 'BVA-TS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Base Variation Autographs', 'BVA-TT', 'tua-tagovailoa', 'Tua Tagovailoa', 'Atlanta Falcons', false)
    (2026, 'Base Variation Autographs', 'BVA-TVH', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2026, 'Base Variation Autographs', 'BVA-TW', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2026, 'Base Variation Autographs', 'BVA-TZJ', 'tez-johnson', 'Tez Johnson', 'Tampa Bay Buccaneers', false)
    (2026, 'Base Variation Autographs', 'BVA-WH', 'will-howard', 'Will Howard', 'Pittsburgh Steelers', false)
    (2026, 'Base Variation Autographs', 'BVA-WM', 'woody-marks', 'Woody Marks', 'Houston Texans', false)
    (2026, 'Base Variation Autographs', 'BVA-XW', 'xavier-worthy', 'Xavier Worthy', 'Kansas City Chiefs', false)
    (2026, 'Chrome Legends Autographs', 'CLA-AB', 'anquan-boldin', 'Anquan Boldin', 'Arizona Cardinals', false)
    (2026, 'Chrome Legends Autographs', 'CLA-AG', 'antonio-gates', 'Antonio Gates', 'Los Angeles Chargers', false)
    (2026, 'Chrome Legends Autographs', 'CLA-AJ', 'andre-johnson', 'Andre Johnson', 'Houston Texans', false)
    (2026, 'Chrome Legends Autographs', 'CLA-AM', 'archie-manning', 'Archie Manning', 'New Orleans Saints', false)
    (2026, 'Chrome Legends Autographs', 'CLA-BE', 'boomer-esiason', 'Boomer Esiason', 'Cincinnati Bengals', false)
    (2026, 'Chrome Legends Autographs', 'CLA-BG', 'bob-griese', 'Bob Griese', 'Miami Dolphins', false)
    (2026, 'Chrome Legends Autographs', 'CLA-BJ', 'bo-jackson', 'Bo Jackson', 'Las Vegas Raiders', false)
    (2026, 'Chrome Legends Autographs', 'CLA-BK', 'bernie-kosar', 'Bernie Kosar', 'Cleveland Browns', false)
    (2026, 'Chrome Legends Autographs', 'CLA-BS', 'barry-sanders', 'Barry Sanders', 'Detroit Lions', false)
    (2026, 'Chrome Legends Autographs', 'CLA-BW', 'brian-westbrook', 'Brian Westbrook', 'Philadelphia Eagles', false)
    (2026, 'Chrome Legends Autographs', 'CLA-DB', 'dez-bryant', 'Dez Bryant', 'Dallas Cowboys', false)
    (2026, 'Chrome Legends Autographs', 'CLA-DEH', 'deangelo-hall', 'DeAngelo Hall', 'Washington Commanders', false)
    (2026, 'Chrome Legends Autographs', 'CLA-DH', 'dante-hall', 'Dante Hall', 'Kansas City Chiefs', false)
    (2026, 'Chrome Legends Autographs', 'CLA-DM', 'demarco-murray', 'DeMarco Murray', 'Dallas Cowboys', false)
    (2026, 'Chrome Legends Autographs', 'CLA-DR', 'darrelle-revis', 'Darrelle Revis', 'New York Jets', false)
    (2026, 'Chrome Legends Autographs', 'CLA-EA', 'eric-allen', 'Eric Allen', 'Philadelphia Eagles', false)
    (2026, 'Chrome Legends Autographs', 'CLA-ED', 'eric-dickerson', 'Eric Dickerson', 'Los Angeles Rams', false)
    (2026, 'Chrome Legends Autographs', 'CLA-EM', 'eli-manning', 'Eli Manning', 'New York Giants', false)
    (2026, 'Chrome Legends Autographs', 'CLA-FG', 'frank-gore', 'Frank Gore', 'San Francisco 49ers', false)
    (2026, 'Chrome Legends Autographs', 'CLA-HL', 'howie-long', 'Howie Long', 'Las Vegas Raiders', false)
    (2026, 'Chrome Legends Autographs', 'CLA-JE', 'john-elway', 'John Elway', 'Denver Broncos', false)
    (2026, 'Chrome Legends Autographs', 'CLA-JM', 'jim-mcmahon', 'Jim McMahon', 'Chicago Bears', false)
    (2026, 'Chrome Legends Autographs', 'CLA-JR', 'jerry-rice', 'Jerry Rice', 'San Francisco 49ers', false)
    (2026, 'Chrome Legends Autographs', 'CLA-JRI', 'john-riggins', 'John Riggins', 'Washington Commanders', false)
    (2026, 'Chrome Legends Autographs', 'CLA-JT', 'joe-thomas', 'Joe Thomas', 'Cleveland Browns', false)
    (2026, 'Chrome Legends Autographs', 'CLA-KC', 'kam-chancellor', 'Kam Chancellor', 'Seattle Seahawks', false)
    (2026, 'Chrome Legends Autographs', 'CLA-KW', 'kurt-warner', 'Kurt Warner', 'Arizona Cardinals', false)
    (2026, 'Chrome Legends Autographs', 'CLA-LB', 'leroy-butler', 'LeRoy Butler', 'Green Bay Packers', false)
    (2026, 'Chrome Legends Autographs', 'CLA-LM', 'lesean-mccoy', 'LeSean McCoy', 'Buffalo Bills', false)
    (2026, 'Chrome Legends Autographs', 'CLA-MA', 'mike-alstott', 'Mike Alstott', 'Tampa Bay Buccaneers', false)
    (2026, 'Chrome Legends Autographs', 'CLA-MJ', 'maurice-jones-drew', 'Maurice Jones-Drew', 'Jacksonville Jaguars', false)
    (2026, 'Chrome Legends Autographs', 'CLA-MV', 'michael-vick', 'Michael Vick', 'Atlanta Falcons', false)
    (2026, 'Chrome Legends Autographs', 'CLA-PM', 'peyton-manning', 'Peyton Manning', 'Indianapolis Colts', false)
    (2026, 'Chrome Legends Autographs', 'CLA-RG', 'rob-gronkowski', 'Rob Gronkowski', 'New England Patriots', false)
    (2026, 'Chrome Legends Autographs', 'CLA-RL', 'ray-lewis', 'Ray Lewis', 'Baltimore Ravens', false)
    (2026, 'Chrome Legends Autographs', 'CLA-RM', 'randy-moss', 'Randy Moss', 'Minnesota Vikings', false)
    (2026, 'Chrome Legends Autographs', 'CLA-RS', 'richard-sherman', 'Richard Sherman', 'Seattle Seahawks', false)
    (2026, 'Chrome Legends Autographs', 'CLA-RW', 'rod-woodson', 'Rod Woodson', 'Pittsburgh Steelers', false)
    (2026, 'Chrome Legends Autographs', 'CLA-SA', 'steve-atwater', 'Steve Atwater', 'Denver Broncos', false)
    (2026, 'Chrome Legends Autographs', 'CLA-SS', 'sterling-sharpe', 'Sterling Sharpe', 'Green Bay Packers', false)
    (2026, 'Chrome Legends Autographs', 'CLA-TB', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2026, 'Chrome Legends Autographs', 'CLA-TG', 'tony-gonzalez', 'Tony Gonzalez', 'Atlanta Falcons', false)
    (2026, 'Chrome Legends Autographs', 'CLA-TP', 'troy-polamalu', 'Troy Polamalu', 'Pittsburgh Steelers', false)
    (2026, 'Chrome Legends Autographs', 'CLA-TS', 'terrell-suggs', 'Terrell Suggs', 'Baltimore Ravens', false)
    (2026, 'Chrome Legends Autographs', 'CLA-TT', 'thurman-thomas', 'Thurman Thomas', 'Buffalo Bills', false)
    (2026, 'Chrome Legends Autographs', 'CLA-WM', 'warren-moon', 'Warren Moon', 'Tennessee Titans', false)
    (2026, 'Chrome Legends Autographs', 'CLA-WP', 'william-perry', 'William Perry', 'Chicago Bears', false)
    (2026, 'Chrome Legends Autographs', 'CLA-WS', 'warren-sapp', 'Warren Sapp', 'Tampa Bay Buccaneers', false)
    (2026, 'Chromographs', 'CG-AJ', 'aaron-jones-sr', 'Aaron Jones Sr.', 'Minnesota Vikings', false)
    (2026, 'Chromographs', 'CG-AK', 'alvin-kamara', 'Alvin Kamara', 'New Orleans Saints', false)
    (2026, 'Chromographs', 'CG-AR', 'aaron-rodgers', 'Aaron Rodgers', 'Pittsburgh Steelers', false)
    (2026, 'Chromographs', 'CG-AS', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2026, 'Chromographs', 'CG-BH', 'breece-hall', 'Breece Hall', 'New York Jets', false)
    (2026, 'Chromographs', 'CG-BP', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Chromographs', 'CG-BT', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2026, 'Chromographs', 'CG-CL', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2026, 'Chromographs', 'CG-CT', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Chromographs', 'CG-DL', 'drake-london', 'Drake London', 'Atlanta Falcons', false)
    (2026, 'Chromographs', 'CG-DS', 'deebo-samuel', 'Deebo Samuel', 'Washington Commanders', false)
    (2026, 'Chromographs', 'CG-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, 'Chromographs', 'CG-FM', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Chromographs', 'CG-JB', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Chromographs', 'CG-JJ', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2026, 'Chromographs', 'CG-JL', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Chromographs', 'CG-JT', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2026, 'Chromographs', 'CG-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2026, 'Chromographs', 'CG-MC', 'maxx-crosby', 'Maxx Crosby', 'Las Vegas Raiders', false)
    (2026, 'Chromographs', 'CG-ML', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Chromographs', 'CG-MS', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2026, 'Chromographs', 'CG-NCO', 'nico-collins', 'Nico Collins', 'Houston Texans', false)
    (2026, 'Chromographs', 'CG-TS', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Chromographs', 'CG-ZF', 'zay-flowers', 'Zay Flowers', 'Baltimore Ravens', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2026, 'Base Variation Autographs', 'Standard Autograph', null, true, true)
    (2026, 'Base Variation Autographs', 'Refractor', 499, false, true)
    (2026, 'Base Variation Autographs', 'Magenta Refractor', 399, false, true)
    (2026, 'Base Variation Autographs', 'Magenta Wave Refractor', 399, false, true)
    (2026, 'Base Variation Autographs', 'Magenta Lava Refractor', 399, false, true)
    (2026, 'Base Variation Autographs', 'Yellow Wave Refractor', 275, false, true)
    (2026, 'Base Variation Autographs', 'Lavender Refractor', 299, false, true)
    (2026, 'Base Variation Autographs', 'Lavender Wave Refractor', 299, false, true)
    (2026, 'Base Variation Autographs', 'Pink Refractor', 250, false, true)
    (2026, 'Base Variation Autographs', 'Pink Lava Refractor', 250, false, true)
    (2026, 'Base Variation Autographs', 'Lavender Lava Refractor', 299, false, true)
    (2026, 'Base Variation Autographs', 'Pink Wave Refractor', 250, false, true)
    (2026, 'Base Variation Autographs', 'Yellow Refractor', 275, false, true)
    (2026, 'Base Variation Autographs', 'Yellow Lava Refractor', 275, false, true)
    (2026, 'Base Variation Autographs', 'Aqua Wave Refractor', 199, false, true)
    (2026, 'Base Variation Autographs', 'Aqua Refractor', 199, false, true)
    (2026, 'Base Variation Autographs', 'Aqua Lava Refractor', 199, false, true)
    (2026, 'Base Variation Autographs', 'Blue Wave Refractor', 150, false, true)
    (2026, 'Base Variation Autographs', 'Blue Refractor', 150, false, true)
    (2026, 'Base Variation Autographs', 'Blue Lava Refractor', 150, false, true)
    (2026, 'Base Variation Autographs', 'Green Lava Refractor', 99, false, true)
    (2026, 'Base Variation Autographs', 'Green Refractor', 99, false, true)
    (2026, 'Base Variation Autographs', 'Green Geometric Refractor', 99, false, true)
    (2026, 'Base Variation Autographs', 'Green Wave Refractor', 99, false, true)
    (2026, 'Base Variation Autographs', 'Purple Wave Refractor', 75, false, true)
    (2026, 'Base Variation Autographs', 'Purple Refractor', 75, false, true)
    (2026, 'Base Variation Autographs', 'Purple Geometric Refractor', 75, false, true)
    (2026, 'Base Variation Autographs', 'Purple Lava Refractor', 75, false, true)
    (2026, 'Base Variation Autographs', 'Gold Wave Refractor', 50, false, true)
    (2026, 'Base Variation Autographs', 'Gold Refractor', 50, false, true)
    (2026, 'Base Variation Autographs', 'Gold Lava Refractor', 50, false, true)
    (2026, 'Base Variation Autographs', 'Gold Geometric Refractor', 50, false, true)
    (2026, 'Base Variation Autographs', 'White Refractor', 30, false, true)
    (2026, 'Base Variation Autographs', 'Orange Lava Refractor', 25, false, true)
    (2026, 'Base Variation Autographs', 'Orange Wave Refractor', 25, false, true)
    (2026, 'Base Variation Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2026, 'Base Variation Autographs', 'Orange Refractor', 25, false, true)
    (2026, 'Base Variation Autographs', 'Black Geometric Refractor', 10, false, true)
    (2026, 'Base Variation Autographs', 'Black Refractor', 10, false, true)
    (2026, 'Base Variation Autographs', 'Black Wave Refractor', 10, false, true)
    (2026, 'Base Variation Autographs', 'Black Lava Refractor', 10, false, true)
    (2026, 'Base Variation Autographs', 'Red Geometric Refractor', 5, false, true)
    (2026, 'Base Variation Autographs', 'Red Wave Refractor', 5, false, true)
    (2026, 'Base Variation Autographs', 'Red Refractor', 5, false, true)
    (2026, 'Base Variation Autographs', 'Red Lava Refractor', 5, false, true)
    (2026, 'Base Variation Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2026, 'Base Variation Autographs', 'SuperFractor', 1, false, true)
    (2026, 'Chrome Legends Autographs', 'Standard Autograph', 99, true, true)
    (2026, 'Chrome Legends Autographs', 'Gold Refractor', 50, false, true)
    (2026, 'Chrome Legends Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2026, 'Chrome Legends Autographs', 'Orange Refractor', 25, false, true)
    (2026, 'Chrome Legends Autographs', 'Black Geometric Refractor', 10, false, true)
    (2026, 'Chrome Legends Autographs', 'Black Refractor', 10, false, true)
    (2026, 'Chrome Legends Autographs', 'Red Geometric Refractor', 5, false, true)
    (2026, 'Chrome Legends Autographs', 'Red Refractor', 5, false, true)
    (2026, 'Chrome Legends Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2026, 'Chrome Legends Autographs', 'SuperFractor', 1, false, true)
    (2026, 'Chromographs', 'Standard Autograph', 50, true, true)
    (2026, 'Chromographs', 'Gold Refractor', 50, false, true)
    (2026, 'Chromographs', 'Orange Refractor', 25, false, true)
    (2026, 'Chromographs', 'Orange Geometric Refractor', 25, false, true)
    (2026, 'Chromographs', 'Black Geometric Refractor', 10, false, true)
    (2026, 'Chromographs', 'Black Refractor', 10, false, true)
    (2026, 'Chromographs', 'Red Refractor', 5, false, true)
    (2026, 'Chromographs', 'Red Geometric Refractor', 5, false, true)
    (2026, 'Chromographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2026, 'Chromographs', 'SuperFractor', 1, false, true);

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
