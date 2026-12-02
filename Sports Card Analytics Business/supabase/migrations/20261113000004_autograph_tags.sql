begin;
alter table public.card_variants add column if not exists is_autographed boolean not null default false;

update public.card_variants v
set is_autographed = true
from public.checklist_entries e
where e.id = v.checklist_entry_id
  and e.set_slug = '2024-topps-chrome-baseball'
  and e.card_number = 'RA-WL'
  and v.name = 'Standard Autograph';

create index if not exists card_variants_autographed_entry
  on public.card_variants (checklist_entry_id) where is_autographed;
commit;
