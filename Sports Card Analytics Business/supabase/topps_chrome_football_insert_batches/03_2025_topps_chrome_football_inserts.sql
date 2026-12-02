-- Football inserts batch 3 of 16. Run the whole file at once.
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
    (2025, 'Fortune 15', 'F15-1', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Fortune 15', 'F15-2', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Fortune 15', 'F15-3', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Fortune 15', 'F15-4', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Fortune 15', 'F15-5', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Fortune 15', 'F15-6', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Fortune 15', 'F15-7', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Fortune 15', 'F15-8', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'Fortune 15', 'F15-9', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'Fortune 15', 'F15-10', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2025, 'Fortune 15', 'F15-11', 'micah-parsons', 'Micah Parsons', 'Green Bay Packers', false)
    (2025, 'Fortune 15', 'F15-12', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Fortune 15', 'F15-13', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2025, 'Fortune 15', 'F15-14', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Fortune 15', 'F15-15', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2025, 'Fortune 15', 'F15-16', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Fortune 15', 'F15-17', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2025, 'Fortune 15', 'F15-18', 'jj-mccarthy', 'J.J. McCarthy', 'Minnesota Vikings', false)
    (2025, 'Fortune 15', 'F15-19', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Fortune 15', 'F15-20', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Fortune 15', 'F15-21', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Fortune 15', 'F15-22', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Fortune 15', 'F15-23', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Fortune 15', 'F15-24', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Fortune 15', 'F15-25', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Fortune 15', 'F15-26', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2025, 'Fortune 15', 'F15-27', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Fortune 15', 'F15-28', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'Fortune 15', 'F15-29', 'jacory-croskey-merritt', 'Jacory Croskey-Merritt', 'Washington Commanders', false)
    (2025, 'Fortune 15', 'F15-30', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Fortune 15', 'F15-31', 'ray-lewis', 'Ray Lewis', 'Baltimore Ravens', false)
    (2025, 'Fortune 15', 'F15-32', 'lawrence-taylor', 'Lawrence Taylor', 'New York Giants', false)
    (2025, 'Fortune 15', 'F15-33', 'peyton-manning', 'Peyton Manning', 'Denver Broncos', false)
    (2025, 'Fortune 15', 'F15-34', 'walter-payton', 'Walter Payton', 'Chicago Bears', false)
    (2025, 'Fortune 15', 'F15-35', 'tom-brady', 'Tom Brady', 'Tampa Bay Buccaneers', false)
    (2025, 'Future Stars Autographs', 'FSA-BB', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'Future Stars Autographs', 'FSA-BI', 'bucky-irving', 'Bucky Irving', 'Tampa Bay Buccaneers', false)
    (2025, 'Future Stars Autographs', 'FSA-BN', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Future Stars Autographs', 'FSA-BY', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2025, 'Future Stars Autographs', 'FSA-CB', 'chase-brown', 'Chase Brown', 'Cincinnati Bengals', false)
    (2025, 'Future Stars Autographs', 'FSA-CD', 'cooper-dejean', 'Cooper Dejean', 'Philadelphia Eagles', false)
    (2025, 'Future Stars Autographs', 'FSA-CS', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2025, 'Future Stars Autographs', 'FSA-CW', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Future Stars Autographs', 'FSA-DA', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2025, 'Future Stars Autographs', 'FSA-DM', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, 'Future Stars Autographs', 'FSA-JD', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Future Stars Autographs', 'FSA-JG', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Future Stars Autographs', 'FSA-JMC', 'jalen-mcmillan', 'Jalen McMillan', 'Tampa Bay Buccaneers', false)
    (2025, 'Future Stars Autographs', 'FSA-JV', 'jared-verse', 'Jared Verse', 'Los Angeles Rams', false)
    (2025, 'Future Stars Autographs', 'FSA-JW', 'jaylen-wright', 'Jaylen Wright', 'Miami Dolphins', false)
    (2025, 'Future Stars Autographs', 'FSA-KC', 'keon-coleman', 'Keon Coleman', 'Buffalo Bills', false)
    (2025, 'Future Stars Autographs', 'FSA-KH', 'kyle-hamilton', 'Kyle Hamilton', 'Baltimore Ravens', false)
    (2025, 'Future Stars Autographs', 'FSA-LM', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2025, 'Future Stars Autographs', 'FSA-MH', 'marvin-harrison-jr', 'Marvin Harrison Jr.', 'Arizona Cardinals', false)
    (2025, 'Future Stars Autographs', 'FSA-MN', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2025, 'Future Stars Autographs', 'FSA-PN', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Future Stars Autographs', 'FSA-PS', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2025, 'Future Stars Autographs', 'FSA-RP', 'ricky-pearsall', 'Ricky Pearsall', 'San Francisco 49ers', false)
    (2025, 'Future Stars Autographs', 'FSA-TB', 'trey-benson', 'Trey Benson', 'Arizona Cardinals', false)
    (2025, 'Future Stars Autographs', 'FSA-TJ', 'theo-johnson', 'Theo Johnson', 'New York Giants', false)
    (2025, 'Future Stars', 'FS-1', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Future Stars', 'FS-2', 'rome-odunze', 'Rome Odunze', 'Chicago Bears', false)
    (2025, 'Future Stars', 'FS-3', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2025, 'Future Stars', 'FS-4', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2025, 'Future Stars', 'FS-5', 'xavier-worthy', 'Xavier Worthy', 'Kansas City Chiefs', false)
    (2025, 'Future Stars', 'FS-6', 'marvin-harrison-jr', 'Marvin Harrison Jr.', 'Arizona Cardinals', false)
    (2025, 'Future Stars', 'FS-7', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, 'Future Stars', 'FS-8', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2025, 'Future Stars', 'FS-9', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Future Stars', 'FS-10', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Future Stars', 'FS-11', 'bucky-irving', 'Bucky Irving', 'Tampa Bay Buccaneers', false)
    (2025, 'Future Stars', 'FS-12', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2025, 'Future Stars', 'FS-13', 'chase-brown', 'Chase Brown', 'Cincinnati Bengals', false)
    (2025, 'Future Stars', 'FS-14', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Future Stars', 'FS-15', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Future Stars', 'FS-16', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2025, 'Future Stars', 'FS-17', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2025, 'Future Stars', 'FS-18', 'jj-mccarthy', 'J.J. McCarthy', 'Minnesota Vikings', false)
    (2025, 'Future Stars', 'FS-19', 'michael-penix-jr', 'Michael Penix Jr.', 'Atlanta Falcons', false)
    (2025, 'Future Stars', 'FS-20', 'cooper-dejean', 'Cooper Dejean', 'Philadelphia Eagles', false)
    (2025, 'Future Stars', 'FS-21', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'Future Stars', 'FS-22', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2025, 'Future Stars', 'FS-23', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Future Stars', 'FS-24', 'jared-verse', 'Jared Verse', 'Los Angeles Rams', false)
    (2025, 'Future Stars', 'FS-25', 'jalen-carter', 'Jalen Carter', 'Philadelphia Eagles', false)
    (2025, 'Game Genies', 'GG-1', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Game Genies', 'GG-2', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2025, 'Game Genies', 'GG-3', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Game Genies', 'GG-4', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Game Genies', 'GG-5', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Game Genies', 'GG-6', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Game Genies', 'GG-7', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Game Genies', 'GG-8', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Game Genies', 'GG-9', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'Game Genies', 'GG-10', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Game Genies', 'GG-11', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2025, 'Game Genies', 'GG-12', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Game Genies', 'GG-13', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Game Genies', 'GG-14', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Game Genies', 'GG-15', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Game Genies', 'GG-16', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Game Genies', 'GG-17', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Game Genies', 'GG-18', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Game Genies', 'GG-19', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Game Genies', 'GG-20', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Game Genies', 'GG-21', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Game Genies', 'GG-22', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2025, 'Game Genies', 'GG-23', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Game Genies', 'GG-24', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2025, 'Game Genies', 'GG-25', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-AG', 'antonio-gates', 'Antonio Gates', 'San Diego Chargers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-AJ', 'andre-johnson', 'Andre Johnson', 'Houston Texans', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-BC', 'bill-cowher', 'Bill Cowher', 'Pittsburgh Steelers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-BF', 'brett-favre', 'Brett Favre', 'Green Bay Packers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-BS', 'barry-sanders', 'Barry Sanders', 'Detroit Lions', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-BY', 'bryant-young', 'Bryant Young', 'San Francisco 49ers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-CW', 'charles-woodson', 'Charles Woodson', 'Oakland Raiders', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-DP', 'drew-pearson', 'Drew Pearson', 'Dallas Cowboys', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-DR', 'darrelle-revis', 'Darrelle Revis', 'New York Jets', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-DW', 'demarcus-ware', 'DeMarcus Ware', 'Dallas Cowboys', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-EA', 'eric-allen', 'Eric Allen', 'Philadelphia Eagles', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-IB', 'isaac-bruce', 'Isaac Bruce', 'St. Louis Rams', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-JA', 'jared-allen', 'Jared Allen', 'Minnesota Vikings', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-JE', 'john-elway', 'John Elway', 'Denver Broncos', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-JK', 'joe-klecko', 'Joe Klecko', 'New York Jets', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-LB', 'leroy-butler', 'LeRoy Butler', 'Green Bay Packers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-MS', 'michael-strahan', 'Michael Strahan', 'New York Giants', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-PM', 'peyton-manning', 'Peyton Manning', 'Indianapolis Colts', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-RB', 'ronde-barber', 'Ronde Barber', 'Tampa Bay Buccaneers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-RL', 'ray-lewis', 'Ray Lewis', 'Baltimore Ravens', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-RM', 'randy-moss', 'Randy Moss', 'Minnesota Vikings', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-RS', 'richard-seymour', 'Richard Seymour', 'New England Patriots', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-SS', 'sterling-sharpe', 'Sterling Sharpe', 'Green Bay Packers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-TA', 'troy-aikman', 'Troy Aikman', 'Dallas Cowboys', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-TO', 'terrell-owens', 'Terrell Owens', 'Philadelphia Eagles', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-TP', 'troy-polamalu', 'Troy Polamalu', 'Pittsburgh Steelers', false)
    (2025, 'Hall of Chrome Autographs', 'HOCA-ZT', 'zach-thomas', 'Zach Thomas', 'Miami Dolphins', false)
    (2025, 'Helix', 'HX-1', 'tom-brady', 'Tom Brady', 'Tampa Bay Buccaneers', false)
    (2025, 'Helix', 'HX-2', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Helix', 'HX-3', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Helix', 'HX-4', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Helix', 'HX-5', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Helix', 'HX-6', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Helix', 'HX-7', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'Helix', 'HX-8', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Helix', 'HX-9', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Helix', 'HX-10', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Helix', 'HX-11', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Helix', 'HX-12', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2025, 'Helix', 'HX-13', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Helix', 'HX-14', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Helix', 'HX-15', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'Helix', 'HX-16', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2025, 'Helix', 'HX-17', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Helix', 'HX-18', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Helix', 'HX-19', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Helix', 'HX-20', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Helix', 'HX-21', 'aaron-rodgers', 'Aaron Rodgers', 'Pittsburgh Steelers', false)
    (2025, 'Helix', 'HX-22', 'jj-mccarthy', 'J.J. McCarthy', 'Minnesota Vikings', false)
    (2025, 'Helix', 'HX-23', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Helix', 'HX-24', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Helix', 'HX-25', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Helix', 'HX-26', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Helix', 'HX-27', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2025, 'Helix', 'HX-28', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2025, 'Helix', 'HX-29', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2025, 'Helix', 'HX-30', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Hidden Gems Emerald Green', 'HG-1', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Hidden Gems Emerald Green', 'HG-2', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Hidden Gems Emerald Green', 'HG-4', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Hidden Gems Emerald Green', 'HG-5', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Kaiju', 'KAI-1', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2025, 'Kaiju', 'KAI-2', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Kaiju', 'KAI-3', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Kaiju', 'KAI-4', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Kaiju', 'KAI-5', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Kaiju', 'KAI-6', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Kaiju', 'KAI-7', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Kaiju', 'KAI-8', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Kaiju', 'KAI-9', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Kaiju', 'KAI-10', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2025, 'Fortune 15', 'Standard', null, true, false)
    (2025, 'Fortune 15', 'Refractor', null, false, false)
    (2025, 'Fortune 15', 'X-Fractor', null, false, false)
    (2025, 'Fortune 15', 'Yellow Refractor', 275, false, false)
    (2025, 'Fortune 15', 'Pink Refractor', 250, false, false)
    (2025, 'Fortune 15', 'Aqua Refractor', 199, false, false)
    (2025, 'Fortune 15', 'Blue Refractor', 150, false, false)
    (2025, 'Fortune 15', 'Green Refractor', 99, false, false)
    (2025, 'Fortune 15', 'Gold Refractor', 50, false, false)
    (2025, 'Fortune 15', 'Orange Refractor', 25, false, false)
    (2025, 'Fortune 15', 'Red Refractor', 5, false, false)
    (2025, 'Fortune 15', 'SuperFractor', 1, false, false)
    (2025, 'Future Stars Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Future Stars Autographs', 'Gold Refractor', 50, false, true)
    (2025, 'Future Stars Autographs', 'Orange Refractor', 25, false, true)
    (2025, 'Future Stars Autographs', 'Black Refractor', 10, false, true)
    (2025, 'Future Stars Autographs', 'Red Refractor', 5, false, true)
    (2025, 'Future Stars Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Future Stars Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2025, 'Future Stars Autographs', 'Black Geometric Refractor', 10, false, true)
    (2025, 'Future Stars Autographs', 'Red Geometric Refractor', 5, false, true)
    (2025, 'Future Stars Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2025, 'Future Stars', 'Standard', null, true, false)
    (2025, 'Future Stars', 'Refractor', null, false, false)
    (2025, 'Future Stars', 'X-Fractor', null, false, false)
    (2025, 'Future Stars', 'Yellow Refractor', 275, false, false)
    (2025, 'Future Stars', 'Pink Refractor', 250, false, false)
    (2025, 'Future Stars', 'Aqua Refractor', 199, false, false)
    (2025, 'Future Stars', 'Blue Refractor', 150, false, false)
    (2025, 'Future Stars', 'Green Refractor', 99, false, false)
    (2025, 'Future Stars', 'Gold Refractor', 50, false, false)
    (2025, 'Future Stars', 'Orange Refractor', 25, false, false)
    (2025, 'Future Stars', 'Red Refractor', 5, false, false)
    (2025, 'Future Stars', 'SuperFractor', 1, false, false)
    (2025, 'Game Genies', 'Standard', null, true, false)
    (2025, 'Game Genies', 'SuperFractor', 1, false, false)
    (2025, 'Hall of Chrome Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Hall of Chrome Autographs', 'Gold Refractor', 50, false, true)
    (2025, 'Hall of Chrome Autographs', 'Orange Refractor', 25, false, true)
    (2025, 'Hall of Chrome Autographs', 'Black Refractor', 10, false, true)
    (2025, 'Hall of Chrome Autographs', 'Red Refractor', 5, false, true)
    (2025, 'Hall of Chrome Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Hall of Chrome Autographs', 'Gold Geometric Refractor', 50, false, true)
    (2025, 'Hall of Chrome Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2025, 'Hall of Chrome Autographs', 'Black Geometric Refractor', 10, false, true)
    (2025, 'Hall of Chrome Autographs', 'Red Geometric Refractor', 5, false, true)
    (2025, 'Hall of Chrome Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2025, 'Helix', 'Standard', null, true, false)
    (2025, 'Helix', 'SuperFractor', 1, false, false)
    (2025, 'Hidden Gems Emerald Green', 'Standard', null, true, false)
    (2025, 'Hidden Gems Emerald Green', 'Citrine Orange', 10, false, false)
    (2025, 'Hidden Gems Emerald Green', 'Alexandrite Blue', 5, false, false)
    (2025, 'Hidden Gems Emerald Green', 'Painite Red', 1, false, false)
    (2025, 'Kaiju', 'Standard', null, true, false)
    (2025, 'Kaiju', 'SuperFractor', 1, false, false);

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
