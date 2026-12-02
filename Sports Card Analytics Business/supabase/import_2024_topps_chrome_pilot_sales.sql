-- PSA-reported eBay sales. Run after the 2024 checklist and checklist-group migrations.
-- Running this script publishes these comps. Confirm intended display rights first.
-- Noon UTC preserves the reported sale date when the time is unavailable.
do $$
declare
  item record;
  entry_key bigint;
  variant_key bigint;
  grade_key bigint;
begin
  insert into public.grades (grader, grade_label) values ('PSA', '9'), ('PSA', '10')
  on conflict (grader, grade_label) do nothing;

  for item in select * from (values
    ('88', 'jackson-holliday', 'Refractor', '10', '407227551925', '2026-09-28', 10.50, 'https://www.psacard.com/en-CA/cert/96975759/psa'),
    ('88', 'jackson-holliday', 'Refractor', '10', '257756979814', '2026-09-28', 26.00, 'https://www.psacard.com/en-CA/cert/96975759/psa'),
    ('88', 'jackson-holliday', 'Refractor', '10', '800704906255', '2026-09-30', 24.50, 'https://www.psacard.com/en-CA/cert/96975759/psa'),
    ('88', 'jackson-holliday', 'Refractor', '10', '366692082597', '2026-10-02', 20.26, 'https://www.psacard.com/en-CA/cert/96975759/psa'),
    ('44', 'elly-de-la-cruz', 'Refractor', '10', '377590561292', '2026-10-28', 145.50, 'https://www.psacard.com/cert/96676447/psa'),
    ('44', 'elly-de-la-cruz', 'Refractor', '10', '407332492452', '2026-11-02', 139.99, 'https://www.psacard.com/cert/96676447/psa'),
    ('44', 'elly-de-la-cruz', 'Sepia Refractor', '10', '860069769206', '2026-10-28', 100.00, 'https://www.psacard.com/cert/157287852'),
    ('161', 'jackson-chourio', 'Refractor', '10', '366704973959', '2026-10-09', 127.50, 'https://www.psacard.com/cert/130296726/psa'),
    ('161', 'jackson-chourio', 'Refractor', '10', '147633217773', '2026-10-20', 127.50, 'https://www.psacard.com/cert/130296726/psa'),
    ('18', 'yoshinobu-yamamoto', 'Refractor', '9', '168806327037', '2026-10-25', 33.00, 'https://www.psacard.com/cert/154650277/psa')
  ) as batch(card_number, player, variant, grade, listing, sold_date, amount, url)
  loop
    select e.id into strict entry_key
    from public.checklist_entries e
    join public.card_subjects s on s.card_id = e.card_id
    where e.set_slug = '2024-topps-chrome-baseball'
      and e.card_number = item.card_number and s.player = item.player;

    insert into public.card_variants (checklist_entry_id, name, is_base)
    values (entry_key, item.variant, false)
    on conflict (checklist_entry_id, name) do nothing;

    select id into strict variant_key from public.card_variants
    where checklist_entry_id = entry_key and name = item.variant and not is_base;
    select id into strict grade_key from public.grades
    where grader = 'PSA' and grade_label = item.grade;

    insert into public.price_observations
      (variant_id, grade_id, kind, source, source_reference, observed_at,
       amount, currency, verified_at, source_url)
    values (variant_key, grade_key, 'sale', 'eBay', item.listing,
      (item.sold_date || ' 12:00:00+00')::timestamptz, item.amount, 'USD', now(), item.url)
    on conflict (source, source_reference) do nothing;

    if not exists (
      select 1 from public.price_observations o
      where o.source = 'eBay' and o.source_reference = item.listing
        and o.variant_id = variant_key and o.grade_id = grade_key
        and o.kind = 'sale' and o.currency = 'USD' and o.amount = item.amount
        and o.observed_at = (item.sold_date || ' 12:00:00+00')::timestamptz
        and o.verified_at is not null
    ) then
      raise exception 'Existing sale conflicts with eBay item %', item.listing;
    end if;
  end loop;
end;
$$;

select count(*) as pilot_sales
from public.price_observations
where source = 'eBay' and source_reference in (
  '407227551925', '257756979814', '800704906255', '366692082597',
  '377590561292', '407332492452', '860069769206', '366704973959',
  '147633217773', '168806327037'
);
