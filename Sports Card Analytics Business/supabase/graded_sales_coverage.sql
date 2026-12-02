-- Verified graded sales coverage for the 300-card base checklist.
select e.card_number, c.title,
       count(o.id) filter (where v.is_base) as base_graded_sales,
       count(o.id) filter (where not v.is_base) as parallel_graded_sales,
       max(o.observed_at) as latest_graded_sale,
       string_agg(distinct g.grader || ' ' || g.grade_label, ', ') as grades
from public.checklist_entries e
join public.cards c on c.id = e.card_id
left join public.card_variants v on v.checklist_entry_id = e.id
left join public.price_observations o on o.variant_id = v.id
  and o.kind = 'sale' and o.verified_at is not null and o.grade_id is not null
left join public.grades g on g.id = o.grade_id
where e.set_slug = '2024-topps-chrome-baseball'
  and e.checklist_group = 'Base' and e.required_for_completion
group by e.id, c.title
order by e.card_number_sort nulls last, e.card_number;
