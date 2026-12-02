"use strict";

const collectionPage = Boolean(byId("owned-cards"));
const recentCollection = byId("recent-collection-cards");
const homeSetList = byId("home-set-list");
if (collectionPage) { settings = readSettings(); }
let account = readAccount();
let collectionRequest = null;
let homeSetsRequest = null;
let collectionError = "";
let ownedRows = [];

function clearCollectionSession(message = "") {
  account = null;
  saveAccount(null);
  collectionError = "";
  collectionRequest?.abort();
  homeSetsRequest?.abort();
  if (homeSetList) {
    homeSetList.replaceChildren();
    byId("home-sets-status").textContent = "Sign in to see your tracked sets.";
  }
  byId("header-sign-in").hidden = false;
  if (recentCollection) {
    recentCollection.replaceChildren();
    byId("recent-collection-status").textContent = "Sign in to see your recently added cards.";
  }
  if (!collectionPage) return;
  byId("sign-out").hidden = true;
  clearPortfolio();
  ownedRows = [];
  byId("collection-filters").reset();
  byId("collection-filters").hidden = true;
  byId("collection-count").textContent = "";
  byId("owned-cards").replaceChildren();
  byId("collection-status").textContent = message;
}

function requireAccount() {
  if (account && account.expiresAt > Date.now()) return account;
  clearCollectionSession("Sign in to access your collection.");
  throw new Error("Use Sign in at the top of the page, then try again.");
}

function privateRequest(path, options = {}) {
  const session = requireAccount();
  return request(path, {
    ...options,
    headers: { ...options.headers, Authorization: "Bearer " + session.token },
  });
}

async function loadHomeSets() {
  if (!homeSetList || !account) return;
  homeSetsRequest?.abort();
  homeSetsRequest = new AbortController();
  const { signal } = homeSetsRequest;
  const status = byId("home-sets-status");
  status.textContent = "Loading tracked sets…";
  try {
    const progress = [];
    const params = new URLSearchParams({
      select: "set_slug,full_owned,full_total,base_owned,base_total",
      order: "set_slug.asc", limit: "200",
    });
    for (let offset = 0; ; offset += 200) {
      params.set("offset", String(offset));
      const rows = await privateRequest("collection_set_progress?" + params, { signal });
      progress.push(...rows);
      if (rows.length < 200) break;
    }
    const fraction = (row) => row.full_owned / row.full_total;
    const top = progress.filter((row) => row.full_total > 0 && fraction(row) < 1)
      .sort((a, b) => fraction(b) - fraction(a) ||
      a.set_slug.localeCompare(b.set_slug)).slice(0, 5);
    const sets = await Promise.all(top.map(async (row) => {
      const [set] = await request("card_sets?" + new URLSearchParams({
        select: "name,release_year", slug: "eq." + row.set_slug,
      }), { signal });
      return { row, set };
    }));
    if (signal.aborted) return;
    homeSetList.replaceChildren(...sets.map(({ row, set }) => {
      const item = document.createElement("li");
      const link = document.createElement("a");
      link.href = "set.html?" + new URLSearchParams({ set: row.set_slug });
      const name = document.createElement("strong");
      name.textContent = set ? set.release_year + " " + set.name : row.set_slug;
      link.append(name);
      if (row.full_total > 0) {
        const meter = document.createElement("progress");
        meter.max = row.full_total;
        meter.value = row.full_owned;
        meter.setAttribute("aria-label", "Set completion");
        link.append(meter);
      }
      link.append("Full set " + setCompletionPercent(row.full_owned, row.full_total),
        " · Base only " + setCompletionPercent(row.base_owned, row.base_total));
      item.append(link);
      return item;
    }));
    status.textContent = top.length ? "" : "No incomplete tracked sets.";
  } catch {
    if (!signal.aborted) status.textContent = "Could not load tracked sets.";
  }
}

