"use strict";

let pending;
let playerSuggestionTimer;
const catalogNavigation = document.querySelectorAll(".catalog-pages");

function resetResults() {
  clearTimeout(playerSuggestionTimer);
  byId("catalog-search").hidden = false;
  byId("player-page-link").hidden = true;
  for (const nav of catalogNavigation) nav.hidden = true;
  pending?.abort();
  byId("players").after(byId("results"));
  byId("players").replaceChildren();
  byId("cards").replaceChildren();
  byId("results").hidden = true;
  byId("status").textContent = "";
}

function salesPanel(variant, grade, controls) {
  const panel = document.createElement("div");
  panel.className = "verified-sales-action";
  const button = document.createElement("button");
  const status = document.createElement("p");
  const results = document.createElement("ul");
  results.className = "sale-list";
  const sales = document.createElement("div");
  sales.className = "verified-sales-results";
  sales.hidden = true;
  let controller;
  button.type = "button";
  button.textContent = "Verified sales";
  button.setAttribute("aria-expanded", "false");
  status.setAttribute("role", "status");
  sales.append(status, results);
  panel.append(button, sales);

  function positionSales() {
    if (!controls || sales.hidden) return;
    const bounds = controls.getBoundingClientRect();
    const viewport = document.documentElement.clientWidth;
    const roomRight = viewport - bounds.right - 16;
    const roomLeft = bounds.left - 16;
    const room = Math.max(roomRight, roomLeft);
    if (room < 180) {
      sales.classList.remove("collection-edit-flyout");
      sales.style.cssText = "";
      panel.append(sales);
      return;
    }
    controls.parentElement.append(sales);
    sales.classList.add("collection-edit-flyout");
    const width = Math.min(280, room);
    const left = roomRight >= roomLeft ? bounds.right + 8 : bounds.left - width - 8;
    const anchor = sales.offsetParent.getBoundingClientRect();
    sales.style.width = width + "px";
    sales.style.left = left - anchor.left - sales.offsetParent.clientLeft + "px";
    sales.style.top = bounds.top - anchor.top - sales.offsetParent.clientTop + "px";
    sales.style.maxHeight = Math.max(100, document.documentElement.clientHeight - bounds.top - 8) + "px";
  }
  panel.addEventListener("position-sales", positionSales);
  panel.addEventListener("close-sales", () => {
    controller?.abort();
    button.setAttribute("aria-expanded", "false");
    button.textContent = "Verified sales";
    sales.hidden = true;
    panel.append(sales);
  });

  button.addEventListener("click", async () => {
    if (button.getAttribute("aria-expanded") === "true") {
      panel.dispatchEvent(new Event("close-sales"));
      return;
    }
    button.setAttribute("aria-expanded", "true");
    button.textContent = "Hide verified sales";
    controller?.abort();
    controller = new AbortController();
    const { signal } = controller;
    results.replaceChildren();
    status.textContent = "Loading verified sales…";
    sales.hidden = false;
    positionSales();
    try {
      const rows = await loadMatchingSales(variant.id, grade, signal);
      if (signal.aborted) return;
      status.textContent = rows.length
        ? rows.length + (rows.length === 1 ? " verified sale" : " verified sales")
        : "No verified sales for this variant and condition.";
      for (const sale of rows) {
        const item = document.createElement("li");
        const amount = new Intl.NumberFormat("en-US", {
          style: "currency", currency: "USD",
        }).format(sale.amount);
        const date = new Intl.DateTimeFormat("en-US", {
          dateStyle: "medium", timeZone: "UTC",
        }).format(new Date(sale.sold_at));
        item.textContent = amount + " · " + date + " · ";
        const source = document.createElement("a");
        const url = new URL(sale.source_url);
        source.textContent = saleSourceLabel(sale);
        if (url.protocol === "https:" || url.protocol === "http:") {
          source.href = url.href;
          source.target = "_blank";
          source.rel = "noopener noreferrer";
        }
        item.append(source);
        results.append(item);
      }
    } catch (error) {
      if (!signal.aborted) status.textContent = "Could not load sales. " + error.message;
    }
  });
  return panel;
}

