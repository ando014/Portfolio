-- eBay item 147613440098, as shown in the supplied sold-listing screenshot.
-- The screenshot date is Mon Nov 9. The screenshot was taken Nov 12, 2026.
-- Noon UTC preserves the displayed calendar date. The listing timezone is unknown.
do $$
declare
  target_variant bigint;
  target_grade bigint;
  sale_date constant timestamptz := '2026-11-09 12:00:00+00';
begin
  select v.id into strict target_variant
  from public.card_variants v
  join public.checklist_entries e on e.id = v.checklist_entry_id
  join public.card_subjects s on s.card_id = e.card_id
  where e.set_slug = '2024-topps-chrome-baseball'
    and e.card_number = '122' and v.is_base and s.player = 'wyatt-langford';

  select id into strict target_grade from public.grades
  where grader = 'PSA' and grade_label = '10';

  insert into public.price_observations
    (variant_id, grade_id, kind, source, source_reference, observed_at,
     amount, currency, verified_at, source_url)
  values
    (target_variant, target_grade, 'sale', 'eBay', '147613440098', sale_date,
     30.00, 'USD', now(), 'https://www.ebay.com/itm/147613440098')
  on conflict (source, source_reference) do nothing;

  if not exists (
    select 1 from public.price_observations o
    where o.source = 'eBay' and o.source_reference = '147613440098'
      and o.variant_id = target_variant and o.grade_id = target_grade
      and o.kind = 'sale' and o.amount = 30.00 and o.currency = 'USD'
      and o.observed_at = sale_date and o.verified_at is not null
  ) then
    raise exception 'An existing observation for this eBay item conflicts with the import';
  end if;
end;
$$;

select observed_at::date as sale_date, amount, currency, source_url
from public.price_observations where source = 'eBay' and source_reference = '147613440098';