async function loadRecentCollection() {
  const status = byId("recent-collection-status");
  const session = account;
  if (!session) return;
  collectionRequest?.abort();
  const controller = new AbortController();
  collectionRequest = controller;
  status.textContent = "Loading recently added cards…";
  const params = new URLSearchParams({
    select: "quantity,variant_id,grade_id,serial_number,acquisition_amount_each,acquisition_currency,grades(grader,grade_label),raw_conditions(label),card_variants(name,print_run,checklist_entries(id,card_number,card_sets(slug,name,release_year),cards(title,card_subjects(players(slug,name)))))",
    order: "added_at.desc,id.desc",
    limit: "10",
  });
  try {
    const rows = await privateRequest("collection_items?" + params, { signal: controller.signal });
    if (controller.signal.aborted || account !== session) return;
    recentCollection.replaceChildren(...rows.map((row) => {
      const item = document.createElement("li");
      const variant = row.card_variants;
      const entry = variant.checklist_entries;
      const set = collectionSet(row);
      const name = document.createElement("strong");
      name.textContent = entry.cards.title + " #" + entry.card_number;
      const details = document.createElement("small");
      const condition = row.grades
        ? row.grades.grader + " " + row.grades.grade_label
        : row.raw_conditions?.label ?? "Raw";
      details.textContent = set.release_year + " " + set.name + " · " + variant.name + " · " + condition
        + (row.quantity > 1 ? " · ×" + row.quantity : "");
      const setName = document.createElement("small");
      const printNumber = row.serial_number
        ? row.serial_number + (variant.print_run ? "/" + variant.print_run : "")
        : variant.print_run ? "#/" + variant.print_run : "";
      setName.textContent = set.release_year + " " + set.name + (printNumber ? " · " + printNumber : "");
      const paid = document.createElement("small");
      paid.textContent = row.acquisition_amount_each == null ? "Purchase price —"
        : "Paid " + row.acquisition_currency + " " + Number(row.acquisition_amount_each).toFixed(2) + " each";
      const serial = document.createElement("small");
      serial.textContent = printNumber;
      const art = createCardArt(set.slug, entry.card_number, entry.cards.title,
        variant.name === "Base" ? "" : variant.name);
      const player = collectionSubjects(row).map((subject) => subject.players).filter(Boolean)
        .sort((a, b) => a.name.localeCompare(b.name) || a.slug.localeCompare(b.slug))[0];
      const playerLink = player ? document.createElement("a") : null;
      if (playerLink) {
        playerLink.className = "player-page-action card-back-player-link";
        playerLink.textContent = "View player page";
        playerLink.href = "player.html?" + new URLSearchParams({
          player: player.slug,
          card: entry.id,
          variant: row.variant_id,
          condition: row.grade_id == null ? "raw" : "grade:" + row.grade_id,
        });
        playerLink.hidden = true;
      }
      item.append(createSearchFlipCard([art, name, setName],
        [name.cloneNode(true), details, ...(serial.textContent ? [serial] : []), paid],
        () => latestCardSale(row.variant_id, row.grade_id), playerLink));
      return item;
    }));
    status.textContent = rows.length ? "" : "Your collection is empty. Add a card from search results.";
  } catch {
    if (!controller.signal.aborted && account === session) {
      status.textContent = "Could not load recently added cards.";
    }
  }
}

async function loadCollection() {
  collectionRequest?.abort();
  const controller = new AbortController();
  collectionRequest = controller;
  byId("collection-status").textContent = "Loading your collection…";
  try {
    const select = "id,variant_id,quantity,serial_number,grade_id,raw_condition,acquisition_amount_each,acquisition_currency,grades(grader,grade_label),raw_conditions(label)," +
      "card_variants(name,print_run,checklist_entries(id,card_number,card_sets(slug,name,release_year,sports(slug,name)),cards(title,card_subjects(players(slug,name),teams(slug,name)))))";
    const params = new URLSearchParams({ select, order: "added_at.desc,id.desc" });
    const rows = [];
    for (let offset = 0; ; offset += 200) {
      params.set("limit", "200");
      params.set("offset", String(offset));
      const batch = await privateRequest("collection_items?" + params, { signal: controller.signal });
      rows.push(...batch);
      if (batch.length < 200) break;
    }
    if (controller.signal.aborted) return;
    ownedRows = rows;
    syncCollectionFilters();
    renderCollection();
    void loadPortfolio(rows, controller.signal);
    byId("collection-status").textContent = rows.length
      ? "" : "Your collection is empty. Add a card from search results.";
    collectionError = "";
  } catch (error) {
    if (!controller.signal.aborted) {
      collectionError = error.message;
      byId("collection-status").textContent = "Could not load collection. " + error.message;
    }
  }
}

