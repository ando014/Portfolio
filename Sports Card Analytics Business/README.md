# Card Scout database

## Set up a Supabase project

1. Open the **SQL Editor** in a new Supabase project running PostgreSQL 15 or later.
2. Paste and run `supabase/migrations/20261112000000_initial_card_scout.sql` once, then run `supabase/migrations/20261112000001_baseball_pilot.sql` once. They expect Supabase Auth and its standard roles.
3. For a development project, run `supabase/seed.sql` once. The checklist numbers, variants and prices are demo fixtures.
4. Run the four searches in `supabase/examples.sql`. Their expected row counts are 0, 2, 1 and 0. Run `supabase/verify.sql` to assert these counts and exercise collection isolation and set progress in a rolled-back transaction.

For an existing Supabase CLI workflow, copy the migration and optional seed into the project's Supabase directory and apply the migration through the usual migration workflow. Apply the demo seed to development environments only.

## Search and collections

Call the `search_cards` RPC with any combination of `p_sport`, `p_year`, `p_team` and `p_player`. Pass the catalog slugs from the filter controls, such as `baseball`, `yankees` and `aaron-judge`. Omit a filter or pass null to ignore it. Year is the set's release year. Team means the team depicted alongside the matching player. The search returns one row per checklist entry.

Signed-in users can add copies to `collection_items` using a variant ID, quantity and optional grade or raw condition. The owner defaults to the signed-in user. Store copies in separate rows when their grade, condition or acquisition price differs. The example collection query sorts by acquisition cost per copy within one currency. Historical market observations record the currency and distinguish sales, asking prices and estimates.

Add a row to `collection_set_targets` to track a set. Read `collection_set_progress` for owned and required checklist counts. By default only base variants count. Set `base_only` to false to let any owned variant satisfy its checklist entry. Duplicate copies count once, optional entries are excluded, and an empty required checklist stays incomplete.

The catalog and published sales are publicly readable. Use a trusted server role to maintain them. Run collection requests through a signed-in user's session so row-level security applies. The SQL Editor normally runs with elevated access.

## Baseball pilot

Apply both migrations in timestamp order before seeding. The second migration requires Supabase's standard extensions schema and installs pg_trgm there. On an existing project, check that pg_trgm is installed in extensions before applying it.

Start the player page with find_players, which matches canonical names and aliases by prefix and tolerates common misspellings. It defaults to baseball. Use the returned player slug with search_cards to fetch the player's checklist entries, then fetch their card_variants by checklist entry. Catalog discovery works for cards with zero sales.

Call recent_card_sales with the exact variant ID, currency and optional grade ID or raw condition. Omitting both condition filters returns sales with unknown condition. The query returns up to 20 recent comparable sales and their source links. An empty list means no verified matching sales. The API does not calculate a valuation. To publish a sale, a trusted backend or reviewer must confirm its source, catalog match and publication rights, then set verified_at and provide its source reference and URL. The demo prices remain unverified and are visible to administrators only after the second migration.

Use a fixed baseball sample for pilot testing, including affordable base cards, less-searched players, parallels and cards with zero sales. Defer player stats, player-wide price indexes and forecasting until the pilot validates discovery and comp coverage.


## If the SQL Editor reports an error

Open each SQL file as plain text. Copy its entire contents into a new SQL Editor query, clear any text selection, and click Run. Run one file at a time in this order: initial migration, baseball pilot migration, optional development seed, then verification. Continue only after the previous file succeeds.

If the pilot reports that public.players does not exist, check whether the initial migration ran successfully. If a migration reports that a relation already exists, check which migrations have already completed before running anything again. If the pilot reports that extensions.gin_trgm_ops does not exist, check the installed extension schema with this read-only query:

    select n.nspname as installed_schema
    from pg_extension e
    join pg_namespace n on n.oid = e.extnamespace
    where e.extname = 'pg_trgm';

Keep the full error text, including the line number, so the failing statement can be identified.