function addVariantDetails(card, title, detail, applySelection) {
  const asFlyout = Boolean(applySelection);
  const disclosure = document.createElement("details");
  const summary = document.createElement("summary");
  const status = document.createElement("p");
  const pickerLabel = document.createElement("label");
  const picker = document.createElement("select");
  picker.className = "card-variant-select";
  const gradeLabel = document.createElement("label");
  const grade = document.createElement("select");
  gradeLabel.hidden = true;
  gradeLabel.append("Grade", grade);
  const variantActions = document.createElement("div");
  pickerLabel.hidden = true;
  pickerLabel.append("Card variant", picker);
  status.setAttribute("role", "status");
  const controls = asFlyout ? document.createElement("div") : disclosure;
  if (asFlyout) {
    summary.textContent = "Card options";
    summary.setAttribute("aria-label", "Card options for " + card.card_title + " #" + card.card_number);
    controls.className = "collection-edit-flyout search-card-flyout";
    picker.addEventListener("searchable-select-toggle", () => {
      positionCollectionEditor(controls);
      controls.querySelector(".verified-sales-action")?.dispatchEvent(new Event("position-sales"));
    });
    disclosure.append(summary, controls);
  } else {
    summary.append(title);
    if (detail) summary.append(detail);
    disclosure.append(summary);
  }
  controls.append(status, pickerLabel, gradeLabel, variantActions);

  let loading = false;
  let loaded = false;
  disclosure.addEventListener("toggle", async () => {
    if (!disclosure.open) controls.querySelector(".verified-sales-action")?.dispatchEvent(new Event("close-sales"));
    if (asFlyout && disclosure.open) positionCollectionEditor(controls);
    if (!disclosure.open || loading || loaded) return;
    loading = true;
    status.textContent = "Loading variants…";
    const filters = new URLSearchParams({
      select: "id,name,is_base,print_run,designation",
      checklist_entry_id: "eq." + card.checklist_entry_id,
      order: "is_base.desc,name.asc,id.asc",
    });
    try {
      const rows = await request("card_variants?" + filters);
      if (rows.length) await fillSaleGrades(grade);
      for (const variant of rows) {
        picker.add(new Option(variantFilterLabel(variant), String(variant.id)));
      }
      if (rows.length) {
        const variantsById = new Map(rows.map((variant) => [String(variant.id), variant]));
        if (applySelection) {
          const apply = document.createElement("button");
          apply.type = "button";
          apply.className = "apply-card-selection";
          apply.textContent = "Apply to card";
          apply.addEventListener("click", () => {
            applySelection(variantsById.get(picker.value), grade.value, grade.selectedOptions[0].label);
          });
          variantActions.before(apply);
        }
        const showSelection = () => {
          const variant = variantsById.get(picker.value);
          const subjects = card.player_slug ? [{ slug: card.player_slug }] : card.subjects ?? [];
          variantActions.querySelector(".verified-sales-action")?.dispatchEvent(new Event("close-sales"));
          variantActions.replaceChildren(salesPanel(variant, selectedGrade(grade.value), asFlyout ? controls : null), collectionPanel(variant, selectedGrade(grade.value), asFlyout));
          for (const subject of subjects) {
            const link = document.createElement("a");
            link.href = "player.html?" + new URLSearchParams({
              player: subject.slug,
              card: card.checklist_entry_id,
              variant: variant.id,
              condition: grade.value,
            });
            link.textContent = subjects.length > 1
              ? "View card on " + subject.name + "'s player page"
              : "View card on player page";
            const action = document.createElement("div");
            link.className = "player-page-action";
            const calculatorLink = document.createElement("a");
            calculatorLink.className = "player-page-action";
            calculatorLink.href = link.href + "&calculator=1#price-calculator";
            calculatorLink.textContent = subjects.length > 1
              ? subject.name + " price calculator" : "Price calculator";
            action.append(link, calculatorLink);
            variantActions.insertBefore(action, variantActions.querySelector(".verified-sales-action"));
          }
          if (asFlyout) positionCollectionEditor(controls);
        };
        picker.addEventListener("change", showSelection);
        grade.addEventListener("change", showSelection);
        gradeLabel.hidden = false;
        pickerLabel.hidden = false;
        makeSelectSearchable(picker);
        makeSelectSearchable(grade);
        showSelection();
      }
      loaded = true;
      status.textContent = rows.length
        ? ""
        : "No variants are cataloged for this card yet.";
    } catch (error) {
      status.textContent = "Could not load variants. Close and reopen this card to retry. " + error.message;
    } finally {
      loading = false;
      if (asFlyout) positionCollectionEditor(controls);
    }
  });
  return disclosure;
}

async function runQuery(message, query, render) {
  pending?.abort();
  const controller = new AbortController();
  pending = controller;
  byId("status").textContent = message;
  try {
    const rows = await query(controller.signal);
    if (!controller.signal.aborted) await render(rows);
  } catch (error) {
    if (!controller.signal.aborted) {
      byId("status").textContent = "Search could not finish. " + error.message;
    }
  }
}

let playerCards = [];

const playerFilterNames = ["year", "set", "group", "number"];

