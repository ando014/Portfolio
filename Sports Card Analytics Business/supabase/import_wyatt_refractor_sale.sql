-- PSA Sales of Similar Items reports these eBay transactions, including Best Offer prices.
-- Noon UTC represents the reported calendar date.
do $$
declare
  variant_key bigint;
  grade_key bigint;
begin
  select v.id into strict variant_key
  from public.card_variants v
  join public.checklist_entries e on e.id = v.checklist_entry_id
  where e.set_slug = '2024-topps-chrome-baseball'
    and e.card_number = '122' and v.name = 'Refractor' and not v.is_base;
  select id into strict grade_key from public.grades
  where grader = 'PSA' and grade_label = '10';

  insert into public.price_observations
    (variant_id, grade_id, kind, source, source_reference, observed_at,
     amount, currency, verified_at, source_url)
  values
    (variant_key, grade_key, 'sale', 'eBay', '227461756728', '2026-08-12 12:00:00+00',
     34.00, 'USD', now(), 'https://www.psacard.com/cert/102672508/psa'),
    (variant_key, grade_key, 'sale', 'eBay', '147425489148', '2026-09-13 12:00:00+00',
     49.99, 'USD', now(), 'https://www.psacard.com/cert/102672508/psa'),
    (variant_key, grade_key, 'sale', 'eBay', '188803916685', '2026-08-20 12:00:00+00',
     34.00, 'USD', now(), 'https://www.psacard.com/cert/102672508/psa'),
    (variant_key, grade_key, 'sale', 'eBay', '128033405083', '2026-08-30 12:00:00+00',
     30.00, 'USD', now(), 'https://www.psacard.com/cert/102672508/psa'),
    (variant_key, grade_key, 'sale', 'eBay', '298578890957', '2026-09-03 12:00:00+00',
     45.00, 'USD', now(), 'https://www.psacard.com/cert/102672508/psa')
  on conflict (source, source_reference) do nothing;
end;
$$;

select v.name as variant, o.amount, o.currency, o.observed_at, o.verified_at
from public.price_observations o
join public.card_variants v on v.id = o.variant_id
where o.source = 'eBay' and o.source_reference in ('227461756728', '147425489148', '188803916685', '128033405083', '298578890957')
order by o.observed_at;