function collectionSet(row) {
  return row.card_variants.checklist_entries.card_sets;
}

function setFilterOptions(id, choices, allLabel) {
  const select = byId(id);
  const previous = select.value;
  select.replaceChildren();
  if (allLabel) select.add(new Option(allLabel, ""));
  for (const [value, label] of choices) select.add(new Option(label, value));
  if (Array.from(select.options).some((option) => option.value === previous)) {
    select.value = previous;
  }
}

function syncCollectionFilters() {
  const sports = new Map();
  const years = new Set();
  const players = new Map();
  const teams = new Map();
  for (const row of ownedRows) {
    const set = collectionSet(row);
    sports.set(set.sports.slug, set.sports.name);
    years.add(set.release_year);
    for (const subject of collectionSubjects(row)) {
      if (subject.players) players.set(subject.players.slug, subject.players.name);
      if (subject.teams) teams.set(subject.teams.slug, subject.teams.name);
    }
  }
  setFilterOptions("collection-sport", Array.from(sports).sort(), "All sports");
  setFilterOptions("collection-year", Array.from(years).sort((a, b) => b - a)
    .map((year) => [year, year]), "All years");
  setFilterOptions("collection-player", [...players].sort(), "All players");
  setFilterOptions("collection-team", [...teams].sort(), "All teams");
  byId("collection-filters").hidden = !ownedRows.length;
}

let ownedPage = 0;
const ownedPageSize = 50;
function collectionSubjects(row) {
  return row.card_variants.checklist_entries.cards.card_subjects;
}

function filteredOwnedRows() {
  const sport = byId("collection-sport").value;
  const year = byId("collection-year").value;
  const player = byId("collection-player").value;
  const team = byId("collection-team").value;
  return ownedRows.filter((row) => {
    const set = collectionSet(row);
    return (!sport || set.sports.slug === sport) && (!year || set.release_year === Number(year)) &&
      ((!player && !team) || collectionSubjects(row).some((subject) =>
        (!player || subject.players?.slug === player) && (!team || subject.teams?.slug === team)));
  });
}

