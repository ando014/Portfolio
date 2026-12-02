alter table public.collection_items
  add column serial_number text,
  add constraint collection_serial_number_format check (
    serial_number is null or (
      quantity = 1 and serial_number ~ '^[0-9]{1,10}$'
      and serial_number !~ '^0+$'
    )
  );
