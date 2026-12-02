-- Football inserts batch 6 of 16. Run the whole file at once.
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
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-AC', 'alfred-collins', 'Alfred Collins', 'San Francisco 49ers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-AE', 'aireontae-ersery', 'Aireontae Ersery', 'Houston Texans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-AG', 'ashton-gillotte', 'Ashton Gillotte', 'Kansas City Chiefs', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-AME', 'armand-membou', 'Armand Membou', 'New York Jets', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-AT', 'azareyeh-thomas', 'Azareye''h Thomas', 'New York Jets', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-BB', 'billy-bowman-jr', 'Billy Bowman Jr.', 'Atlanta Falcons', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-BCA', 'barrett-carter', 'Barrett Carter', 'Cincinnati Bengals', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-BM', 'benjamin-morrison', 'Benjamin Morrison', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-BS', 'brashard-smith', 'Brashard Smith', 'Kansas City Chiefs', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-BT', 'bhayshul-tuten', 'Bhayshul Tuten', 'Jacksonville Jaguars', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-CB', 'cobee-bryant', 'Cobee Bryant', 'Atlanta Falcons', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-CD', 'chimere-dike', 'Chimere Dike', 'Tennessee Titans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-CLO', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-CS', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-CSC', 'carson-schwesinger', 'Carson Schwesinger', 'Cleveland Browns', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-CW', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DA', 'darius-alexander', 'Darius Alexander', 'New York Giants', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DB', 'denzel-burke', 'Denzel Burke', 'Arizona Cardinals', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DG', 'dj-giddens', 'DJ Giddens', 'Indianapolis Colts', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DGA', 'dillon-gabriel', 'Dillon Gabriel', 'Cleveland Browns', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DJ', 'donovan-jackson', 'Donovan Jackson', 'Minnesota Vikings', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DP', 'darien-porter', 'Darien Porter', 'Las Vegas Raiders', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DS', 'danny-stutsman', 'Danny Stutsman', 'New Orleans Saints', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DSA', 'dylan-sampson', 'Dylan Sampson', 'Cleveland Browns', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-DTJ', 'donte-thornton-jr', 'Dont''e Thornton Jr.', 'Las Vegas Raiders', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-EA', 'elic-ayomanor', 'Elic Ayomanor', 'Tennessee Titans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-EAR', 'elijah-arroyo', 'Elijah Arroyo', 'Seattle Seahawks', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-GH', 'gunnar-helm', 'Gunnar Helm', 'Tennessee Titans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-GZ', 'grey-zabel', 'Grey Zabel', 'Seattle Seahawks', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-HF', 'harold-fannin-jr', 'Harold Fannin Jr.', 'Cleveland Browns', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-IB', 'isaiah-bond', 'Isaiah Bond', 'Cleveland Browns', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-IT', 'isaac-teslaa', 'Isaac TeSlaa', 'Detroit Lions', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JAH', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JB', 'jordan-burch', 'Jordan Burch', 'Arizona Cardinals', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JBA', 'jandae-barron', 'Jandae Barron', 'Denver Broncos', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JCA', 'jamaree-caldwell', 'Jamaree Caldwell', 'Los Angeles Chargers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JEB', 'jeffrey-bassa', 'Jeffrey Bassa', 'Kansas City Chiefs', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JHI', 'jay-higgins-iv', 'Jay Higgins IV', 'Baltimore Ravens', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JK', 'jack-kiser', 'Jack Kiser', 'Jacksonville Jaguars', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JN', 'jaylin-noel', 'Jaylin Noel', 'Houston Texans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JOS', 'josaiah-stewart', 'Josaiah Stewart', 'Los Angeles Rams', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JOSA', 'jonas-sanker', 'Jonas Sanker', 'New Orleans Saints', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JR', 'jalen-royals', 'Jalen Royals', 'Kansas City Chiefs', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JSA', 'jonah-savaiinaea', 'Jonah Savaiinaea', 'Miami Dolphins', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JSAW', 'jack-sawyer', 'Jack Sawyer', 'Pittsburgh Steelers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JSI', 'josh-simmons', 'Josh Simmons', 'Kansas City Chiefs', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JTU', 'jt-tuimoloau', 'JT Tuimoloau', 'Indianapolis Colts', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-JWA', 'jalon-walker', 'Jalon Walker', 'Atlanta Falcons', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-KB', 'kelvin-banks-jr', 'Kelvin Banks Jr.', 'New Orleans Saints', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-KG', 'kenneth-grant', 'Kenneth Grant', 'Miami Dolphins', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-KJ', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-KKE', 'kyle-kennard', 'Kyle Kennard', 'Los Angeles Chargers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-KM', 'kalel-mullings', 'Kalel Mullings', 'Tennessee Titans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-KMO', 'kyle-monangai', 'Kyle Monangai', 'Chicago Bears', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-KW', 'kyle-williams', 'Kyle Williams', 'New England Patriots', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-LA', 'lequint-allen-jr', 'LeQuint Allen Jr.', 'Jacksonville Jaguars', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-LR', 'lathan-ransom', 'Lathan Ransom', 'Carolina Panthers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-ME', 'mitchell-evans', 'Mitchell Evans', 'Carolina Panthers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-MG', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-MGR', 'mason-graham', 'Mason Graham', 'Cleveland Browns', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-MGRE', 'mike-green', 'Mike Green', 'Baltimore Ravens', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-MMB', 'marcus-mbow', 'Marcus Mbow', 'New York Giants', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-MMO', 'malachi-moore', 'Malachi Moore', 'New York Jets', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-MST', 'malaki-starks', 'Malaki Starks', 'Baltimore Ravens', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-MT', 'mason-taylor', 'Mason Taylor', 'New York Jets', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-MW', 'mykel-williams', 'Mykel Williams', 'San Francisco 49ers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-NM', 'nick-martin', 'Nick Martin', 'San Francisco 49ers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-NS', 'nic-scourton', 'Nic Scourton', 'Carolina Panthers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-OG', 'ollie-gordon-ii', 'Ollie Gordon II', 'Miami Dolphins', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-OH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-ON', 'omarr-norman-lott', 'Omarr Norman-Lott', 'Kansas City Chiefs', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-PB', 'pat-bryant', 'Pat Bryant', 'Denver Broncos', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-QJ', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-QR', 'quincy-riley', 'Quincy Riley', 'New Orleans Saints', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-SM', 'smael-mondon-jr', 'Smael Mondon Jr.', 'Philadelphia Eagles', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-SS', 'shedeur-sanders', 'Shedeur Sanders', 'Cleveland Browns', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-SST', 'shemar-stewart', 'Shemar Stewart', 'Cincinnati Bengals', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-ST', 'shemar-turner', 'Shemar Turner', 'Chicago Bears', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-SW', 'savion-williams', 'Savion Williams', 'Green Bay Packers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TBR', 'tahj-brooks', 'Tahj Brooks', 'Cincinnati Bengals', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TF', 'tai-felton', 'Tai Felton', 'Minnesota Vikings', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TFE', 'terrance-ferguson', 'Terrance Ferguson', 'Los Angeles Rams', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TH', 'tory-horton', 'Tory Horton', 'Seattle Seahawks', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-THA', 'tre-harris', 'Tre Harris III', 'Los Angeles Chargers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-THE', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-THU', 'travis-hunter', 'Travis Hunter', 'Jacksonville Jaguars', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TM', 'tetairoa-mcmillan', 'Tetairoa McMillan', 'Carolina Panthers', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TR', 'ty-robinson', 'Ty Robinson', 'Philadelphia Eagles', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TRA', 'tate-ratledge', 'Tate Ratledge', 'Detroit Lions', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TW', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-TWI', 'tyleik-williams', 'Tyleik Williams', 'Detroit Lions', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-WC', 'will-campbell', 'Will Campbell', 'New England Patriots', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-WM', 'woody-marks', 'Woody Marks', 'Houston Texans', false)
    (2025, 'Rookie Prem1ere Patch Autographs', 'RPPA-XW', 'xavier-watts', 'Xavier Watts', 'Atlanta Falcons', false)
    (2025, 'Rookie Relics', 'RR-AC', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2025, 'Rookie Relics', 'RR-AJ', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Rookie Relics', 'RR-CL', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, 'Rookie Relics', 'RR-CS', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Rookie Relics', 'RR-CW', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Rookie Relics', 'RR-DG', 'dillon-gabriel', 'Dillon Gabriel', 'Cleveland Browns', false)
    (2025, 'Rookie Relics', 'RR-EAY', 'elic-ayomanor', 'Elic Ayomanor', 'Tennessee Titans', false)
    (2025, 'Rookie Relics', 'RR-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookie Relics', 'RR-ERR', 'elijah-arroyo', 'Elijah Arroyo', 'Seattle Seahawks', false)
    (2025, 'Rookie Relics', 'RR-JB', 'jack-bech', 'Jack Bech', 'Las Vegas Raiders', false)
    (2025, 'Rookie Relics', 'RR-JBL', 'jaydon-blue', 'Jaydon Blue', 'Dallas Cowboys', false)
    (2025, 'Rookie Relics', 'RR-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Rookie Relics', 'RR-JH', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2025, 'Rookie Relics', 'RR-JL', 'jaylin-lane', 'Jaylin Lane', 'Washington Commanders', false)
    (2025, 'Rookie Relics', 'RR-JN', 'jaylin-noel', 'Jaylin Noel', 'Houston Texans', false)
    (2025, 'Rookie Relics', 'RR-JR', 'jalen-royals', 'Jalen Royals', 'Kansas City Chiefs', false)
    (2025, 'Rookie Relics', 'RR-KJ', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2025, 'Rookie Relics', 'RR-KM', 'kyle-mccord', 'Kyle McCord', 'Philadelphia Eagles', false)
    (2025, 'Rookie Relics', 'RR-KWI', 'kyle-williams', 'Kyle Williams', 'New England Patriots', false)
    (2025, 'Rookie Relics', 'RR-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'Rookie Relics', 'RR-MG', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Rookie Relics', 'RR-MT', 'mason-taylor', 'Mason Taylor', 'New York Jets', false)
    (2025, 'Rookie Relics', 'RR-MW', 'mykel-williams', 'Mykel Williams', 'San Francisco 49ers', false)
    (2025, 'Rookie Relics', 'RR-OH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Rookie Relics', 'RR-PB', 'pat-bryant', 'Pat Bryant', 'Denver Broncos', false)
    (2025, 'Rookie Relics', 'RR-QJ', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2025, 'Rookie Relics', 'RR-RH', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2025, 'Rookie Relics', 'RR-RL', 'riley-leonard', 'Riley Leonard', 'Indianapolis Colts', false)
    (2025, 'Rookie Relics', 'RR-SW', 'savion-williams', 'Savion Williams', 'Green Bay Packers', false)
    (2025, 'Rookie Relics', 'RR-TET', 'trevor-etienne', 'Trevor Etienne', 'Carolina Panthers', false)
    (2025, 'Rookie Relics', 'RR-TF', 'tai-felton', 'Tai Felton', 'Minnesota Vikings', false)
    (2025, 'Rookie Relics', 'RR-TFE', 'terrance-ferguson', 'Terrance Ferguson', 'Los Angeles Rams', false)
    (2025, 'Rookie Relics', 'RR-TH', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2025, 'Rookie Relics', 'RR-THA', 'tre-harris', 'Tre Harris III', 'Los Angeles Chargers', false)
    (2025, 'Rookie Relics', 'RR-TJ', 'tez-johnson', 'Tez Johnson', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookie Relics', 'RR-TS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2025, 'Rookie Relics', 'RR-TW', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Rookie Relics', 'RR-WH', 'will-howard', 'Will Howard', 'Pittsburgh Steelers', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2025, 'Rookie Prem1ere Patch Autographs', 'Standard Autograph', 1, true, true)
    (2025, 'Rookie Relics', 'Standard', null, true, false)
    (2025, 'Rookie Relics', 'Green Refractor', 99, false, false)
    (2025, 'Rookie Relics', 'Gold Refractor', 50, false, false)
    (2025, 'Rookie Relics', 'Orange Refractor', 25, false, false)
    (2025, 'Rookie Relics', 'Red Refractor', 5, false, false)
    (2025, 'Rookie Relics', 'SuperFractor', 1, false, false);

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