function renderCollection() {
  const rows = filteredOwnedRows();
  const sort = byId("collection-sort").value;
  if (sort === "oldest") rows.reverse();
  if (sort.startsWith("price-")) {
    rows.sort((a,b) => {
      const first = portfolioPrice(a), second = portfolioPrice(b);
      if (first == null || second == null) return Number(first == null) - Number(second == null);
      return sort === "price-asc" ? first - second : second - first;
    });
  }
  ownedPage = Math.min(ownedPage, Math.max(0, Math.ceil(rows.length / ownedPageSize) - 1));
  const start = ownedPage * ownedPageSize;
  for (const nav of document.querySelectorAll(".owned-pages")) {
    nav.hidden = rows.length <= ownedPageSize;
    nav.querySelector('[data-turn="-1"]').disabled = ownedPage === 0;
    nav.querySelector('[data-turn="1"]').disabled = start + ownedPageSize >= rows.length;
  }
  byId("collection-count").textContent = rows.length ? "Showing " + (start + 1) + "–" +
    Math.min(start + ownedPageSize, rows.length) + " of " + rows.length + " entries"
    : ownedRows.length ? "No cards match these filters." : "";
  const list = byId("owned-cards");
  list.replaceChildren();
  for (const row of rows.slice(start, start + ownedPageSize)) {
    const item = document.createElement("li");
    const variant = row.card_variants;
    const entry = variant.checklist_entries;
    const condition = row.grades
      ? row.grades.grader + " " + row.grades.grade_label
      : row.raw_conditions?.label ?? "Raw";
    const set = collectionSet(row);
    const art = createCardArt(set.slug, entry.card_number, entry.cards.title,
      variant.name === "Base" ? "" : variant.name);
    const name = document.createElement("strong");
    const serial = row.serial_number
      ? row.serial_number + (variant.print_run ? "/" + variant.print_run : "")
      : variant.print_run ? "#/" + variant.print_run : "";
    name.textContent = entry.cards.title + (serial ? " · " + serial : "");
    const subjects = collectionSubjects(row);
    const player = subjects.find((subject) => subject.players?.slug === byId("collection-player").value)?.players
      ?? subjects.map((subject) => subject.players).filter(Boolean)
        .sort((a, b) => a.name.localeCompare(b.name) || a.slug.localeCompare(b.slug))[0];
    const tile = document.createElement("div");
    tile.className = "owned-card-tile";
    const faces = document.createElement("div");
    faces.className = "owned-card-faces";
    const front = document.createElement("button");
    front.type = "button";
    front.className = "owned-card-front";
    front.setAttribute("aria-label", "Show details for " + entry.cards.title + " #" + entry.card_number);
    const frontName = document.createElement("strong");
    frontName.textContent = entry.cards.title;
    const frontSet = document.createElement("small");
    frontSet.textContent = set.release_year + " " + set.name + (serial ? " · " + serial : "");
    front.append(art, frontName, frontSet);
    const back = document.createElement("div");
    back.className = "owned-card-back";
    back.inert = true;
    back.append(name);
    const flipBack = document.createElement("button");
    flipBack.type = "button";
    flipBack.className = "owned-card-flip-trigger";
    flipBack.setAttribute("aria-label", "Flip card to front");
    const flip = (showDetails) => {
      faces.classList.toggle("flipped", showDetails);
      front.inert = showDetails;
      back.inert = !showDetails;
      (showDetails ? flipBack : front).focus({ preventScroll: true });
    };
    front.addEventListener("click", () => flip(true));
    flipBack.addEventListener("click", () => flip(false));
    faces.append(front, back);
    tile.append(faces);
    const detail = (text) => {
      const line = document.createElement("small");
      line.textContent = text;
      back.append(line);
    };
    detail(set.release_year + " " + set.name + " #" + entry.card_number);
    detail(variant.name + " · " + condition + " · Qty " + row.quantity);
    detail(row.acquisition_amount_each == null ? "Paid —"
      : "Paid " + row.acquisition_currency + " " + Number(row.acquisition_amount_each).toFixed(2) + " each");
    const price = portfolioPrice(row);
    detail(price == null ? "Median —" : "Median " + portfolioMoney.format(price) + " each");
    if (player) {
      const link = document.createElement("a");
      link.className = "owned-card-profile";
      link.textContent = "View player page";
      link.href = "player.html?" + new URLSearchParams({
        player: player.slug,
        card: entry.id,
        variant: row.variant_id,
        condition: row.grade_id == null ? "raw" : "grade:" + row.grade_id,
      });
      back.append(link);
    }
    back.append(flipBack);
    item.append(tile, collectionEditor(row));
    list.append(item);
  }
}

if (collectionPage) {
  byId("reset-collection-filters").addEventListener("click", () => {
    byId("collection-filters").reset();
    ownedPage = 0;
    syncPortfolioCards();
    document.dispatchEvent(new Event("player-filter-sync"));
    renderCollection();
    renderPortfolio();
  });
  byId("collection-filters").addEventListener("change", (event) => {
    ownedPage = 0;
    renderCollection();
    if (event.target.id !== "collection-sort") { syncPortfolioCards(); renderPortfolio(); }
  });
  for (const button of document.querySelectorAll(".owned-pages button")) {
    button.addEventListener("click", () => { ownedPage += Number(button.dataset.turn); renderCollection(); });
  }
}

