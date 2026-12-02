alter table public.checklist_entries
  add column card_number_sort numeric generated always as (
    case when card_number ~ '^[0-9]{1,40}$' then card_number::numeric end
  ) stored;
