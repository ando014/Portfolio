-- Add reviewed parallels to existing checklist entries.
-- Paste rows into the JSON array below before running.
-- Each object needs set_slug, card_number and name. print_run can be null.
-- Use the exact parallel name and a known print run only.
do $$
declare
  batch constant jsonb := $batch$
[]
$batch$;
  item record;
  entry_id bigint;
begin
  if jsonb_array_length(batch) = 0 then
    raise exception 'Add at least one reviewed parallel to the JSON array before running';
  end if;

  for item in
    select * from jsonb_to_recordset(batch) as input(
      set_slug text, card_number text, name text, print_run integer
    )
  loop
    if item.name is null or btrim(item.name) = '' or lower(btrim(item.name)) = 'base' then
      raise exception 'Enter the exact parallel name for card %', item.card_number;
    end if;

    select id into entry_id from public.checklist_entries
    where set_slug = item.set_slug and card_number = item.card_number;
    if not found then
      raise exception 'No checklist entry for set % card %', item.set_slug, item.card_number;
    end if;

    insert into public.card_variants (checklist_entry_id, name, is_base, print_run)
    values (entry_id, btrim(item.name), false, item.print_run)
    on conflict (checklist_entry_id, name) do nothing;

    if not exists (
      select 1 from public.card_variants v
      where v.checklist_entry_id = entry_id and v.name = btrim(item.name)
        and not v.is_base and v.print_run is not distinct from item.print_run
    ) then
      raise exception 'Existing variant % has different details for card %', item.name, item.card_number;
    end if;
  end loop;
end;
$$;