function collectionSerialField(quantity, printRun, value = "") {
  const label = document.createElement("label");
  const input = document.createElement("input");
  input.inputMode = "numeric";
  input.pattern = "[0-9]{1,10}";
  input.maxLength = 10;
  input.value = value;
  label.append("Serial number (optional, before the slash)", input);
  function validate() {
    const number = Number(input.value);
    input.setCustomValidity(!input.value ? "" : quantity.valueAsNumber !== 1
      ? "Use quantity 1 when recording a serial number."
      : number < 1 || (printRun && number > printRun)
        ? "Enter a positive serial number within the print run."
        : "");
  }
  input.addEventListener("input", validate);
  quantity.addEventListener("input", validate);
  validate();
  return { label, input };
}

function collectionEditor(row) {
  const panel = document.createElement("details");
  const summary = document.createElement("summary");
  const form = document.createElement("form");
  const condition = document.createElement("select");
  const quantity = document.createElement("input");
  const price = document.createElement("input");
  const currency = document.createElement("input");
  const save = document.createElement("button");
  const remove = document.createElement("button");
  const status = document.createElement("p");
  const endpoint = "collection_items?" + new URLSearchParams({ id: "eq." + row.id });
  let loading = false;
  let ready = false;

  summary.textContent = "Edit / Remove";
  quantity.type = "number";
  quantity.min = "1";
  quantity.max = "2147483647";
  quantity.required = true;
  quantity.value = row.quantity;
  price.type = "number";
  price.min = "0";
  price.max = "999999999999.99";
  price.step = "0.01";
  price.value = row.acquisition_amount_each ?? "";
  currency.maxLength = 3;
  currency.placeholder = "USD";
  currency.value = row.acquisition_currency ?? "";
  save.textContent = "Save changes";
  save.disabled = true;
  remove.type = "button";
  remove.textContent = "Remove card";
  status.setAttribute("role", "status");

  for (const [name, field] of [
    ["Grade", condition], ["Quantity", quantity],
    ["Purchase price per card (optional)", price], ["Currency code", currency],
  ]) {
    const label = document.createElement("label");
    label.append(name, field);
    form.append(label);
  }
  const serial = collectionSerialField(quantity, row.card_variants.print_run, row.serial_number ?? "");
  if (row.card_variants.print_run || row.serial_number) form.append(serial.label);
  form.append(save, remove);
  const flyout = document.createElement("div");
  flyout.className = "collection-edit-flyout";
  const cancel = document.createElement("button");
  cancel.type = "button";
  cancel.textContent = "Cancel";
  cancel.addEventListener("click", () => {
    panel.open = false;
    summary.focus();
  });
  flyout.append(cancel, form, status);
  panel.append(summary, flyout);
  const resizeEditor = new ResizeObserver(() => positionCollectionEditor(flyout));
  panel.addEventListener("toggle", () => {
    if (!panel.open) {
      resizeEditor.disconnect();
      return;
    }
    const grid = byId("owned-cards");
    for (const other of grid.querySelectorAll("details[open]")) {
      if (other !== panel) other.open = false;
    }
    positionCollectionEditor(flyout);
    resizeEditor.observe(flyout);
  });
  panel.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && panel.open) {
      panel.open = false;
      summary.focus();
    }
  });

  panel.addEventListener("toggle", async () => {
    if (!panel.open || loading || ready) return;
    loading = true;
    status.textContent = "Loading grades and conditions…";
    try {
      await fillSaleGrades(condition);
      condition.value = row.grade_id !== null ? "grade:" + row.grade_id
        : "raw";
      ready = true;
      save.disabled = false;
      status.textContent = "";
    } catch {
      status.textContent = "Could not load conditions. Close and reopen to retry.";
    } finally {
      loading = false;
    }
  });

  async function update(method, changes) {
    save.disabled = true;
    remove.disabled = true;
    status.textContent = method === "DELETE" ? "Removing…" : "Saving…";
    try {
      const session = requireAccount();
      const rows = await privateRequest(endpoint, {
        method,
        headers: { Prefer: "return=representation" },
        body: changes && JSON.stringify(changes),
      });
      if (account !== session) return;
      if (rows.length !== 1) throw new Error("This collection entry is no longer available.");
      status.textContent = method === "DELETE" ? "Removed." : "Changes saved.";
      await loadCollection();
    } catch (error) {
      status.textContent = error.message;
    } finally {
      save.disabled = !ready;
      remove.disabled = false;
    }
  }

  form.addEventListener("submit", (event) => {
    event.preventDefault();
    if (!ready || save.disabled) return;
    const code = currency.value.trim().toUpperCase();
    if (price.value && !/^[A-Z]{3}$/.test(code)) {
      status.textContent = "Enter a three-letter currency code, such as USD.";
      currency.focus();
      return;
    }
    const grade = selectedGrade(condition.value);
    return update("PATCH", {
      quantity: quantity.valueAsNumber,
      serial_number: serial.input.value || null,
      grade_id: grade,
      raw_condition: grade ? null : row.raw_condition,
      acquisition_amount_each: price.value ? price.value : null,
      acquisition_currency: price.value ? code : null,
    });
  });

  remove.addEventListener("click", () => {
    if (window.confirm("Remove this entry and all its copies from My Collection?")) {
      return update("DELETE");
    }
  });
  return panel;
}

