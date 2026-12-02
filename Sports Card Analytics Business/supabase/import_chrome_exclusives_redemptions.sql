-- Chrome catalog exclusives and redemptions. Apply after the prior expansion and follow-up scripts.
-- FAR-* and GOLDA/GOLD-DUAL-* are catalog identifiers for entries without published card numbers.
-- https://ripped.topps.com/topps-chrome-baseball-big-apple-refractors-a-fanatics-fest-exclusive-product/
do $$
declare
  item record;
  entry_key bigint;
  card_key bigint;
begin
  perform pg_advisory_xact_lock(hashtext('chrome-catalog-followup'));
  create temp table chrome_extras (
    product text, number text, group_name text, player_slug text, player_name text,
    team_slug text, team_name text, variant_name text, print_run integer, signed boolean,
    primary key (product, number, player_slug)
  ) on commit drop;

  insert into pg_temp.chrome_extras values
    ('2025-topps-chrome-baseball', 'FAR-aaron-nola', 'Fanatics Authentics Redemption', 'aaron-nola', 'Aaron Nola', 'philadelphia-phillies', 'Philadelphia Phillies', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-adolis-garcia', 'Fanatics Authentics Redemption', 'adolis-garcia', 'Adolis Garcia', 'rangers', 'Texas Rangers', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-bo-jackson', 'Fanatics Authentics Redemption', 'bo-jackson', 'Bo Jackson', 'chicago-white-sox', 'Chicago White Sox', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-brooks-lee', 'Fanatics Authentics Redemption', 'brooks-lee', 'Brooks Lee', 'minnesota-twins', 'Minnesota Twins', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-bryan-reynolds', 'Fanatics Authentics Redemption', 'bryan-reynolds', 'Bryan Reynolds', 'pittsburgh-pirates', 'Pittsburgh Pirates', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-cam-smith', 'Fanatics Authentics Redemption', 'cam-smith', 'Cam Smith', 'houston-astros', 'Houston Astros', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-carl-yastrzemski', 'Fanatics Authentics Redemption', 'carl-yastrzemski', 'Carl Yastrzemski', 'boston-red-sox', 'Boston Red Sox', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-dansby-swanson', 'Fanatics Authentics Redemption', 'dansby-swanson', 'Dansby Swanson', 'chicago-cubs', 'Chicago Cubs', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-eddie-murray', 'Fanatics Authentics Redemption', 'eddie-murray', 'Eddie Murray', 'baltimore-orioles', 'Baltimore Orioles', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-fernando-tatis-jr', 'Fanatics Authentics Redemption', 'fernando-tatis-jr', 'Fernando Tatis Jr.', 'san-diego-padres', 'San Diego Padres', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-francisco-lindor', 'Fanatics Authentics Redemption', 'francisco-lindor', 'Francisco Lindor', 'new-york-mets', 'New York Mets', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-ichiro', 'Fanatics Authentics Redemption', 'ichiro', 'Ichiro', 'seattle-mariners', 'Seattle Mariners', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-jackson-chourio', 'Fanatics Authentics Redemption', 'jackson-chourio', 'Jackson Chourio', 'milwaukee-brewers', 'Milwaukee Brewers', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-jasson-dominguez', 'Fanatics Authentics Redemption', 'jasson-dominguez', 'Jasson Domínguez', 'yankees', 'New York Yankees', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-jose-ramirez', 'Fanatics Authentics Redemption', 'jose-ramirez', 'José Ramírez', 'cleveland-guardians', 'Cleveland Guardians', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-juan-soto', 'Fanatics Authentics Redemption', 'juan-soto', 'Juan Soto', 'washington-nationals', 'Washington Nationals', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-junior-caminero', 'Fanatics Authentics Redemption', 'junior-caminero', 'Junior Caminero', 'tampa-bay-rays', 'Tampa Bay Rays', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-kerry-carpenter', 'Fanatics Authentics Redemption', 'kerry-carpenter', 'Kerry Carpenter', 'detroit-tigers', 'Detroit Tigers', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-kirk-gibson', 'Fanatics Authentics Redemption', 'kirk-gibson', 'Kirk Gibson', 'los-angeles-dodgers', 'Los Angeles Dodgers', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-luis-severino', 'Fanatics Authentics Redemption', 'luis-severino', 'Luis Severino', 'athletics', 'Athletics', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-miguel-cabrera', 'Fanatics Authentics Redemption', 'miguel-cabrera', 'Miguel Cabrera', 'florida-marlins', 'Florida Marlins', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-randy-johnson', 'Fanatics Authentics Redemption', 'randy-johnson', 'Randy Johnson', 'arizona-diamondbacks', 'Arizona Diamondbacks', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-reggie-jackson', 'Fanatics Authentics Redemption', 'reggie-jackson', 'Reggie Jackson', 'california-angels', 'California Angels', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-ronald-acuna-jr', 'Fanatics Authentics Redemption', 'ronald-acuna-jr', 'Ronald Acuña Jr.', 'atlanta-braves', 'Atlanta Braves', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-salvador-perez', 'Fanatics Authentics Redemption', 'salvador-perez', 'Salvador Perez', 'kansas-city-royals', 'Kansas City Royals', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-stan-musial', 'Fanatics Authentics Redemption', 'stan-musial', 'Stan Musial', 'st-louis-cardinals', 'St. Louis Cardinals', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-todd-helton', 'Fanatics Authentics Redemption', 'todd-helton', 'Todd Helton', 'colorado-rockies', 'Colorado Rockies', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-tony-perez', 'Fanatics Authentics Redemption', 'tony-perez', 'Tony Pérez', 'cincinnati-reds', 'Cincinnati Reds', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-vladimir-guerrero-jr', 'Fanatics Authentics Redemption', 'vladimir-guerrero-jr', 'Vladimir Guerrero Jr.', 'toronto-blue-jays', 'Toronto Blue Jays', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'FAR-willy-adames', 'Fanatics Authentics Redemption', 'willy-adames', 'Willy Adames', 'san-francisco-giants', 'San Francisco Giants', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-adolis-garcia', 'Fanatics Authentics Redemption', 'adolis-garcia', 'Adolis Garcia', 'rangers', 'Texas Rangers', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-bobby-witt-jr', 'Fanatics Authentics Redemption', 'bobby-witt-jr', 'Bobby Witt Jr.', 'kansas-city-royals', 'Kansas City Royals', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-bryce-harper', 'Fanatics Authentics Redemption', 'bryce-harper', 'Bryce Harper', 'philadelphia-phillies', 'Philadelphia Phillies', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-cam-smith', 'Fanatics Authentics Redemption', 'cam-smith', 'Cam Smith', 'houston-astros', 'Houston Astros', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-corbin-carroll', 'Fanatics Authentics Redemption', 'corbin-carroll', 'Corbin Carroll', 'arizona-diamondbacks', 'Arizona Diamondbacks', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-dansby-swanson', 'Fanatics Authentics Redemption', 'dansby-swanson', 'Dansby Swanson', 'chicago-cubs', 'Chicago Cubs', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-dylan-crews', 'Fanatics Authentics Redemption', 'dylan-crews', 'Dylan Crews', 'washington-nationals', 'Washington Nationals', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-hunter-greene', 'Fanatics Authentics Redemption', 'hunter-greene', 'Hunter Greene', 'cincinnati-reds', 'Cincinnati Reds', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-ichiro', 'Fanatics Authentics Redemption', 'ichiro', 'Ichiro', 'florida-marlins', 'Florida Marlins', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-jackson-holliday', 'Fanatics Authentics Redemption', 'jackson-holliday', 'Jackson Holliday', 'baltimore-orioles', 'Baltimore Orioles', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-jim-thome', 'Fanatics Authentics Redemption', 'jim-thome', 'Jim Thome', 'chicago-white-sox', 'Chicago White Sox', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-joe-mauer', 'Fanatics Authentics Redemption', 'joe-mauer', 'Joe Mauer', 'minnesota-twins', 'Minnesota Twins', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-julio-rodriguez', 'Fanatics Authentics Redemption', 'julio-rodriguez', 'Julio Rodriguez', 'seattle-mariners', 'Seattle Mariners', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-junior-caminero', 'Fanatics Authentics Redemption', 'junior-caminero', 'Junior Caminero', 'tampa-bay-rays', 'Tampa Bay Rays', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-manny-machado', 'Fanatics Authentics Redemption', 'manny-machado', 'Manny Machado', 'san-diego-padres', 'San Diego Padres', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-mariano-rivera', 'Fanatics Authentics Redemption', 'mariano-rivera', 'Mariano Rivera', 'yankees', 'New York Yankees', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-mike-trout', 'Fanatics Authentics Redemption', 'mike-trout', 'Mike Trout', 'angels', 'Los Angeles Angels', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-nick-kurtz', 'Fanatics Authentics Redemption', 'nick-kurtz', 'Nick Kurtz', 'athletics', 'Athletics', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-nomar-garciaparra', 'Fanatics Authentics Redemption', 'nomar-garciaparra', 'Nomar Garciaparra', 'boston-red-sox', 'Boston Red Sox', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-ozzie-smith', 'Fanatics Authentics Redemption', 'ozzie-smith', 'Ozzie Smith', 'st-louis-cardinals', 'St. Louis Cardinals', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-paul-skenes', 'Fanatics Authentics Redemption', 'paul-skenes', 'Paul Skenes', 'pittsburgh-pirates', 'Pittsburgh Pirates', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-pete-alonso', 'Fanatics Authentics Redemption', 'pete-alonso', 'Pete Alonso', 'new-york-mets', 'New York Mets', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-roki-sasaki', 'Fanatics Authentics Redemption', 'roki-sasaki', 'Roki Sasaki', 'los-angeles-dodgers', 'Los Angeles Dodgers', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-ronald-acuna-jr', 'Fanatics Authentics Redemption', 'ronald-acuna-jr', 'Ronald Acuña Jr.', 'atlanta-braves', 'Atlanta Braves', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-tanner-bibee', 'Fanatics Authentics Redemption', 'tanner-bibee', 'Tanner Bibee', 'cleveland-guardians', 'Cleveland Guardians', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-tarik-skubal', 'Fanatics Authentics Redemption', 'tarik-skubal', 'Tarik Skubal', 'detroit-tigers', 'Detroit Tigers', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-todd-helton', 'Fanatics Authentics Redemption', 'todd-helton', 'Todd Helton', 'colorado-rockies', 'Colorado Rockies', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-vladimir-guerrero-jr', 'Fanatics Authentics Redemption', 'vladimir-guerrero-jr', 'Vladimir Guerrero Jr.', 'toronto-blue-jays', 'Toronto Blue Jays', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-william-contreras', 'Fanatics Authentics Redemption', 'william-contreras', 'William Contreras', 'milwaukee-brewers', 'Milwaukee Brewers', 'Redemption', null, false),
    ('2025-topps-chrome-update-baseball', 'FAR-willy-adames', 'Fanatics Authentics Redemption', 'willy-adames', 'Willy Adames', 'san-francisco-giants', 'San Francisco Giants', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-alex-rodriguez', 'Fanatics Authentics Redemption', 'alex-rodriguez', 'Alex Rodriguez', 'yankees', 'New York Yankees', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-austin-riley', 'Fanatics Authentics Redemption', 'austin-riley', 'Austin Riley', 'atlanta-braves', 'Atlanta Braves', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-bobby-witt-jr', 'Fanatics Authentics Redemption', 'bobby-witt-jr', 'Bobby Witt Jr.', 'kansas-city-royals', 'Kansas City Royals', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-byron-buxton', 'Fanatics Authentics Redemption', 'byron-buxton', 'Byron Buxton', 'minnesota-twins', 'Minnesota Twins', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-cal-raleigh', 'Fanatics Authentics Redemption', 'cal-raleigh', 'Cal Raleigh', 'seattle-mariners', 'Seattle Mariners', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-carlton-fisk', 'Fanatics Authentics Redemption', 'carlton-fisk', 'Carlton Fisk', 'chicago-white-sox', 'Chicago White Sox', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-chase-utley', 'Fanatics Authentics Redemption', 'chase-utley', 'Chase Utley', 'philadelphia-phillies', 'Philadelphia Phillies', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-christian-yelich', 'Fanatics Authentics Redemption', 'christian-yelich', 'Christian Yelich', 'milwaukee-brewers', 'Milwaukee Brewers', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-craig-biggio', 'Fanatics Authentics Redemption', 'craig-biggio', 'Craig Biggio', 'houston-astros', 'Houston Astros', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-darryl-strawberry', 'Fanatics Authentics Redemption', 'darryl-strawberry', 'Darryl Strawberry', 'new-york-mets', 'New York Mets', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-dylan-crews', 'Fanatics Authentics Redemption', 'dylan-crews', 'Dylan Crews', 'washington-nationals', 'Washington Nationals', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-george-springer', 'Fanatics Authentics Redemption', 'george-springer', 'George Springer', 'toronto-blue-jays', 'Toronto Blue Jays', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-hunter-greene', 'Fanatics Authentics Redemption', 'hunter-greene', 'Hunter Greene', 'cincinnati-reds', 'Cincinnati Reds', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-jackson-holliday', 'Fanatics Authentics Redemption', 'jackson-holliday', 'Jackson Holliday', 'baltimore-orioles', 'Baltimore Orioles', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-jacob-degrom', 'Fanatics Authentics Redemption', 'jacob-degrom', 'Jacob deGrom', 'rangers', 'Texas Rangers', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-jordan-lawlar', 'Fanatics Authentics Redemption', 'jordan-lawlar', 'Jordan Lawlar', 'arizona-diamondbacks', 'Arizona Diamondbacks', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-jose-ramirez', 'Fanatics Authentics Redemption', 'jose-ramirez', 'José Ramírez', 'cleveland-guardians', 'Cleveland Guardians', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-masataka-yoshida', 'Fanatics Authentics Redemption', 'masataka-yoshida', 'Masataka Yoshida', 'boston-red-sox', 'Boston Red Sox', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-matt-holliday', 'Fanatics Authentics Redemption', 'matt-holliday', 'Matt Holliday', 'st-louis-cardinals', 'St. Louis Cardinals', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-miguel-cabrera', 'Fanatics Authentics Redemption', 'miguel-cabrera', 'Miguel Cabrera', 'miami-marlins', 'Miami Marlins', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-mookie-betts', 'Fanatics Authentics Redemption', 'mookie-betts', 'Mookie Betts', 'los-angeles-dodgers', 'Los Angeles Dodgers', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-nick-kurtz', 'Fanatics Authentics Redemption', 'nick-kurtz', 'Nick Kurtz', 'athletics', 'Athletics', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-oniel-cruz', 'Fanatics Authentics Redemption', 'oniel-cruz', 'Oniel Cruz', 'pittsburgh-pirates', 'Pittsburgh Pirates', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-riley-greene', 'Fanatics Authentics Redemption', 'riley-greene', 'Riley Greene', 'detroit-tigers', 'Detroit Tigers', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-shota-imanaga', 'Fanatics Authentics Redemption', 'shota-imanaga', 'Shota Imanaga', 'chicago-cubs', 'Chicago Cubs', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-tony-gwynn', 'Fanatics Authentics Redemption', 'tony-gwynn', 'Tony Gwynn', 'san-diego-padres', 'San Diego Padres', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-vladimir-guerrero', 'Fanatics Authentics Redemption', 'vladimir-guerrero', 'Vladimir Guerrero', 'angels', 'Los Angeles Angels', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-wade-boggs', 'Fanatics Authentics Redemption', 'wade-boggs', 'Wade Boggs', 'tampa-bay-rays', 'Tampa Bay Rays', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-will-clark', 'Fanatics Authentics Redemption', 'will-clark', 'Will Clark', 'san-francisco-giants', 'San Francisco Giants', 'Redemption', null, false),
    ('2026-topps-chrome-baseball', 'FAR-zac-veen', 'Fanatics Authentics Redemption', 'zac-veen', 'Zac Veen', 'colorado-rockies', 'Colorado Rockies', 'Redemption', null, false),
    ('2025-topps-chrome-baseball', 'GOLDA-DUAL-ohtani-judge', 'Gold Logoman Autograph Relics Redemption', 'shohei-ohtani', 'Shohei Ohtani', null, null, 'Standard Autograph', 1, true),
    ('2025-topps-chrome-baseball', 'GOLDA-DUAL-ohtani-judge', 'Gold Logoman Autograph Relics Redemption', 'aaron-judge', 'Aaron Judge', null, null, 'Standard Autograph', 1, true),
    ('2025-topps-chrome-baseball', 'GOLDA-DUAL-skubal-sale', 'Gold Logoman Autograph Relics Redemption', 'tarik-skubal', 'Tarik Skubal', null, null, 'Standard Autograph', 1, true),
    ('2025-topps-chrome-baseball', 'GOLDA-DUAL-skubal-sale', 'Gold Logoman Autograph Relics Redemption', 'chris-sale', 'Chris Sale', null, null, 'Standard Autograph', 1, true),
    ('2025-topps-chrome-baseball', 'GOLD-DUAL-ohtani-judge', 'Gold Logoman Relics Redemption', 'shohei-ohtani', 'Shohei Ohtani', null, null, 'Standard', 4, false),
    ('2025-topps-chrome-baseball', 'GOLD-DUAL-ohtani-judge', 'Gold Logoman Relics Redemption', 'aaron-judge', 'Aaron Judge', null, null, 'Standard', 4, false),
    ('2025-topps-chrome-baseball', 'GOLD-DUAL-skubal-sale', 'Gold Logoman Relics Redemption', 'tarik-skubal', 'Tarik Skubal', null, null, 'Standard', 4, false),
    ('2025-topps-chrome-baseball', 'GOLD-DUAL-skubal-sale', 'Gold Logoman Relics Redemption', 'chris-sale', 'Chris Sale', null, null, 'Standard', 4, false);

  if (select count(*) from public.checklist_entries
      where set_slug = '2024-topps-chrome-baseball' and checklist_group = 'Base'
        and required_for_completion) <> 300 then
    raise exception 'Import the 2024 Base checklist first';
  end if;

  insert into public.card_variants (checklist_entry_id, name)
  select id, 'Big Apple Refractor' from public.checklist_entries
  where set_slug = '2024-topps-chrome-baseball' and checklist_group = 'Base'
    and required_for_completion
  on conflict (checklist_entry_id, name) do nothing;

  -- Topps identifies Rookie Debut Patch Autographs as one-of-one cards.
  update public.card_variants v set print_run = 1
  from public.checklist_entries e
  where v.checklist_entry_id = e.id
    and e.set_slug = '2026-topps-chrome-update-baseball'
    and e.checklist_group = 'MLB Rookie Debut Patch Autographs'
    and v.is_base and v.print_run is null;

  insert into public.teams (slug, sport, league, name)
  select distinct on (team_slug) team_slug, 'baseball', 'MLB', team_name
  from pg_temp.chrome_extras where team_slug is not null order by team_slug, team_name
  on conflict (slug) do nothing;

  insert into public.players (slug, sport, name)
  select distinct on (player_slug) player_slug, 'baseball', player_name
  from pg_temp.chrome_extras order by player_slug, player_name
  on conflict (slug) do nothing;

  for item in
    select product, number, group_name, variant_name, print_run, signed,
           string_agg(player_name, ' / ' order by player_name) as title
    from pg_temp.chrome_extras
    group by product, number, group_name, variant_name, print_run, signed
  loop
    select e.id, e.card_id into entry_key, card_key
    from public.checklist_entries e
    where e.set_slug = item.product and e.card_number = item.number;

    if entry_key is null then
      insert into public.cards (sport, title) values ('baseball', item.title) returning id into card_key;
      insert into public.checklist_entries
        (sport, set_slug, card_id, card_number, required_for_completion, checklist_group)
      values ('baseball', item.product, card_key, item.number, false, item.group_name)
      returning id into entry_key;
    elsif not exists (
      select 1 from public.checklist_entries e
      where e.id = entry_key and e.checklist_group = item.group_name and not e.required_for_completion
    ) then
      raise exception 'Conflicting checklist entry: % %', item.product, item.number;
    end if;

    insert into public.card_subjects (sport, card_id, player, depicted_team)
    select 'baseball', card_key, player_slug, team_slug from pg_temp.chrome_extras
    where product = item.product and number = item.number
    on conflict (card_id, player) do nothing;

    insert into public.card_variants (checklist_entry_id, name, is_base, print_run, is_autographed)
    values (entry_key, item.variant_name, true, item.print_run, item.signed)
    on conflict (checklist_entry_id, name) do nothing;
  end loop;
end;
$$;

select e.set_slug, e.checklist_group, count(*) as entries
from public.checklist_entries e
where e.checklist_group = 'Fanatics Authentics Redemption'
  and e.set_slug in ('2025-topps-chrome-baseball', '2025-topps-chrome-update-baseball', '2026-topps-chrome-baseball')
group by e.set_slug, e.checklist_group
union all
select e.set_slug, 'Big Apple Refractor', count(*)
from public.checklist_entries e
join public.card_variants v on v.checklist_entry_id = e.id
where e.set_slug = '2024-topps-chrome-baseball' and v.name = 'Big Apple Refractor'
group by e.set_slug
order by 1, 2;
