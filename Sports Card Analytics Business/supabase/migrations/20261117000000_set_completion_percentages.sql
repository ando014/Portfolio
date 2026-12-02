begin;

-- Keep existing tracker fields and append independent checklist totals.
create or replace view public.collection_set_progress
with (security_invoker = true) as
select t.user_id, t.set_slug, t.base_only,
       count(e.id) filter (where e.required_for_completion) as required_cards,
       count(e.id) filter (where e.required_for_completion and
         (case when t.base_only then owned.standard_print else owned.any_print end)) as owned_cards,
       count(e.id) filter (where e.required_for_completion) > 0 and
         count(e.id) filter (where e.required_for_completion) =
         count(e.id) filter (where e.required_for_completion and
           (case when t.base_only then owned.standard_print else owned.any_print end)) as is_complete,
       count(e.id) as full_total,
       count(e.id) filter (where owned.any_print) as full_owned,
       count(e.id) filter (where lower(e.checklist_group) in ('base', 'base set')) as base_total,
       count(e.id) filter (where lower(e.checklist_group) in ('base', 'base set')
         and owned.standard_print) as base_owned
from public.collection_set_targets t
left join public.checklist_entries e on e.set_slug = t.set_slug
left join lateral (
  select count(*) > 0 as any_print, coalesce(bool_or(v.is_base), false) as standard_print
  from public.collection_items i
  join public.card_variants v on v.id = i.variant_id
  where i.user_id = t.user_id and v.checklist_entry_id = e.id
) owned on true
group by t.user_id, t.set_slug, t.base_only;

commit;
