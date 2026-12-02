-- Football inserts batch 2 of 16. Run the whole file at once.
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
    (2025, 'Chrome Legends Autographs', 'CLA-AG', 'aj-green', 'A.J. Green', 'Cincinnati Bengals', false)
    (2025, 'Chrome Legends Autographs', 'CLA-AP', 'adrian-peterson', 'Adrian Peterson', 'Minnesota Vikings', false)
    (2025, 'Chrome Legends Autographs', 'CLA-BU', 'brian-urlacher', 'Brian Urlacher', 'Chicago Bears', false)
    (2025, 'Chrome Legends Autographs', 'CLA-CC', 'cris-carter', 'Cris Carter', 'Minnesota Vikings', false)
    (2025, 'Chrome Legends Autographs', 'CLA-CJ', 'chris-johnson', 'Chris Johnson', 'Tennessee Titans', false)
    (2025, 'Chrome Legends Autographs', 'CLA-DB', 'drew-brees', 'Drew Brees', 'New Orleans Saints', false)
    (2025, 'Chrome Legends Autographs', 'CLA-DF', 'dan-fouts', 'Dan Fouts', 'San Diego Chargers', false)
    (2025, 'Chrome Legends Autographs', 'CLA-DM', 'dan-marino', 'Dan Marino', 'Miami Dolphins', false)
    (2025, 'Chrome Legends Autographs', 'CLA-EJ', 'edgerrin-james', 'Edgerrin James', 'Indianapolis Colts', false)
    (2025, 'Chrome Legends Autographs', 'CLA-ER', 'ed-reed', 'Ed Reed', 'Baltimore Ravens', false)
    (2025, 'Chrome Legends Autographs', 'CLA-FT', 'fred-taylor', 'Fred Taylor', 'Jacksonville Jaguars', false)
    (2025, 'Chrome Legends Autographs', 'CLA-GB', 'gilbert-brown', 'Gilbert Brown', 'Green Bay Packers', false)
    (2025, 'Chrome Legends Autographs', 'CLA-HD', 'hugh-douglas', 'Hugh Douglas', 'Philadelphia Eagles', false)
    (2025, 'Chrome Legends Autographs', 'CLA-JC', 'josh-cribbs', 'Josh Cribbs', 'Cleveland Browns', false)
    (2025, 'Chrome Legends Autographs', 'CLA-JK', 'jim-kelly', 'Jim Kelly', 'Buffalo Bills', false)
    (2025, 'Chrome Legends Autographs', 'CLA-JL', 'jamal-lewis', 'Jamal Lewis', 'Baltimore Ravens', false)
    (2025, 'Chrome Legends Autographs', 'CLA-JP', 'julius-peppers', 'Julius Peppers', 'Carolina Panthers', false)
    (2025, 'Chrome Legends Autographs', 'CLA-JWI', 'jason-witten', 'Jason Witten', 'Dallas Cowboys', false)
    (2025, 'Chrome Legends Autographs', 'CLA-MF', 'marshall-faulk', 'Marshall Faulk', 'St. Louis Rams', false)
    (2025, 'Chrome Legends Autographs', 'CLA-MS', 'marcus-stroud', 'Marcus Stroud', 'Jacksonville Jaguars', false)
    (2025, 'Chrome Legends Autographs', 'CLA-NS', 'ndamukong-suh', 'Ndamukong Suh', 'Detroit Lions', false)
    (2025, 'Chrome Legends Autographs', 'CLA-PPR', 'peerless-price', 'Peerless Price', 'Buffalo Bills', false)
    (2025, 'Chrome Legends Autographs', 'CLA-TB', 'tom-brady', 'Tom Brady', 'Tampa Bay Buccaneers', false)
    (2025, 'Chrome Legends Autographs', 'CLA-TBR', 'tim-brown', 'Tim Brown', 'Oakland Raiders', false)
    (2025, 'Chrome Legends Autographs', 'CLA-TD', 'terrell-davis', 'Terrell Davis', 'Denver Broncos', false)
    (2025, 'Chrome Legends Autographs', 'CLA-TR', 'tony-romo', 'Tony Romo', 'Dallas Cowboys', false)
    (2025, 'Chrome Legends Autographs', 'CLA-VD', 'vernon-davis', 'Vernon Davis', 'San Francisco 49ers', false)
    (2025, 'Chrome Legends Autographs', 'CLA-VW', 'vince-wilfork', 'Vince Wilfork', 'New England Patriots', false)
    (2025, 'Chromographs', 'CG-AJ', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Chromographs', 'CG-BB', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'Chromographs', 'CG-BN', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Chromographs', 'CG-CL', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, 'Chromographs', 'CG-CS', 'cj-stroud', 'C.J. Stroud', 'Houston Texans', false)
    (2025, 'Chromographs', 'CG-CW', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Chromographs', 'CG-CWA', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Chromographs', 'CG-DM', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, 'Chromographs', 'CG-DP', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2025, 'Chromographs', 'CG-JA', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Chromographs', 'CG-JC0', 'james-cook', 'James Cook', 'Buffalo Bills', false)
    (2025, 'Chromographs', 'CG-JD', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Chromographs', 'CG-JDA', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Chromographs', 'CG-JJ', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Chromographs', 'CG-JSN', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2025, 'Chromographs', 'CG-JWA', 'jaylen-waddle', 'Jaylen Waddle', 'Miami Dolphins', false)
    (2025, 'Chromographs', 'CG-KJ', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2025, 'Chromographs', 'CG-ME', 'mike-evans', 'Mike Evans', 'Tampa Bay Buccaneers', false)
    (2025, 'Chromographs', 'CG-MGA', 'myles-garrett', 'Myles Garrett', 'Cleveland Browns', false)
    (2025, 'Chromographs', 'CG-MGO', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Chromographs', 'CG-PN', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Chromographs', 'CG-RJH', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2025, 'Chromographs', 'CG-TJW', 'tj-watt', 'T.J. Watt', 'Pittsburgh Steelers', false)
    (2025, 'Chromographs', 'CG-TWA', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Dual Autographs', 'DA-AK', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Dual Autographs', 'DA-AK', 'jim-kelly', 'Jim Kelly', 'Buffalo Bills', false)
    (2025, 'Dual Autographs', 'DA-BJ', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2025, 'Dual Autographs', 'DA-BJ', 'isaiah-bond', 'Isaiah Bond', 'Cleveland Browns', false)
    (2025, 'Dual Autographs', 'DA-BW', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'Dual Autographs', 'DA-BW', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Dual Autographs', 'DA-FB', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2025, 'Dual Autographs', 'DA-FB', 'jerome-bettis', 'Jerome Bettis', 'Pittsburgh Steelers', false)
    (2025, 'Dual Autographs', 'DA-GE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Dual Autographs', 'DA-GE', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Dual Autographs', 'DA-HB', 'pat-bryant', 'Pat Bryant', 'Denver Broncos', false)
    (2025, 'Dual Autographs', 'DA-HB', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2025, 'Dual Autographs', 'DA-HH', 'tre-harris', 'Tre Harris III', 'Los Angeles Chargers', false)
    (2025, 'Dual Autographs', 'DA-HH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Dual Autographs', 'DA-HMA', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, 'Dual Autographs', 'DA-HMA', 'treveyon-henderson', 'Treveyon Henderson', 'New England Patriots', false)
    (2025, 'Dual Autographs', 'DA-IE', 'bucky-irving', 'Bucky Irving', 'Tampa Bay Buccaneers', false)
    (2025, 'Dual Autographs', 'DA-IE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Dual Autographs', 'DA-JS', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Dual Autographs', 'DA-JS', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Dual Autographs', 'DA-LP', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'Dual Autographs', 'DA-LP', 'george-pickens', 'George Pickens', 'Dallas Cowboys', false)
    (2025, 'Dual Autographs', 'DA-NA', 'davante-adams', 'Davante Adams', 'Los Angeles Rams', false)
    (2025, 'Dual Autographs', 'DA-NA', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Dual Autographs', 'DA-SD', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Dual Autographs', 'DA-SD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Fanatical', 'FF-1', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Fanatical', 'FF-2', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Fanatical', 'FF-3', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Fanatical', 'FF-4', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Fanatical', 'FF-5', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Fanatical', 'FF-6', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Fanatical', 'FF-7', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'Fanatical', 'FF-8', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Fanatical', 'FF-9', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2025, 'Fanatical', 'FF-10', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Fanatical', 'FF-11', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Fanatical', 'FF-12', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Fanatical', 'FF-13', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Fanatical', 'FF-14', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Fanatical', 'FF-15', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Fanatical', 'FF-16', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2025, 'Fanatical', 'FF-17', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Fanatical', 'FF-18', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Fanatical', 'FF-19', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Fanatical', 'FF-20', 'tom-brady', 'Tom Brady', 'Tampa Bay Buccaneers', false)
    (2025, 'Fanatical', 'FF-21', 'myles-garrett', 'Myles Garrett', 'Cleveland Browns', false)
    (2025, 'Fanatical', 'FF-22', 'maxx-crosby', 'Maxx Crosby', 'Las Vegas Raiders', false)
    (2025, 'Fanatical', 'FF-23', 'micah-parsons', 'Micah Parsons', 'Green Bay Packers', false)
    (2025, 'Fanatical', 'FF-24', 'aidan-hutchinson', 'Aidan Hutchinson', 'Detroit Lions', false)
    (2025, 'Fanatical', 'FF-25', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2025, 'Fanatical', 'FF-26', 'aaron-rodgers', 'Aaron Rodgers', 'Pittsburgh Steelers', false)
    (2025, 'Fanatical', 'FF-27', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2025, 'Fanatical', 'FF-28', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2025, 'Fanatical', 'FF-29', 'travis-kelce', 'Travis Kelce', 'Kansas City Chiefs', false)
    (2025, 'Fanatical', 'FF-30', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-ASHTON-JEANTY', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-BEN-ROETHLISBERGER', 'ben-roethlisberger', 'Ben Roethlisberger', 'Pittsburgh Steelers', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-BO-NIX', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-BROCK-PURDY', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-BRYCE-YOUNG', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-CALEB-WILLIAMS', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-CALVIN-RIDLEY', 'calvin-ridley', 'Calvin Ridley', 'Tennessee Titans', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-CEEDEE-LAMB', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-CHARLES-WOODSON', 'charles-woodson', 'Charles Woodson', 'Green Bay Packers', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-CJ-STROUD', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-DALTON-KINCAID', 'dalton-kincaid', 'Dalton Kincaid', 'Buffalo Bills', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-DAN-MARINO', 'dan-marino', 'Dan Marino', 'Miami Dolphins', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-DAVANTE-ADAMS', 'davante-adams', 'Davante Adams', 'Los Angeles Rams', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-DRAKE-MAYE', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-EMEKA-EGBUKA', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-GARRETT-WILSON', 'garrett-wilson', 'Garrett Wilson', 'New York Jets', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JAHMYR-GIBBS', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JALEN-HURTS', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JAXON-SMITH-NJIGBA', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JAXSON-DART', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JAYDEN-DANIELS', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JOE-BURROW-JAMARR-CHASE', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JOE-BURROW-JAMARR-CHASE', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JONATHAN-TAYLOR', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JUSTIN-HERBERT', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-JUSTIN-JEFFERSON', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-KYLER-MURRAY', 'kyler-murray', 'Kyler Murray', 'Arizona Cardinals', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-MICHAEL-PENIX-JR', 'michael-penix-jr', 'Michael Penix Jr.', 'Atlanta Falcons', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-QUINSHON-JUDKINS', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-RICKY-WILLIAMS', 'ricky-williams', 'Ricky Williams', 'New Orleans Saints', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-TREVOR-LAWRENCE', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-XAVIER-WORTHY', 'xavier-worthy', 'Xavier Worthy', 'Kansas City Chiefs', false)
    (2025, 'Fanatics Authentics Redemption', 'NNO-ZAY-FLOWERS', 'zay-flowers', 'Zay Flowers', 'Baltimore Ravens', false)
    (2025, 'First Year Fabric', 'FYF-AC', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2025, 'First Year Fabric', 'FYF-AJ', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'First Year Fabric', 'FYF-CL', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, 'First Year Fabric', 'FYF-CS', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'First Year Fabric', 'FYF-CW', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'First Year Fabric', 'FYF-DG', 'dillon-gabriel', 'Dillon Gabriel', 'Cleveland Browns', false)
    (2025, 'First Year Fabric', 'FYF-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'First Year Fabric', 'FYF-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'First Year Fabric', 'FYF-JR', 'jalen-royals', 'Jalen Royals', 'Kansas City Chiefs', false)
    (2025, 'First Year Fabric', 'FYF-KJ', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2025, 'First Year Fabric', 'FYF-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'First Year Fabric', 'FYF-MG', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'First Year Fabric', 'FYF-OH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'First Year Fabric', 'FYF-RH', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2025, 'First Year Fabric', 'FYF-TH', 'tre-harris', 'Tre Harris III', 'Los Angeles Chargers', false)
    (2025, 'First Year Fabric', 'FYF-THE', 'treveyon-henderson', 'Treveyon Henderson', 'New England Patriots', false)
    (2025, 'First Year Fabric', 'FYF-TS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2025, 'First Year Fabric', 'FYF-TW', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'First Year Fabric', 'FYF-WH', 'will-howard', 'Will Howard', 'Pittsburgh Steelers', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2025, 'Chrome Legends Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Chrome Legends Autographs', 'Gold Refractor', 50, false, true)
    (2025, 'Chrome Legends Autographs', 'Orange Refractor', 25, false, true)
    (2025, 'Chrome Legends Autographs', 'Black Refractor', 10, false, true)
    (2025, 'Chrome Legends Autographs', 'Red Refractor', 5, false, true)
    (2025, 'Chrome Legends Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Chrome Legends Autographs', 'Gold Geometric Refractor', 50, false, true)
    (2025, 'Chrome Legends Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2025, 'Chrome Legends Autographs', 'Black Geometric Refractor', 10, false, true)
    (2025, 'Chrome Legends Autographs', 'Red Geometric Refractor', 5, false, true)
    (2025, 'Chrome Legends Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2025, 'Chromographs', 'Standard Autograph', null, true, true)
    (2025, 'Chromographs', 'Orange Refractor', 25, false, true)
    (2025, 'Chromographs', 'Black Refractor', 10, false, true)
    (2025, 'Chromographs', 'Red Refractor', 5, false, true)
    (2025, 'Chromographs', 'SuperFractor', 1, false, true)
    (2025, 'Chromographs', 'Orange Geometric Refractor', 25, false, true)
    (2025, 'Chromographs', 'Black Geometric Refractor', 10, false, true)
    (2025, 'Chromographs', 'Red Geometric Refractor', 5, false, true)
    (2025, 'Chromographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2025, 'Dual Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Dual Autographs', 'Gold Refractor', 50, false, true)
    (2025, 'Dual Autographs', 'Orange Refractor', 25, false, true)
    (2025, 'Dual Autographs', 'Black Refractor', 10, false, true)
    (2025, 'Dual Autographs', 'Red Refractor', 5, false, true)
    (2025, 'Dual Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Dual Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2025, 'Dual Autographs', 'Black Geometric Refractor', 10, false, true)
    (2025, 'Dual Autographs', 'Red Geometric Refractor', 5, false, true)
    (2025, 'Dual Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2025, 'Fanatical', 'Standard', null, true, false)
    (2025, 'Fanatical', 'SuperFractor', 1, false, false)
    (2025, 'Fanatics Authentics Redemption', 'Standard', null, true, false)
    (2025, 'First Year Fabric', 'Standard', null, true, false)
    (2025, 'First Year Fabric', 'Green Refractor', 99, false, false)
    (2025, 'First Year Fabric', 'Gold Refractor', 50, false, false)
    (2025, 'First Year Fabric', 'Orange Refractor', 25, false, false)
    (2025, 'First Year Fabric', 'Red Refractor', 5, false, false)
    (2025, 'First Year Fabric', 'SuperFractor', 1, false, false);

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
