-- Football inserts batch 1 of 16. Run the whole file at once.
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
    (2025, '1975 Topps', '1975-1', 'marvin-harrison-jr', 'Marvin Harrison Jr.', 'Arizona Cardinals', false)
    (2025, '1975 Topps', '1975-2', 'michael-penix-jr', 'Michael Penix Jr.', 'Atlanta Falcons', false)
    (2025, '1975 Topps', '1975-3', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, '1975 Topps', '1975-4', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, '1975 Topps', '1975-5', 'chuba-hubbard', 'Chuba Hubbard', 'Carolina Panthers', false)
    (2025, '1975 Topps', '1975-6', 'rome-odunze', 'Rome Odunze', 'Chicago Bears', false)
    (2025, '1975 Topps', '1975-7', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, '1975 Topps', '1975-8', 'myles-garrett', 'Myles Garrett', 'Cleveland Browns', false)
    (2025, '1975 Topps', '1975-9', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, '1975 Topps', '1975-10', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2025, '1975 Topps', '1975-11', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, '1975 Topps', '1975-12', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, '1975 Topps', '1975-13', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, '1975 Topps', '1975-14', 'joe-mixon', 'Joe Mixon', 'Houston Texans', false)
    (2025, '1975 Topps', '1975-15', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, '1975 Topps', '1975-16', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2025, '1975 Topps', '1975-17', 'travis-kelce', 'Travis Kelce', 'Kansas City Chiefs', false)
    (2025, '1975 Topps', '1975-18', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2025, '1975 Topps', '1975-19', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, '1975 Topps', '1975-20', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, '1975 Topps', '1975-21', 'tua-tagovailoa', 'Tua Tagovailoa', 'Miami Dolphins', false)
    (2025, '1975 Topps', '1975-22', 'jj-mccarthy', 'J.J. McCarthy', 'Minnesota Vikings', false)
    (2025, '1975 Topps', '1975-23', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, '1975 Topps', '1975-24', 'alvin-kamara', 'Alvin Kamara', 'New Orleans Saints', false)
    (2025, '1975 Topps', '1975-25', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, '1975 Topps', '1975-26', 'justin-fields', 'Justin Fields', 'New York Jets', false)
    (2025, '1975 Topps', '1975-27', 'cooper-dejean', 'Cooper DeJean', 'Philadelphia Eagles', false)
    (2025, '1975 Topps', '1975-28', 'aaron-rodgers', 'Aaron Rodgers', 'Pittsburgh Steelers', false)
    (2025, '1975 Topps', '1975-29', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2025, '1975 Topps', '1975-30', 'kenneth-walker-iii', 'Kenneth Walker III', 'Seattle Seahawks', false)
    (2025, '1975 Topps', '1975-31', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2025, '1975 Topps', '1975-32', 'bucky-irving', 'Bucky Irving', 'Tampa Bay Buccaneers', false)
    (2025, '1975 Topps', '1975-33', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, '1975 Topps', '1975-34', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, '1975 Topps', '1975-35', 'terry-mclaurin', 'Terry McLaurin', 'Washington Commanders', false)
    (2025, '1990 Topps Autographs', '1990-AK', 'alvin-kamara', 'Alvin Kamara', 'New Orleans Saints', false)
    (2025, '1990 Topps Autographs', '1990-BN', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, '1990 Topps Autographs', '1990-CB', 'chase-brown', 'Chase Brown', 'Cincinnati Bengals', false)
    (2025, '1990 Topps Autographs', '1990-CD', 'cooper-dejean', 'Cooper DeJean', 'Philadelphia Eagles', false)
    (2025, '1990 Topps Autographs', '1990-CL', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, '1990 Topps Autographs', '1990-CW', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, '1990 Topps Autographs', '1990-DG', 'dillon-gabriel', 'Dillon Gabriel', 'Cleveland Browns', false)
    (2025, '1990 Topps Autographs', '1990-DMA', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, '1990 Topps Autographs', '1990-DP', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2025, '1990 Topps Autographs', '1990-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, '1990 Topps Autographs', '1990-GK', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2025, '1990 Topps Autographs', '1990-JA', 'jordan-addison', 'Jordan Addison', 'Minnesota Vikings', false)
    (2025, '1990 Topps Autographs', '1990-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, '1990 Topps Autographs', '1990-JDA', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, '1990 Topps Autographs', '1990-JH', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2025, '1990 Topps Autographs', '1990-JJ', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2025, '1990 Topps Autographs', '1990-JR', 'jalen-royals', 'Jalen Royals', 'Kansas City Chiefs', false)
    (2025, '1990 Topps Autographs', '1990-JW', 'jaylen-waddle', 'Jaylen Waddle', 'Miami Dolphins', false)
    (2025, '1990 Topps Autographs', '1990-KC', 'keon-coleman', 'Keon Coleman', 'Buffalo Bills', false)
    (2025, '1990 Topps Autographs', '1990-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, '1990 Topps Autographs', '1990-LM', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2025, '1990 Topps Autographs', '1990-MG', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, '1990 Topps Autographs', '1990-MH', 'marvin-harrison-jr', 'Marvin Harrison Jr.', 'Arizona Cardinals', false)
    (2025, '1990 Topps Autographs', '1990-MN', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2025, '1990 Topps Autographs', '1990-MT', 'mason-taylor', 'Mason Taylor', 'New York Jets', false)
    (2025, '1990 Topps Autographs', '1990-NC', 'nico-collins', 'Nico Collins', 'Houston Texans', false)
    (2025, '1990 Topps Autographs', '1990-OH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, '1990 Topps Autographs', '1990-PN', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, '1990 Topps Autographs', '1990-SW', 'savion-williams', 'Savion Williams', 'Green Bay Packers', false)
    (2025, '1990 Topps Autographs', '1990-THE', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2025, '1990 Topps Autographs', '1990-TMB', 'trey-mcbride', 'Trey McBride', 'Arizona Cardinals', false)
    (2025, '1990 Topps Autographs', '1990-TS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2025, '1990 Topps Autographs', '1990-TW', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, '1990 Topps Autographs', '1990-WH', 'will-howard', 'Will Howard', 'Pittsburgh Steelers', false)
    (2025, 'All-Chrome Team', 'ACT-1', 'lamar-jackson', 'Lamar Jackson', 'Baltimore Ravens', false)
    (2025, 'All-Chrome Team', 'ACT-2', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'All-Chrome Team', 'ACT-3', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'All-Chrome Team', 'ACT-4', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2025, 'All-Chrome Team', 'ACT-5', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2025, 'All-Chrome Team', 'ACT-6', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'All-Chrome Team', 'ACT-7', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2025, 'All-Chrome Team', 'ACT-8', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'All-Chrome Team', 'ACT-9', 'terry-mclaurin', 'Terry McLaurin', 'Washington Commanders', false)
    (2025, 'All-Chrome Team', 'ACT-10', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'All-Chrome Team', 'ACT-11', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2025, 'All-Chrome Team', 'ACT-12', 'jordan-mailata', 'Jordan Mailata', 'Philadelphia Eagles', false)
    (2025, 'All-Chrome Team', 'ACT-13', 'penei-sewell', 'Penei Sewell', 'Detroit Lions', false)
    (2025, 'All-Chrome Team', 'ACT-14', 'joe-thuney', 'Joe Thuney', 'Chicago Bears', false)
    (2025, 'All-Chrome Team', 'ACT-15', 'myles-garrett', 'Myles Garrett', 'Cleveland Browns', false)
    (2025, 'All-Chrome Team', 'ACT-16', 'trey-hendrickson', 'Trey Hendrickson', 'Cincinnati Bengals', false)
    (2025, 'All-Chrome Team', 'ACT-17', 'chris-jones', 'Chris Jones', 'Kansas City Chiefs', false)
    (2025, 'All-Chrome Team', 'ACT-18', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2025, 'All-Chrome Team', 'ACT-19', 'derek-stingley-jr', 'Derek Stingley Jr.', 'Houston Texans', false)
    (2025, 'All-Chrome Team', 'ACT-20', 'fred-warner', 'Fred Warner', 'San Francisco 49ers', false)
    (2025, 'All-Chrome Team', 'ACT-21', 'roquan-smith', 'Roquan Smith', 'Baltimore Ravens', false)
    (2025, 'All-Chrome Team', 'ACT-22', 'zack-baun', 'Zack Baun', 'Philadelphia Eagles', false)
    (2025, 'All-Chrome Team', 'ACT-23', 'kerby-joseph', 'Kerby Joseph', 'Detroit Lions', false)
    (2025, 'All-Chrome Team', 'ACT-24', 'xavier-mckinney', 'Xavier McKinney', 'Green Bay Packers', false)
    (2025, 'All-Chrome Team', 'ACT-25', 'chris-boswell', 'Chris Boswell', 'Pittsburgh Steelers', false)
    (2025, 'Base Autographs', 'BA-AB', 'aj-brown', 'A.J. Brown', 'Philadelphia Eagles', false)
    (2025, 'Base Autographs', 'BA-AK', 'alvin-kamara', 'Alvin Kamara', 'New Orleans Saints', false)
    (2025, 'Base Autographs', 'BA-AR', 'aaron-rodgers', 'Aaron Rodgers', 'Pittsburgh Steelers', false)
    (2025, 'Base Autographs', 'BA-AS', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2025, 'Base Autographs', 'BA-BB', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2025, 'Base Autographs', 'BA-BH', 'breece-hall', 'Breece Hall', 'New York Jets', false)
    (2025, 'Base Autographs', 'BA-BI', 'bucky-irving', 'Bucky Irving', 'Tampa Bay Buccaneers', false)
    (2025, 'Base Autographs', 'BA-BN', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2025, 'Base Autographs', 'BA-BP', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2025, 'Base Autographs', 'BA-BT', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2025, 'Base Autographs', 'BA-BY', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2025, 'Base Autographs', 'BA-CB', 'chase-brown', 'Chase Brown', 'Cincinnati Bengals', false)
    (2025, 'Base Autographs', 'BA-CH', 'chuba-hubbard', 'Chuba Hubbard', 'Carolina Panthers', false)
    (2025, 'Base Autographs', 'BA-CHE', 'cameron-heyward', 'Cameron Heyward', 'Pittsburgh Steelers', false)
    (2025, 'Base Autographs', 'BA-CL', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2025, 'Base Autographs', 'BA-CO', 'chris-olave', 'Chris Olave', 'New Orleans Saints', false)
    (2025, 'Base Autographs', 'BA-CS', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2025, 'Base Autographs', 'BA-CSU', 'courtland-sutton', 'Courtland Sutton', 'Denver Broncos', false)
    (2025, 'Base Autographs', 'BA-CT', 'cedric-tillman', 'Cedric Tillman', 'Cleveland Browns', false)
    (2025, 'Base Autographs', 'BA-CW', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2025, 'Base Autographs', 'BA-DA', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2025, 'Base Autographs', 'BA-DAA', 'davante-adams', 'Davante Adams', 'Los Angeles Rams', false)
    (2025, 'Base Autographs', 'BA-DH', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2025, 'Base Autographs', 'BA-DL', 'drake-london', 'Drake London', 'Atlanta Falcons', false)
    (2025, 'Base Autographs', 'BA-DMA', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2025, 'Base Autographs', 'BA-DP', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2025, 'Base Autographs', 'BA-DSJ', 'derek-stingley-jr', 'Derek Stingley Jr.', 'Houston Texans', false)
    (2025, 'Base Autographs', 'BA-DSW', 'dandre-swift', 'D''Andre Swift', 'Chicago Bears', false)
    (2025, 'Base Autographs', 'BA-GK', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2025, 'Base Autographs', 'BA-GP', 'george-pickens', 'George Pickens', 'Dallas Cowboys', false)
    (2025, 'Base Autographs', 'BA-GS', 'geno-smith', 'Geno Smith', 'Las Vegas Raiders', false)
    (2025, 'Base Autographs', 'BA-GW', 'garrett-wilson', 'Garrett Wilson', 'New York Jets', false)
    (2025, 'Base Autographs', 'BA-JA', 'jordan-addison', 'Jordan Addison', 'Minnesota Vikings', false)
    (2025, 'Base Autographs', 'BA-JAC', 'james-cook', 'James Cook', 'Buffalo Bills', false)
    (2025, 'Base Autographs', 'BA-JAL', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2025, 'Base Autographs', 'BA-JAWI', 'javonte-williams', 'Javonte Williams', 'Dallas Cowboys', false)
    (2025, 'Base Autographs', 'BA-JB', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2025, 'Base Autographs', 'BA-JD', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2025, 'Base Autographs', 'BA-JG', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2025, 'Base Autographs', 'BA-JGO', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2025, 'Base Autographs', 'BA-JH', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2025, 'Base Autographs', 'BA-JJ', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2025, 'Base Autographs', 'BA-JJA', 'josh-jacobs', 'Josh Jacobs', 'Green Bay Packers', false)
    (2025, 'Base Autographs', 'BA-JJE', 'jerry-jeudy', 'Jerry Jeudy', 'Cleveland Browns', false)
    (2025, 'Base Autographs', 'BA-JKD', 'jk-dobbins', 'J.K. Dobbins', 'Denver Broncos', false)
    (2025, 'Base Autographs', 'BA-JSN', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2025, 'Base Autographs', 'BA-JT', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2025, 'Base Autographs', 'BA-JW', 'jaylen-waddle', 'Jaylen Waddle', 'Miami Dolphins', false)
    (2025, 'Base Autographs', 'BA-KC', 'keon-coleman', 'Keon Coleman', 'Buffalo Bills', false)
    (2025, 'Base Autographs', 'BA-KW', 'kenneth-walker-iii', 'Kenneth Walker III', 'Seattle Seahawks', false)
    (2025, 'Base Autographs', 'BA-LM', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2025, 'Base Autographs', 'BA-MC', 'maxx-crosby', 'Maxx Crosby', 'Las Vegas Raiders', false)
    (2025, 'Base Autographs', 'BA-ME', 'mike-evans', 'Mike Evans', 'Tampa Bay Buccaneers', false)
    (2025, 'Base Autographs', 'BA-MG', 'myles-garrett', 'Myles Garrett', 'Cleveland Browns', false)
    (2025, 'Base Autographs', 'BA-MH', 'marvin-harrison-jr', 'Marvin Harrison Jr.', 'Arizona Cardinals', false)
    (2025, 'Base Autographs', 'BA-MN', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2025, 'Base Autographs', 'BA-MP', 'michael-penix-jr', 'Michael Penix Jr.', 'Atlanta Falcons', false)
    (2025, 'Base Autographs', 'BA-MS', 'matthew-stafford', 'Matthew Stafford', 'Los Angeles Rams', false)
    (2025, 'Base Autographs', 'BA-MSW', 'montez-sweat', 'Montez Sweat', 'Chicago Bears', false)
    (2025, 'Base Autographs', 'BA-NC', 'nico-collins', 'Nico Collins', 'Houston Texans', false)
    (2025, 'Base Autographs', 'BA-PN', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2025, 'Base Autographs', 'BA-RO', 'rome-odunze', 'Rome Odunze', 'Chicago Bears', false)
    (2025, 'Base Autographs', 'BA-SB', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2025, 'Base Autographs', 'BA-SD', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2025, 'Base Autographs', 'BA-SG', 'sauce-gardner', 'Sauce Gardner', 'Indianapolis Colts', false)
    (2025, 'Base Autographs', 'BA-TE', 'travis-etienne-jr', 'Travis Etienne Jr.', 'Jacksonville Jaguars', false)
    (2025, 'Base Autographs', 'BA-TRB', 'trey-benson', 'Trey Benson', 'Arizona Cardinals', false)
    (2025, 'Base Autographs', 'BA-TT', 'tyrone-tracy-jr', 'Tyrone Tracy Jr.', 'New York Giants', false)
    (2025, 'Base Autographs', 'BA-TTA', 'tua-tagovailoa', 'Tua Tagovailoa', 'Miami Dolphins', false)
    (2025, 'Base Autographs', 'BA-XW', 'xavier-worthy', 'Xavier Worthy', 'Kansas City Chiefs', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2025, '1975 Topps', 'Standard', null, true, false)
    (2025, '1975 Topps', 'Refractor', null, false, false)
    (2025, '1975 Topps', 'X-Fractor', null, false, false)
    (2025, '1975 Topps', 'Yellow Refractor', 275, false, false)
    (2025, '1975 Topps', 'Pink Refractor', 250, false, false)
    (2025, '1975 Topps', 'Aqua Refractor', 199, false, false)
    (2025, '1975 Topps', 'Blue Refractor', 150, false, false)
    (2025, '1975 Topps', 'Green Refractor', 99, false, false)
    (2025, '1975 Topps', 'Gold Refractor', 50, false, false)
    (2025, '1975 Topps', 'Orange Refractor', 25, false, false)
    (2025, '1975 Topps', 'Red Refractor', 5, false, false)
    (2025, '1975 Topps', 'SuperFractor', 1, false, false)
    (2025, '1990 Topps Autographs', 'Standard Autograph', null, true, true)
    (2025, '1990 Topps Autographs', 'Orange Refractor', 25, false, true)
    (2025, '1990 Topps Autographs', 'Black Refractor', 10, false, true)
    (2025, '1990 Topps Autographs', 'Red Refractor', 5, false, true)
    (2025, '1990 Topps Autographs', 'SuperFractor', 1, false, true)
    (2025, '1990 Topps Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2025, '1990 Topps Autographs', 'Black Geometric Refractor', 10, false, true)
    (2025, '1990 Topps Autographs', 'Red Geometric Refractor', 5, false, true)
    (2025, '1990 Topps Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2025, 'All-Chrome Team', 'Standard', null, true, false)
    (2025, 'All-Chrome Team', 'Refractor', null, false, false)
    (2025, 'All-Chrome Team', 'X-Fractor', null, false, false)
    (2025, 'All-Chrome Team', 'Yellow Refractor', 275, false, false)
    (2025, 'All-Chrome Team', 'Pink Refractor', 250, false, false)
    (2025, 'All-Chrome Team', 'Aqua Refractor', 199, false, false)
    (2025, 'All-Chrome Team', 'Blue Refractor', 150, false, false)
    (2025, 'All-Chrome Team', 'Green Refractor', 99, false, false)
    (2025, 'All-Chrome Team', 'Gold Refractor', 50, false, false)
    (2025, 'All-Chrome Team', 'Orange Refractor', 25, false, false)
    (2025, 'All-Chrome Team', 'Red Refractor', 5, false, false)
    (2025, 'All-Chrome Team', 'SuperFractor', 1, false, false)
    (2025, 'Base Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Base Autographs', 'Refractor', 499, false, true)
    (2025, 'Base Autographs', 'Magenta Refractor', 399, false, true)
    (2025, 'Base Autographs', 'Magenta Lava Refractor', 399, false, true)
    (2025, 'Base Autographs', 'Teal Refractor', 299, false, true)
    (2025, 'Base Autographs', 'Teal Lava Refractor', 299, false, true)
    (2025, 'Base Autographs', 'Yellow Refractor', 275, false, true)
    (2025, 'Base Autographs', 'Yellow Lava Refractor', 275, false, true)
    (2025, 'Base Autographs', 'Pink Refractor', 250, false, true)
    (2025, 'Base Autographs', 'Pink Lava Refractor', 250, false, true)
    (2025, 'Base Autographs', 'Aqua Refractor', 199, false, true)
    (2025, 'Base Autographs', 'Aqua Lava Refractor', 199, false, true)
    (2025, 'Base Autographs', 'Blue Refractor', 150, false, true)
    (2025, 'Base Autographs', 'Blue Lava Refractor', 150, false, true)
    (2025, 'Base Autographs', 'Green Refractor', 99, false, true)
    (2025, 'Base Autographs', 'Green Lava Refractor', 99, false, true)
    (2025, 'Base Autographs', 'Purple Refractor', 75, false, true)
    (2025, 'Base Autographs', 'Purple Lava Refractor', 75, false, true)
    (2025, 'Base Autographs', 'Gold Refractor', 50, false, true)
    (2025, 'Base Autographs', 'Gold Lava Refractor', 50, false, true)
    (2025, 'Base Autographs', 'Gold Wave Refractor', 50, false, true)
    (2025, 'Base Autographs', 'White Refractor', 30, false, true)
    (2025, 'Base Autographs', 'Orange Refractor', 25, false, true)
    (2025, 'Base Autographs', 'Orange Lava Refractor', 25, false, true)
    (2025, 'Base Autographs', 'Orange Wave Refractor', 25, false, true)
    (2025, 'Base Autographs', 'First Day Issue', 14, false, true)
    (2025, 'Base Autographs', 'Black Refractor', 10, false, true)
    (2025, 'Base Autographs', 'Black Lava Refractor', 10, false, true)
    (2025, 'Base Autographs', 'Black Wave Refractor', 10, false, true)
    (2025, 'Base Autographs', 'Red Refractor', 5, false, true)
    (2025, 'Base Autographs', 'Red Lava Refractor', 5, false, true)
    (2025, 'Base Autographs', 'Red Wave Refractor', 5, false, true)
    (2025, 'Base Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Base Autographs', 'Green Geometric Refractor', 99, false, true)
    (2025, 'Base Autographs', 'Purple Geometric Refractor', 75, false, true)
    (2025, 'Base Autographs', 'Gold Geometric Refractor', 50, false, true)
    (2025, 'Base Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2025, 'Base Autographs', 'Black Geometric Refractor', 10, false, true)
    (2025, 'Base Autographs', 'Red Geometric Refractor', 5, false, true)
    (2025, 'Base Autographs', 'Tie Dye Geometric Refractor', 2, false, true);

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
