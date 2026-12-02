-- Football inserts batch 14 of 16. Run the whole file at once.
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
    (2026, 'Power Players', 'PP-1', 'trey-mcbride', 'Trey McBride', 'Arizona Cardinals', false)
    (2026, 'Power Players', 'PP-2', 'kyle-pitts', 'Kyle Pitts Sr.', 'Atlanta Falcons', false)
    (2026, 'Power Players', 'PP-3', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Power Players', 'PP-4', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Power Players', 'PP-5', 'dawson-knox', 'Dawson Knox', 'Buffalo Bills', false)
    (2026, 'Power Players', 'PP-6', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2026, 'Power Players', 'PP-7', 'harold-fannin-jr', 'Harold Fannin Jr.', 'Cleveland Browns', false)
    (2026, 'Power Players', 'PP-8', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Power Players', 'PP-9', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2026, 'Power Players', 'PP-10', 'aidan-hutchinson', 'Aidan Hutchinson', 'Detroit Lions', false)
    (2026, 'Power Players', 'PP-11', 'tucker-kraft', 'Tucker Kraft', 'Green Bay Packers', false)
    (2026, 'Power Players', 'PP-12', 'micah-parsons', 'Micah Parsons', 'Green Bay Packers', false)
    (2026, 'Power Players', 'PP-13', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2026, 'Power Players', 'PP-14', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Power Players', 'PP-15', 'kenneth-walker-iii', 'Kenneth Walker III', 'Kansas City Chiefs', false)
    (2026, 'Power Players', 'PP-16', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2026, 'Power Players', 'PP-17', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Power Players', 'PP-18', 'alvin-kamara', 'Alvin Kamara', 'New Orleans Saints', false)
    (2026, 'Power Players', 'PP-19', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2026, 'Power Players', 'PP-20', 'kenyon-sadiq', 'Kenyon Sadiq', 'New York Jets', false)
    (2026, 'Power Players', 'PP-21', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2026, 'Power Players', 'PP-22', 'saquon-barkley', 'Saquon Barkley', 'Philadelphia Eagles', false)
    (2026, 'Power Players', 'PP-23', 'george-kittle', 'George Kittle', 'San Francisco 49ers', false)
    (2026, 'Power Players', 'PP-24', 'jadarian-price', 'Jadarian Price', 'Seattle Seahawks', false)
    (2026, 'Power Players', 'PP-25', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-AI', 'andrei-iosivas', 'Andrei Iosivas', 'Cincinnati Bengals', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-AOC', 'aidan-oconnell', 'Aidan O''Connell', 'Las Vegas Raiders', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-AR', 'anthony-richardson', 'Anthony Richardson', 'Indianapolis Colts', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-BA', 'brandon-aubrey', 'Brandon Aubrey', 'Dallas Cowboys', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-BB', 'brian-branch', 'Brian Branch', 'Detroit Lions', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-BR', 'bijan-robinson', 'Bijan Robinson', 'Atlanta Falcons', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-BS', 'brenton-strange', 'Brenton Strange', 'Jacksonville Jaguars', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-BY', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-CB', 'chase-brown', 'Chase Brown', 'Cincinnati Bengals', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-CG', 'christian-gonzalez', 'Christian Gonzalez', 'New England Patriots', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-CS', 'cj-stroud', 'C.J. Stroud', 'Houston Texans', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-CTI', 'cedric-tillman', 'Cedric Tillman', 'Cleveland Browns', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-DK', 'dalton-kincaid', 'Dalton Kincaid', 'Buffalo Bills', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-DTW', 'dontayvion-wicks', 'Dontayvion Wicks', 'Green Bay Packers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-DVA', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-DVW', 'devon-witherspoon', 'Devon Witherspoon', 'Seattle Seahawks', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-DWA', 'darnell-washington', 'Darnell Washington', 'Pittsburgh Steelers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-HT', 'henry-tootoo', 'Henry To''oTo''o', 'Houston Texans', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-JA', 'jordan-addison', 'Jordan Addison', 'Minnesota Vikings', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-JC', 'jalen-carter', 'Jalen Carter', 'Philadelphia Eagles', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-JD', 'josh-downs', 'Josh Downs', 'Indianapolis Colts', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-JG', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-JM', 'jonathan-mingo', 'Jonathan Mingo', 'Carolina Panthers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-JMO', 'jake-moody', 'Jake Moody', 'San Francisco 49ers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-JSN', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-KB', 'kayshon-boutte', 'Kayshon Boutte', 'New England Patriots', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-KT', 'kobie-turner', 'Kobie Turner', 'Los Angeles Rams', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-LM', 'luke-musgrave', 'Luke Musgrave', 'Green Bay Packers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-LS', 'luke-schoonmaker', 'Luke Schoonmaker', 'Dallas Cowboys', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-LV', 'lukas-van-ness', 'Lukas Van Ness', 'Green Bay Packers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-MM', 'marvin-mims-jr', 'Marvin Mims Jr.', 'Denver Broncos', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-MMA', 'michael-mayer', 'Michael Mayer', 'Las Vegas Raiders', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-MW', 'michael-wilson', 'Michael Wilson', 'Arizona Cardinals', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-PN', 'puka-nacua', 'Puka Nacua', 'Los Angeles Rams', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-PW', 'parker-washington', 'Parker Washington', 'Jacksonville Jaguars', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-QJ', 'quentin-johnston', 'Quentin Johnston', 'Los Angeles Chargers', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-RJ', 'roschon-johnson', 'Roschon Johnson', 'Chicago Bears', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-RR', 'rashee-rice', 'Rashee Rice', 'Kansas City Chiefs', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-SL', 'sam-laporta', 'Sam LaPorta', 'Detroit Lions', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-TB', 'tyson-bagent', 'Tyson Bagent', 'Chicago Bears', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-TBI', 'tank-bigsby', 'Tank Bigsby', 'Jacksonville Jaguars', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-TJS', 'tyjae-spears', 'Tyjae Spears', 'Tennessee Titans', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-TT', 'tre-tucker', 'Tre Tucker', 'Las Vegas Raiders', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-WA', 'will-anderson-jr', 'Will Anderson Jr.', 'Houston Texans', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-WL', 'will-levis', 'Will Levis', 'Tennessee Titans', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-ZC', 'zach-charbonnet', 'Zach Charbonnet', 'Seattle Seahawks', false)
    (2026, 'Prem1ere Patch Autographs', '23PPA-ZF', 'zay-flowers', 'Zay Flowers', 'Baltimore Ravens', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-AE', 'audric-estime', 'Audric Estime', 'Denver Broncos', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-AG', 'anthony-gould', 'Anthony Gould', 'Indianapolis Colts', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-AM', 'amarius-mims', 'Amarius Mims', 'Cincinnati Bengals', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-BA', 'braelon-allen', 'Braelon Allen', 'New York Jets', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-BBO', 'brock-bowers', 'Brock Bowers', 'Las Vegas Raiders', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-BCM', 'blake-corum', 'Blake Corum', 'Los Angeles Rams', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-BI', 'bucky-irving', 'Bucky Irving', 'Tampa Bay Buccaneers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-BMU', 'byron-murphy-ii', 'Byron Murphy II', 'Seattle Seahawks', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-BN', 'bo-nix', 'Bo Nix', 'Denver Broncos', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-BS', 'brevyn-spann-ford', 'Brevyn Spann-Ford', 'Dallas Cowboys', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-BT', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-CB', 'cole-bishop', 'Cole Bishop', 'Buffalo Bills', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-CBB', 'cooper-beebe', 'Cooper Beebe', 'Dallas Cowboys', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-CBU', 'calen-bullock', 'Calen Bullock', 'Houston Texans', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-CBZ', 'chris-braswell', 'Chris Braswell', 'Tampa Bay Buccaneers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-CL', 'cam-little', 'Cam Little', 'Jacksonville Jaguars', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-CST', 'cade-stover', 'Cade Stover', 'Houston Texans', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-CWI', 'caleb-williams', 'Caleb Williams', 'Chicago Bears', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-DLT', 'dallas-turner', 'Dallas Turner', 'Minnesota Vikings', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-DMY', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-EC', 'edgerrin-cooper', 'Edgerrin Cooper', 'Green Bay Packers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-GB', 'graham-barton', 'Graham Barton', 'Tampa Bay Buccaneers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-GH', 'george-holani', 'George Holani', 'Seattle Seahawks', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JAL', 'joe-alt', 'Joe Alt', 'Los Angeles Chargers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JBL', 'javon-bullard', 'Javon Bullard', 'Green Bay Packers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JCO', 'jalen-coker', 'Jalen Coker', 'Carolina Panthers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JCW', 'jacob-cowing', 'Jacob Cowing', 'San Francisco 49ers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JKY', 'joshua-karty', 'Joshua Karty', 'Los Angeles Rams', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JLP', 'jalynn-polk', 'Ja''Lynn Polk', 'New England Patriots', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JML', 'joe-milton-iii', 'Joe Milton III', 'New England Patriots', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JMM', 'jalen-mcmillan', 'Jalen McMillan', 'Tampa Bay Buccaneers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JTR', 'jeremiah-trotter', 'Jeremiah Trotter', 'Philadelphia Eagles', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JTS', 'jatavion-sanders', 'Ja''Tavion Sanders', 'Carolina Panthers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JUC', 'junior-colson', 'Junior Colson', 'Los Angeles Chargers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JV', 'jared-verse', 'Jared Verse', 'Los Angeles Rams', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-JYD', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-KC', 'keon-coleman', 'Keon Coleman', 'Buffalo Bills', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-KJ', 'kris-jenkins', 'Kris Jenkins', 'Cincinnati Bengals', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-KK', 'kamren-kinchens', 'Kamren Kinchens', 'Los Angeles Rams', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-LM', 'ladd-mcconkey', 'Ladd McConkey', 'Los Angeles Chargers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-LMC', 'luke-mccaffrey', 'Luke McCaffrey', 'Washington Commanders', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-MLI', 'marist-liufau', 'Marist Liufau', 'Dallas Cowboys', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-MP', 'michael-penix-jr', 'Michael Penix Jr.', 'Atlanta Falcons', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-MSL', 'marshawn-lloyd', 'MarShawn Lloyd', 'Green Bay Packers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-MSR', 'mike-sainristil', 'Mike Sainristil', 'Washington Commanders', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-MWA', 'malik-washington', 'Malik Washington', 'Miami Dolphins', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-NW', 'nate-wiggins', 'Nate Wiggins', 'Baltimore Ravens', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-PW', 'payton-wilson', 'Payton Wilson', 'Pittsburgh Steelers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-ROD', 'rome-odunze', 'Rome Odunze', 'Chicago Bears', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-SR', 'spencer-rattler', 'Spencer Rattler', 'New Orleans Saints', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-TB', 'trey-benson', 'Trey Benson', 'Arizona Cardinals', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-TGU', 'tyler-guyton', 'Tyler Guyton', 'Dallas Cowboys', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-TJO', 'theo-johnson', 'Theo Johnson', 'New York Giants', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-TTR', 'tyrone-tracy-jr', 'Tyrone Tracy Jr.', 'New York Giants', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-TVS', 'tvondre-sweat', 'T''Vondre Sweat', 'Tennessee Titans', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-WRE', 'will-reichard', 'Will Reichard', 'Minnesota Vikings', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-WS', 'will-shipley', 'Will Shipley', 'Philadelphia Eagles', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-XL', 'xavier-legette', 'Xavier Legette', 'Carolina Panthers', false)
    (2026, 'Prem1ere Patch Autographs', '24PPA-XWO', 'xavier-worthy', 'Xavier Worthy', 'Kansas City Chiefs', false)
    (2026, 'Radiating Rookies', 'RR-1', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Radiating Rookies', 'RR-2', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Radiating Rookies', 'RR-3', 'chris-brazzell-ii', 'Chris Brazzell II', 'Carolina Panthers', false)
    (2026, 'Radiating Rookies', 'RR-4', 'kc-concepcion', 'KC Concepcion', 'Cleveland Browns', false)
    (2026, 'Radiating Rookies', 'RR-5', 'denzel-boston', 'Denzel Boston', 'Cleveland Browns', false)
    (2026, 'Radiating Rookies', 'RR-6', 'caleb-downs', 'Caleb Downs', 'Dallas Cowboys', false)
    (2026, 'Radiating Rookies', 'RR-7', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Radiating Rookies', 'RR-8', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Radiating Rookies', 'RR-9', 'chris-bell', 'Chris Bell', 'Miami Dolphins', false)
    (2026, 'Radiating Rookies', 'RR-10', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Radiating Rookies', 'RR-11', 'arvell-reese', 'Arvell Reese', 'New York Giants', false)
    (2026, 'Radiating Rookies', 'RR-12', 'cade-klubnik', 'Cade Klubnik', 'New York Jets', false)
    (2026, 'Radiating Rookies', 'RR-13', 'kenyon-sadiq', 'Kenyon Sadiq', 'New York Jets', false)
    (2026, 'Radiating Rookies', 'RR-14', 'david-bailey', 'David Bailey', 'New York Jets', false)
    (2026, 'Radiating Rookies', 'RR-15', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Radiating Rookies', 'RR-16', 'drew-allar', 'Drew Allar', 'Pittsburgh Steelers', false)
    (2026, 'Radiating Rookies', 'RR-17', 'kaelon-black', 'Kaelon Black', 'San Francisco 49ers', false)
    (2026, 'Radiating Rookies', 'RR-18', 'jadarian-price', 'Jadarian Price', 'Seattle Seahawks', false)
    (2026, 'Radiating Rookies', 'RR-19', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false)
    (2026, 'Radiating Rookies', 'RR-20', 'sonny-styles', 'Sonny Styles', 'Washington Commanders', false)
    (2026, 'Ring of Honor Autographs', 'RHA-JF', 'joe-flacco', 'Joe Flacco', 'Baltimore Ravens', false)
    (2026, 'Ring of Honor Autographs', 'RHA-MS', 'malcolm-smith', 'Malcolm Smith', 'Seattle Seahawks', false)
    (2026, 'Ring of Honor Autographs', 'RHA-TB', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2026, 'Ring of Honor Autographs', 'RHA-TB2', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2026, 'Ring of Honor Autographs', 'RHA-VM', 'von-miller', 'Von Miller', 'Denver Broncos', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2026, 'Power Players', 'Standard', null, true, false)
    (2026, 'Power Players', 'Refractor', null, false, false)
    (2026, 'Power Players', 'Pink Refractor', 250, false, false)
    (2026, 'Power Players', 'Yellow Refractor', 275, false, false)
    (2026, 'Power Players', 'Aqua Refractor', 199, false, false)
    (2026, 'Power Players', 'Blue Refractor', 150, false, false)
    (2026, 'Power Players', 'Green Refractor', 99, false, false)
    (2026, 'Power Players', 'Purple Refractor', 75, false, false)
    (2026, 'Power Players', 'Gold Refractor', 50, false, false)
    (2026, 'Power Players', 'Orange Refractor', 25, false, false)
    (2026, 'Power Players', 'Black Refractor', 10, false, false)
    (2026, 'Power Players', 'Red Refractor', 5, false, false)
    (2026, 'Power Players', 'SuperFractor', 1, false, false)
    (2026, 'Prem1ere Patch Autographs', 'Standard Autograph', 1, true, true)
    (2026, 'Radiating Rookies', 'Standard', null, true, false)
    (2026, 'Radiating Rookies', 'SuperFractor', 1, false, false)
    (2026, 'Ring of Honor Autographs', 'Standard Autograph', 50, true, true)
    (2026, 'Ring of Honor Autographs', 'SuperFractor', 1, false, true);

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
