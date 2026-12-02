-- Football inserts batch 5 of 16. Run the whole file at once.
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
    (2025, 'Retail Rookie Autographs', 'RRA-ABO', 'andres-borregales', 'Andres Borregales', 'New England Patriots', false)
    (2025, 'Retail Rookie Autographs', 'RRA-ACO', 'alfred-collins', 'Alfred Collins', 'San Francisco 49ers', false)
    (2025, 'Retail Rookie Autographs', 'RRA-AG', 'ashton-gillotte', 'Ashton Gillotte', 'Kansas City Chiefs', false)
    (2025, 'Retail Rookie Autographs', 'RRA-AM', 'andrew-mukuba', 'Andrew Mukuba', 'Philadelphia Eagles', false)
    (2025, 'Retail Rookie Autographs', 'RRA-APR', 'antwaun-powell-ryland', 'Antwaun Powell-Ryland', 'Philadelphia Eagles', false)
    (2025, 'Retail Rookie Autographs', 'RRA-BS', 'bradyn-swinson', 'Bradyn Swinson', 'New England Patriots', false)
    (2025, 'Retail Rookie Autographs', 'RRA-CB', 'cobee-bryant', 'Cobee Bryant', 'Atlanta Falcons', false)
    (2025, 'Retail Rookie Autographs', 'RRA-CDI', 'chimere-dike', 'Chimere Dike', 'Tennessee Titans', false)
    (2025, 'Retail Rookie Autographs', 'RRA-CPJ', 'chris-paul-jr', 'Chris Paul Jr.', 'Los Angeles Rams', false)
    (2025, 'Retail Rookie Autographs', 'RRA-CSC', 'carson-schwesinger', 'Carson Schwesinger', 'Cleveland Browns', false)
    (2025, 'Retail Rookie Autographs', 'RRA-DE', 'donovan-ezeiruaku', 'Donovan Ezeiruaku', 'Dallas Cowboys', false)
    (2025, 'Retail Rookie Autographs', 'RRA-DTJ', 'donte-thornton-jr', 'Dont''e Thornton Jr.', 'Las Vegas Raiders', false)
    (2025, 'Retail Rookie Autographs', 'RRA-GME', 'graham-mertz', 'Graham Mertz', 'Houston Texans', false)
    (2025, 'Retail Rookie Autographs', 'RRA-JBAS', 'jeffrey-bassa', 'Jeffrey Bassa', 'Kansas City Chiefs', false)
    (2025, 'Retail Rookie Autographs', 'RRA-JBR', 'jake-briningstool', 'Jake Briningstool', 'Kansas City Chiefs', false)
    (2025, 'Retail Rookie Autographs', 'RRA-JCA', 'jamaree-caldwell', 'Jamaree Caldwell', 'Los Angeles Chargers', false)
    (2025, 'Retail Rookie Autographs', 'RRA-JCJ', 'josh-conerly-jr', 'Josh Conerly Jr.', 'Washington Commanders', false)
    (2025, 'Retail Rookie Autographs', 'RRA-JL', 'jaylin-lane', 'Jaylin Lane', 'Washington Commanders', false)
    (2025, 'Retail Rookie Autographs', 'RRA-JMJ', 'jason-marshall-jr', 'Jason Marshall Jr.', 'Miami Dolphins', false)
    (2025, 'Retail Rookie Autographs', 'RRA-JST', 'josaiah-stewart', 'Josaiah Stewart', 'Los Angeles Rams', false)
    (2025, 'Retail Rookie Autographs', 'RRA-KK', 'kyle-kennard', 'Kyle Kennard', 'Los Angeles Chargers', false)
    (2025, 'Retail Rookie Autographs', 'RRA-KMCC', 'kyle-mccord', 'Kyle McCord', 'Philadelphia Eagles', false)
    (2025, 'Retail Rookie Autographs', 'RRA-LL', 'luke-lachey', 'Luke Lachey', 'Houston Texans', false)
    (2025, 'Retail Rookie Autographs', 'RRA-LRA', 'lathan-ransom', 'Lathan Ransom', 'Carolina Panthers', false)
    (2025, 'Retail Rookie Autographs', 'RRA-MH', 'maxwell-hairston', 'Maxwell Hairston', 'Buffalo Bills', false)
    (2025, 'Retail Rookie Autographs', 'RRA-MM', 'malachi-moore', 'Malachi Moore', 'New York Jets', false)
    (2025, 'Retail Rookie Autographs', 'RRA-NMA', 'nick-martin', 'Nick Martin', 'San Francisco 49ers', false)
    (2025, 'Retail Rookie Autographs', 'RRA-OGII', 'oronde-gadsden', 'Oronde Gadsden', 'Los Angeles Chargers', false)
    (2025, 'Retail Rookie Autographs', 'RRA-ONL', 'omarr-norman-lott', 'Omarr Norman-Lott', 'Kansas City Chiefs', false)
    (2025, 'Retail Rookie Autographs', 'RRA-RRS', 'raheim-rocket-sanders', 'Raheim "Rocket" Sanders', 'Cleveland Browns', false)
    (2025, 'Retail Rookie Autographs', 'RRA-TB', 'tahj-brooks', 'Tahj Brooks', 'Cincinnati Bengals', false)
    (2025, 'Retail Rookie Autographs', 'RRA-TE', 'trevor-etienne', 'Trevor Etienne', 'Carolina Panthers', false)
    (2025, 'Retail Rookie Autographs', 'RRA-TJS', 'tj-sanders', 'T.J. Sanders', 'Buffalo Bills', false)
    (2025, 'Retail Rookie Autographs', 'RRA-TOH', 'tory-horton', 'Tory Horton', 'Seattle Seahawks', false)
    (2025, 'Retail Rookie Autographs', 'RRA-TYR', 'ty-robinson', 'Ty Robinson', 'Philadelphia Eagles', false)
    (2025, 'Retail Rookie Autographs', 'RRA-WJ', 'will-johnson', 'Will Johnson', 'Arizona Cardinals', false)
    (2025, 'Retail Rookie Autographs', 'RRA-WN', 'walter-nolen', 'Walter Nolen', 'Arizona Cardinals', false)
    (2025, 'Retail Rookie Autographs', 'RRA-XRE', 'xavier-restrepo', 'Xavier Restrepo', 'Tennessee Titans', false)
    (2025, 'Rookie Patch Autographs', 'RPA-AC', 'abdul-carter', 'Abdul Carter', 'New York Giants', false)
    (2025, 'Rookie Patch Autographs', 'RPA-AJ', 'ashton-jeanty', 'Ashton Jeanty', 'Las Vegas Raiders', false)
    (2025, 'Rookie Patch Autographs', 'RPA-CL', 'colston-loveland', 'Colston Loveland', 'Chicago Bears', false)
    (2025, 'Rookie Patch Autographs', 'RPA-CS', 'cam-skattebo', 'Cam Skattebo', 'New York Giants', false)
    (2025, 'Rookie Patch Autographs', 'RPA-CW', 'cam-ward', 'Cam Ward', 'Tennessee Titans', false)
    (2025, 'Rookie Patch Autographs', 'RPA-DG', 'dillon-gabriel', 'Dillon Gabriel', 'Cleveland Browns', false)
    (2025, 'Rookie Patch Autographs', 'RPA-EA', 'elic-ayomanor', 'Elic Ayomanor', 'Tennessee Titans', false)
    (2025, 'Rookie Patch Autographs', 'RPA-EAR', 'elijah-arroyo', 'Elijah Arroyo', 'Seattle Seahawks', false)
    (2025, 'Rookie Patch Autographs', 'RPA-EE', 'emeka-egbuka', 'Emeka Egbuka', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-JB', 'jack-bech', 'Jack Bech', 'Las Vegas Raiders', false)
    (2025, 'Rookie Patch Autographs', 'RPA-JBL', 'jaydon-blue', 'Jaydon Blue', 'Dallas Cowboys', false)
    (2025, 'Rookie Patch Autographs', 'RPA-JD', 'jaxson-dart', 'Jaxson Dart', 'New York Giants', false)
    (2025, 'Rookie Patch Autographs', 'RPA-JH', 'jayden-higgins', 'Jayden Higgins', 'Houston Texans', false)
    (2025, 'Rookie Patch Autographs', 'RPA-JL', 'jaylin-lane', 'Jaylin Lane', 'Washington Commanders', false)
    (2025, 'Rookie Patch Autographs', 'RPA-JN', 'jaylin-noel', 'Jaylin Noel', 'Houston Texans', false)
    (2025, 'Rookie Patch Autographs', 'RPA-JR', 'jalen-royals', 'Jalen Royals', 'Kansas City Chiefs', false)
    (2025, 'Rookie Patch Autographs', 'RPA-KJ', 'kaleb-johnson', 'Kaleb Johnson', 'Pittsburgh Steelers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-KM', 'kyle-mccord', 'Kyle McCord', 'Philadelphia Eagles', false)
    (2025, 'Rookie Patch Autographs', 'RPA-KW', 'kyle-williams', 'Kyle Williams', 'New England Patriots', false)
    (2025, 'Rookie Patch Autographs', 'RPA-LB', 'luther-burden-iii', 'Luther Burden III', 'Chicago Bears', false)
    (2025, 'Rookie Patch Autographs', 'RPA-MG', 'matthew-golden', 'Matthew Golden', 'Green Bay Packers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-MT', 'mason-taylor', 'Mason Taylor', 'New York Jets', false)
    (2025, 'Rookie Patch Autographs', 'RPA-MW', 'mykel-williams', 'Mykel Williams', 'San Francisco 49ers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-OH', 'omarion-hampton', 'Omarion Hampton', 'Los Angeles Chargers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-PB', 'pat-bryant', 'Pat Bryant', 'Denver Broncos', false)
    (2025, 'Rookie Patch Autographs', 'RPA-QJ', 'quinshon-judkins', 'Quinshon Judkins', 'Cleveland Browns', false)
    (2025, 'Rookie Patch Autographs', 'RPA-RH', 'rj-harvey', 'RJ Harvey', 'Denver Broncos', false)
    (2025, 'Rookie Patch Autographs', 'RPA-RL', 'riley-leonard', 'Riley Leonard', 'Indianapolis Colts', false)
    (2025, 'Rookie Patch Autographs', 'RPA-SW', 'savion-williams', 'Savion Williams', 'Green Bay Packers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-TE', 'trevor-etienne', 'Trevor Etienne', 'Carolina Panthers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-TF', 'tai-felton', 'Tai Felton', 'Minnesota Vikings', false)
    (2025, 'Rookie Patch Autographs', 'RPA-TFE', 'terrance-ferguson', 'Terrance Ferguson', 'Los Angeles Rams', false)
    (2025, 'Rookie Patch Autographs', 'RPA-TH', 'treveyon-henderson', 'TreVeyon Henderson', 'New England Patriots', false)
    (2025, 'Rookie Patch Autographs', 'RPA-THIII', 'tre-harris', 'Tre Harris III', 'Los Angeles Chargers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-TJ', 'tez-johnson', 'Tez Johnson', 'Tampa Bay Buccaneers', false)
    (2025, 'Rookie Patch Autographs', 'RPA-TS', 'tyler-shough', 'Tyler Shough', 'New Orleans Saints', false)
    (2025, 'Rookie Patch Autographs', 'RPA-TW', 'tyler-warren', 'Tyler Warren', 'Indianapolis Colts', false)
    (2025, 'Rookie Patch Autographs', 'RPA-WH', 'will-howard', 'Will Howard', 'Pittsburgh Steelers', false);

  create temp table pg_temp.chrome_insert_rules (
    edition integer, group_name text, variant_name text, print_run integer,
    is_standard boolean, signed boolean,
    primary key (edition, group_name, variant_name)
  ) on commit drop;
  insert into pg_temp.chrome_insert_rules values
    (2025, 'Retail Rookie Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Retail Rookie Autographs', 'Refractor', 499, false, true)
    (2025, 'Retail Rookie Autographs', 'Magenta Refractor', 399, false, true)
    (2025, 'Retail Rookie Autographs', 'Teal Refractor', 299, false, true)
    (2025, 'Retail Rookie Autographs', 'Teal Lava Refractor', 299, false, true)
    (2025, 'Retail Rookie Autographs', 'Yellow Refractor', 275, false, true)
    (2025, 'Retail Rookie Autographs', 'Yellow Lava Refractor', 275, false, true)
    (2025, 'Retail Rookie Autographs', 'Pink Refractor', 250, false, true)
    (2025, 'Retail Rookie Autographs', 'Pink Lava Refractor', 250, false, true)
    (2025, 'Retail Rookie Autographs', 'Aqua Refractor', 199, false, true)
    (2025, 'Retail Rookie Autographs', 'Aqua Lava Refractor', 199, false, true)
    (2025, 'Retail Rookie Autographs', 'Blue Refractor', 150, false, true)
    (2025, 'Retail Rookie Autographs', 'Blue Lava Refractor', 150, false, true)
    (2025, 'Retail Rookie Autographs', 'Green Refractor', 99, false, true)
    (2025, 'Retail Rookie Autographs', 'Green Lava Refractor', 99, false, true)
    (2025, 'Retail Rookie Autographs', 'Purple Refractor', 75, false, true)
    (2025, 'Retail Rookie Autographs', 'Purple Lava Refractor', 75, false, true)
    (2025, 'Retail Rookie Autographs', 'Gold Refractor', 50, false, true)
    (2025, 'Retail Rookie Autographs', 'Gold Lava Refractor', 50, false, true)
    (2025, 'Retail Rookie Autographs', 'Gold Wave Refractor', 50, false, true)
    (2025, 'Retail Rookie Autographs', 'White Refractor', 30, false, true)
    (2025, 'Retail Rookie Autographs', 'Orange Refractor', 25, false, true)
    (2025, 'Retail Rookie Autographs', 'Orange Lava Refractor', 25, false, true)
    (2025, 'Retail Rookie Autographs', 'Orange Wave Refractor', 25, false, true)
    (2025, 'Retail Rookie Autographs', 'Black Refractor', 10, false, true)
    (2025, 'Retail Rookie Autographs', 'Black Lava Refractor', 10, false, true)
    (2025, 'Retail Rookie Autographs', 'Black Wave Refractor', 10, false, true)
    (2025, 'Retail Rookie Autographs', 'Red Refractor', 5, false, true)
    (2025, 'Retail Rookie Autographs', 'Red Lava Refractor', 5, false, true)
    (2025, 'Retail Rookie Autographs', 'Red Wave Refractor', 5, false, true)
    (2025, 'Retail Rookie Autographs', 'SuperFractor', 1, false, true)
    (2025, 'Rookie Patch Autographs', 'Standard Autograph', null, true, true)
    (2025, 'Rookie Patch Autographs', 'Gold Refractor', 50, false, true)
    (2025, 'Rookie Patch Autographs', 'Orange Refractor', 25, false, true)
    (2025, 'Rookie Patch Autographs', 'Red Refractor', 5, false, true)
    (2025, 'Rookie Patch Autographs', 'SuperFractor', 1, false, true);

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
