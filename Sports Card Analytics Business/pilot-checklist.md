# Card Scout baseball pilot

Use your existing account and the 2024 Topps Chrome Baseball set. Start with the first four cases. The catalog entries are already imported. Use photos or slabs you have on hand for the parallel cases.

| Case | Search or action | Expected result | Pass or issue |
| --- | --- | --- | --- |
| 1 | Search Wyatt Langford and open #122 Base | Exact card appears | |
| 2 | Open #122 Base verified sales and choose PSA 10 | $30.00 eBay comp appears with date and source link | |
| 3 | Switch Wyatt #122 Base to Near Mint (raw) | The PSA 10 sale disappears | |
| 4 | Open My Collection and filter to Baseball and 2024 | Your saved Wyatt PSA 10 appears | |
| 5 | Search Aaron Jud and open the 2024 Topps Chrome result | Aaron Judge #50 Base is available | |
| 6 | Search Shohei Ohtani and choose the 2024 Topps Chrome result | #1 Base is available alongside any demo results | |
| 7 | Search Colt Keith | #2 Base can be found even without a verified comp | |
| 8 | Search Elly De La Cruz | #44 Base is available | |
| 9 | Search Jasson Dominguez without the accent | Check whether Jasson Domínguez #89 is easy to find | |
| 10 | Search Jackson Holliday | #88 Base is available | |
| 11 | Compare a Base card with an identified refractor for the same card number | Each variant is distinct and sales are filtered to the selected variant | |
| 12 | Add a test copy and check set progress, then remove the test copy | A new required Base card counts once. A parallel or duplicate adds no extra progress | |

Case 11 needs a real parallel whose exact name can be confirmed. Keep existing collection entries and use a temporary additional entry for case 12.

For each issue, record the search text, expected result, actual result, and the point where you got stuck. If a page shows no sales, record whether the empty state made sense. Save screenshots of confusing results. After the first pass, prioritize issues that could make someone choose the wrong variant or misread a sale.

## One live pass for the current website

1. If you have not already done so, run the serial-number migration in Supabase SQL Editor. Refresh Card Scout and sign in with your existing test account.
2. Find Wyatt Langford #122 Base, select PSA 10 in Verified sales, and confirm the $30 eBay sale. Switch to Near Mint (raw) and confirm the sale disappears.
3. Find Kyle Manzardo #117 Aqua Refractor. Confirm Print Run: #/199, then save or edit your existing copy with quantity 1 and serial number 078. Sign out and back in to confirm it displays as 078/199.
4. Open My Collection > Sets and select 2024 Topps Chrome Baseball. Check the progress bar, search missing cards by name and number, and add then remove a spare Base entry to check that the count changes by one and returns to its starting value.

## Upcoming search improvement

Allow general catalog lookup by year, set name or card number without requiring a player name. Combine these inputs so a collector can find a card from the details printed on it.

## Future player pages

Place a View player page link beside the player name above card results when that page is available. Use the player slug to link to the profile with the player card market, models, stats, and related cards.
