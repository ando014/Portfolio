-- Football inserts batch 15 of 16. Run the whole file at once.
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
    (2026, 'Rookie Variation Autographs', 'RRA-AA', 'aaron-anderson', 'Aaron Anderson', 'Cleveland Browns', false)
    (2026, 'Rookie Variation Autographs', 'RRA-AH', 'anthony-hill-jr', 'Anthony Hill Jr.', 'Tennessee Titans', false)
    (2026, 'Rookie Variation Autographs', 'RRA-AK', 'athan-kaliakmanis', 'Athan Kaliakmanis', 'Washington Commanders', false)
    (2026, 'Rookie Variation Autographs', 'RRA-AR', 'adam-randall', 'Adam Randall', 'Baltimore Ravens', false)
    (2026, 'Rookie Variation Autographs', 'RRA-AS', 'anthony-smith', 'Anthony Smith', 'Dallas Cowboys', false)
    (2026, 'Rookie Variation Autographs', 'RRA-BM', 'blake-miller', 'Blake Miller', 'Detroit Lions', false)
    (2026, 'Rookie Variation Autographs', 'RRA-CA', 'cyrus-allen', 'Cyrus Allen', 'Kansas City Chiefs', false)
    (2026, 'Rookie Variation Autographs', 'RRA-CB', 'chase-bisontis', 'Chase Bisontis', 'Arizona Cardinals', false)
    (2026, 'Rookie Variation Autographs', 'RRA-CC', 'caden-curry', 'Caden Curry', 'Indianapolis Colts', false)
    (2026, 'Rookie Variation Autographs', 'RRA-CT', 'caleb-tiernan', 'Caleb Tiernan', 'Minnesota Vikings', false)
    (2026, 'Rookie Variation Autographs', 'RRA-DJ', 'domani-jackson', 'Domani Jackson', 'Green Bay Packers', false)
    (2026, 'Rookie Variation Autographs', 'RRA-DL', 'deontae-lawson', 'Deontae Lawson', 'Philadelphia Eagles', false)
    (2026, 'Rookie Variation Autographs', 'RRA-DPO', 'dangelo-ponds', 'D''Angelo Ponds', 'New York Jets', false)
    (2026, 'Rookie Variation Autographs', 'RRA-EH', 'emmanuel-henderson-jr', 'Emmanuel Henderson Jr.', 'Seattle Seahawks', false)
    (2026, 'Rookie Variation Autographs', 'RRA-EP', 'ephesians-prysock', 'Ephesians Prysock', 'San Francisco 49ers', false)
    (2026, 'Rookie Variation Autographs', 'RRA-IW', 'isaiah-world', 'Isaiah World', 'Los Angeles Chargers', false)
    (2026, 'Rookie Variation Autographs', 'RRA-JC', 'josh-cuevas', 'Josh Cuevas', 'Baltimore Ravens', false)
    (2026, 'Rookie Variation Autographs', 'RRA-JD', 'jalon-daniels', 'Jalon Daniels', 'Tampa Bay Buccaneers', false)
    (2026, 'Rookie Variation Autographs', 'RRA-JE', 'jack-endries', 'Jack Endries', 'Cincinnati Bengals', false)
    (2026, 'Rookie Variation Autographs', 'RRA-JK', 'jalon-kilgore', 'Jalon Kilgore', 'Buffalo Bills', false)
    (2026, 'Rookie Variation Autographs', 'RRA-JR', 'joe-royer', 'Joe Royer', 'Cleveland Browns', false)
    (2026, 'Rookie Variation Autographs', 'RRA-JS', 'jake-slaughter', 'Jake Slaughter', 'Los Angeles Chargers', false)
    (2026, 'Rookie Variation Autographs', 'RRA-JT', 'jmari-taylor', 'J''Mari Taylor', 'Jacksonville Jaguars', false)
    (2026, 'Rookie Variation Autographs', 'RRA-KC', 'kevin-coleman-jr', 'Kevin Coleman Jr.', 'Miami Dolphins', false)
    (2026, 'Rookie Variation Autographs', 'RRA-LA', 'luke-altmyer', 'Luke Altmyer', 'Detroit Lions', false)
    (2026, 'Rookie Variation Autographs', 'RRA-LB', 'lewis-bond', 'Lewis Bond', 'Houston Texans', false)
    (2026, 'Rookie Variation Autographs', 'RRA-LMC', 'lake-mcree', 'Lake McRee', 'Pittsburgh Steelers', false)
    (2026, 'Rookie Variation Autographs', 'RRA-LO', 'lt-overton', 'LT Overton', 'Dallas Cowboys', false)
    (2026, 'Rookie Variation Autographs', 'RRA-MF', 'monroe-freeling', 'Monroe Freeling', 'Carolina Panthers', false)
    (2026, 'Rookie Variation Autographs', 'RRA-MM', 'miller-moss', 'Miller Moss', 'Chicago Bears', false)
    (2026, 'Rookie Variation Autographs', 'RRA-MMU', 'malik-muhammad', 'Malik Muhammad', 'Chicago Bears', false)
    (2026, 'Rookie Variation Autographs', 'RRA-MT', 'michael-trigg', 'Michael Trigg', 'Dallas Cowboys', false)
    (2026, 'Rookie Variation Autographs', 'RRA-NW', 'noah-whittington', 'Noah Whittington', 'Houston Texans', false)
    (2026, 'Rookie Variation Autographs', 'RRA-OD', 'oscar-delp', 'Oscar Delp', 'New Orleans Saints', false)
    (2026, 'Rookie Variation Autographs', 'RRA-RH', 'roman-hemby', 'Roman Hemby', 'Las Vegas Raiders', false)
    (2026, 'Rookie Variation Autographs', 'RRA-RHJ', 'robert-henry-jr', 'Robert Henry Jr.', 'Washington Commanders', false)
    (2026, 'Rookie Variation Autographs', 'RRA-SF', 'spencer-fano', 'Spencer Fano', 'Cleveland Browns', false)
    (2026, 'Rookie Variation Autographs', 'RRA-SM', 'seth-mcgowan', 'Seth McGowan', 'Indianapolis Colts', false)
    (2026, 'Rookie Variation Autographs', 'RRA-TK', 'tanner-koziol', 'Tanner Koziol', 'Jacksonville Jaguars', false)
    (2026, 'Rookie Variation Autographs', 'RRA-TK3', 'tim-keenan-iii', 'Tim Keenan III', 'Los Angeles Rams', false)
    (2026, 'Rookie Variation Autographs', 'RRA-TY', 'taurean-york', 'Taurean York', 'Denver Broncos', false)
    (2026, 'Rookie Variation Autographs', 'RRA-ZD', 'zane-durant', 'Zane Durant', 'Buffalo Bills', false)
    (2026, 'Rookie Variation Autographs', 'RRA-ZW', 'zakee-wheatley', 'Zakee Wheatley', 'Carolina Panthers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-AH', 'aj-haulcy', 'A.J. Haulcy', 'Indianapolis Colts', false)
    (2026, 'Rookie Variation Autographs', 'RVA-AM', 'akheem-mesidor', 'Akheem Mesidor', 'Los Angeles Chargers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-AR', 'albert-regis', 'Albert Regis', 'Jacksonville Jaguars', false)
    (2026, 'Rookie Variation Autographs', 'RVA-ARE', 'arvell-reese', 'Arvell Reese', 'New York Giants', false)
    (2026, 'Rookie Variation Autographs', 'RVA-AT', 'avieon-terrell', 'Avieon Terrell', 'Atlanta Falcons', false)
    (2026, 'Rookie Variation Autographs', 'RVA-AW', 'antonio-williams', 'Antonio Williams', 'Washington Commanders', false)
    (2026, 'Rookie Variation Autographs', 'RVA-BC', 'brandon-cisse', 'Brandon Cisse', 'Green Bay Packers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-BL', 'bryce-lance', 'Bryce Lance', 'New Orleans Saints', false)
    (2026, 'Rookie Variation Autographs', 'RVA-BM', 'behren-morton', 'Behren Morton', 'New England Patriots', false)
    (2026, 'Rookie Variation Autographs', 'RVA-BT', 'brenen-thompson', 'Brenen Thompson', 'Los Angeles Chargers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CA', 'cj-allen', 'CJ Allen', 'Indianapolis Colts', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CB', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CBA', 'caleb-banks', 'Caleb Banks', 'Minnesota Vikings', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CBE', 'chris-bell', 'Chris Bell', 'Miami Dolphins', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CBZ', 'chris-brazzell-ii', 'Chris Brazzell II', 'Carolina Panthers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CD', 'caleb-downs', 'Caleb Downs', 'Dallas Cowboys', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CDO', 'caleb-douglas', 'Caleb Douglas', 'Miami Dolphins', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CH', 'cashius-howell', 'Cashius Howell', 'Cincinnati Bengals', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CHO', 'colton-hood', 'Colton Hood', 'New York Giants', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CJD', 'cj-daniels', 'CJ Daniels', 'Los Angeles Rams', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CK', 'cade-klubnik', 'Cade Klubnik', 'New York Jets', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CL', 'caleb-lomu', 'Caleb Lomu', 'New England Patriots', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CMI', 'christen-miller', 'Christen Miller', 'New Orleans Saints', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CP', 'cole-payton', 'Cole Payton', 'Philadelphia Eagles', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CT', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Rookie Variation Autographs', 'RVA-CY', 'colbie-young', 'Colbie Young', 'Cincinnati Bengals', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DA', 'drew-allar', 'Drew Allar', 'Pittsburgh Steelers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DB', 'denzel-boston', 'Denzel Boston', 'Cleveland Browns', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DBA', 'david-bailey', 'David Bailey', 'New York Jets', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DBT', 'dallen-bentley', 'Dallen Bentley', 'Denver Broncos', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DBU', 'deion-burks', 'Deion Burks', 'Indianapolis Colts', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DC', 'demond-claiborne', 'Demond Claiborne', 'Minnesota Vikings', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DD', 'dani-dennis-sutton', 'Dani Dennis-Sutton', 'Green Bay Packers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DE', 'daylen-everette', 'Daylen Everette', 'Pittsburgh Steelers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DI', 'davison-igbinosun', 'Davison Igbinosun', 'Buffalo Bills', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DM', 'derrick-moore', 'Derrick Moore', 'Detroit Lions', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DS', 'dezhaun-stribling', 'De''Zhaun Stribling', 'San Francisco 49ers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-DT', 'dillon-thieneman', 'Dillon Thieneman', 'Chicago Bears', false)
    (2026, 'Rookie Variation Autographs', 'RVA-EJ', 'emmett-johnson', 'Emmett Johnson', 'Kansas City Chiefs', false)
    (2026, 'Rookie Variation Autographs', 'RVA-EM', 'emmanuel-mcneil-warren', 'Emmanuel McNeil-Warren', 'Cleveland Browns', false)
    (2026, 'Rookie Variation Autographs', 'RVA-ER', 'eli-raridon', 'Eli Raridon', 'New England Patriots', false)
    (2026, 'Rookie Variation Autographs', 'RVA-ES', 'elijah-sarratt', 'Elijah Sarratt', 'Baltimore Ravens', false)
    (2026, 'Rookie Variation Autographs', 'RVA-FM', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Rookie Variation Autographs', 'RVA-FMA', 'francis-mauigoa', 'Francis Mauigoa', 'New York Giants', false)
    (2026, 'Rookie Variation Autographs', 'RVA-GB', 'germie-bernard', 'Germie Bernard', 'Pittsburgh Steelers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-GN', 'garrett-nussmeier', 'Garrett Nussmeier', 'Kansas City Chiefs', false)
    (2026, 'Rookie Variation Autographs', 'RVA-GS', 'genesis-smith', 'Genesis Smith', 'Los Angeles Chargers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-HP', 'harold-perkins-jr', 'Harold Perkins Jr.', 'Atlanta Falcons', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JB', 'jaishawn-barham', 'Jaishawn Barham', 'Dallas Cowboys', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JCA', 'josh-cameron', 'Josh Cameron', 'Jacksonville Jaguars', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JG', 'jake-golday', 'Jake Golday', 'Minnesota Vikings', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JJ', 'justin-joly', 'Justin Joly', 'Denver Broncos', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JKL', 'jakobi-lane', 'Ja''Kobi Lane', 'Baltimore Ravens', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JL', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JM', 'jermod-mccoy', 'Jermod McCoy', 'Las Vegas Raiders', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JP', 'jadarian-price', 'Jadarian Price', 'Seattle Seahawks', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JR', 'jacob-rodriguez', 'Jacob Rodriguez', 'Miami Dolphins', false)
    (2026, 'Rookie Variation Autographs', 'RVA-JT', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KA', 'keith-abney-ii', 'Keith Abney II', 'Detroit Lions', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KAL', 'kaytron-allen', 'Kaytron Allen', 'Washington Commanders', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KB', 'kaelon-black', 'Kaelon Black', 'San Francisco 49ers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KC', 'kc-concepcion', 'KC Concepcion', 'Cleveland Browns', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KF', 'keldric-faulk', 'Keldric Faulk', 'Tennessee Titans', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KL', 'kendrick-law', 'Kendrick Law', 'Detroit Lions', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KM', 'kayden-mcdonald', 'Kayden McDonald', 'Houston Texans', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KR', 'keylan-rutledge', 'Keylan Rutledge', 'Houston Texans', false)
    (2026, 'Rookie Variation Autographs', 'RVA-KS', 'kenyon-sadiq', 'Kenyon Sadiq', 'New York Jets', false)
    (2026, 'Rookie Variation Autographs', 'RVA-MD', 'mansoor-delane', 'Mansoor Delane', 'Kansas City Chiefs', false)
    (2026, 'Rookie Variation Autographs', 'RVA-MF', 'malachi-fields', 'Malachi Fields', 'New York Giants', false)
    (2026, 'Rookie Variation Autographs', 'RVA-MK', 'marlin-klein', 'Marlin Klein', 'Houston Texans', false)
    (2026, 'Rookie Variation Autographs', 'RVA-MKL', 'max-klare', 'Max Klare', 'Los Angeles Rams', false)
    (2026, 'Rookie Variation Autographs', 'RVA-ML', 'malachi-lawrence', 'Malachi Lawrence', 'Dallas Cowboys', false)
    (2026, 'Rookie Variation Autographs', 'RVA-MLE', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Rookie Variation Autographs', 'RVA-MW', 'mike-washington-jr', 'Mike Washington Jr.', 'Las Vegas Raiders', false)
    (2026, 'Rookie Variation Autographs', 'RVA-NB', 'nate-boerkircher', 'Nate Boerkircher', 'Jacksonville Jaguars', false)
    (2026, 'Rookie Variation Autographs', 'RVA-NS', 'nick-singleton', 'Nick Singleton', 'Tennessee Titans', false)
    (2026, 'Rookie Variation Autographs', 'RVA-PW', 'peter-woods', 'Peter Woods', 'Kansas City Chiefs', false)
    (2026, 'Rookie Variation Autographs', 'RVA-RB', 'rueben-bain-jr', 'Rueben Bain Jr.', 'Tampa Bay Buccaneers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-RH', 'romello-height', 'Romello Height', 'San Francisco 49ers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-RV', 'reggie-virgil', 'Reggie Virgil', 'Arizona Cardinals', false)
    (2026, 'Rookie Variation Autographs', 'RVA-SB', 'skyler-bell', 'Skyler Bell', 'Buffalo Bills', false)
    (2026, 'Rookie Variation Autographs', 'RVA-SR', 'sam-roush', 'Sam Roush', 'Chicago Bears', false)
    (2026, 'Rookie Variation Autographs', 'RVA-SS', 'sonny-styles', 'Sonny Styles', 'Washington Commanders', false)
    (2026, 'Rookie Variation Autographs', 'RVA-TD', 'tacario-davis', 'Tacario Davis', 'Cincinnati Bengals', false)
    (2026, 'Rookie Variation Autographs', 'RVA-TG', 'taylen-green', 'Taylen Green', 'Cleveland Browns', false)
    (2026, 'Rookie Variation Autographs', 'RVA-TH', 'ted-hurst', 'Ted Hurst', 'Tampa Bay Buccaneers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-TP', 'tj-parker', 'T.J. Parker', 'Buffalo Bills', false)
    (2026, 'Rookie Variation Autographs', 'RVA-TS', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Rookie Variation Autographs', 'RVA-WL', 'will-lee-iii', 'Will Lee III', 'Carolina Panthers', false)
    (2026, 'Rookie Variation Autographs', 'RVA-ZB', 'zachariah-branch', 'Zachariah Branch', 'Atlanta Falcons', false)
    (2026, 'Rookie Variation Autographs', 'RVA-ZT', 'zavion-thomas', 'Zavion Thomas', 'Chicago Bears', false)
    (2026, 'Rookie Variation Autographs', 'RVA-ZY', 'zion-young', 'Zion Young', 'Baltimore Ravens', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2026, 'Rookie Variation Autographs', 'Standard Autograph', null, true, true)
    (2026, 'Rookie Variation Autographs', 'Refractor', 499, false, true)
    (2026, 'Rookie Variation Autographs', 'Magenta Wave Refractor', 399, false, true)
    (2026, 'Rookie Variation Autographs', 'Magenta Refractor', 399, false, true)
    (2026, 'Rookie Variation Autographs', 'Magenta Lava Refractor', 399, false, true)
    (2026, 'Rookie Variation Autographs', 'Lavender Lava Refractor', 299, false, true)
    (2026, 'Rookie Variation Autographs', 'Lavender Refractor', 299, false, true)
    (2026, 'Rookie Variation Autographs', 'Pink Lava Refractor', 250, false, true)
    (2026, 'Rookie Variation Autographs', 'Pink Wave Refractor', 250, false, true)
    (2026, 'Rookie Variation Autographs', 'Yellow Wave Refractor', 275, false, true)
    (2026, 'Rookie Variation Autographs', 'Pink Refractor', 250, false, true)
    (2026, 'Rookie Variation Autographs', 'Lavender Wave Refractor', 299, false, true)
    (2026, 'Rookie Variation Autographs', 'Yellow Refractor', 275, false, true)
    (2026, 'Rookie Variation Autographs', 'Yellow Lava Refractor', 275, false, true)
    (2026, 'Rookie Variation Autographs', 'Aqua Refractor', 199, false, true)
    (2026, 'Rookie Variation Autographs', 'Aqua Wave Refractor', 199, false, true)
    (2026, 'Rookie Variation Autographs', 'Aqua Lava Refractor', 199, false, true)
    (2026, 'Rookie Variation Autographs', 'Blue Refractor', 150, false, true)
    (2026, 'Rookie Variation Autographs', 'Blue Wave Refractor', 150, false, true)
    (2026, 'Rookie Variation Autographs', 'Blue Lava Refractor', 150, false, true)
    (2026, 'Rookie Variation Autographs', 'Green Refractor', 99, false, true)
    (2026, 'Rookie Variation Autographs', 'Green Geometric Refractor', 99, false, true)
    (2026, 'Rookie Variation Autographs', 'Green RayWave Refractor', 99, false, true)
    (2026, 'Rookie Variation Autographs', 'Green Wave Refractor', 99, false, true)
    (2026, 'Rookie Variation Autographs', 'Green Lava Refractor', 99, false, true)
    (2026, 'Rookie Variation Autographs', 'Purple Refractor', 75, false, true)
    (2026, 'Rookie Variation Autographs', 'Purple RayWave Refractor', 75, false, true)
    (2026, 'Rookie Variation Autographs', 'Purple Wave Refractor', 75, false, true)
    (2026, 'Rookie Variation Autographs', 'Purple Geometric Refractor', 75, false, true)
    (2026, 'Rookie Variation Autographs', 'Purple Lava Refractor', 75, false, true)
    (2026, 'Rookie Variation Autographs', 'Gold Refractor', 50, false, true)
    (2026, 'Rookie Variation Autographs', 'Gold Geometric Refractor', 50, false, true)
    (2026, 'Rookie Variation Autographs', 'Gold RayWave Refractor', 50, false, true)
    (2026, 'Rookie Variation Autographs', 'Gold Wave Refractor', 50, false, true)
    (2026, 'Rookie Variation Autographs', 'Gold Lava Refractor', 50, false, true)
    (2026, 'Rookie Variation Autographs', 'White Refractor', 30, false, true)
    (2026, 'Rookie Variation Autographs', 'Orange Refractor', 25, false, true)
    (2026, 'Rookie Variation Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2026, 'Rookie Variation Autographs', 'Orange Lava Refractor', 25, false, true)
    (2026, 'Rookie Variation Autographs', 'Orange Wave Refractor', 25, false, true)
    (2026, 'Rookie Variation Autographs', 'Orange RayWave Refractor', 25, false, true)
    (2026, 'Rookie Variation Autographs', 'Black RayWave Refractor', 10, false, true)
    (2026, 'Rookie Variation Autographs', 'Black Refractor', 10, false, true)
    (2026, 'Rookie Variation Autographs', 'Black Lava Refractor', 10, false, true)
    (2026, 'Rookie Variation Autographs', 'Black Geometric Refractor', 10, false, true)
    (2026, 'Rookie Variation Autographs', 'Black Wave Refractor', 10, false, true)
    (2026, 'Rookie Variation Autographs', 'Red Refractor', 5, false, true)
    (2026, 'Rookie Variation Autographs', 'Red RayWave Refractor', 5, false, true)
    (2026, 'Rookie Variation Autographs', 'Red Wave Refractor', 5, false, true)
    (2026, 'Rookie Variation Autographs', 'Red Geometric Refractor', 5, false, true)
    (2026, 'Rookie Variation Autographs', 'Red Lava Refractor', 5, false, true)
    (2026, 'Rookie Variation Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2026, 'Rookie Variation Autographs', 'SuperFractor', 1, false, true);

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
