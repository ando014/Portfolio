-- Card Scout | 2025 and 2026 Topps Chrome Football base parallels and variations.
-- Run the entire statement after the 800-card base import.
-- 2025: https://www.checklistinsider.com/2025-topps-chrome-football
-- 2025 Team Camo: Topps checklist, 300 veterans and 96 rookies.
-- 2026: https://www.hobbymonitor.com/release/2026-topps-chrome-football-checklist
-- FrozenFractor print_run is the positive copy count. Its stamp may use negative numbers.
-- 2025 rookie Green Wave and Purple Wave print runs are left null because sources disagree.
-- 2026 Garrett #71 Award Winners depicts Cleveland; variant teams are inherited from
-- the base checklist entry in this schema, so the catalog still displays Los Angeles Rams.

do $expansion$
declare
  import_year integer;
  product text;
  item record;
  team_key text;
  player_key text;
  card_key bigint;
  expected_count integer;
  actual_count integer;
begin
  perform pg_advisory_xact_lock(hashtext('card-scout-topps-chrome-football'));

  foreach import_year in array array[2025, 2026] loop
    product := import_year || '-topps-chrome-football';
    if (select count(*) from public.checklist_entries e
        where e.set_slug = product and e.sport = 'football'
          and e.checklist_group = 'Base' and e.required_for_completion
          and e.card_number in (select n::text from generate_series(1,400) n)) <> 400 then
      raise exception 'Run the 400-card base checklist import for % first', product;
    end if;
  end loop;

  for item in
    select * from (values
    (2025, '401', 'Tom Brady', 'New England Patriots'),
    (2025, '402', 'Walter Payton', 'Chicago Bears'),
    (2025, '403', 'Peyton Manning', 'Indianapolis Colts'),
    (2025, '404', 'Barry Sanders', 'Detroit Lions'),
    (2025, '405', 'Randy Moss', 'Minnesota Vikings'),
    (2026, '401', 'Pat Tillman', 'Arizona Cardinals'),
    (2026, '402', 'Brett Favre', 'Green Bay Packers'),
    (2026, '403', 'Dan Marino', 'Miami Dolphins'),
    (2026, '404', 'Jerry Rice', 'San Francisco 49ers'),
    (2026, '405', 'Tom Brady', 'Tampa Bay Buccaneers')
    ) as legends(release_year, number, player_name, team_name)
  loop
    product := item.release_year || '-topps-chrome-football';
    select t.slug into strict team_key
    from public.teams t
    where t.sport = 'football' and t.league = 'NFL' and lower(t.name) = lower(item.team_name)
    order by t.slug limit 1;

    select p.slug into player_key from public.players p
    where p.sport = 'football' and lower(p.name) = lower(item.player_name)
    order by p.slug limit 1;
    if player_key is null then
      player_key := replace(lower(item.player_name), ' ', '-');
      if exists (select 1 from public.players p where p.slug = player_key) then
        player_key := 'nfl-' || player_key;
      end if;
      insert into public.players (slug, sport, name)
      values (player_key, 'football', item.player_name);
    end if;

    select e.card_id into card_key from public.checklist_entries e
    where e.set_slug = product and e.card_number = item.number;
    if card_key is null then
      insert into public.cards (sport, title) values ('football', item.player_name)
      returning id into card_key;
      insert into public.card_subjects (sport, card_id, player, depicted_team)
      values ('football', card_key, player_key, team_key);
      insert into public.checklist_entries
        (sport, set_slug, card_id, card_number, required_for_completion, checklist_group)
      values ('football', product, card_key, item.number, false, 'Image Variations');
    elsif not exists (
      select 1 from public.checklist_entries e
      join public.card_subjects s on s.card_id = e.card_id
      where e.set_slug = product and e.card_number = item.number
        and not e.required_for_completion and s.player = player_key and s.depicted_team = team_key
    ) then
      raise exception 'Unexpected existing entry for % card %', product, item.number;
    end if;
  end loop;

  create temp table pg_temp.chrome_football_variants on commit drop as
  select rules.edition, card.number::text as number, rules.variant_name,
         rules.print_run, rules.designation,
         card.number > 400 and rules.variant_name = 'Image Variation' as is_base
  from (values
    (2025, array(select generate_series(1,300)), 'Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'Topps Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'X-Fractor', null, null),
    (2025, array(select generate_series(1,300)), 'Hot Pink X-Fractor', null, null),
    (2025, array(select generate_series(1,300)), 'Lime Green X-Fractor', null, null),
    (2025, array(select generate_series(1,300)), 'Prism Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'Neon Pulse Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'Pulsar Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'Teal Refractor', 299, null),
    (2025, array(select generate_series(1,300)), 'Pink Refractor', 250, null),
    (2025, array(select generate_series(1,300)), 'Pink Wave Refractor', 250, null),
    (2025, array(select generate_series(1,300)), 'Aqua Refractor', 199, null),
    (2025, array(select generate_series(1,300)), 'Aqua Wave Refractor', 199, null),
    (2025, array(select generate_series(1,300)), 'Blue Refractor', 150, null),
    (2025, array(select generate_series(1,300)), 'Blue Wave Refractor', 150, null),
    (2025, array(select generate_series(1,300)), 'Green Refractor', 99, null),
    (2025, array(select generate_series(1,300)), 'Green Lava Refractor', 99, null),
    (2025, array(select generate_series(1,300)), 'Green Wave Refractor', 99, null),
    (2025, array(select generate_series(1,300)), 'Purple Refractor', 75, null),
    (2025, array(select generate_series(1,300)), 'Purple Lava Refractor', 75, null),
    (2025, array(select generate_series(1,300)), 'Purple Wave Refractor', 75, null),
    (2025, array(select generate_series(1,300)), 'Gold Refractor', 50, null),
    (2025, array(select generate_series(1,300)), 'Gold Lava Refractor', 50, null),
    (2025, array(select generate_series(1,300)), 'Gold Wave Refractor', 50, null),
    (2025, array(select generate_series(1,300)), 'White Refractor', 30, null),
    (2025, array(select generate_series(1,300)), 'Orange Refractor', 25, null),
    (2025, array(select generate_series(1,300)), 'Orange Lava Refractor', 25, null),
    (2025, array(select generate_series(1,300)), 'Orange Wave Refractor', 25, null),
    (2025, array(select generate_series(1,300)), 'Black Refractor', 10, null),
    (2025, array(select generate_series(1,300)), 'Black Lava Refractor', 10, null),
    (2025, array(select generate_series(1,300)), 'Black Wave Refractor', 10, null),
    (2025, array(select generate_series(1,300)), 'First Day Issue', 6, null),
    (2025, array(select generate_series(1,300)), 'Red Refractor', 5, null),
    (2025, array(select generate_series(1,300)), 'Red Lava Refractor', 5, null),
    (2025, array(select generate_series(1,300)), 'Red Wave Refractor', 5, null),
    (2025, array(select generate_series(1,300)), 'FrozenFractor', 5, null),
    (2025, array(select generate_series(1,300)), 'SuperFractor', 1, null),
    (2025, array(select generate_series(1,300)), 'Geometric Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'Gold Geometric Refractor', 50, null),
    (2025, array(select generate_series(1,300)), 'Orange Geometric Refractor', 25, null),
    (2025, array(select generate_series(1,300)), 'Black Geometric Refractor', 10, null),
    (2025, array(select generate_series(1,300)), 'Red Geometric Refractor', 5, null),
    (2025, array(select generate_series(1,300)), 'Tie Dye Geometric Refractor', 2, null),
    (2025, array(select generate_series(1,300)), 'RayWave Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'Red/White/Blue Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'Football Leather Refractor', null, null),
    (2025, array(select generate_series(1,300)), 'Football Leather Green Refractor', 99, null),
    (2025, array(select generate_series(1,300)), 'Football Leather Purple Refractor', 75, null),
    (2025, array(select generate_series(1,300)), 'Football Leather Gold Refractor', 50, null),
    (2025, array(select generate_series(1,300)), 'Football Leather Orange Refractor', 25, null),
    (2025, array(select generate_series(1,300)), 'Football Leather Black Refractor', 10, null),
    (2025, array(select generate_series(1,300)), 'Football Leather Red Refractor', 5, null),
    (2025, array(select generate_series(301,400)), 'Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Topps Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'X-Fractor', null, null),
    (2025, array(select generate_series(301,400)), 'Hot Pink X-Fractor', null, null),
    (2025, array(select generate_series(301,400)), 'Lime Green X-Fractor', null, null),
    (2025, array(select generate_series(301,400)), 'Prism Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Neon Pulse Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Pulsar Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Teal Refractor', 299, null),
    (2025, array(select generate_series(301,400)), 'Teal Wave Refractor', 299, null),
    (2025, array(select generate_series(301,400)), 'Yellow Wave Refractor', 275, null),
    (2025, array(select generate_series(301,400)), 'Pink Refractor', 250, null),
    (2025, array(select generate_series(301,400)), 'Pink Wave Refractor', 250, null),
    (2025, array(select generate_series(301,400)), 'Aqua Refractor', 199, null),
    (2025, array(select generate_series(301,400)), 'Aqua Wave Refractor', 199, null),
    (2025, array(select generate_series(301,400)), 'Blue Refractor', 150, null),
    (2025, array(select generate_series(301,400)), 'Blue Wave Refractor', 150, null),
    (2025, array(select generate_series(301,400)), 'Green Refractor', 99, null),
    (2025, array(select generate_series(301,400)), 'Green Lava Refractor', 99, null),
    (2025, array(select generate_series(301,400)), 'Green Wave Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Purple Refractor', 75, null),
    (2025, array(select generate_series(301,400)), 'Purple Lava Refractor', 75, null),
    (2025, array(select generate_series(301,400)), 'Purple Wave Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Gold Refractor', 50, null),
    (2025, array(select generate_series(301,400)), 'Gold Lava Refractor', 50, null),
    (2025, array(select generate_series(301,400)), 'Gold Wave Refractor', 50, null),
    (2025, array(select generate_series(301,400)), 'White Refractor', 30, null),
    (2025, array(select generate_series(301,400)), 'Orange Refractor', 25, null),
    (2025, array(select generate_series(301,400)), 'Orange Lava Refractor', 25, null),
    (2025, array(select generate_series(301,400)), 'Orange Wave Refractor', 25, null),
    (2025, array(select generate_series(301,400)), 'Black Refractor', 10, null),
    (2025, array(select generate_series(301,400)), 'Black Lava Refractor', 10, null),
    (2025, array(select generate_series(301,400)), 'Black Wave Refractor', 10, null),
    (2025, array(select generate_series(301,400)), 'First Day Issue', 6, null),
    (2025, array(select generate_series(301,400)), 'Red Refractor', 5, null),
    (2025, array(select generate_series(301,400)), 'Red Lava Refractor', 5, null),
    (2025, array(select generate_series(301,400)), 'Red Wave Refractor', 5, null),
    (2025, array(select generate_series(301,400)), 'FrozenFractor', 5, null),
    (2025, array(select generate_series(301,400)), 'SuperFractor', 1, null),
    (2025, array(select generate_series(301,400)), 'Geometric Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Blue Geometric Refractor', 150, null),
    (2025, array(select generate_series(301,400)), 'Green Geometric Refractor', 99, null),
    (2025, array(select generate_series(301,400)), 'Purple Geometric Refractor', 75, null),
    (2025, array(select generate_series(301,400)), 'Gold Geometric Refractor', 50, null),
    (2025, array(select generate_series(301,400)), 'Orange Geometric Refractor', 25, null),
    (2025, array(select generate_series(301,400)), 'Black Geometric Refractor', 10, null),
    (2025, array(select generate_series(301,400)), 'Red Geometric Refractor', 5, null),
    (2025, array(select generate_series(301,400)), 'Tie Dye Geometric Refractor', 2, null),
    (2025, array(select generate_series(301,400)), 'RayWave Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Red/White/Blue Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Football Leather Refractor', null, null),
    (2025, array(select generate_series(301,400)), 'Football Leather Blue Refractor', 150, null),
    (2025, array(select generate_series(301,400)), 'Football Leather Green Refractor', 99, null),
    (2025, array(select generate_series(301,400)), 'Football Leather Purple Refractor', 75, null),
    (2025, array(select generate_series(301,400)), 'Football Leather Gold Refractor', 50, null),
    (2025, array(select generate_series(301,400)), 'Football Leather Orange Refractor', 25, null),
    (2025, array(select generate_series(301,400)), 'Football Leather Black Refractor', 10, null),
    (2025, array(select generate_series(301,400)), 'Football Leather Red Refractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Lime Green X-Fractor', null, null),
    (2026, array(select generate_series(1,400)), 'Pulsar Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'Football Leather Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'Red/White/Blue Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'RayWave Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'Hot Pink X-Fractor', null, null),
    (2026, array(select generate_series(1,400)), 'X-Fractor', null, null),
    (2026, array(select generate_series(1,400)), 'Wave Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'Geometric Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'Neon Burst Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'Prism Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'Refractor', null, null),
    (2026, array(select generate_series(1,400)), 'Lavender Refractor', 299, null),
    (2026, array(select generate_series(1,400)), 'Pink Refractor', 250, null),
    (2026, array(select generate_series(1,400)), 'Yellow Refractor', 275, null),
    (2026, array(select generate_series(1,400)), 'Aqua Refractor', 199, null),
    (2026, array(select generate_series(1,400)), 'Aqua Wave Refractor', 199, null),
    (2026, array(select generate_series(1,400)), 'Aqua Lava Refractor', 199, null),
    (2026, array(select generate_series(1,400)), 'Aqua X-Fractor', 199, null),
    (2026, array(select generate_series(1,400)), 'Blue Wave Refractor', 150, null),
    (2026, array(select generate_series(1,400)), 'Football Leather Blue Refractor', 150, null),
    (2026, array(select generate_series(1,400)), 'Blue RayWave Refractor', 150, null),
    (2026, array(select generate_series(1,400)), 'Blue Refractor', 150, null),
    (2026, array(select generate_series(1,400)), 'Blue X-Fractor', 150, null),
    (2026, array(select generate_series(1,400)), 'Blue Lava Refractor', 150, null),
    (2026, array(select generate_series(1,400)), 'Green X-Fractor', 99, null),
    (2026, array(select generate_series(1,400)), 'Football Leather Green Refractor', 99, null),
    (2026, array(select generate_series(1,400)), 'Green Lava Refractor', 99, null),
    (2026, array(select generate_series(1,400)), 'Green Pulsar Refractor', 99, null),
    (2026, array(select generate_series(1,400)), 'Green Wave Refractor', 99, null),
    (2026, array(select generate_series(1,400)), 'Green Refractor', 99, null),
    (2026, array(select generate_series(1,400)), 'Green RayWave Refractor', 99, null),
    (2026, array(select generate_series(1,400)), 'Purple RayWave Refractor', 75, null),
    (2026, array(select generate_series(1,400)), 'Purple Refractor', 75, null),
    (2026, array(select generate_series(1,400)), 'Purple Lava Refractor', 75, null),
    (2026, array(select generate_series(1,400)), 'Purple Geometric Refractor', 75, null),
    (2026, array(select generate_series(1,400)), 'Purple Wave Refractor', 75, null),
    (2026, array(select generate_series(1,400)), 'Purple X-Fractor', 75, null),
    (2026, array(select generate_series(1,400)), 'Football Leather Purple Refractor', 75, null),
    (2026, array(select generate_series(1,400)), 'Purple Pulsar Refractor', 75, null),
    (2026, array(select generate_series(1,400)), 'Gold X-Fractor', 50, null),
    (2026, array(select generate_series(1,400)), 'Gold Wave Refractor', 50, null),
    (2026, array(select generate_series(1,400)), 'Gold Lava Refractor', 50, null),
    (2026, array(select generate_series(1,400)), 'Football Leather Gold Refractor', 50, null),
    (2026, array(select generate_series(1,400)), 'Gold Geometric Refractor', 50, null),
    (2026, array(select generate_series(1,400)), 'Gold RayWave Refractor', 50, null),
    (2026, array(select generate_series(1,400)), 'Gold Refractor', 50, null),
    (2026, array(select generate_series(1,400)), 'Gold Pulsar Refractor', 50, null),
    (2026, array(select generate_series(1,400)), 'White Pulsar Refractor', 30, null),
    (2026, array(select generate_series(1,400)), 'White Wave Refractor', 30, null),
    (2026, array(select generate_series(1,400)), 'White X-Fractor', 30, null),
    (2026, array(select generate_series(1,400)), 'White Lava Refractor', 30, null),
    (2026, array(select generate_series(1,400)), 'White Refractor', 30, null),
    (2026, array(select generate_series(1,400)), 'White RayWave Refractor', 30, null),
    (2026, array(select generate_series(1,400)), 'Football Leather White Refractor', 30, null),
    (2026, array(select generate_series(1,400)), 'White Geometric Refractor', 30, null),
    (2026, array(select generate_series(1,400)), 'Orange X-Fractor', 25, null),
    (2026, array(select generate_series(1,400)), 'Orange Geometric Refractor', 25, null),
    (2026, array(select generate_series(1,400)), 'Orange Wave Refractor', 25, null),
    (2026, array(select generate_series(1,400)), 'Orange RayWave Refractor', 25, null),
    (2026, array(select generate_series(1,400)), 'Football Leather Orange Refractor', 25, null),
    (2026, array(select generate_series(1,400)), 'Orange Lava Refractor', 25, null),
    (2026, array(select generate_series(1,400)), 'Orange Refractor', 25, null),
    (2026, array(select generate_series(1,400)), 'Orange Pulsar Refractor', 25, null),
    (2026, array(select generate_series(1,400)), 'Black Refractor', 10, null),
    (2026, array(select generate_series(1,400)), 'Black Lava Refractor', 10, null),
    (2026, array(select generate_series(1,400)), 'Black Wave Refractor', 10, null),
    (2026, array(select generate_series(1,400)), 'Black RayWave Refractor', 10, null),
    (2026, array(select generate_series(1,400)), 'Football Leather Black Refractor', 10, null),
    (2026, array(select generate_series(1,400)), 'Black X-Fractor', 10, null),
    (2026, array(select generate_series(1,400)), 'Black Geometric Refractor', 10, null),
    (2026, array(select generate_series(1,400)), 'FrozenFractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Red Refractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Red Lava Refractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Red Geometric Refractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Red Wave Refractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Red X-Fractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Red RayWave Refractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Football Leather Red Refractor', 5, null),
    (2026, array(select generate_series(1,400)), 'Tie Dye Geometric Refractor', 2, null),
    (2026, array(select generate_series(1,400)), 'SuperFractor', 1, null),
    (2025, array(select generate_series(1,400)), 'Lightboard Logo Variation', null, null),
    (2025, array[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,149,150,151,152,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,169,170,171,172,173,174,175,176,177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242,243,244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269,270,271,272,273,274,275,276,277,278,279,280,281,282,283,284,285,286,287,288,289,290,291,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306,307,308,309,310,311,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,335,336,337,338,339,340,341,342,343,344,345,346,347,348,349,350,351,352,353,354,355,356,357,358,359,360,361,362,363,364,365,366,367,368,369,370,371,372,373,374,375,376,377,378,379,380,381,383,386,388,389,390,391,392,393,394,395,396,397,398,399,400], 'Team Camo Variation', null, null),
    (2026, array(select generate_series(1,400)), 'Lightboard Logo Variation', null, null),
    (2026, array(select generate_series(1,400)), 'Team Camo Variation', null, null),
    (2025, array(select generate_series(1,400)), 'Touchdown Variation', null, null),
    (2025, array[1,5,15,16,24,25,34,40,49,52,58,61,69,76,79,88,98,101,109,110,115,119,130,138,148,150,156,158,166,169,178,185,187,195,199,207,215,225,235,237,247,248,254,255,262,263,276,281,291,295,302,306,308,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,336,337,338,340,341,342,343,345,346,347,349,350,351,352,353,355,356,357,379,380,389,390,394,395], 'Chrome Etch Variation', null, null),
    (2025, array[1,5,15,16,24,25,34,40,49,52,58,61,69,76,79,88,98,101,109,110,115,119,130,138,148,150,156,158,166,169,178,185,187,195,199,207,215,225,235,237,247,248,254,255,262,263,276,281,291,295,302,306,308,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,336,337,338,340,341,342,343,345,346,347,349,350,351,352,353,355,356,357,379,380,389,390,394,395], 'Chrome Etch Variation - Gold Refractor', 50, null),
    (2025, array[1,5,15,16,24,25,34,40,49,52,58,61,69,76,79,88,98,101,109,110,115,119,130,138,148,150,156,158,166,169,178,185,187,195,199,207,215,225,235,237,247,248,254,255,262,263,276,281,291,295,302,306,308,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,336,337,338,340,341,342,343,345,346,347,349,350,351,352,353,355,356,357,379,380,389,390,394,395], 'Chrome Etch Variation - Orange Refractor', 25, null),
    (2025, array[1,5,15,16,24,25,34,40,49,52,58,61,69,76,79,88,98,101,109,110,115,119,130,138,148,150,156,158,166,169,178,185,187,195,199,207,215,225,235,237,247,248,254,255,262,263,276,281,291,295,302,306,308,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,336,337,338,340,341,342,343,345,346,347,349,350,351,352,353,355,356,357,379,380,389,390,394,395], 'Chrome Etch Variation - Black Refractor', 10, null),
    (2025, array[1,5,15,16,24,25,34,40,49,52,58,61,69,76,79,88,98,101,109,110,115,119,130,138,148,150,156,158,166,169,178,185,187,195,199,207,215,225,235,237,247,248,254,255,262,263,276,281,291,295,302,306,308,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,336,337,338,340,341,342,343,345,346,347,349,350,351,352,353,355,356,357,379,380,389,390,394,395], 'Chrome Etch Variation - Red Refractor', 5, null),
    (2025, array[1,5,15,16,24,25,34,40,49,52,58,61,69,76,79,88,98,101,109,110,115,119,130,138,148,150,156,158,166,169,178,185,187,195,199,207,215,225,235,237,247,248,254,255,262,263,276,281,291,295,302,306,308,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,336,337,338,340,341,342,343,345,346,347,349,350,351,352,353,355,356,357,379,380,389,390,394,395], 'Chrome Etch Variation - SuperFractor', 1, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation', null, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - First Day Issue', null, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Green Refractor', 99, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Gold Refractor', 50, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - White Refractor', 30, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Orange Refractor', 25, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Black Refractor', 10, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Red Refractor', 5, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - SuperFractor', 1, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Green Geometric Refractor', 99, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Purple Geometric Refractor', 75, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Gold Geometric Refractor', 50, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Orange Geometric Refractor', 25, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Black Geometric Refractor', 10, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Red Geometric Refractor', 5, null),
    (2025, array[4,24,25,34,52,58,61,76,79,88,98,101,109,110,148,150,156,158,166,195,225,247,248,263,295,401,402,403,404,405,306,312,314,315,322,323,324,326,328,330,332,333,334,338,343,345,346,350,388,398], 'Image Variation - Tie Dye Geometric Refractor', 2, null),
    (2026, array[14,25,29,38,57,78,89,100,108,127,137,155,165,174,194,200,209,218,231,236,260,264,266,283,292,301,302,307,313,323,324,328,347,350,351,357,362,369,374,378,379,381,382,383,384,389,393,395,396,400], 'Chrome Etch Variation', null, null),
    (2026, array[14,25,29,38,57,78,89,100,108,127,137,155,165,174,194,200,209,218,231,236,260,264,266,283,292,301,302,307,313,323,324,328,347,350,351,357,362,369,374,378,379,381,382,383,384,389,393,395,396,400], 'Chrome Etch Variation - Gold Refractor', 50, null),
    (2026, array[14,25,29,38,57,78,89,100,108,127,137,155,165,174,194,200,209,218,231,236,260,264,266,283,292,301,302,307,313,323,324,328,347,350,351,357,362,369,374,378,379,381,382,383,384,389,393,395,396,400], 'Chrome Etch Variation - Orange Refractor', 25, null),
    (2026, array[14,25,29,38,57,78,89,100,108,127,137,155,165,174,194,200,209,218,231,236,260,264,266,283,292,301,302,307,313,323,324,328,347,350,351,357,362,369,374,378,379,381,382,383,384,389,393,395,396,400], 'Chrome Etch Variation - Black Refractor', 10, null),
    (2026, array[14,25,29,38,57,78,89,100,108,127,137,155,165,174,194,200,209,218,231,236,260,264,266,283,292,301,302,307,313,323,324,328,347,350,351,357,362,369,374,378,379,381,382,383,384,389,393,395,396,400], 'Chrome Etch Variation - Red Refractor', 5, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation', null, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Green Refractor', 99, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Green Geometric Refractor', 99, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Purple Geometric Refractor', 75, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Purple Refractor', 75, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Gold Refractor', 50, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Gold Geometric Refractor', 50, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - White Refractor', 30, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Orange Geometric Refractor', 25, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Orange Refractor', 25, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Black Refractor', 10, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Black Geometric Refractor', 10, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Red Refractor', 5, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Red Geometric Refractor', 5, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - Tie Dye Geometric Refractor', 2, null),
    (2026, array[12,19,29,38,47,57,71,75,94,95,113,115,125,135,144,159,174,194,200,218,236,245,254,260,266,301,302,313,323,324,328,347,351,357,362,369,374,377,379,381,383,386,389,396,400,401,402,403,404,405], 'Image Variation - SuperFractor', 1, null),
    (2026, array[41,71,72,174,266], 'Award Winners Variation', null, 'SP'),
    (2026, array[41,71,72,174,266], 'Award Winners Variation - SuperFractor', 1, null)
  ) as rules(edition, numbers, variant_name, print_run, designation)
  cross join lateral unnest(rules.numbers) as card(number);

  alter table pg_temp.chrome_football_variants add primary key (edition, number, variant_name);

  insert into public.card_variants (checklist_entry_id, name, is_base, print_run, designation)
  select e.id, v.variant_name, v.is_base, v.print_run, v.designation
  from pg_temp.chrome_football_variants v
  join public.checklist_entries e
    on e.set_slug = v.edition || '-topps-chrome-football' and e.card_number = v.number
  on conflict (checklist_entry_id, name) do nothing;

  foreach import_year in array array[2025, 2026] loop
    product := import_year || '-topps-chrome-football';
    select count(*) into expected_count from pg_temp.chrome_football_variants v where v.edition = import_year;
    select count(*) into actual_count
    from pg_temp.chrome_football_variants v
    join public.checklist_entries e on e.set_slug = product and e.card_number = v.number
    join public.card_variants cv on cv.checklist_entry_id = e.id and cv.name = v.variant_name
    where v.edition = import_year;
    if actual_count <> expected_count then
      raise exception 'Expected % variant rows for %, found %', expected_count, product, actual_count;
    end if;
    raise notice 'Verified % variant rows for %', actual_count, product;
  end loop;
end;
$expansion$;
