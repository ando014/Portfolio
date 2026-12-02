-- Populate the JSON batch with exact-match sales. Review first. Change false to true only after verifying the listing and approving display.
do $$
declare
  apply_import constant boolean := false;
  batch constant jsonb := $batch$
[
  {"set_slug":"2024-topps-chrome-baseball","card_number":"207","player":"jackson-merrill","variant":"Base","grader":"PSA","grade":"10","source":"eBay","listing":"377572018283","sold_on":"2026-10-21","amount":26.00,"currency":"USD","url":"https://www.psacard.com/cert/99860607/psa","reviewed":false},
  {"set_slug":"2024-topps-chrome-baseball","card_number":"207","player":"jackson-merrill","variant":"Base","grader":"PSA","grade":"10","source":"eBay","listing":"820207490131","sold_on":"2026-10-06","amount":20.50,"currency":"USD","url":"https://www.psacard.com/cert/99860607/psa","reviewed":false},
  {"set_slug":"2024-topps-chrome-baseball","card_number":"18","player":"yoshinobu-yamamoto","variant":"Base","grader":"PSA","grade":"10","source":"eBay","listing":"147626155260","sold_on":"2026-10-18","amount":106.50,"currency":"USD","url":"https://www.psacard.com/cert/152907609/psa","reviewed":false},
  {"set_slug":"2024-topps-chrome-baseball","card_number":"18","player":"yoshinobu-yamamoto","variant":"Base","grader":"PSA","grade":"10","source":"eBay","listing":"366704419529","sold_on":"2026-10-09","amount":182.50,"currency":"USD","url":"https://www.psacard.com/cert/152907609/psa","reviewed":false}
]
$batch$;
  item record;
  variant_key bigint;
  grade_key bigint;
  existing public.price_observations%rowtype;
  sold_at timestamptz;
  disposition text;
begin
  if jsonb_array_length(batch) = 0 then
    raise notice 'No sale candidates in this batch.';
    return;
  end if;
  for item in select * from jsonb_to_recordset(batch) as b(
    set_slug text, card_number text, player text, variant text, grader text, grade text,
    raw_condition text, source text, listing text, sold_on date, amount numeric,
    currency text, url text, reviewed boolean
  ) loop
    grade_key := null;
    sold_at := (item.sold_on + time '12:00') at time zone 'UTC';
    select v.id into variant_key
    from public.card_variants v
    join public.checklist_entries e on e.id = v.checklist_entry_id
    join public.card_subjects s on s.card_id = e.card_id
    where e.set_slug = item.set_slug and e.card_number = item.card_number
      and s.player = item.player and v.name = item.variant;

    if item.grader is not null then
      select id into grade_key from public.grades
      where grader = item.grader and grade_label = item.grade;
    end if;
    select * into existing from public.price_observations
    where source = item.source and source_reference = item.listing;

    if variant_key is null or (item.grader is null) <> (item.grade is null)
      or (item.grader is not null and grade_key is null)
      or (item.raw_condition is not null and (grade_key is not null or not exists (
        select 1 from public.raw_conditions where code = item.raw_condition)))
      or nullif(btrim(item.source), '') is null or nullif(btrim(item.listing), '') is null
      or sold_at is null or sold_at > now() or item.amount is null
      or item.amount < 0 or item.amount > 999999999999.99 or item.amount <> round(item.amount, 2)
      or item.currency is null or item.currency !~ '^[A-Z]{3}$'
      or item.url is null or item.url !~ '^https?://[^[:space:]]+$' then
      disposition := 'needs review: missing or invalid sale or catalog fields';
    elsif existing.id is not null then
      disposition := case when existing.variant_id = variant_key and existing.kind = 'sale'
        and existing.grade_id is not distinct from grade_key
        and existing.raw_condition is not distinct from item.raw_condition
        and existing.observed_at = sold_at and existing.amount = item.amount
        and existing.currency = item.currency and existing.verified_at is not null
        then 'already imported' else 'needs review: conflicting listing' end;
    elsif item.reviewed is not true then
      disposition := 'needs review: confirm final price, exact match and display rights';
    else
      disposition := 'new';
      if apply_import then
        insert into public.price_observations
          (variant_id, grade_id, raw_condition, kind, source, source_reference,
           observed_at, amount, currency, verified_at, source_url)
        values (variant_key, grade_key, item.raw_condition, 'sale', item.source, item.listing,
                sold_at, item.amount, item.currency, now(), item.url);
        disposition := 'imported';
      end if;
    end if;
    raise notice '% / %: %', item.source, item.listing, disposition;
  end loop;
end;
$$;