function positionCollectionEditor(flyout, reference = flyout.closest("li")) {
  if (!flyout.isConnected || !flyout.parentElement.open) return;
  const anchor = flyout.offsetParent;
  if (!anchor || !reference) return;
  const card = reference.getBoundingClientRect();
  const viewport = document.documentElement;
  const margin = 8;
  const right = card.right + 6;
  const left = right + flyout.offsetWidth <= viewport.clientWidth - margin
    ? right : card.left - flyout.offsetWidth - 6;
  const x = Math.max(margin, Math.min(left, viewport.clientWidth - flyout.offsetWidth - margin));
  const y = Math.max(margin, Math.min(card.top, viewport.clientHeight - flyout.offsetHeight - margin));
  const bounds = anchor.getBoundingClientRect();
  flyout.style.left = x - bounds.left - anchor.clientLeft + "px";
  flyout.style.top = y - bounds.top - anchor.clientTop + "px";
}

if (collectionPage) {
  const repositionEditor = () => {
    const open = byId("owned-cards").querySelector("details[open] > .collection-edit-flyout");
    if (open) positionCollectionEditor(open);
  };
  window.addEventListener("resize", repositionEditor);
  document.addEventListener("click", (event) => {
    for (const flyout of byId("owned-cards").querySelectorAll("details[open] > .collection-edit-flyout")) {
      if (!flyout.parentElement.contains(event.target)) flyout.parentElement.open = false;
    }
  });
}

