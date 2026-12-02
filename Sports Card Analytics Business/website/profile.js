"use strict";

const profile = byId("player-profile");
let profileRequest;

const saleFilters = ["year", "set", "group", "number", "variant", "grade"];
const saleFilterText = (value) => value.trim().toLowerCase().replace(/^#\s*/, "");

let salesSince = null;
const salePageSize = 10;
let salePage = 0;

function filterProfileSales(resetPage = true) {
  if (resetPage) salePage = 0;
  const rows = Array.from(byId("profile-sales").children);
  const queries = Object.fromEntries(saleFilters.map((key) =>
    [key, saleFilterText(byId("sale-" + key).value)]));
  const matches = (row, except) => (!salesSince || Date.parse(row.dataset.soldAt) >= Date.parse(salesSince)) && saleFilters.every((key) =>
    key === except || saleFilterText(row.dataset[key]).includes(queries[key]));
  for (const key of saleFilters) {
    const values = [...new Set(rows.filter((row) => matches(row, key)).map((row) => row.dataset[key]).filter(Boolean))];
    values.sort((a, b) => key === "year" ? Number(b) - Number(a)
      : a.localeCompare(b, undefined, { numeric: true }));
    byId("sale-" + key + "-options").replaceChildren(...values.map((value) => new Option(value)));
  }
  const matchingRows = rows.filter((row) => matches(row));
  const start = salePage * salePageSize;
  const visible = new Set(matchingRows.slice(start, start + salePageSize));
  for (const row of rows) row.hidden = !visible.has(row);
  byId("profile-filter-status").textContent = matchingRows.length
    ? "Showing " + (start + 1) + "–" + (start + visible.size) + " of " + matchingRows.length + " sales"
    : rows.length ? "No verified sales match these filters." : "";
  byId("profile-sales-pages").hidden = matchingRows.length <= salePageSize;
  byId("profile-sales-prev").disabled = salePage === 0;
  byId("profile-sales-next").disabled = start + salePageSize >= matchingRows.length;
}

for (const key of saleFilters) byId("sale-" + key).addEventListener("input", filterProfileSales);
byId("reset-sale-filters").addEventListener("click", () => {
  for (const key of saleFilters) byId("sale-" + key).value = "";
  byId("sale-range").value = "";
  salesSince = null;
  document.dispatchEvent(new Event("player-filter-sync"));
  filterProfileSales();
});

document.addEventListener("chart-sale-filters", ({ detail }) => {
  for (const key of saleFilters) byId("sale-" + key).value = detail[key];
  salesSince = detail.since;
  byId("sale-range").value = detail.since
    ? byId("history-range").value : "";
  document.dispatchEvent(new Event("player-filter-sync"));
  filterProfileSales();
});

byId("sale-range").addEventListener("change", (event) => {
  const days = Number(event.target.value);
  salesSince = days ? new Date(Date.now() - days * 86400000).toISOString() : null;
  filterProfileSales();
});

byId("profile-sales-prev").addEventListener("click", () => {
  salePage--;
  filterProfileSales(false);
});
byId("profile-sales-next").addEventListener("click", () => {
  salePage++;
  filterProfileSales(false);
});

const profileSaleDate = new Intl.DateTimeFormat("en-US", {
  dateStyle: "medium", timeZone: "UTC",
});

function renderProfileMarket(rows) {
  byId("profile-sale-count").textContent = String(rows.length);
  byId("profile-latest-sale").textContent = rows.length
    ? profileSaleDate.format(new Date(rows[0].observed_at))
    : "No verified sales";
  byId("profile-market").hidden = false;
}

async function loadProfileSales(player, signal) {
  const list = byId("profile-sales");
  const status = byId("profile-status");
  list.replaceChildren();
  for (const key of saleFilters) byId("sale-" + key).value = "";
  salesSince = null;
  byId("sale-range").value = "";
  document.dispatchEvent(new Event("player-filter-sync"));
  filterProfileSales();
  byId("profile-filters").hidden = true;
  byId("profile-filter-status").textContent = "";
  byId("profile-market").hidden = true;
  status.textContent = "Loading verified sales…";

  const params = new URLSearchParams({
    select: "grade_id,raw_condition,amount,currency,observed_at,source,source_url,grades(grader,grade_label)," +
      "raw_conditions(label),card_variants!inner(id,name,print_run,checklist_entries!inner(id,card_number,checklist_group," +
      "card_sets(name,release_year),cards!inner(title,card_subjects!inner(player))))",
    "card_variants.checklist_entries.cards.card_subjects.player": "eq." + player,
    verified_at: "not.is.null",
    order: "observed_at.desc,id.desc",
    limit: "200",
  });

  try {
    const rows = [];
    for (let offset = 0; ; offset += 200) {
      params.set("offset", String(offset));
      const batch = await request("price_observations?" + params, { signal });
      if (signal.aborted) return;
      rows.push(...batch);
      if (batch.length < 200) break;
    }
    for (const sale of rows) {
      const variant = sale.card_variants;
      const entry = variant.checklist_entries;
      const set = entry.card_sets;
      const grade = sale.grades ? sale.grades.grader + " " + sale.grades.grade_label
        : sale.raw_conditions?.label ?? "Unknown condition";
      const date = profileSaleDate
        .format(new Date(sale.observed_at));
      const price = new Intl.NumberFormat("en-US", { style: "currency", currency: sale.currency })
        .format(sale.amount);
      const item = document.createElement("li");
      Object.assign(item.dataset, { year: String(set.release_year), set: set.name,
        group: entry.checklist_group, soldAt: sale.observed_at, number: entry.card_number,
        variant: variantFilterLabel(variant), grade: sale.grades ? grade : "Raw" });
      item.textContent = set.release_year + " " + set.name + " #" + entry.card_number +
        " · " + variant.name + " · " + grade + " · " + price + " · " + date + " · ";
      const source = document.createElement("a");
      source.href = sale.source_url;
      source.textContent = saleSourceLabel(sale);
      source.target = "_blank";
      source.rel = "noopener noreferrer";
      item.append(source);
      if (sale.currency === "USD") {
        const jump = document.createElement("button");
        jump.type = "button";
        jump.textContent = "View price history";
        jump.dataset.cardId = String(entry.id);
        jump.disabled = byId("profile-cards-section").hidden ||
          !Array.from(historyCard.options).some((option) => option.value === jump.dataset.cardId);
        jump.addEventListener("click", () => openSaleHistory(sale));
        item.append(" ", jump);
      }
      list.append(item);
    }
    byId("profile-filters").hidden = !rows.length;
    filterProfileSales();
    renderProfileMarket(rows);
    status.textContent = rows.length ? "" : "No verified sales for this player yet.";
  } catch (error) {
    if (!signal.aborted) status.textContent = "Could not load verified sales. " + error.message;
  }
}

async function loadBatting(player, signal) {
  const status = byId("batting-status");
  const results = byId("batting-results");
  const lines = byId("batting-lines");
  results.hidden = true;
  lines.replaceChildren();
  status.textContent = "Loading batting stats…";
  const params = new URLSearchParams({
    select: "season,games,home_runs,runs_batted_in,batting_average,ops,source_url",
    player: "eq." + player,
    order: "season.desc",
  });
  try {
    const rows = await request("mlb_season_batting?" + params, { signal });
    if (signal.aborted) return;
    for (const stat of rows) {
      const row = document.createElement("tr");
      const rate = (value) => Number(value).toFixed(3).replace(/^0\./, ".");
      for (const value of [stat.season, stat.games, stat.home_runs, stat.runs_batted_in,
        rate(stat.batting_average), rate(stat.ops)]) {
        const cell = document.createElement("td");
        cell.textContent = value;
        row.append(cell);
      }
      const sourceCell = document.createElement("td");
      const source = document.createElement("a");
      source.href = stat.source_url;
      source.textContent = "Source";
      sourceCell.append(source);
      row.append(sourceCell);
      lines.append(row);
    }
    results.hidden = !rows.length;
    status.textContent = rows.length ? "" : "No batting stats have been added for this player.";
  } catch (error) {
    if (!signal.aborted) status.textContent = "Batting stats are unavailable. " + error.message;
  }
}

async function loadPlayerPage() {
  profileRequest?.abort();
  resetPriceHistory();
  profile.hidden = true;
  byId("profile-cards-section").hidden = true;
  const status = byId("player-status");
  const slug = new URLSearchParams(location.search).get("player");
  if (!slug || !/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(slug)) {
    status.textContent = "Choose a player from Card Scout search.";
    return;
  }
  if (!settings) {
    status.textContent = "Save your Supabase connection to open this profile.";
    return;
  }
  profileRequest = new AbortController();
  const { signal } = profileRequest;
  status.textContent = "Loading player…";
  try {
    const params = new URLSearchParams({ select: "name,sport", slug: "eq." + slug });
    const [player] = await request("players?" + params, { signal });
    if (signal.aborted) return;
    if (!player) {
      status.textContent = "Player not found in this catalog.";
      return;
    }
    byId("profile-name").textContent = player.name;
    document.title = player.name + " | Card Scout";
    byId("profile-catalog").textContent = "";
    byId("batting-heading").parentElement.hidden = player.sport !== "baseball";
    profile.hidden = false;
    status.textContent = "";
    if (player.sport === "baseball") void loadBatting(slug, signal);
    void loadProfileSales(slug, signal);
    try {
      const cards = await rpc("search_grouped_cards", { p_player: slug, p_sport: player.sport }, signal);
      if (signal.aborted) return;
      setupPriceHistory(cards, new URLSearchParams(location.search));
      byId("profile-catalog").textContent = cards.length
        ? cards.length + (cards.length === 1 ? " checklist entry" : " checklist entries")
        : "No cards are cataloged for this player yet.";
      byId("profile-cards-section").hidden = !cards.length;
      const cardIds = new Set(cards.map((card) => String(card.checklist_entry_id)));
      for (const button of byId("profile-sales").querySelectorAll("button[data-card-id]")) {
        button.disabled = !cardIds.has(button.dataset.cardId);
      }
    } catch (error) {
      if (!signal.aborted) byId("profile-catalog").textContent = "Could not load cards. " + error.message;
    }
  } catch (error) {
    if (!signal.aborted) status.textContent = "Could not load this player. " + error.message;
  }
}

byId("settings").addEventListener("submit", (event) => {
  event.preventDefault();
  const details = connectionDetails(byId("connection-status"));
  if (!details) return;
  saveConnection(details);
  showConnection();
  void loadPlayerPage();
});

settings = readSettings();
showConnection();
void loadPlayerPage();


