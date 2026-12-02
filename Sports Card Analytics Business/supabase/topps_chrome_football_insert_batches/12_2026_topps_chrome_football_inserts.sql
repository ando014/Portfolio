-- Football inserts batch 12 of 16. Run the whole file at once.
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
    (2026, 'Fanatics Authentics Redemption', 'NNO-AARON-DONALD', 'aaron-donald', 'Aaron Donald', 'Los Angeles Rams', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ADRIAN-PETERSON', 'adrian-peterson', 'Adrian Peterson', 'Minnesota Vikings', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ANDRE-JOHNSON', 'andre-johnson', 'Andre Johnson', 'Houston Texans', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ANDRE-REED', 'andre-reed', 'Andre Reed', 'Buffalo Bills', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ANQUAN-BOLDIN', 'anquan-boldin', 'Anquan Boldin', 'Arizona Cardinals', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ANQUAN-BOLDIN', 'anquan-boldin', 'Anquan Boldin', 'San Francisco 49ers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ANTONIO-GATES', 'antonio-gates', 'Antonio Gates', 'Los Angeles Chargers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ARCHIE-MANNING', 'archie-manning', 'Archie Manning', 'New Orleans Saints', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-BAKER-MAYFIELD', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-BERNIE-KOSAR', 'bernie-kosar', 'Bernie Kosar', 'Cleveland Browns', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-BRAELON-ALLEN', 'braelon-allen', 'Braelon Allen', 'New York Jets', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-BRIAN-THOMAS-JR', 'brian-thomas-jr', 'Brian Thomas Jr.', 'Jacksonville Jaguars', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-BRIAN-URLACHER', 'brian-urlacher', 'Brian Urlacher', 'Chicago Bears', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-BROCK-PURDY', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-BRYCE-YOUNG', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CAM-SKATTEBO', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CARSON-BECK', 'carson-beck', 'Carson Beck', 'Arizona Cardinals', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CARSON-SCHWESINGER', 'carson-schwesinger', 'Carson Schwesinger', 'Cleveland Browns', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CEEDEE-LAMB', 'ceedee-lamb', 'CeeDee Lamb', 'Dallas Cowboys', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CHAMP-BAILEY', 'champ-bailey', 'Champ Bailey', 'Denver Broncos', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CHARLES-WOODSON', 'charles-woodson', 'Charles Woodson', 'Green Bay Packers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CHASE-BROWN', 'chase-brown', 'Chase Brown', 'Cincinnati Bengals', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CHOP-ROBINSON', 'chop-robinson', 'Chop Robinson', 'Miami Dolphins', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CHRISTIAN-MCCAFFREY', 'christian-mccaffrey', 'Christian McCaffrey', 'San Francisco 49ers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CJ-STROUD', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-COOPER-DEJEAN', 'cooper-dejean', 'Cooper DeJean', 'Philadelphia Eagles', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-CRIS-CARTER', 'cris-carter', 'Cris Carter', 'Minnesota Vikings', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-DALTON-KINCAID', 'dalton-kincaid', 'Dalton Kincaid', 'Buffalo Bills', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-DAN-MARINO', 'dan-marino', 'Dan Marino', 'Miami Dolphins', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-DERRICK-HENRY', 'derrick-henry', 'Derrick Henry', 'Baltimore Ravens', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-DRAKE-LONDON', 'drake-london', 'Drake London', 'Atlanta Falcons', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-DRAKE-MAYE', 'drake-maye', 'Drake Maye', 'New England Patriots', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-EDDIE-GEORGE', 'eddie-george', 'Eddie George', 'Tennessee Titans', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-EMEKA-EGBUKA', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-FERNANDO-MENDOZA', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-GARRETT-WILSON', 'garrett-wilson', 'Garrett Wilson', 'New York Jets', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-GEORGE-PICKENS', 'george-pickens', 'George Pickens', 'Dallas Cowboys', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JAMARR-CHASE', 'jamarr-chase', 'Ja''Marr Chase', 'Cincinnati Bengals', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JACK-CAMPBELL', 'jack-campbell', 'Jack Campbell', 'Detroit Lions', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JACK-HAM', 'jack-ham', 'Jack Ham', 'Pittsburgh Steelers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JAHMYR-GIBBS', 'jahmyr-gibbs', 'Jahmyr Gibbs', 'Detroit Lions', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JALEN-HURTS', 'jalen-hurts', 'Jalen Hurts', 'Philadelphia Eagles', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JALEN-MILROE', 'jalen-milroe', 'Jalen Milroe', 'Seattle Seahawks', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JAMAAL-CHARLES', 'jamaal-charles', 'Jamaal Charles', 'Kansas City Chiefs', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JARED-GOFF', 'jared-goff', 'Jared Goff', 'Detroit Lions', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JAXON-SMITH-NJIGBA', 'jaxon-smith-njigba', 'Jaxon Smith-Njigba', 'Seattle Seahawks', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JAXSON-DART', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JAYDEN-DANIELS', 'jayden-daniels', 'Jayden Daniels', 'Washington Commanders', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JAYDEN-REED', 'jayden-reed', 'Jayden Reed', 'Green Bay Packers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JAYLEN-WARREN', 'jaylen-warren', 'Jaylen Warren', 'Pittsburgh Steelers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JEVON-KEARSE', 'jevon-kearse', 'Jevon Kearse', 'Tennessee Titans', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JOE-BURROW', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JOE-MONTANA', 'joe-montana', 'Joe Montana', 'Kansas City Chiefs', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JONATHAN-TAYLOR', 'jonathan-taylor', 'Jonathan Taylor', 'Indianapolis Colts', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JOSH-ALLEN', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JUSTIN-HERBERT', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-JUSTIN-JEFFERSON', 'justin-jefferson', 'Justin Jefferson', 'Minnesota Vikings', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-KAYSHON-BOUTTE', 'kayshon-boutte', 'Kayshon Boutte', 'New England Patriots', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-KYREN-WILLIAMS', 'kyren-williams', 'Kyren Williams', 'Los Angeles Rams', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-LUKE-KUECHLY', 'luke-kuechly', 'Luke Kuechly', 'Carolina Panthers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-LUTHER-BURDEN-III', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-MALIK-NABERS', 'malik-nabers', 'Malik Nabers', 'New York Giants', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-MARCUS-ALLEN', 'marcus-allen', 'Marcus Allen', 'Las Vegas Raiders', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-MARK-ANDREWS', 'mark-andrews', 'Mark Andrews', 'Baltimore Ravens', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-MATTHEW-GOLDEN', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-MICHAEL-PENIX-JR', 'michael-penix-jr', 'Michael Penix Jr.', 'Atlanta Falcons', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-MICHAEL-VICK', 'michael-vick', 'Michael Vick', 'Atlanta Falcons', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-MICHAEL-VICK', 'michael-vick', 'Michael Vick', 'Philadelphia Eagles', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-MIKE-ALSTOTT', 'mike-alstott', 'Mike Alstott', 'Tampa Bay Buccaneers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-NOAH-SEWELL', 'noah-sewell', 'Noah Sewell', 'Chicago Bears', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ORONDE-GADSDEN', 'oronde-gadsden', 'Oronde Gadsden', 'Los Angeles Chargers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-PAT-SURTAIN-II', 'pat-surtain-ii', 'Pat Surtain II', 'Denver Broncos', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-PATRICK-MAHOMES-II', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-PEYTON-MANNING', 'peyton-manning', 'Peyton Manning', 'Denver Broncos', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-PEYTON-MANNING', 'peyton-manning', 'Peyton Manning', 'Indianapolis Colts', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-QUINSHON-JUDKINS', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-RASHID-SHAHEED', 'rashid-shaheed', 'Rashid Shaheed', 'Seattle Seahawks', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-RICKY-WILLIAMS', 'ricky-williams', 'Ricky Williams', 'Miami Dolphins', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TJ-WATT', 'tj-watt', 'T.J. Watt', 'Pittsburgh Steelers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TERRY-MCLAURIN', 'terry-mclaurin', 'Terry McLaurin', 'Washington Commanders', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TETAIROA-MCMILLAN', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TIM-BROWN', 'tim-brown', 'Tim Brown', 'Las Vegas Raiders', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TOM-BRADY', 'tom-brady', 'Tom Brady', 'New England Patriots', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TONY-DORSETT', 'tony-dorsett', 'Tony Dorsett', 'Dallas Cowboys', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TONY-POLLARD', 'tony-pollard', 'Tony Pollard', 'Tennessee Titans', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TORRY-HOLT', 'torry-holt', 'Torry Holt', 'Los Angeles Rams', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TRAVIS-HUNTER', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TREVOR-LAWRENCE', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TREY-MCBRIDE', 'trey-mcbride', 'Trey McBride', 'Arizona Cardinals', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TYLER-SHOUGH', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-TYLER-WARREN', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-WAYNE-CHREBET', 'wayne-chrebet', 'Wayne Chrebet', 'New York Jets', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-WILL-ANDERSON-JR', 'will-anderson-jr', 'Will Anderson Jr.', 'Houston Texans', false)
    (2026, 'Fanatics Authentics Redemption', 'NNO-ZAY-FLOWERS', 'zay-flowers', 'Zay Flowers', 'Baltimore Ravens', false)
    (2026, 'Future Stars Autographs', 'FSA-AJ', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2026, 'Future Stars Autographs', 'FSA-CL', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2026, 'Future Stars Autographs', 'FSA-CS', 'carson-schwesinger', 'Carson Schwesinger', 'Cleveland Browns', false)
    (2026, 'Future Stars Autographs', 'FSA-CW', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2026, 'Future Stars Autographs', 'FSA-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, 'Future Stars Autographs', 'FSA-JC', 'jihaad-campbell', 'Jihaad Campbell', 'Philadelphia Eagles', false)
    (2026, 'Future Stars Autographs', 'FSA-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, 'Future Stars Autographs', 'FSA-JH', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2026, 'Future Stars Autographs', 'FSA-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2026, 'Future Stars Autographs', 'FSA-MG', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2026, 'Future Stars Autographs', 'FSA-OH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2026, 'Future Stars Autographs', 'FSA-QJ', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2026, 'Future Stars Autographs', 'FSA-RH', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2026, 'Future Stars Autographs', 'FSA-TH', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2026, 'Future Stars Autographs', 'FSA-TM', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Future Stars Autographs', 'FSA-TS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Future Stars Autographs', 'FSA-TW', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2026, 'Future Stars Autographs', 'FSA-WM', 'woody-marks', 'Woody Marks', 'Houston Texans', false)
    (2026, 'Future Stars', 'FS-1', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2026, 'Future Stars', 'FS-2', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2026, 'Future Stars', 'FS-3', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2026, 'Future Stars', 'FS-4', 'riley-leonard', 'Riley Leonard', 'Indianapolis Colts', false)
    (2026, 'Future Stars', 'FS-5', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2026, 'Future Stars', 'FS-6', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2026, 'Future Stars', 'FS-7', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2026, 'Future Stars', 'FS-8', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2026, 'Future Stars', 'FS-9', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2026, 'Future Stars', 'FS-10', 'woody-marks', 'Woody Marks', 'Houston Texans', false)
    (2026, 'Future Stars', 'FS-11', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2026, 'Future Stars', 'FS-12', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2026, 'Future Stars', 'FS-13', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2026, 'Future Stars', 'FS-14', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2026, 'Future Stars', 'FS-15', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2026, 'Future Stars', 'FS-16', 'isaac-teslaa', 'Isaac TeSlaa', 'Detroit Lions', false)
    (2026, 'Future Stars', 'FS-17', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2026, 'Future Stars', 'FS-18', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2026, 'Future Stars', 'FS-19', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2026, 'Future Stars', 'FS-20', 'harold-fannin-jr', 'Harold Fannin Jr.', 'Cleveland Browns', false)
    (2026, 'Future Stars', 'FS-21', 'jihaad-campbell', 'Jihaad Campbell', 'Philadelphia Eagles', false)
    (2026, 'Future Stars', 'FS-22', 'carson-schwesinger', 'Carson Schwesinger', 'Cleveland Browns', false)
    (2026, 'Future Stars', 'FS-23', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2026, 'Future Stars', 'FS-24', 'nick-emmanwori', 'Nick Emmanwori', 'Seattle Seahawks', false)
    (2026, 'Future Stars', 'FS-25', 'xavier-watts', 'Xavier Watts', 'Atlanta Falcons', false)
    (2026, 'Game Genies', 'GG-1', 'jeremiyah-love', 'Jeremiyah Love', 'Arizona Cardinals', false)
    (2026, 'Game Genies', 'GG-2', 'josh-allen', 'Josh Allen', 'Buffalo Bills', false)
    (2026, 'Game Genies', 'GG-3', 'bryce-young', 'Bryce Young', 'Carolina Panthers', false)
    (2026, 'Game Genies', 'GG-4', 'joe-burrow', 'Joe Burrow', 'Cincinnati Bengals', false)
    (2026, 'Game Genies', 'GG-5', 'shedeur-sanders', 'Shedeur Sanders', 'Cleveland Browns', false)
    (2026, 'Game Genies', 'GG-6', 'dak-prescott', 'Dak Prescott', 'Dallas Cowboys', false)
    (2026, 'Game Genies', 'GG-7', 'jaylen-waddle', 'Jaylen Waddle', 'Denver Broncos', false)
    (2026, 'Game Genies', 'GG-8', 'amon-ra-st-brown', 'Amon-Ra St. Brown', 'Detroit Lions', false)
    (2026, 'Game Genies', 'GG-9', 'jordan-love', 'Jordan Love', 'Green Bay Packers', false)
    (2026, 'Game Genies', 'GG-10', 'cj-stroud', 'CJ Stroud', 'Houston Texans', false)
    (2026, 'Game Genies', 'GG-11', 'daniel-jones', 'Daniel Jones', 'Indianapolis Colts', false)
    (2026, 'Game Genies', 'GG-12', 'trevor-lawrence', 'Trevor Lawrence', 'Jacksonville Jaguars', false)
    (2026, 'Game Genies', 'GG-13', 'patrick-mahomes', 'Patrick Mahomes II', 'Kansas City Chiefs', false)
    (2026, 'Game Genies', 'GG-14', 'fernando-mendoza', 'Fernando Mendoza', 'Las Vegas Raiders', false)
    (2026, 'Game Genies', 'GG-15', 'justin-herbert', 'Justin Herbert', 'Los Angeles Chargers', false)
    (2026, 'Game Genies', 'GG-16', 'ty-simpson', 'Ty Simpson', 'Los Angeles Rams', false)
    (2026, 'Game Genies', 'GG-17', 'devon-achane', 'De''Von Achane', 'Miami Dolphins', false)
    (2026, 'Game Genies', 'GG-18', 'jordyn-tyson', 'Jordyn Tyson', 'New Orleans Saints', false)
    (2026, 'Game Genies', 'GG-19', 'garrett-wilson', 'Garrett Wilson', 'New York Jets', false)
    (2026, 'Game Genies', 'GG-20', 'makai-lemon', 'Makai Lemon', 'Philadelphia Eagles', false)
    (2026, 'Game Genies', 'GG-21', 'aaron-rodgers', 'Aaron Rodgers', 'Pittsburgh Steelers', false)
    (2026, 'Game Genies', 'GG-22', 'brock-purdy', 'Brock Purdy', 'San Francisco 49ers', false)
    (2026, 'Game Genies', 'GG-23', 'sam-darnold', 'Sam Darnold', 'Seattle Seahawks', false)
    (2026, 'Game Genies', 'GG-24', 'baker-mayfield', 'Baker Mayfield', 'Tampa Bay Buccaneers', false)
    (2026, 'Game Genies', 'GG-25', 'carnell-tate', 'Carnell Tate', 'Tennessee Titans', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2026, 'Fanatics Authentics Redemption', 'Standard', null, true, false)
    (2026, 'Future Stars Autographs', 'Standard Autograph', 99, true, true)
    (2026, 'Future Stars Autographs', 'Gold Refractor', 50, false, true)
    (2026, 'Future Stars Autographs', 'Orange Geometric Refractor', 25, false, true)
    (2026, 'Future Stars Autographs', 'Orange Refractor', 25, false, true)
    (2026, 'Future Stars Autographs', 'Black Geometric Refractor', 10, false, true)
    (2026, 'Future Stars Autographs', 'Black Refractor', 10, false, true)
    (2026, 'Future Stars Autographs', 'Red Geometric Refractor', 5, false, true)
    (2026, 'Future Stars Autographs', 'Red Refractor', 5, false, true)
    (2026, 'Future Stars Autographs', 'Tie Dye Geometric Refractor', 2, false, true)
    (2026, 'Future Stars Autographs', 'SuperFractor', 1, false, true)
    (2026, 'Future Stars', 'Standard', null, true, false)
    (2026, 'Future Stars', 'Refractor', null, false, false)
    (2026, 'Future Stars', 'Pink Refractor', 250, false, false)
    (2026, 'Future Stars', 'Yellow Refractor', 275, false, false)
    (2026, 'Future Stars', 'Aqua Refractor', 199, false, false)
    (2026, 'Future Stars', 'Blue Refractor', 150, false, false)
    (2026, 'Future Stars', 'Green Refractor', 99, false, false)
    (2026, 'Future Stars', 'Purple Refractor', 75, false, false)
    (2026, 'Future Stars', 'Gold Refractor', 50, false, false)
    (2026, 'Future Stars', 'Orange Refractor', 25, false, false)
    (2026, 'Future Stars', 'Black Refractor', 10, false, false)
    (2026, 'Future Stars', 'Red Refractor', 5, false, false)
    (2026, 'Future Stars', 'SuperFractor', 1, false, false)
    (2026, 'Game Genies', 'Standard', null, true, false)
    (2026, 'Game Genies', 'SuperFractor', 1, false, false);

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