function collectionPanel(variant, grade, expanded = false) {
  const panel = document.createElement(expanded ? "div" : "details");
  const summary = document.createElement("summary");
  const form = document.createElement("form");
  const quantityLabel = document.createElement("label");
  const quantity = document.createElement("input");
  const button = document.createElement("button");
  const status = document.createElement("p");

  summary.textContent = "Add to collection";
  quantity.type = "number";
  quantity.min = "1";
  quantity.max = "2147483647";
  quantity.value = "1";
  quantity.required = true;
  quantityLabel.append("Quantity", quantity);
  button.textContent = "Save to collection";
  status.setAttribute("role", "status");
  const serial = collectionSerialField(quantity, variant.print_run);
  const price = document.createElement("input");
  price.type = "number";
  price.min = "0";
  price.max = "999999999999.99";
  price.step = "0.01";
  const priceLabel = document.createElement("label");
  priceLabel.append("Purchase price per card (USD, optional)", price);
  const splitLabel = document.createElement("label");
  splitLabel.className = "collection-split-price-toggle";
  const split = document.createElement("input");
  split.type = "checkbox";
  splitLabel.append(split, "Bought at different prices");
  const priceGroups = document.createElement("fieldset");
  priceGroups.className = "collection-price-groups";
  const legend = document.createElement("legend");
  legend.textContent = "Purchase prices (USD per card)";
  const addGroup = document.createElement("button");
  addGroup.type = "button";
  addGroup.textContent = "Add another price";
  const groups = [];
  priceGroups.append(legend, addGroup);

  function addPriceGroup(count = 1, amount = "") {
    const group = document.createElement("div");
    group.className = "collection-price-group";
    const countInput = quantity.cloneNode();
    countInput.value = String(count);
    const amountInput = price.cloneNode();
    amountInput.value = amount;
    amountInput.required = true;
    const countLabel = document.createElement("label");
    countLabel.append("Copies", countInput);
    const amountLabel = document.createElement("label");
    amountLabel.append("Price each", amountInput);
    group.append(countLabel, amountLabel);
    const remove = document.createElement("button");
    remove.type = "button";
    remove.textContent = "Remove price";
    const entry = { countInput, amountInput, remove };
    remove.addEventListener("click", () => {
      groups.splice(groups.indexOf(entry), 1);
      group.remove();
      syncPriceGroups();
      addGroup.focus();
    });
    group.append(remove);
    groups.push(entry);
    addGroup.before(group);
    return countInput;
  }

  function syncPriceGroups() {
    const total = quantity.valueAsNumber;
    const canSplit = Number.isInteger(total) && total > 1;
    splitLabel.hidden = !canSplit;
    if (!canSplit) split.checked = false;
    priceGroups.hidden = priceGroups.disabled = !split.checked;
    priceLabel.hidden = price.disabled = split.checked;
    serial.label.hidden = serial.input.disabled = split.checked;
    if (split.checked && !groups.length) {
      addPriceGroup(total - 1, price.value);
      addPriceGroup();
    }
    addGroup.disabled = groups.length >= total;
    for (const { remove } of groups) remove.hidden = groups.length <= 2;
  }

  quantity.addEventListener("input", syncPriceGroups);
  split.addEventListener("change", syncPriceGroups);
  addGroup.addEventListener("click", () => {
    const input = addPriceGroup();
    syncPriceGroups();
    input.focus();
  });
  syncPriceGroups();
  form.append(quantityLabel, splitLabel, priceLabel, priceGroups);
  if (variant.print_run) form.append(serial.label);
  form.append(button);
  if (!expanded) panel.append(summary);
  panel.append(form, status);

  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    if (button.disabled) return;
    const purchases = split.checked ? groups.map(({ countInput, amountInput }) => ({
      quantity: countInput.valueAsNumber, price: amountInput.value, serial: null,
    })) : [{ quantity: quantity.valueAsNumber, price: price.value, serial: serial.input.value || null }];
    if (purchases.reduce((total, purchase) => total + purchase.quantity, 0) !== quantity.valueAsNumber) {
      status.textContent = "The copies across all prices must add up to " + quantity.value + ".";
      return;
    }
    button.disabled = true;
    status.textContent = "Saving…";
    try {
      const session = requireAccount();
      await privateRequest("collection_items", {
        method: "POST",
        headers: { Prefer: "return=representation,missing=default" },
        body: JSON.stringify(purchases.map((purchase) => ({
          variant_id: variant.id,
          grade_id: grade,
          raw_condition: null,
          quantity: purchase.quantity,
          serial_number: purchase.serial,
          acquisition_amount_each: purchase.price || null,
          acquisition_currency: purchase.price ? "USD" : null,
        }))),
      });
      if (account !== session) return;
      status.textContent = "Saved to My Collection.";
      document.dispatchEvent(new Event("collection-item-added"));
      if (collectionPage) await loadCollection();
      if (recentCollection) {
        void loadRecentCollection();
        void loadHomeSets();
      }
      if (collectionError) status.textContent = "Saved. My Collection could not refresh.";
    } catch (error) {
      status.textContent = error.message;
    } finally {
      button.disabled = false;
    }
  });
  return panel;
}










document.addEventListener("DOMContentLoaded", () => {
  byId("header-sign-in").hidden = Boolean(account);
  if (recentCollection && account) void loadRecentCollection();
  void loadHomeSets();
  if (!collectionPage) return;
  byId("sign-out").hidden = !account;
  if (account) void loadCollection();
  else byId("collection-status").textContent = "Sign in to view your collection.";
});

window.addEventListener("pageshow", (event) => {
  if (event.persisted && recentCollection && account) void loadRecentCollection();
  if (event.persisted) void loadHomeSets();
});
