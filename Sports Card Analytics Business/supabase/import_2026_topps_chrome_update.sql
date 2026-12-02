-- 2026 Topps Chrome Update Baseball: Base checklist.
-- https://baseball.cards/checklists/2026-topps-chrome-update-baseball/
do $$
declare
  product constant text := '2026-topps-chrome-update-baseball';
  item record;
  card_key bigint;
  entry_key bigint;
begin
  perform pg_advisory_xact_lock(hashtext(product));
  insert into public.sports values ('baseball', 'Baseball') on conflict (slug) do nothing;
  insert into public.manufacturers values ('topps', 'Topps') on conflict (slug) do nothing;
  insert into public.card_sets (slug, sport, manufacturer, release_year, name)
  values (product, 'baseball', 'topps', 2026, 'Topps Chrome Update Baseball')
  on conflict (slug) do nothing;

  create temp table chrome_update_base (
    number text primary key, player_slug text, player_name text, team_slug text, team_name text
  ) on commit drop;
  insert into pg_temp.chrome_update_base values
  ('USC1', 'munetaka-murakami', 'Munetaka Murakami', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC2', 'sonny-gray', 'Sonny Gray', 'boston-red-sox', 'Boston Red Sox'),
  ('USC3', 'justin-wrobleski', 'Justin Wrobleski', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC4', 'cristopher-sanchez', 'Cristopher Sánchez', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC5', 'bryce-harper', 'Bryce Harper', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC6', 'yoshinobu-yamamoto', 'Yoshinobu Yamamoto', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC7', 'justin-crawford', 'Justin Crawford', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC8', 'carter-jensen', 'Carter Jensen', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC9', 'james-wood', 'James Wood', 'washington-nationals', 'Washington Nationals'),
  ('USC10', 'max-muncy', 'Max Muncy', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC11', 'eduardo-rodriguez', 'Eduardo Rodriguez', 'arizona-diamondbacks', 'Arizona Diamondbacks'),
  ('USC12', 'josh-jung', 'Josh Jung', 'rangers', 'Texas Rangers'),
  ('USC13', 'robbie-ray', 'Robbie Ray', 'san-diego-padres', 'San Diego Padres'),
  ('USC14', 'juan-soto', 'Juan Soto', 'new-york-mets', 'New York Mets'),
  ('USC15', 'jacob-misiorowski', 'Jacob Misiorowski', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC16', 'travis-bazzana', 'Travis Bazzana', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC17', 'ryan-weiss', 'Ryan Weiss', 'houston-astros', 'Houston Astros'),
  ('USC18', 'kendry-rojas', 'Kendry Rojas', 'minnesota-twins', 'Minnesota Twins'),
  ('USC19', 'sung-mun-song', 'Sung-Mun Song', 'san-diego-padres', 'San Diego Padres'),
  ('USC20', 'yordan-alvarez', 'Yordan Alvarez', 'houston-astros', 'Houston Astros'),
  ('USC21', 'eric-cerantola', 'Eric Cerantola', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC22', 'evan-carter', 'Evan Carter', 'rangers', 'Texas Rangers'),
  ('USC23', 'trey-gibson', 'Trey Gibson', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC24', 'cody-ponce', 'Cody Ponce', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC25', 'jesus-rodriguez', 'Jesus Rodriguez', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC26', 'cam-schlittler', 'Cam Schlittler', 'yankees', 'New York Yankees'),
  ('USC27', 'luis-castillo', 'Luis Castillo', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC28', 'shea-langeliers', 'Shea Langeliers', 'athletics', 'Athletics'),
  ('USC29', 'ryan-o-hearn', 'Ryan O''Hearn', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC30', 'brandon-marsh', 'Brandon Marsh', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC31', 'bryce-eldridge', 'Bryce Eldridge', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC32', 'freddie-freeman', 'Freddie Freeman', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC33', 'alex-hoppe', 'Alex Hoppe', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC34', 'kyle-harrison', 'Kyle Harrison', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC35', 'tj-rumfield', 'TJ Rumfield', 'colorado-rockies', 'Colorado Rockies'),
  ('USC36', 'luis-garcia-jr', 'Luis García Jr.', 'yankees', 'New York Yankees'),
  ('USC37', 'casey-schmitt', 'Casey Schmitt', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC38', 'mickey-moniak', 'Mickey Moniak', 'colorado-rockies', 'Colorado Rockies'),
  ('USC39', 'riley-o-brien', 'Riley O''Brien', 'st-louis-cardinals', 'St. Louis Cardinals'),
  ('USC40', 'jonah-tong', 'Jonah Tong', 'new-york-mets', 'New York Mets'),
  ('USC41', 'tyler-samaniego', 'Tyler Samaniego', 'boston-red-sox', 'Boston Red Sox'),
  ('USC42', 'mason-miller', 'Mason Miller', 'san-diego-padres', 'San Diego Padres'),
  ('USC43', 'brandon-sproat', 'Brandon Sproat', 'new-york-mets', 'New York Mets'),
  ('USC44', 'jeferson-quero', 'Jeferson Quero', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC45', 'gavin-collyer', 'Gavin Collyer', 'rangers', 'Texas Rangers'),
  ('USC46', 'nathan-eovaldi', 'Nathan Eovaldi', 'rangers', 'Texas Rangers'),
  ('USC47', 'brandon-valenzuela', 'Brandon Valenzuela', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC48', 'jr-ritchie', 'JR Ritchie', 'atlanta-braves', 'Atlanta Braves'),
  ('USC49', 'travis-bazzana', 'Travis Bazzana', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC50', 'ryan-watson', 'Ryan Watson', 'boston-red-sox', 'Boston Red Sox'),
  ('USC51', 'anthony-nunez', 'Anthony Nunez', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC52', 'brian-fitzpatrick', 'Brian Fitzpatrick', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC53', 'liam-hicks', 'Liam Hicks', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC54', 'chase-delauter', 'Chase DeLauter', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC55', 'roman-anthony', 'Roman Anthony', 'boston-red-sox', 'Boston Red Sox'),
  ('USC56', 'pete-crow-armstrong', 'Pete Crow-Armstrong', 'chicago-cubs', 'Chicago Cubs'),
  ('USC57', 'daniel-susac', 'Daniel Susac', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC58', 'jose-fernandez', 'Jose Fernandez', 'arizona-diamondbacks', 'Arizona Diamondbacks'),
  ('USC59', 'alec-gamboa', 'Alec Gamboa', 'boston-red-sox', 'Boston Red Sox'),
  ('USC60', 'jac-caglianone', 'Jac Caglianone', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC61', 'heliot-ramos', 'Heliot Ramos', 'yankees', 'New York Yankees'),
  ('USC62', 'justin-verlander', 'Justin Verlander', 'detroit-tigers', 'Detroit Tigers'),
  ('USC63', 'noah-schultz', 'Noah Schultz', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC64', 'didier-fuentes', 'Didier Fuentes', 'atlanta-braves', 'Atlanta Braves'),
  ('USC65', 'miguel-vargas', 'Miguel Vargas', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC66', 'connelly-early', 'Connelly Early', 'boston-red-sox', 'Boston Red Sox'),
  ('USC67', 'david-bednar', 'David Bednar', 'yankees', 'New York Yankees'),
  ('USC68', 'jose-franco', 'Jose Franco', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC69', 'bubba-chandler', 'Bubba Chandler', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC70', 'felix-reyes', 'Felix Reyes', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC71', 'jack-anderson', 'Jack Anderson', 'minnesota-twins', 'Minnesota Twins'),
  ('USC72', 'trevor-martin', 'Trevor Martin', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC73', 'mike-trout', 'Mike Trout', 'angels', 'Los Angeles Angels'),
  ('USC74', 'michael-harris-ii', 'Michael Harris II', 'atlanta-braves', 'Atlanta Braves'),
  ('USC75', 'rodolfo-duran', 'Rodolfo Durán', 'san-diego-padres', 'San Diego Padres'),
  ('USC76', 'freddy-peralta', 'Freddy Peralta', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC77', 'brayan-rocchio', 'Brayan Rocchio', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC78', 'tanner-murray', 'Tanner Murray', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC79', 'chase-burns', 'Chase Burns', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC80', 'willson-contreras', 'Willson Contreras', 'boston-red-sox', 'Boston Red Sox'),
  ('USC81', 'foster-griffin', 'Foster Griffin', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC82', 'tatsuya-imai', 'Tatsuya Imai', 'houston-astros', 'Houston Astros'),
  ('USC83', 'dalton-rushing', 'Dalton Rushing', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC84', 'dustin-may', 'Dustin May', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC85', 'carlos-cortes', 'Carlos Cortes', 'athletics', 'Athletics'),
  ('USC86', 'tyler-glasnow', 'Tyler Glasnow', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC87', 'tyler-schweitzer', 'Tyler Schweitzer', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC88', 'shohei-ohtani', 'Shohei Ohtani', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC89', 'jake-burger', 'Jake Burger', 'rangers', 'Texas Rangers'),
  ('USC90', 'matt-pushard', 'Matt Pushard', 'miami-marlins', 'Miami Marlins'),
  ('USC91', 'dillon-dingler', 'Dillon Dingler', 'detroit-tigers', 'Detroit Tigers'),
  ('USC92', 'jacob-latz', 'Jacob Latz', 'rangers', 'Texas Rangers'),
  ('USC93', 'luis-arraez', 'Luis Arraez', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC94', 'andy-pages', 'Andy Pages', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC95', 'dax-fulton', 'Dax Fulton', 'miami-marlins', 'Miami Marlins'),
  ('USC96', 'jack-perkins', 'Jack Perkins', 'athletics', 'Athletics'),
  ('USC97', 'ildemaro-vargas', 'Ildemaro Vargas', 'arizona-diamondbacks', 'Arizona Diamondbacks'),
  ('USC98', 'ozzie-albies', 'Ozzie Albies', 'atlanta-braves', 'Atlanta Braves'),
  ('USC99', 'aaron-nola', 'Aaron Nola', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC100', 'carson-benge', 'Carson Benge', 'new-york-mets', 'New York Mets'),
  ('USC101', 'otto-lopez', 'Otto Lopez', 'miami-marlins', 'Miami Marlins'),
  ('USC102', 'andrew-abbott', 'Andrew Abbott', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC103', 'bradgley-rodriguez', 'Bradgley Rodriguez', 'san-diego-padres', 'San Diego Padres'),
  ('USC104', 'deyvison-de-los-santos', 'Deyvison De Los Santos', 'miami-marlins', 'Miami Marlins'),
  ('USC105', 'jj-bleday', 'JJ Bleday', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC106', 'cedric-mullins', 'Cedric Mullins', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC107', 'parker-messick', 'Parker Messick', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC108', 'spencer-miles', 'Spencer Miles', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC109', 'nolan-mclean', 'Nolan McLean', 'new-york-mets', 'New York Mets'),
  ('USC110', 'alec-bohm', 'Alec Bohm', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC111', 'john-klein', 'John Klein', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC112', 'noah-schultz', 'Noah Schultz', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC113', 'jordan-walker', 'Jordan Walker', 'st-louis-cardinals', 'St. Louis Cardinals'),
  ('USC114', 'corbin-carroll', 'Corbin Carroll', 'arizona-diamondbacks', 'Arizona Diamondbacks'),
  ('USC115', 'kike-hernandez', 'Kiké Hernández', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC116', 'cody-bellinger', 'Cody Bellinger', 'yankees', 'New York Yankees'),
  ('USC117', 'yandy-diaz', 'Yandy Díaz', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC118', 'elmer-rodriguez', 'Elmer Rodríguez', 'yankees', 'New York Yankees'),
  ('USC119', 'travis-bazzana', 'Travis Bazzana', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC120', 'ian-happ', 'Ian Happ', 'chicago-cubs', 'Chicago Cubs'),
  ('USC121', 'andrew-morris', 'Andrew Morris', 'minnesota-twins', 'Minnesota Twins'),
  ('USC122', 'juan-brito', 'Juan Brito', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC123', 'joe-mack', 'Joe Mack', 'miami-marlins', 'Miami Marlins'),
  ('USC124', 'kyle-schwarber', 'Kyle Schwarber', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC125', 'bobby-witt-jr', 'Bobby Witt Jr.', 'kansas-city-royals', 'Kansas City Royals'),
  ('USC126', 'hunter-goodman', 'Hunter Goodman', 'colorado-rockies', 'Colorado Rockies'),
  ('USC127', 'jeferson-quero', 'Jeferson Quero', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC128', 'tyler-uberstine', 'Tyler Uberstine', 'atlanta-braves', 'Atlanta Braves'),
  ('USC129', 'elmer-rodriguez', 'Elmer Rodríguez', 'yankees', 'New York Yankees'),
  ('USC130', 'brice-matthews', 'Brice Matthews', 'houston-astros', 'Houston Astros'),
  ('USC131', 'adley-rutschman', 'Adley Rutschman', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC132', 'brendan-beck', 'Brendan Beck', 'yankees', 'New York Yankees'),
  ('USC133', 'ernie-clement', 'Ernie Clement', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC134', 'colson-montgomery', 'Colson Montgomery', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC135', 'drake-baldwin', 'Drake Baldwin', 'atlanta-braves', 'Atlanta Braves'),
  ('USC136', 'jim-jarvis', 'Jim Jarvis', 'atlanta-braves', 'Atlanta Braves'),
  ('USC137', 'aaron-judge', 'Aaron Judge', 'yankees', 'New York Yankees'),
  ('USC138', 'riley-martin', 'Riley Martin', 'chicago-cubs', 'Chicago Cubs'),
  ('USC139', 'hao-yu-lee', 'Hao-Yu Lee', 'detroit-tigers', 'Detroit Tigers'),
  ('USC140', 'shane-mcclanahan', 'Shane McClanahan', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC141', 'edward-cabrera', 'Edward Cabrera', 'chicago-cubs', 'Chicago Cubs'),
  ('USC142', 'gavin-sheets', 'Gavin Sheets', 'san-diego-padres', 'San Diego Padres'),
  ('USC143', 'ryan-ward', 'Ryan Ward', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC144', 'kyle-teel', 'Kyle Teel', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC145', 'connor-prielipp', 'Connor Prielipp', 'minnesota-twins', 'Minnesota Twins'),
  ('USC146', 'nathaniel-lowe', 'Nathaniel Lowe', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC147', 'peyton-pallette', 'Peyton Pallette', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC148', 'jeremiah-jackson', 'Jeremiah Jackson', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC149', 'kevin-gausman', 'Kevin Gausman', 'chicago-cubs', 'Chicago Cubs'),
  ('USC150', 'kevin-mcgonigle', 'Kevin McGonigle', 'detroit-tigers', 'Detroit Tigers'),
  ('USC151', 'parker-messick', 'Parker Messick', 'cleveland-guardians', 'Cleveland Guardians'),
  ('USC152', 'walbert-urena', 'Walbert Ureña', 'angels', 'Los Angeles Angels'),
  ('USC153', 'ben-rice', 'Ben Rice', 'yankees', 'New York Yankees'),
  ('USC154', 'sal-stewart', 'Sal Stewart', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC155', 'riley-greene', 'Riley Greene', 'detroit-tigers', 'Detroit Tigers'),
  ('USC156', 'george-klassen', 'George Klassen', 'angels', 'Los Angeles Angels'),
  ('USC157', 'paul-skenes', 'Paul Skenes', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC158', 'joe-mack', 'Joe Mack', 'miami-marlins', 'Miami Marlins'),
  ('USC159', 'ceddanne-rafaela', 'Ceddanne Rafaela', 'boston-red-sox', 'Boston Red Sox'),
  ('USC160', 'tristan-peters', 'Tristan Peters', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC161', 'samuel-basallo', 'Samuel Basallo', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC162', 'junior-caminero', 'Junior Caminero', 'tampa-bay-rays', 'Tampa Bay Rays'),
  ('USC163', 'jose-fernandez', 'Jose Fernandez', 'arizona-diamondbacks', 'Arizona Diamondbacks'),
  ('USC164', 'william-contreras', 'William Contreras', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC165', 'george-klassen', 'George Klassen', 'angels', 'Los Angeles Angels'),
  ('USC166', 'randy-arozarena', 'Randy Arozarena', 'seattle-mariners', 'Seattle Mariners'),
  ('USC167', 'troy-johnston', 'Troy Johnston', 'colorado-rockies', 'Colorado Rockies'),
  ('USC168', 'cameron-foster', 'Cameron Foster', 'baltimore-orioles', 'Baltimore Orioles'),
  ('USC169', 'luis-arraez', 'Luis Arraez', 'san-francisco-giants', 'San Francisco Giants'),
  ('USC170', 'sung-mun-song', 'Sung-Mun Song', 'san-diego-padres', 'San Diego Padres'),
  ('USC171', 'andrew-painter', 'Andrew Painter', 'philadelphia-phillies', 'Philadelphia Phillies'),
  ('USC172', 'william-kempner', 'William Kempner', 'miami-marlins', 'Miami Marlins'),
  ('USC173', 'jacob-misiorowski', 'Jacob Misiorowski', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC174', 'teoscar-hernandez', 'Teoscar Hernández', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC175', 'jose-caballero', 'José Caballero', 'yankees', 'New York Yankees'),
  ('USC176', 'sal-stewart', 'Sal Stewart', 'cincinnati-reds', 'Cincinnati Reds'),
  ('USC177', 'sam-antonacci', 'Sam Antonacci', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC178', 'payton-tolle', 'Payton Tolle', 'boston-red-sox', 'Boston Red Sox'),
  ('USC179', 'peyton-gray', 'Peyton Gray', 'rangers', 'Texas Rangers'),
  ('USC180', 'nick-kurtz', 'Nick Kurtz', 'athletics', 'Athletics'),
  ('USC181', 'shane-drohan', 'Shane Drohan', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC182', 'coleman-crow', 'Coleman Crow', 'milwaukee-brewers', 'Milwaukee Brewers'),
  ('USC183', 'hunter-barco', 'Hunter Barco', 'pittsburgh-pirates', 'Pittsburgh Pirates'),
  ('USC184', 'jj-wetherholt', 'JJ Wetherholt', 'st-louis-cardinals', 'St. Louis Cardinals'),
  ('USC185', 'yohendrick-pinango', 'Yohendrick Piñango', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC186', 'byron-buxton', 'Byron Buxton', 'minnesota-twins', 'Minnesota Twins'),
  ('USC187', 'alex-freeland', 'Alex Freeland', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC188', 'chris-sale', 'Chris Sale', 'atlanta-braves', 'Atlanta Braves'),
  ('USC189', 'adley-rutschman', 'Adley Rutschman', 'boston-red-sox', 'Boston Red Sox'),
  ('USC190', 'tyler-davis', 'Tyler Davis', 'chicago-white-sox', 'Chicago White Sox'),
  ('USC191', 'tj-rumfield', 'TJ Rumfield', 'colorado-rockies', 'Colorado Rockies'),
  ('USC192', 'cole-young', 'Cole Young', 'seattle-mariners', 'Seattle Mariners'),
  ('USC193', 'duncan-davitt', 'Duncan Davitt', 'atlanta-braves', 'Atlanta Braves'),
  ('USC194', 'trey-yesavage', 'Trey Yesavage', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC195', 'jr-ritchie', 'JR Ritchie', 'atlanta-braves', 'Atlanta Braves'),
  ('USC196', 'cj-abrams', 'CJ Abrams', 'washington-nationals', 'Washington Nationals'),
  ('USC197', 'jose-altuve', 'Jose Altuve', 'houston-astros', 'Houston Astros'),
  ('USC198', 'tarik-skubal', 'Tarik Skubal', 'los-angeles-dodgers', 'Los Angeles Dodgers'),
  ('USC199', 'kazuma-okamoto', 'Kazuma Okamoto', 'toronto-blue-jays', 'Toronto Blue Jays'),
  ('USC200', 'konnor-griffin', 'Konnor Griffin', 'pittsburgh-pirates', 'Pittsburgh Pirates');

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
where e.set_slug = '2026-topps-chrome-update-baseball' and e.required_for_completion;
