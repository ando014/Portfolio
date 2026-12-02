-- 2025 Topps Chrome Update Baseball: Base checklist.
-- https://www.checklistinsider.com/2025-topps-chrome-update-series-baseball
-- USC45b is the catalog identifier for Cal Raleigh's printed USC45.
do $$
declare
  product constant text := '2025-topps-chrome-update-baseball';
  item record;
  card_key bigint;
  entry_key bigint;
begin
  perform pg_advisory_xact_lock(hashtext(product));
  insert into public.sports values ('baseball', 'Baseball') on conflict (slug) do nothing;
  insert into public.manufacturers values ('topps', 'Topps') on conflict (slug) do nothing;
  insert into public.card_sets (slug, sport, manufacturer, release_year, name)
  values (product, 'baseball', 'topps', 2025, 'Topps Chrome Update Baseball')
  on conflict (slug) do nothing;

  create temp table chrome_update_base (
    number text primary key, player_slug text, player_name text, team_slug text, team_name text
  ) on commit drop;
  insert into pg_temp.chrome_update_base values
  ('USC2', 'jose-trevino', 'Jose Trevino', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC3', 'justin-steele', 'Justin Steele', 'chicago-cubs', 'Chicago Cubs'),
  ('USC4', 'victor-mesa-jr', 'Victor Mesa Jr.', 'miami-marlins', 'Miami Marlins'),
  ('USC5', 'matt-svanson', 'Matt Svanson', 'st-louis-cardinals', 'St. Louis Cardinals'),
  ('USC6', 'brooks-lee', 'Brooks Lee', 'minnesota-twins', 'Minnesota Twins'),
  ('USC7', 'moises-ballesteros', 'Moisés Ballesteros', 'chicago-cubs', 'Chicago Cubs'),
  ('USC8', 'ryan-fitzgerald', 'Ryan Fitzgerald', 'minnesota-twins', 'Minnesota Twins'),
  ('USC9', 'marcelo-mayer', 'Marcelo Mayer', 'boston-red-sox', 'Boston Red Sox'),
  ('USC10', 'chris-paddack', 'Chris Paddack', 'detroit-tigers', 'Detroit Tigers'),
  ('USC11', 'carlos-santana', 'Carlos Santana', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC12', 'ryan-helsley', 'Ryan Helsley', 'new-york-mets', 'New York Mets'),
  ('USC13', 'ke-bryan-hayes', 'Ke''Bryan Hayes', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC14', 'blade-tidwell', 'Blade Tidwell', 'new-york-mets', 'New York Mets'),
  ('USC15', 'denzel-clarke', 'Denzel Clarke', 'athletics', 'Athletics'),
  ('USC16', 'bryan-woo', 'Bryan Woo', 'seattle-mariners', 'Seattle Mariners'),
  ('USC17', 'chandler-simpson', 'Chandler Simpson', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC18', 'chase-dollander', 'Chase Dollander', 'colorado-rockies', 'Colorado Rockies'),
  ('USC19', 'cam-smith', 'Cam Smith', 'houston-astros', 'Houston Astros'),
  ('USC20', 'garrett-mcdaniels', 'Garrett McDaniels', 'angels', 'Los Angeles Angels'),
  ('USC21', 'gage-workman', 'Gage Workman', 'detroit-tigers', 'Detroit Tigers'),
  ('USC22', 'yoan-moncada', 'Yoán Moncada', 'angels', 'Los Angeles Angels'),
  ('USC23', 'colton-gordon', 'Colton Gordon', 'houston-astros', 'Houston Astros'),
  ('USC24', 'shane-smith', 'Shane Smith', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC25', 'kevin-alcantara', 'Kevin Alcántara', 'chicago-cubs', 'Chicago Cubs'),
  ('USC26', 'christian-koss', 'Christian Koss', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC27', 'spencer-torkelson', 'Spencer Torkelson', 'detroit-tigers', 'Detroit Tigers'),
  ('USC28', 'zac-veen', 'Zac Veen', 'colorado-rockies', 'Colorado Rockies'),
  ('USC29', 'isaac-paredes', 'Isaac Paredes', 'houston-astros', 'Houston Astros'),
  ('USC30', 'clay-holmes', 'Clay Holmes', 'new-york-mets', 'New York Mets'),
  ('USC31', 'grant-wolfram', 'Grant Wolfram', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC32', 'harrison-bader', 'Harrison Bader', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC33', 'david-morgan', 'David Morgan', 'san-diego-padres', 'San Diego Padres'),
  ('USC34', 'caden-dana', 'Caden Dana', 'angels', 'Los Angeles Angels'),
  ('USC35', 'ronny-simon', 'Ronny Simon', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC36', 'michael-mcgreevy', 'Michael McGreevy', 'st-louis-cardinals', 'St. Louis Cardinals'),
  ('USC37', 'jake-burger', 'Jake Burger', 'rangers', 'Texas Rangers'),
  ('USC38', 'agustin-ramirez', 'Agustín Ramírez', 'miami-marlins', 'Miami Marlins'),
  ('USC39', 'jack-dreyer', 'Jack Dreyer', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC40', 'cedric-mullins', 'Cedric Mullins', 'new-york-mets', 'New York Mets'),
  ('USC41', 'alan-roden', 'Alan Roden', 'minnesota-twins', 'Minnesota Twins'),
  ('USC42', 'jack-leiter', 'Jack Leiter', 'rangers', 'Texas Rangers'),
  ('USC43', 'chase-lee', 'Chase Lee', 'detroit-tigers', 'Detroit Tigers'),
  ('USC44', 'mike-yastrzemski', 'Mike Yastrzemski', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC45', 'tommy-pham', 'Tommy Pham', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC45b', 'cal-raleigh', 'Cal Raleigh', 'seattle-mariners', 'Seattle Mariners'),
  ('USC46', 'joc-pederson', 'Joc Pederson', 'rangers', 'Texas Rangers'),
  ('USC47', 'drew-avans', 'Drew Avans', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC48', 'jackson-jobe', 'Jackson Jobe', 'detroit-tigers', 'Detroit Tigers'),
  ('USC49', 'mick-abel', 'Mick Abel', 'minnesota-twins', 'Minnesota Twins'),
  ('USC50', 'kyle-stowers', 'Kyle Stowers', 'miami-marlins', 'Miami Marlins'),
  ('USC51', 'amed-rosario', 'Amed Rosario', 'yankees', 'New York Yankees'),
  ('USC52', 'shane-bieber', 'Shane Bieber', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC53', 'luisangel-acuna', 'Luisangel Acuña', 'new-york-mets', 'New York Mets'),
  ('USC54', 'trent-grisham', 'Trent Grisham', 'yankees', 'New York Yankees'),
  ('USC55', 'walker-buehler', 'Walker Buehler', 'boston-red-sox', 'Boston Red Sox'),
  ('USC56', 'eric-wagaman', 'Eric Wagaman', 'miami-marlins', 'Miami Marlins'),
  ('USC57', 'victor-caratini', 'Victor Caratini', 'houston-astros', 'Houston Astros'),
  ('USC58', 'maverick-handley', 'Maverick Handley', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC59', 'yusei-kikuchi', 'Yusei Kikuchi', 'angels', 'Los Angeles Angels'),
  ('USC60', 'jose-iglesias', 'Jose Iglesias', 'san-diego-padres', 'San Diego Padres'),
  ('USC61', 'justin-hagenman', 'Justin Hagenman', 'new-york-mets', 'New York Mets'),
  ('USC62', 'josh-naylor', 'Josh Naylor', 'seattle-mariners', 'Seattle Mariners'),
  ('USC63', 'cade-horton', 'Cade Horton', 'chicago-cubs', 'Chicago Cubs'),
  ('USC64', 'rich-hill', 'Rich Hill', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC65', 'logan-henderson', 'Logan Henderson', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC66', 'ryan-mcmahon', 'Ryan McMahon', 'yankees', 'New York Yankees'),
  ('USC67', 'willi-castro', 'Willi Castro', 'chicago-cubs', 'Chicago Cubs'),
  ('USC68', 'jonathan-aranda', 'Jonathan Aranda', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC69', 'noah-cameron', 'Noah Cameron', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC70', 'maikel-garcia', 'Maikel Garcia', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC71', 'ryan-o-hearn', 'Ryan O''Hearn', 'san-diego-padres', 'San Diego Padres'),
  ('USC72', 'cole-henry', 'Cole Henry', 'washington-nationals', 'Washington Nationals'),
  ('USC73', 'roki-sasaki', 'Roki Sasaki', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC74', 'tsung-che-cheng', 'Tsung-Che Cheng', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC75', 'chase-meidroth', 'Chase Meidroth', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC76', 'pete-crow-armstrong', 'Pete Crow-Armstrong', 'chicago-cubs', 'Chicago Cubs'),
  ('USC77', 'brad-lord', 'Brad Lord', 'washington-nationals', 'Washington Nationals'),
  ('USC78', 'yaramil-hiraldo', 'Yaramil Hiraldo', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC79', 'tim-elko', 'Tim Elko', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC80', 'tyler-locklear', 'Tyler Locklear', 'arizona-diamondbacks', 'Arizona Diamondbacks'),
  ('USC81', 'willie-maciver', 'Willie MacIver', 'athletics', 'Athletics'),
  ('USC82', 'caleb-durbin', 'Caleb Durbin', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC83', 'blaine-crim', 'Blaine Crim', 'rangers', 'Texas Rangers'),
  ('USC84', 'carlos-duran', 'Carlos Duran', 'athletics', 'Athletics'),
  ('USC85', 'jp-sears', 'JP Sears', 'san-diego-padres', 'San Diego Padres'),
  ('USC86', 'liam-hicks', 'Liam Hicks', 'miami-marlins', 'Miami Marlins'),
  ('USC87', 'mick-abel', 'Mick Abel', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC88', 'drake-baldwin', 'Drake Baldwin', 'atlanta-braves', 'Atlanta Braves'),
  ('USC89', 'erick-fedde', 'Erick Fedde', 'atlanta-braves', 'Atlanta Braves'),
  ('USC90', 'chad-patrick', 'Chad Patrick', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC91', 'max-kepler', 'Max Kepler', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC92', 'adrian-del-castillo', 'Adrian Del Castillo', 'arizona-diamondbacks', 'Arizona Diamondbacks'),
  ('USC93', 'moises-ballesteros', 'Moisés Ballesteros', 'chicago-cubs', 'Chicago Cubs'),
  ('USC94', 'coby-mayo', 'Coby Mayo', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC95', 'james-wood', 'James Wood', 'washington-nationals', 'Washington Nationals'),
  ('USC96', 'drake-baldwin', 'Drake Baldwin', 'atlanta-braves', 'Atlanta Braves'),
  ('USC97', 'chase-petty', 'Chase Petty', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC98', 'tyler-tolbert', 'Tyler Tolbert', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC99', 'matt-gorski', 'Matt Gorski', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC100', 'seranthony-dominguez', 'Seranthony Domínguez', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC101', 'paxton-schultz', 'Paxton Schultz', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC102', 'cade-horton', 'Cade Horton', 'chicago-cubs', 'Chicago Cubs'),
  ('USC103', 'nic-enright', 'Nic Enright', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC104', 'tim-tawa', 'Tim Tawa', 'arizona-diamondbacks', 'Arizona Diamondbacks'),
  ('USC105', 'rafael-devers', 'Rafael Devers', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC106', 'luke-keaschall', 'Luke Keaschall', 'minnesota-twins', 'Minnesota Twins'),
  ('USC107', 'ryan-gusto', 'Ryan Gusto', 'houston-astros', 'Houston Astros'),
  ('USC108', 'andres-munoz', 'Andrés Muñoz', 'seattle-mariners', 'Seattle Mariners'),
  ('USC109', 'junior-caminero', 'Junior Caminero', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC110', 'rhett-lowder', 'Rhett Lowder', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC111', 'will-wagner', 'Will Wagner', 'san-diego-padres', 'San Diego Padres'),
  ('USC112', 'caleb-durbin', 'Caleb Durbin', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC113', 'jorbit-vivas', 'Jorbit Vivas', 'yankees', 'New York Yankees'),
  ('USC114', 'nick-pivetta', 'Nick Pivetta', 'san-diego-padres', 'San Diego Padres'),
  ('USC115', 'kris-bubic', 'Kris Bubic', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC116', 'ryan-johnson', 'Ryan Johnson', 'angels', 'Los Angeles Angels'),
  ('USC117', 'marcelo-mayer', 'Marcelo Mayer', 'boston-red-sox', 'Boston Red Sox'),
  ('USC118', 'wilyer-abreu', 'Wilyer Abreu', 'boston-red-sox', 'Boston Red Sox'),
  ('USC119', 'doug-nikhazy', 'Doug Nikhazy', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC120', 'jhoan-duran', 'Jhoan Duran', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC121', 'jace-jung', 'Jace Jung', 'detroit-tigers', 'Detroit Tigers'),
  ('USC122', 'danny-jansen', 'Danny Jansen', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC123', 'ryan-rolison', 'Ryan Rolison', 'colorado-rockies', 'Colorado Rockies'),
  ('USC124', 'caleb-freeman', 'Caleb Freeman', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC125', 'eugenio-suarez', 'Eugenio Suárez', 'seattle-mariners', 'Seattle Mariners'),
  ('USC126', 'ceddanne-rafaela', 'Ceddanne Rafaela', 'boston-red-sox', 'Boston Red Sox'),
  ('USC127', 'gunnar-hoglund', 'Gunnar Hoglund', 'athletics', 'Athletics'),
  ('USC128', 'hayden-senger', 'Hayden Senger', 'new-york-mets', 'New York Mets'),
  ('USC129', 'dalton-rushing', 'Dalton Rushing', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC130', 'nestor-cortes', 'Nestor Cortes', 'san-diego-padres', 'San Diego Padres'),
  ('USC131', 'craig-yoho', 'Craig Yoho', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC132', 'spencer-schwellenbach', 'Spencer Schwellenbach', 'atlanta-braves', 'Atlanta Braves'),
  ('USC133', 'jorge-soler', 'Jorge Soler', 'angels', 'Los Angeles Angels'),
  ('USC134', 'luke-keaschall', 'Luke Keaschall', 'minnesota-twins', 'Minnesota Twins'),
  ('USC135', 'matt-shaw', 'Matt Shaw', 'chicago-cubs', 'Chicago Cubs'),
  ('USC136', 'john-rave', 'John Rave', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC137', 'austin-slater', 'Austin Slater', 'yankees', 'New York Yankees'),
  ('USC138', 'ben-rice', 'Ben Rice', 'yankees', 'New York Yankees'),
  ('USC139', 'tirso-ornelas', 'Tirso Ornelas', 'san-diego-padres', 'San Diego Padres'),
  ('USC140', 'luis-mey', 'Luis Mey', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC141', 'logan-vanwey', 'Logan VanWey', 'houston-astros', 'Houston Astros'),
  ('USC142', 'braxton-ashcraft', 'Braxton Ashcraft', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC143', 'adael-amador', 'Adael Amador', 'colorado-rockies', 'Colorado Rockies'),
  ('USC144', 'ramon-laureano', 'Ramón Laureano', 'san-diego-padres', 'San Diego Padres'),
  ('USC145', 'cam-smith', 'Cam Smith', 'houston-astros', 'Houston Astros'),
  ('USC146', 'daylen-lile', 'Daylen Lile', 'washington-nationals', 'Washington Nationals'),
  ('USC147', 'taylor-rogers', 'Taylor Rogers', 'chicago-cubs', 'Chicago Cubs'),
  ('USC148', 'tyler-rogers', 'Tyler Rogers', 'new-york-mets', 'New York Mets'),
  ('USC149', 'hyeseong-kim', 'Hyeseong Kim', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC150', 'jacob-wilson', 'Jacob Wilson', 'athletics', 'Athletics'),
  ('USC151', 'dalton-rushing', 'Dalton Rushing', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC152', 'camilo-doval', 'Camilo Doval', 'yankees', 'New York Yankees'),
  ('USC153', 'tylor-megill', 'Tylor Megill', 'new-york-mets', 'New York Mets'),
  ('USC154', 'robert-hassell-iii', 'Robert Hassell III', 'washington-nationals', 'Washington Nationals'),
  ('USC155', 'carson-mccusker', 'Carson McCusker', 'minnesota-twins', 'Minnesota Twins'),
  ('USC156', 'tyler-callihan', 'Tyler Callihan', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC157', 'thomas-saggese', 'Thomas Saggese', 'st-louis-cardinals', 'St. Louis Cardinals'),
  ('USC158', 'randal-grichuk', 'Randal Grichuk', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC159', 'hayden-birdsong', 'Hayden Birdsong', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC160', 'kumar-rocker', 'Kumar Rocker', 'rangers', 'Texas Rangers'),
  ('USC161', 'mason-fluharty', 'Mason Fluharty', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC162', 'merrill-kelly', 'Merrill Kelly', 'rangers', 'Texas Rangers'),
  ('USC163', 'aj-blubaugh', 'AJ Blubaugh', 'houston-astros', 'Houston Astros'),
  ('USC164', 'carlos-correa', 'Carlos Correa', 'houston-astros', 'Houston Astros'),
  ('USC165', 'edgar-quero', 'Edgar Quero', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC166', 'matthew-lugo', 'Matthew Lugo', 'angels', 'Los Angeles Angels'),
  ('USC167', 'dustin-may', 'Dustin May', 'boston-red-sox', 'Boston Red Sox'),
  ('USC168', 'ben-williamson', 'Ben Williamson', 'seattle-mariners', 'Seattle Mariners'),
  ('USC169', 'edgar-quero', 'Edgar Quero', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC170', 'justin-turner', 'Justin Turner', 'chicago-cubs', 'Chicago Cubs'),
  ('USC171', 'zebby-matthews', 'Zebby Matthews', 'minnesota-twins', 'Minnesota Twins'),
  ('USC172', 'nathan-wiles', 'Nathan Wiles', 'atlanta-braves', 'Atlanta Braves'),
  ('USC173', 'carson-palmquist', 'Carson Palmquist', 'colorado-rockies', 'Colorado Rockies'),
  ('USC174', 'alejandro-osuna', 'Alejandro Osuna', 'rangers', 'Texas Rangers'),
  ('USC175', 'chase-dollander', 'Chase Dollander', 'colorado-rockies', 'Colorado Rockies'),
  ('USC176', 'jake-mangum', 'Jake Mangum', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC177', 'thomas-harrington', 'Thomas Harrington', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC178', 'nick-kurtz', 'Nick Kurtz', 'athletics', 'Athletics'),
  ('USC179', 'chandler-simpson', 'Chandler Simpson', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC180', 'nick-kurtz', 'Nick Kurtz', 'athletics', 'Athletics'),
  ('USC181', 'cade-gibson', 'Cade Gibson', 'miami-marlins', 'Miami Marlins'),
  ('USC182', 'david-bednar', 'David Bednar', 'yankees', 'New York Yankees'),
  ('USC183', 'max-meyer', 'Max Meyer', 'miami-marlins', 'Miami Marlins'),
  ('USC184', 'matthew-boyd', 'Matthew Boyd', 'chicago-cubs', 'Chicago Cubs'),
  ('USC185', 'rhylan-thomas', 'Rhylan Thomas', 'seattle-mariners', 'Seattle Mariners'),
  ('USC186', 'zac-veen', 'Zac Veen', 'colorado-rockies', 'Colorado Rockies'),
  ('USC187', 'will-wilson', 'Will Wilson', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC188', 'kristian-campbell', 'Kristian Campbell', 'boston-red-sox', 'Boston Red Sox'),
  ('USC189', 'elly-de-la-cruz', 'Elly De La Cruz', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC190', 'dylan-crews', 'Dylan Crews', 'washington-nationals', 'Washington Nationals'),
  ('USC191', 'aroldis-chapman', 'Aroldis Chapman', 'boston-red-sox', 'Boston Red Sox'),
  ('USC192', 'connor-thomas', 'Connor Thomas', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC193', 'kade-strowd', 'Kade Strowd', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC194', 'logan-evans', 'Logan Evans', 'seattle-mariners', 'Seattle Mariners'),
  ('USC195', 'mason-miller', 'Mason Miller', 'san-diego-padres', 'San Diego Padres'),
  ('USC196', 'will-smith', 'Will Smith', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC197', 'j-c-escarra', 'J.C. Escarra', 'yankees', 'New York Yankees'),
  ('USC198', 'sauryn-lao', 'Sauryn Lao', 'seattle-mariners', 'Seattle Mariners'),
  ('USC199', 'braxton-fulford', 'Braxton Fulford', 'colorado-rockies', 'Colorado Rockies'),
  ('USC200', 'agustin-ramirez', 'Agustín Ramírez', 'miami-marlins', 'Miami Marlins');

  create temp table chrome_update_variants (
    number text, variant_name text, print_run integer, designation text
  ) on commit drop;
  insert into pg_temp.chrome_update_variants values
  (null, 'Base', null, null);

  insert into public.teams (slug, sport, league, name)
  select distinct team_slug, 'baseball', 'MLB', team_name from pg_temp.chrome_update_base
  on conflict (slug) do nothing;
  insert into public.players (slug, sport, name)
  select distinct on (player_slug) player_slug, 'baseball', player_name
  from pg_temp.chrome_update_base order by player_slug, player_name
  on conflict (slug) do nothing;

  for item in select * from pg_temp.chrome_update_base loop
    select id, card_id into entry_key, card_key
    from public.checklist_entries where set_slug = product and card_number = item.number;
    if entry_key is null then
      insert into public.cards (sport, title)
      values ('baseball', item.player_name) returning id into card_key;
      insert into public.card_subjects (sport, card_id, player, depicted_team)
      values ('baseball', card_key, item.player_slug, item.team_slug);
      insert into public.checklist_entries
        (sport, set_slug, card_id, card_number, required_for_completion, checklist_group)
      values ('baseball', product, card_key, item.number, true, 'Base') returning id into entry_key;
    elsif not exists (
      select 1 from public.card_subjects where card_id = card_key
        and player = item.player_slug and depicted_team = item.team_slug
    ) then
      raise exception 'Existing card % has a different player or team', item.number;
    end if;

    insert into public.card_variants (checklist_entry_id, name, is_base, print_run, designation)
    select entry_key, v.variant_name, v.variant_name = 'Base', v.print_run, v.designation
    from pg_temp.chrome_update_variants v where v.number is null or v.number = item.number
    on conflict (checklist_entry_id, name) do nothing;
  end loop;

  if (select count(*) from public.checklist_entries
      where set_slug = product and checklist_group = 'Base' and required_for_completion) <> 200 then
    raise exception 'Expected 200 required Base cards';
  end if;
end;
$$;

select count(distinct e.id) as required_cards, count(v.id) as variants
from public.checklist_entries e
left join public.card_variants v on v.checklist_entry_id = e.id
where e.set_slug = '2025-topps-chrome-update-baseball' and e.required_for_completion;
