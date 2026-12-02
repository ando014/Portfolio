-- Football inserts batch 7 of 16. Run the whole file at once.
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
    (2025, 'Rookies Autographs', 'RA-AC', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2025, 'Rookies Autographs', 'RA-AJ', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Rookies Autographs', 'RA-AW', 'antwane-wells-jr', 'Antwane Wells Jr.', 'New York Giants', false)
    (2025, 'Rookies Autographs', 'RA-BCO', 'brady-cook', 'Brady Cook', 'New York Jets', false)
    (2025, 'Rookies Autographs', 'RA-BM', 'benjamin-morrison', 'Benjamin Morrison', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookies Autographs', 'RA-BS', 'brashard-smith', 'Brashard Smith', 'Kansas City Chiefs', false)
    (2025, 'Rookies Autographs', 'RA-BT', 'bhayshul-tuten', 'Bhayshul Tuten', 'Jacksonville Jaguars', false)
    (2025, 'Rookies Autographs', 'RA-CL', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, 'Rookies Autographs', 'RA-CS', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Rookies Autographs', 'RA-CWA', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Rookies Autographs', 'RA-DB', 'denzel-burke', 'Denzel Burke', 'Arizona Cardinals', false)
    (2025, 'Rookies Autographs', 'RA-DE', 'donovan-edwards', 'Donovan Edwards', 'New York Jets', false)
    (2025, 'Rookies Autographs', 'RA-DG', 'dj-giddens', 'DJ Giddens', 'Indianapolis Colts', false)
    (2025, 'Rookies Autographs', 'RA-DGA', 'dillon-gabriel', 'Dillon Gabriel', 'Cleveland Browns', false)
    (2025, 'Rookies Autographs', 'RA-DH', 'derrick-harmon', 'Derrick Harmon', 'Pittsburgh Steelers', false)
    (2025, 'Rookies Autographs', 'RA-DN', 'devin-neal', 'Devin Neal', 'New Orleans Saints', false)
    (2025, 'Rookies Autographs', 'RA-DP', 'darien-porter', 'Darien Porter', 'Las Vegas Raiders', false)
    (2025, 'Rookies Autographs', 'RA-DS', 'danny-stutsman', 'Danny Stutsman', 'New Orleans Saints', false)
    (2025, 'Rookies Autographs', 'RA-DSA', 'dylan-sampson', 'Dylan Sampson', 'Cleveland Browns', false)
    (2025, 'Rookies Autographs', 'RA-DTH', 'donte-thornton-jr', 'Dont''e Thornton Jr.', 'Las Vegas Raiders', false)
    (2025, 'Rookies Autographs', 'RA-DW', 'deone-walker', 'Deone Walker', 'Buffalo Bills', false)
    (2025, 'Rookies Autographs', 'RA-EA', 'elijah-arroyo', 'Elijah Arroyo', 'Seattle Seahawks', false)
    (2025, 'Rookies Autographs', 'RA-EAY', 'elic-ayomanor', 'Elic Ayomanor', 'Tennessee Titans', false)
    (2025, 'Rookies Autographs', 'RA-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookies Autographs', 'RA-EJ', 'emery-jones-jr', 'Emery Jones Jr.', 'Baltimore Ravens', false)
    (2025, 'Rookies Autographs', 'RA-GH', 'gunnar-helm', 'Gunnar Helm', 'Tennessee Titans', false)
    (2025, 'Rookies Autographs', 'RA-HF', 'harold-fannin-jr', 'Harold Fannin Jr.', 'Cleveland Browns', false)
    (2025, 'Rookies Autographs', 'RA-IBO', 'isaiah-bond', 'Isaiah Bond', 'Cleveland Browns', false)
    (2025, 'Rookies Autographs', 'RA-ITS', 'isaac-teslaa', 'Isaac TeSlaa', 'Detroit Lions', false)
    (2025, 'Rookies Autographs', 'RA-JB', 'jandae-barron', 'Jandae Barron', 'Denver Broncos', false)
    (2025, 'Rookies Autographs', 'RA-JBE', 'jack-bech', 'Jack Bech', 'Las Vegas Raiders', false)
    (2025, 'Rookies Autographs', 'RA-JC', 'jihaad-campbell', 'Jihaad Campbell', 'Philadelphia Eagles', false)
    (2025, 'Rookies Autographs', 'RA-JCM', 'jacory-croskey-merritt', 'Jacory Croskey-Merritt', 'Washington Commanders', false)
    (2025, 'Rookies Autographs', 'RA-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Rookies Autographs', 'RA-JH', 'jackson-hawes', 'Jackson Hawes', 'Buffalo Bills', false)
    (2025, 'Rookies Autographs', 'RA-JHI', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2025, 'Rookies Autographs', 'RA-JJ', 'jordan-james', 'Jordan James', 'San Francisco 49ers', false)
    (2025, 'Rookies Autographs', 'RA-JR', 'jaylen-reed', 'Jaylen Reed', 'Houston Texans', false)
    (2025, 'Rookies Autographs', 'RA-JRO', 'jalen-royals', 'Jalen Royals', 'Kansas City Chiefs', false)
    (2025, 'Rookies Autographs', 'RA-JS', 'jonah-savaiinaea', 'Jonah Savaiinaea', 'Miami Dolphins', false)
    (2025, 'Rookies Autographs', 'RA-JSA', 'jack-sawyer', 'Jack Sawyer', 'Pittsburgh Steelers', false)
    (2025, 'Rookies Autographs', 'RA-JT', 'jt-tuimoloau', 'JT Tuimoloau', 'Indianapolis Colts', false)
    (2025, 'Rookies Autographs', 'RA-JW', 'jalon-walker', 'Jalon Walker', 'Atlanta Falcons', false)
    (2025, 'Rookies Autographs', 'RA-KB', 'kelvin-banks-jr', 'Kelvin Banks Jr.', 'New Orleans Saints', false)
    (2025, 'Rookies Autographs', 'RA-KJ', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2025, 'Rookies Autographs', 'RA-KMU', 'kalel-mullings', 'Kalel Mullings', 'Tennessee Titans', false)
    (2025, 'Rookies Autographs', 'RA-KP', 'kaden-prather', 'Kaden Prather', 'Buffalo Bills', false)
    (2025, 'Rookies Autographs', 'RA-KW', 'kevin-winston-jr', 'Kevin Winston Jr.', 'Tennessee Titans', false)
    (2025, 'Rookies Autographs', 'RA-KYM', 'kyle-monangai', 'Kyle Monangai', 'Chicago Bears', false)
    (2025, 'Rookies Autographs', 'RA-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'Rookies Autographs', 'RA-LEA', 'lequint-allen', 'LeQuint Allen', 'Jacksonville Jaguars', false)
    (2025, 'Rookies Autographs', 'RA-LJ', 'landon-jackson', 'Landon Jackson', 'Buffalo Bills', false)
    (2025, 'Rookies Autographs', 'RA-MG', 'mike-green', 'Mike Green', 'Baltimore Ravens', false)
    (2025, 'Rookies Autographs', 'RA-MGO', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Rookies Autographs', 'RA-MGR', 'mason-graham', 'Mason Graham', 'Cleveland Browns', false)
    (2025, 'Rookies Autographs', 'RA-MS', 'malaki-starks', 'Malaki Starks', 'Baltimore Ravens', false)
    (2025, 'Rookies Autographs', 'RA-MT', 'mason-taylor', 'Mason Taylor', 'New York Jets', false)
    (2025, 'Rookies Autographs', 'RA-MW', 'mykel-williams', 'Mykel Williams', 'San Francisco 49ers', false)
    (2025, 'Rookies Autographs', 'RA-NE', 'nick-emmanwori', 'Nick Emmanwori', 'Seattle Seahawks', false)
    (2025, 'Rookies Autographs', 'RA-NS', 'nic-scourton', 'Nic Scourton', 'Carolina Panthers', false)
    (2025, 'Rookies Autographs', 'RA-OG', 'ollie-gordon-ii', 'Ollie Gordon II', 'Miami Dolphins', false)
    (2025, 'Rookies Autographs', 'RA-OH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Rookies Autographs', 'RA-PM', 'phil-mafah', 'Phil Mafah', 'Dallas Cowboys', false)
    (2025, 'Rookies Autographs', 'RA-PU', 'princely-umanmielen', 'Princely Umanmielen', 'Carolina Panthers', false)
    (2025, 'Rookies Autographs', 'RA-QJ', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2025, 'Rookies Autographs', 'RA-QR', 'quincy-riley', 'Quincy Riley', 'New Orleans Saints', false)
    (2025, 'Rookies Autographs', 'RA-RH', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2025, 'Rookies Autographs', 'RA-RL', 'riley-leonard', 'Riley Leonard', 'Indianapolis Colts', false)
    (2025, 'Rookies Autographs', 'RA-SC', 'sebastian-castro', 'Sebastian Castro', 'Pittsburgh Steelers', false)
    (2025, 'Rookies Autographs', 'RA-SH', 'seth-henigan', 'Seth Henigan', 'Jacksonville Jaguars', false)
    (2025, 'Rookies Autographs', 'RA-SR', 'shavon-revel-jr', 'Shavon Revel Jr.', 'Dallas Cowboys', false)
    (2025, 'Rookies Autographs', 'RA-SS', 'shemar-stewart', 'Shemar Stewart', 'Cincinnati Bengals', false)
    (2025, 'Rookies Autographs', 'RA-SSA', 'shedeur-sanders', 'Shedeur Sanders', 'Cleveland Browns', false)
    (2025, 'Rookies Autographs', 'RA-SW', 'savion-williams', 'Savion Williams', 'Green Bay Packers', false)
    (2025, 'Rookies Autographs', 'RA-TA', 'trey-amos', 'Trey Amos', 'Washington Commanders', false)
    (2025, 'Rookies Autographs', 'RA-TB', 'tyler-booker', 'Tyler Booker', 'Dallas Cowboys', false)
    (2025, 'Rookies Autographs', 'RA-TF', 'tai-felton', 'Tai Felton', 'Minnesota Vikings', false)
    (2025, 'Rookies Autographs', 'RA-TFE', 'terrance-ferguson', 'Terrance Ferguson', 'Los Angeles Rams', false)
    (2025, 'Rookies Autographs', 'RA-TH', 'tre-harris', 'Tre Harris III', 'Los Angeles Chargers', false)
    (2025, 'Rookies Autographs', 'RA-THE', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2025, 'Rookies Autographs', 'RA-THU', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Rookies Autographs', 'RA-TJ', 'tez-johnson', 'Tez Johnson', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookies Autographs', 'RA-TM', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Rookies Autographs', 'RA-TR', 'tate-ratledge', 'Tate Ratledge', 'Detroit Lions', false)
    (2025, 'Rookies Autographs', 'RA-TRHU', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Rookies Autographs', 'RA-TW', 'tyleik-williams', 'Tyleik Williams', 'Detroit Lions', false)
    (2025, 'Rookies Autographs', 'RA-TWA', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Rookies Autographs', 'RA-TYS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2025, 'Rookies Autographs', 'RA-WC', 'will-campbell', 'Will Campbell', 'New England Patriots', false)
    (2025, 'Rookies Autographs', 'RA-WH', 'will-howard', 'Will Howard', 'Pittsburgh Steelers', false)
    (2025, 'Rookies Autographs', 'RA-WJ', 'will-johnson', 'Will Johnson', 'Arizona Cardinals', false)
    (2025, 'Rookies Autographs', 'RA-WMA', 'woody-marks', 'Woody Marks', 'Houston Texans', false)
    (2025, 'Rookies Autographs', 'RA-WN', 'walter-nolen', 'Walter Nolen', 'Arizona Cardinals', false)
    (2025, 'Rookies Autographs', 'RA-XW', 'xavier-watts', 'Xavier Watts', 'Atlanta Falcons', false)
    (2025, 'Shadow Etch', 'SE-1', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2025, 'Shadow Etch', 'SE-2', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Shadow Etch', 'SE-3', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'Shadow Etch', 'SE-4', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Shadow Etch', 'SE-5', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Shadow Etch', 'SE-6', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2025, 'Shadow Etch', 'SE-7', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Shadow Etch', 'SE-8', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Shadow Etch', 'SE-9', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Shadow Etch', 'SE-10', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2025, 'Shadow Etch', 'SE-11', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2025, 'Shadow Etch', 'SE-12', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2025, 'Shadow Etch', 'SE-13', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Shadow Etch', 'SE-14', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Shadow Etch', 'SE-15', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2025, 'Shadow Etch', 'SE-16', 'breece-hall', 'Breece Hall', 'New York Jets', false)
    (2025, 'Shadow Etch', 'SE-17', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2025, 'Shadow Etch', 'SE-18', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Shadow Etch', 'SE-19', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2025, 'Shadow Etch', 'SE-20', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Shadow Etch', 'SE-21', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Shadow Etch', 'SE-22', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'Shadow Etch', 'SE-23', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'Shadow Etch', 'SE-24', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2025, 'Shadow Etch', 'SE-25', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Shadow Etch', 'SE-26', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2025, 'Shadow Etch', 'SE-27', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Shadow Etch', 'SE-28', 'travis-kelce', 'Travis Kelce', 'Kansas City Chiefs', false)
    (2025, 'Shadow Etch', 'SE-29', 'trey-mcbride', 'Trey McBride', 'Arizona Cardinals', false)
    (2025, 'Shadow Etch', 'SE-30', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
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
    (2025, 'Tecmo Super Bowl', 'TECMO-25', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2025, 'Rookies Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Rookies Autographs', 'Refractor', 499, false, true)
    (2025, 'Rookies Autographs', 'Magenta Refractor', 399, false, true)
    (2025, 'Rookies Autographs', 'Magenta Lava Refractor', 399, false, true)
    (2025, 'Rookies Autographs', 'Teal Refractor', 299, false, true)
    (2025, 'Rookies Autographs', 'Teal Lava Refractor', 299, false, true)
    (2025, 'Rookies Autographs', 'Yellow Refractor', 275, false, true)
    (2025, 'Rookies Autographs', 'Yellow Lava Refractor', 275, false, true)
    (2025, 'Rookies Autographs', 'Pink Refractor', 250, false, true)
    (2025, 'Rookies Autographs', 'Pink Lava Refractor', 250, false, true)
    (2025, 'Rookies Autographs', 'Aqua Refractor', 199, false, true)
    (2025, 'Rookies Autographs', 'Aqua Lava Refractor', 199, false, true)
    (2025, 'Rookies Autographs', 'Blue Refractor', 150, false, true)
    (2025, 'Rookies Autographs', 'Blue Lava Refractor', 150, false, true)
    (2025, 'Rookies Autographs', 'Green Refractor', 99, false, true)
    (2025, 'Rookies Autographs', 'Green Lava Refractor', 99, false, true)
    (2025, 'Rookies Autographs', 'Purple Refractor', 75, false, true)
    (2025, 'Rookies Autographs', 'Purple Lava Refractor', 75, false, true)
    (2025, 'Rookies Autographs', 'Gold Refractor', 50, false, true)
    (2025, 'Rookies Autographs', 'Gold Lava Refractor', 50, false, true)
    (2025, 'Rookies Autographs', 'Gold Wave Refractor', 50, false, true)
    (2025, 'Rookies Autographs', 'White Refractor', 30, false, true)
    (2025, 'Rookies Autographs', 'Orange Refractor', 25, false, true)
    (2025, 'Rookies Autographs', 'Orange Lava Refractor', 25, false, true)
    (2025, 'Rookies Autographs', 'Orange Wave Refractor', 25, false, true)
    (2025, 'Rookies Autographs', 'First Day Issue', 14, false, true)
    (2025, 'Rookies Autographs', 'Black Refractor', 10, false, true)
    (2025, 'Rookies Autographs', 'Black Lava Refractor', 10, false, true)
    (2025, 'Rookies Autographs', 'Black Wave Refractor', 10, false, true)
    (2025, 'Rookies Autographs', 'Red Refractor', 5, false, true)
    (2025, 'Rookies Autographs', 'Red Lava Refractor', 5, false, true)
    (2025, 'Rookies Autographs', 'Red Wave Refractor', 5, false, true)
    (2025, 'Rookies Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Rookies Autographs', 'Green Geometric Refractor', 99, false, true)
    (2025, 'Rookies Autographs', 'Purple Geometric Refractor', 75, false, true)
    (2025, 'Rookies Autographs', 'Gold Geometric Refractor', 50, false, true)
    (2025, 'Rookies Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2025, 'Rookies Autographs', 'Black Geometric Refractor', 10, false, true)
    (2025, 'Rookies Autographs', 'Red Geometric Refractor', 5, false, true)
    (2025, 'Rookies Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2025, 'Shadow Etch', 'Standard', null, true, false)
    (2025, 'Shadow Etch', 'Gold Refractor', 50, false, false)
    (2025, 'Shadow Etch', 'Orange Refractor', 25, false, false)
    (2025, 'Shadow Etch', 'Black Refractor', 10, false, false)
    (2025, 'Shadow Etch', 'Red Refractor', 5, false, false)
    (2025, 'Shadow Etch', 'SuperFractor', 1, false, false)
    (2025, 'Tecmo Super Bowl Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Tecmo Super Bowl Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Tecmo Super Bowl', 'Standard', null, true, false)
    (2025, 'Tecmo Super Bowl', 'SuperFractor', 1, false, false);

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