function playerCardMatches(card, except) {
  const values = {
    year: String(card.release_year),
    set: card.release_year + " " + card.set_name,
    group: card.checklist_group,
    number: card.card_number,
  };
  return playerFilterNames.every((name) => {
    if (name === except) return true;
    const query = byId("card-" + name).value.trim().replace(/^#\s*/, "").toLowerCase();
    return values[name].toLowerCase().includes(query);
  });
}

function refreshPlayerFilters(initialFilters) {
  for (const name of playerFilterNames) {
    const values = playerCards.filter((card) => playerCardMatches(card, name)).map((card) => ({
      year: String(card.release_year),
      set: card.release_year + " " + card.set_name,
      group: card.checklist_group,
      number: card.card_number,
    })[name]);
    byId("player-" + name + "-options").replaceChildren(
      ...[...new Set(values)].map((value) => new Option(value)));
  }
  renderPlayerCards(initialFilters ? playerCards : undefined);
}

function renderPlayerCards(matchingCards = playerCards.filter((card) => playerCardMatches(card)), catalog = false) {
  const list = byId("cards");
  list.classList.toggle("catalog-card-grid", catalog);
  const openSets = new Set(Array.from(list.querySelectorAll(".player-set[open]"),
    (section) => section.dataset.set));
  list.replaceChildren();
  byId("card-count").textContent = !playerCards.length ? "No cards are cataloged for this player yet."
    : !matchingCards.length ? "No cards match these filters."
    : matchingCards.length + " of " + playerCards.length + " cards shown";
  const groups = new Map();
  for (const card of matchingCards) {
    let destination = list;
    if (card.player_slug) {
      if (!groups.has(card.set_slug)) {
        const group = document.createElement("li");
        const disclosure = document.createElement("details");
        disclosure.className = "player-set";
        disclosure.dataset.set = card.set_slug;
        disclosure.open = openSets.has(card.set_slug);
        const heading = document.createElement("summary");
        heading.textContent = card.release_year + " " + card.set_name;
        const cards = document.createElement("ul");
        cards.className = "player-set-cards";
        disclosure.append(heading, cards);
        group.append(disclosure);
        list.append(group);
        groups.set(card.set_slug, cards);
      }
      destination = groups.get(card.set_slug);
    }
    const item = document.createElement("li");
    const title = document.createElement("strong");
    const detail = document.createElement("span");
    title.textContent = card.card_title;
    detail.textContent = card.release_year + " " + card.set_name + " · " + card.checklist_group + " · Card #" + card.card_number;
    const playerSlug = card.player_slug ?? card.subjects?.[0]?.slug;
    const number = document.createElement("small");
    number.textContent = catalog ? detail.textContent : card.checklist_group + " · #" + card.card_number;
    const backTitle = title.cloneNode(true);
    const scope = document.createElement("small");
    scope.textContent = "Standard variant · Raw";
    let art = createCardArt(card.set_slug, card.card_number, card.card_title);
    const frontSelection = document.createElement("small");
    frontSelection.hidden = true;
    let selection;
    const playerLink = playerSlug ? document.createElement("a") : null;
    function updatePlayerLink(condition, variant) {
      if (!playerLink) return;
      playerLink.href = "player.html?" + new URLSearchParams({
        player: playerSlug, card: card.checklist_entry_id, condition,
        ...(variant ? { variant: variant.id } : {}),
      });
    }
    if (playerLink) {
      playerLink.className = "player-page-action card-back-player-link";
      playerLink.textContent = "View player page";
      updatePlayerLink("raw");
    }
    const tile = createSearchFlipCard([art, title, number, frontSelection], [backTitle, detail, scope], async () => {
      if (selection) return latestCardSale(selection.variant.id, selectedGrade(selection.condition));
      const params = new URLSearchParams({
        select: "id", checklist_entry_id: "eq." + card.checklist_entry_id,
        is_base: "eq.true", order: "id.asc", limit: "1",
      });
      const [variant] = await request("card_variants?" + params);
      return variant ? latestCardSale(variant.id, null) : "No standard variant cataloged";
    }, playerLink);
    const applySelection = (variant, condition, gradeLabel) => {
      selection = { variant, condition };
      const description = [variant.name, variant.designation, gradeLabel,
        variant.print_run ? "#/" + variant.print_run : ""].filter(Boolean).join(" · ");
      frontSelection.textContent = scope.textContent = description;
      frontSelection.hidden = false;
      const image = createCardArt(card.set_slug, card.card_number, card.card_title,
        variant.name, variant.is_base);
      art.replaceWith(image);
      art = image;
      updatePlayerLink(condition, variant);
      tile.dispatchEvent(new Event("card-sale-changed"));
    };
    item.append(tile);
    item.append(addVariantDetails(card, title, detail, applySelection));
    destination.append(item);
  }
}

for (const name of playerFilterNames) {
  byId("card-" + name).addEventListener("input", () => refreshPlayerFilters());
}

document.addEventListener("click", (event) => {
  const clickedPath = event.composedPath();
  for (const flyout of byId("cards").querySelectorAll("details[open] > .search-card-flyout")) {
    if (!clickedPath.includes(flyout.parentElement)) flyout.parentElement.open = false;
  }
});

window.addEventListener("resize", () => {
  for (const flyout of byId("cards").querySelectorAll("details[open] > .search-card-flyout")) {
    positionCollectionEditor(flyout);
    flyout.querySelector(".verified-sales-action")?.dispatchEvent(new Event("position-sales"));
  }
});

function showCards(player, selectedButton, filters, saved) {
  if (selectedButton.getAttribute("aria-pressed") === "true") {
    pending?.abort();
    selectedButton.setAttribute("aria-pressed", "false");
    byId("catalog-search").hidden = false;
    byId("player-page-link").hidden = true;
    byId("results").hidden = true;
    byId("cards").replaceChildren();
    byId("status").textContent = "Select a player to see their cards.";
    return;
  }
  byId("player-page-link").hidden = true;
  for (const nav of catalogNavigation) nav.hidden = true;
  for (const button of byId("players").querySelectorAll(":scope > li > button")) {
    button.setAttribute("aria-pressed", String(button === selectedButton));
  }
  byId("cards").replaceChildren();
  byId("results").hidden = true;
  selectedButton.parentElement.append(byId("results"));
  byId("catalog-search").hidden = true;
  return runQuery("Loading cards…", (signal) => filters ? loadScopedPlayerCards(player, filters.scope, signal) : rpc("search_grouped_cards", {
    p_sport: player.sport,
    p_player: player.player_slug,
  }, signal), (rows) => {
    byId("results-title").textContent = "Cards for " + player.player_name;
    playerCards = rows.map((card) => ({ ...card, player_slug: player.player_slug }));
    const link = byId("player-page-link");
    link.href = "player.html?" + new URLSearchParams({ player: player.player_slug });
    link.hidden = false;
    for (const name of playerFilterNames) {
      byId("card-" + name).value = filters?.[name] ?? "";
    }
    byId("card-filters").hidden = !rows.length && !filters;
    const restoring = Boolean(saved);
    if (restoring) {
      for (const name of playerFilterNames) byId("card-" + name).value = saved.playerFilters[name] ?? "";
    }
    refreshPlayerFilters(filters && !restoring);
    if (restoring) {
      for (const section of byId("cards").querySelectorAll(".player-set")) {
        section.open = saved.openSets?.includes(section.dataset.set) ?? false;
      }
    }
    if (filters) {
      void rpc("search_grouped_cards", {
        p_sport: player.sport, p_player: player.player_slug,
      }, pending.signal).then((allCards) => {
        if (selectedButton.isConnected && selectedButton.getAttribute("aria-pressed") === "true") {
          playerCards = allCards.map((card) => ({ ...card, player_slug: player.player_slug }));
          byId("card-filters").hidden = !allCards.length;
          if (restoring) refreshPlayerFilters();
        }
      }).catch(() => {});
    }
    byId("results").hidden = false;
    byId("status").textContent = rows.length
      ? rows.length + (rows.length === 1 ? " card found." : " cards found.")
      : "No cards are cataloged for this player yet.";
  });
}

byId("settings").addEventListener("submit", (event) => {
  event.preventDefault();
  const status = byId("connection-status");
  const details = connectionDetails(status);
  if (!details) return;
  if (settings?.url !== details.url) clearCollectionSession();
  saveConnection(details);
  resetResults();
  status.textContent = "Connection details saved. Try a player search.";
});

function searchPlayers(query, sport, filters, suggestionsOnly = false, saved) {
  const normalizeName = normalizePlayerName;
  const normalizedQuery = normalizeName(query);
  return runQuery("Searching players…", async (signal) => {
    const lookup = rpc("find_players", { p_query: query, p_sport: sport || null }, signal);
    if (!/^\p{L}{2,}$/u.test(query)) return lookup;
    const params = new URLSearchParams({
      select: "player_slug:slug,player_name:name,sport",
      name: "ilike.* " + query + "*",
      order: "name.asc,slug.asc",
      limit: "20",
    });
    if (sport) params.set("sport", "eq." + sport);
    const [matches, surnames] = await Promise.all([lookup, request("players?" + params, { signal })]);
    const startsWithName = (player) => normalizeName(player.player_name).startsWith(normalizedQuery);
    const ranked = [...matches.filter(startsWithName), ...surnames, ...matches];
    return [...new Map(ranked.map((player) => [player.player_slug, player])).values()];
  }, (players) => {
    const prefixes = players.filter((player) => normalizeName(player.player_name).startsWith(normalizedQuery));
    if (normalizedQuery.includes(" ") && (prefixes.length || / \S$/u.test(normalizedQuery))) {
      players = prefixes;
    }
    const exact = players.filter((player) => normalizeName(player.player_name) === normalizedQuery);
    if (exact.length) players = exact;
    for (const player of players) {
      const item = document.createElement("li");
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = player.player_name;
      button.setAttribute("aria-pressed", "false");
      button.addEventListener("click", () => {
        if (button.getAttribute("aria-pressed") === "true") return showCards(player, button);
        const current = readCatalogFilters();
        if (current) return showCards(player, button, current.hasFilters ? current : null);
      });
      button.dataset.player = player.player_slug;
      item.append(button);
      byId("players").append(item);
    }
    const restored = saved?.player && players.find((player) => player.player_slug === saved.player);
    if (restored) {
      const button = [...byId("players").querySelectorAll(":scope > li > button")]
        .find((item) => item.dataset.player === saved.player);
      return showCards(restored, button, filters, saved);
    }
    if (!suggestionsOnly && filters && players.length === 1) {
      return showCards(players[0], byId("players").querySelector("button"), filters);
    }
    byId("status").textContent = players.length
      ? "Select a player to see their cards."
      : "No matching players. Try a shorter name.";
  });
}

settings = readSettings();
showConnection();









let groupRequest;
let catalogSets = [];

function matchingCatalogSet() {
  const text = byId("lookup-set").value.trim().toLowerCase();
  if (!text) return undefined;
  const year = byId("lookup-year").value.trim();
  const sport = selectedCatalogSport();
  const matches = catalogSets.filter((set) => (!sport || set.sport === sport) && (!year || String(set.release_year) === year) &&
    (set.name.toLowerCase().includes(text) || (set.release_year + " " + set.name).toLowerCase().includes(text)));
  return matches.length === 1 ? matches[0] : undefined;
}

let groupChoices = new Map();

function refreshSetSuggestions() {
  const sport = selectedCatalogSport();
  const year = byId("lookup-year").value.trim();
  byId("catalog-teams").replaceChildren(...catalogTeams.filter((team) => !sport || team.sport === sport).map((team) => new Option(team.name)));
  const sets = catalogSets.filter((set) => !sport || set.sport === sport);
  const years = [...new Set(sets.map((set) => set.release_year))].sort((a, b) => b - a);
  const matchingSets = sets.filter((set) => !year || String(set.release_year) === year);
  const latestSet = matchingSets[0];
  byId("catalog-years").replaceChildren(...years.map((year) => new Option(year)));
  byId("catalog-set-names").replaceChildren(...matchingSets
    .map((set) => new Option(set.release_year + " " + set.name)));
  byId("lookup-year").placeholder = "ex. " + (years[0] ?? new Date().getFullYear());
  byId("lookup-set").placeholder = latestSet
    ? "ex. " + latestSet.release_year + " " + latestSet.name
    : "ex. Topps Chrome";
}

function applyCatalogScope(params) {
  const sport = selectedCatalogSport();
  const year = byId("lookup-year").value.trim();
  const set = byId("lookup-set").value.trim();
  if (sport) params.set("sport", "eq." + sport);
  const team = byId("lookup-team").value.trim().toLowerCase();
  if (team) {
    const exactTeam = catalogTeams.find((entry) =>
      (!sport || entry.sport === sport) && (entry.slug === team || entry.name.toLowerCase() === team));
    params.set("select", params.get("select") +
      ",team_match:cards!inner(card_subjects!inner(teams!inner(name,slug)))");
    params.set("team_match.card_subjects.teams." + (exactTeam ? "slug" : "name"),
      exactTeam ? "eq." + exactTeam.slug : containsFilter(team));
  }
  if (/^[0-9]{4}$/.test(year)) params.set("card_sets.release_year", "eq." + year);
  const exact = matchingCatalogSet();
  if (exact) params.set("set_slug", "eq." + exact.slug);
  else if (set) params.set("card_sets.name", containsFilter(set));
}

function containsFilter(value) {
  return "ilike.*" + value.replace(/[\\%_*]/g, "\\$&") + "*";
}

let catalogSports = [];
let catalogTeams = [];
let metadataRequest;
let suggestionTimer;

function selectedCatalogSport() {
  const text = byId("lookup-sport").value.trim().toLowerCase();
  return catalogSports.find((sport) => sport.name.toLowerCase() === text || sport.slug === text)?.slug;
}

async function loadCatalogOptions() {
  metadataRequest?.abort();
  groupRequest?.abort();
  catalogSports = [];
  catalogSets = [];
  byId("catalog-sports").replaceChildren();
  refreshSetSuggestions();
  if (!settings) return;
  metadataRequest = new AbortController();
  const { signal } = metadataRequest;
  try {
    const [sports, teams, sets] = await Promise.all([
      request("sports?select=slug,name&order=name.asc", { signal }),
      request("teams?select=slug,name,sport&order=name.asc", { signal }),
      request("card_sets?select=slug,sport,name,release_year&order=release_year.desc,name.asc", { signal }),
    ]);
    if (signal.aborted) return;
    catalogSports = sports;
    catalogSets = sets;
    catalogTeams = teams;
    byId("catalog-sports").replaceChildren(...sports.map((sport) => new Option(sport.name)));
    refreshSetSuggestions();
    scheduleCatalogSuggestions();
  } catch {
    if (signal.aborted) return;
    const status = byId("lookup-group-status");
    status.textContent = "Catalog suggestions could not load.";
    status.hidden = false;
  }
}

function scheduleCatalogSuggestions() {
  clearTimeout(suggestionTimer);
  groupRequest?.abort();
  byId("catalog-group-names").replaceChildren();
  byId("catalog-numbers").replaceChildren();
  suggestionTimer = setTimeout(loadCatalogSuggestions, 180);
}

async function loadCatalogSuggestions() {
  if (!settings) return;
  groupRequest = new AbortController();
  const { signal } = groupRequest;
  const params = new URLSearchParams({
    select: "set_slug,card_number,checklist_group,card_sets!inner(name,release_year)",
    order: "set_slug.asc,card_number_prefix.asc,card_number_suffix.asc.nullslast,card_number.asc,id.asc", limit: "200",
  });
  applyCatalogScope(params);
  const groupText = byId("lookup-group").value.trim();
  const chosenGroup = groupChoices.get(groupText);
  const numbers = new Set();
  const groups = new Map();
  const status = byId("lookup-group-status");
  try {
    for (let offset = 0; ; offset += 200) {
      params.set("offset", String(offset));
      const rows = await request("checklist_entries?" + params, { signal });
      if (signal.aborted) return;
      for (const row of rows) {
        const set = row.card_sets;
        const label = row.checklist_group + " · " + set.release_year + " " + set.name;
        groups.set(label, row);
        if (!chosenGroup || (row.set_slug === chosenGroup.set_slug &&
            row.checklist_group === chosenGroup.checklist_group)) numbers.add(row.card_number);
      }
      if (rows.length < 200) break;
    }
    for (const [label, row] of groups) groupChoices.set(label, row);
    byId("catalog-group-names").replaceChildren(...[...groups.keys()].sort().map((label) => new Option(label)));
    byId("catalog-numbers").replaceChildren(...[...numbers].map((number) => new Option(number)));
    status.hidden = true;
  } catch {
    if (signal.aborted) return;
    status.textContent = "Checklist suggestions could not load. You can still type a search.";
    status.hidden = false;
  }
}

for (const id of ["lookup-sport", "lookup-team", "lookup-year", "lookup-set", "lookup-group"]) {
  byId(id).addEventListener("input", () => {
    refreshSetSuggestions();
    scheduleCatalogSuggestions();
  });
}
byId("settings").addEventListener("submit", loadCatalogOptions);
const initialCatalogOptions = loadCatalogOptions();

let catalogParams;
let catalogPage = 0;
const catalogPageSize = 50;

function fillSearchFilters(text) {
  const fields = parseCardSearch(text, { sets: catalogSets, sports: catalogSports, teams: catalogTeams });
  const values = {
    "lookup-set": fields.set,
    "lookup-sport": fields.sport?.name,
    "lookup-team": fields.team?.name,
    "lookup-year": fields.year,
    "lookup-number": fields.number,
    "lookup-group": fields.group,
  };
  if (!Object.values(values).some(Boolean)) return;
  byId("name").value = fields.name;
  for (const [id, value] of Object.entries(values)) {
    if (value) byId(id).value = value;
  }
  refreshSetSuggestions();
  scheduleCatalogSuggestions();
}

async function submitSearch(event, suggestionsOnly = false) {
  event?.preventDefault();
  if (settings && event?.currentTarget?.id === "search") {
    await initialCatalogOptions;
    fillSearchFilters(byId("name").value);
  }
  resetResults();
  if (!settings) {
    byId("connection").open = true;
    byId("url").focus();
    byId("status").textContent = "Enter your Supabase connection details first.";
    return;
  }
  const filters = readCatalogFilters();
  if (!filters) return;
  const query = byId("name").value.trim();
  if (suggestionsOnly && query.length < 2) return;
  if (!query && !filters.hasFilters) {
    byId("status").textContent = "Enter a player name or use a catalog filter.";
    return;
  }
  if (query) return searchPlayers(query, filters.sport, filters.hasFilters ? filters : null, suggestionsOnly);
  catalogParams = filters.scope;
  return showCatalogPage(0);
}

function readCatalogFilters() {
  const sport = selectedCatalogSport();
  const year = byId("lookup-year").value.trim();
  const set = byId("lookup-set").value.trim();
  if (byId("lookup-sport").value.trim() && !sport) {
    byId("status").textContent = "Choose a sport from the suggestions.";
    return;
  }
  if (year && !/^[0-9]{4}$/.test(year)) {
    byId("status").textContent = "Enter a four-digit year.";
    return;
  }
  const groupField = byId("lookup-group");
  const group = groupField.disabled ? "" : groupField.value.trim();
  const number = byId("lookup-number").value.trim().replace(/^#\s*/, "");
  const params = new URLSearchParams({
    select: "id,card_number,checklist_group,card_sets!inner(slug,name,release_year),cards(title,card_subjects(players(slug,name)))",
    order: "card_sets(release_year).desc,set_slug.desc,required_for_completion.desc,card_number_prefix.asc,card_number_suffix.asc.nullslast,card_number.asc,id.asc",
    limit: "51",
  });
  applyCatalogScope(params);
  const choice = groupChoices.get(group);
  if (choice) {
    params.set("and", "(set_slug.eq." + choice.set_slug + ")");
    params.set("checklist_group", "eq." + choice.checklist_group);
  } else if (/^(?:all )?autographs?$|^autographed(?: cards?)?$/i.test(group)) {
    params.set("select", params.get("select") + ",signed:card_variants!inner(id)");
    params.set("signed.is_autographed", "eq.true");
  } else if (group) {
    params.set("checklist_group", containsFilter(group));
  }
  if (number) params.set("card_number", "ilike." + number.replace(/[\\%_*]/g, "\\$&"));

  return {
    scope: params, sport, year, set, number,
    group: choice?.checklist_group ?? group,
    hasFilters: Boolean(sport || year || set || group || number || byId("lookup-team").value.trim()),
  };
}

const playerNameField = byId("name");
function queuePlayerSuggestions(event) {
  resetResults();
  if (!settings || event.isComposing || playerNameField.value.trim().length < 2) return;
  playerSuggestionTimer = setTimeout(() => submitSearch(null, true), 250);
}

playerNameField.addEventListener("input", queuePlayerSuggestions);
playerNameField.addEventListener("compositionend", queuePlayerSuggestions);
byId("search").addEventListener("submit", submitSearch);
byId("catalog-search").addEventListener("submit", submitSearch);

async function loadScopedPlayerCards(player, scope, signal) {
  const params = new URLSearchParams(scope);
  params.set("select", params.get("select").replace("cards(title,card_subjects(players(slug,name)))",
    "cards!inner(title,card_subjects!inner(player))"));
  params.set("cards.card_subjects.player", "eq." + player.player_slug);
  if (params.has("team_match.card_subjects.teams.slug") ||
      params.has("team_match.card_subjects.teams.name")) {
    params.set("team_match.card_subjects.player", "eq." + player.player_slug);
  }
  params.set("limit", "200");
  const cards = [];
  for (let offset = 0; !signal.aborted; offset += 200) {
    params.set("offset", String(offset));
    const rows = await request("checklist_entries?" + params, { signal });
    cards.push(...rows.map(catalogCard));
    if (rows.length < 200) break;
  }
  return cards;
}

function catalogCard(row) {
  return {
    checklist_entry_id: row.id,
    card_title: row.cards.title,
    subjects: (row.cards.card_subjects ?? []).map((subject) => subject.players).filter(Boolean),
    card_number: row.card_number,
    checklist_group: row.checklist_group,
    release_year: row.card_sets.release_year,
    set_slug: row.card_sets.slug,
    set_name: row.card_sets.name,
  };
}

function showCatalogPage(page) {
  resetResults();
  const params = new URLSearchParams(catalogParams);
  params.set("offset", String(page * catalogPageSize));
  return runQuery("Searching the catalog…",
    (signal) => request("checklist_entries?" + params, { signal, withCount: true }),
    ({ rows, total }) => {
      catalogPage = page;
      playerCards = rows.slice(0, catalogPageSize).map(catalogCard);
      for (const id of ["card-year", "card-set", "card-group", "card-number"]) byId(id).value = "";
      byId("card-filters").hidden = true;
      byId("results-title").textContent = "Catalog results";
      renderPlayerCards(playerCards, true);
      const first = page * catalogPageSize + 1;
      byId("card-count").textContent = rows.length
        ? "Showing cards " + first + "–" + (first + playerCards.length - 1) +
          (total === null ? "" : " of " + total.toLocaleString())
        : "No cards match this search.";
      const hasNext = rows.length > catalogPageSize;
      for (const nav of catalogNavigation) {
        nav.querySelector('[data-turn="-1"]').disabled = page === 0;
        nav.querySelector('[data-turn="1"]').disabled = !hasNext;
        nav.hidden = page === 0 && !hasNext;
      }
      byId("results").hidden = false;
      byId("status").textContent = "";
    });
}

for (const nav of catalogNavigation) {
  for (const button of nav.querySelectorAll("button[data-turn]")) {
    button.addEventListener("click", () => showCatalogPage(catalogPage + Number(button.dataset.turn)));
  }
}





const searchFields = ["name", "lookup-sport", "lookup-team", "lookup-year", "lookup-set", "lookup-group", "lookup-number"];
const searchStorageKey = "card-scout-last-search";
byId("reset-search-filters").addEventListener("click", () => {
  for (const id of searchFields.slice(1)) byId(id).value = "";
  groupChoices.clear();
  refreshSetSuggestions();
  scheduleCatalogSuggestions();
  try { sessionStorage.removeItem(searchStorageKey); } catch {}
  const url = new URL(location.href);
  url.searchParams.delete("card-search");
  window.history.replaceState({ ...window.history.state, cardScout: null }, "", url);
  if (byId("name").value.trim()) void submitSearch();
  else resetResults();
});
byId("reset-player-card-filters").addEventListener("click", () => {
  for (const name of playerFilterNames) byId("card-" + name).value = "";
  refreshPlayerFilters();
});

function rememberSearch() {
  if (!settings || (byId("results").hidden && !byId("players").children.length)) return;
  const selected = byId("players").querySelector(':scope > li > button[aria-pressed="true"]');
  const saved = {
    project: settings.url,
    fields: Object.fromEntries(searchFields.map((id) => [id, byId(id).value])),
    player: selected?.dataset.player,
    playerFilters: Object.fromEntries(playerFilterNames.map((name) => [name, byId("card-" + name).value])),
    page: catalogPage,
    groupChoice: groupChoices.get(byId("lookup-group").value.trim()),
    openSets: [...byId("cards").querySelectorAll(".player-set[open]")].map((section) => section.dataset.set),
  };
  try { sessionStorage.setItem(searchStorageKey, JSON.stringify(saved)); } catch {}
  try { window.history.replaceState({ ...window.history.state, cardScout: saved }, ""); } catch {}
}

window.addEventListener("pagehide", rememberSearch);
document.addEventListener("click", (event) => {
  if (event.target.closest("a[href]")) rememberSearch();
});

async function restorePreviousSearch() {
  const returning = new URLSearchParams(location.search).get("resume") === "1";
  const navigation = performance.getEntriesByType("navigation")[0]?.type;
  const reloading = navigation === "reload";
  const cardQuery = new URLSearchParams(location.search).get("card-search")?.trim().slice(0, 120);
  if (cardQuery && !window.history.state?.cardScout) {
    await initialCatalogOptions;
    byId("name").value = cardQuery;
    fillSearchFilters(cardQuery);
    void submitSearch();
    return;
  }
  if (!settings || (!returning && !reloading && navigation !== "back_forward")) return;
  let saved = window.history.state?.cardScout;
  if (!saved && (returning || reloading)) {
    try { saved = JSON.parse(sessionStorage.getItem(searchStorageKey)); } catch {}
  }
  if (!saved || (saved.project && saved.project !== settings.url)) return;
  for (const id of searchFields) byId(id).value = saved.fields[id] ?? "";
  if (saved.groupChoice) groupChoices.set(byId("lookup-group").value.trim(), saved.groupChoice);
  await initialCatalogOptions;
  refreshSetSuggestions();
  const filters = readCatalogFilters();
  if (!filters) return;
  if (byId("name").value.trim()) {
    await searchPlayers(byId("name").value.trim(), filters.sport, filters.hasFilters ? filters : null, true, saved);
  } else if (filters.hasFilters) {
    catalogParams = filters.scope;
    await showCatalogPage(saved.page ?? 0);
  }
}
void restorePreviousSearch();

