-- Development smoke test. Run as the SQL Editor administrator after seeding.
begin;
insert into auth.users (id) values
  ('a5c00000-0000-4000-8000-000000000001'),
  ('a5c00000-0000-4000-8000-000000000002');

insert into public.player_aliases values ('aaron-judge', 'A Judge');
update public.price_observations
set verified_at = observed_at, source_url = 'https://example.invalid/demo-sale-1'
where source_reference = 'demo-sale-1';

set local role anon;
do $$
begin
  if not exists (select 1 from public.find_players('A Judge') where player_slug = 'aaron-judge')
     or not exists (select 1 from public.find_players('Aaron Jduge') where player_slug = 'aaron-judge') then
    raise exception 'Player alias or fuzzy lookup failed';
  end if;
  if (select count(*) from public.price_observations) <> 1 or (
    select count(*) from public.price_observations o
    cross join lateral public.recent_card_sales(o.variant_id, 'USD', null, 'nm') c
  ) <> 1 then
    raise exception 'Verified sales visibility or comparable query failed';
  end if;
end;
$$;
do $$
begin
  if (select count(*) from public.search_cards('football', 2023, 'yankees', 'aaron-judge')) <> 0
     or (select count(*) from public.search_cards('baseball', 2023, 'yankees', 'aaron-judge')) <> 2
     or (select count(*) from public.search_cards('football', 2023, 'chiefs', 'patrick-mahomes')) <> 1
     or (select count(*) from public.search_cards('baseball', 2023, 'yankees', 'shohei-ohtani')) <> 0 then
    raise exception 'Unexpected catalog search results';
  end if;
  if has_table_privilege(current_user, 'public.collection_items', 'SELECT')
     or has_table_privilege(current_user, 'public.collection_set_progress', 'SELECT') then
    raise exception 'Anonymous collection access';
  end if;
end;
$$;

set local role authenticated;
select set_config('request.jwt.claim.sub', 'a5c00000-0000-4000-8000-000000000001', true);
insert into public.collection_set_targets (set_slug) values ('2023-topps-demo');
insert into public.collection_items (variant_id, quantity)
select v.id, 2
from public.card_variants v join public.checklist_entries e on e.id = v.checklist_entry_id
where e.set_slug = '2023-topps-demo'
  and ((e.card_number = 'DEMO-1' and v.name = 'Gold')
       or (e.card_number = 'DEMO-2' and v.is_base));

do $$
begin
  if not exists (
    select 1 from public.collection_set_progress
    where required_cards = 2 and owned_cards = 1 and not is_complete
  ) then
    raise exception 'Unexpected base-only set progress';
  end if;
end;
$$;

update public.collection_set_targets set base_only = false;
do $$
begin
  if not exists (
    select 1 from public.collection_set_progress
    where required_cards = 2 and owned_cards = 2 and is_complete
  ) then
    raise exception 'Unexpected set progress with parallels';
  end if;
end;
$$;

select set_config('request.jwt.claim.sub', 'a5c00000-0000-4000-8000-000000000002', true);
do $$
begin
  if exists (select 1 from public.collection_items)
     or exists (select 1 from public.collection_set_targets)
     or exists (select 1 from public.collection_set_progress) then
    raise exception 'Collection data leaked across owners';
  end if;

  begin
    insert into public.collection_set_targets (user_id, set_slug)
    values ('a5c00000-0000-4000-8000-000000000001', '2023-prizm-demo');
    raise exception 'Cross-owner write succeeded';
  exception when insufficient_privilege then
    null;
  end;
end;
$$;
rollback;

