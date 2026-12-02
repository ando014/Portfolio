"use strict";

const historyCard = byId("history-card");
const historyOwnedOnly = byId("history-owned-only");
const historyVariant = byId("history-variant");
const historyGrade = byId("history-grade");
const historyStatus = byId("history-status");
const historyChart = byId("history-chart");
const historyMetrics = byId("history-metrics");
let historyRequest;
const playerAddCollection = byId("player-add-collection");
const playerAddFlyout = byId("player-add-flyout");
let collectionSelection = "";

function resetPriceHistory(keepCollection = false) {
  historyRequest?.abort();
  if (!keepCollection) {
    playerAddCollection.open = false;
    playerAddCollection.hidden = true;
    playerAddFlyout.replaceChildren();
    collectionSelection = "";
  }
  byId("player-collection").hidden = true;
  byId("history-heading").textContent = "Card price history";
  syncPriceCalculator(historyCard.value, historyVariant.value, historyGrade.value);
  historyChart.hidden = true;
  chartPoints = [];
  chartSeries = [];
  byId("history-series").hidden = true;
  chartTip.hidden = true;
  historyMetrics.hidden = true;
  byId("history-metrics-note").hidden = true;
  historyMetrics.replaceChildren();
  historyStatus.textContent = "";
}

let historyCards = [];
let marketPlayer;
const historyYear = byId("history-year");
const historySet = byId("history-set");
const historyGroup = byId("history-group");
const historyNumber = byId("history-number");

function setupPriceHistory(cards, selection) {
  marketPlayer = selection?.get("player");
  historyCards = cards;
  historyCard.replaceChildren();
  historyYear.replaceChildren(new Option("All years", ""), ...[...new Set(cards.map((card) => card.release_year))]
    .sort((a, b) => b - a).map((year) => new Option(year)));
  historySet.replaceChildren(new Option("All sets", ""), ...[...new Set(cards.map((card) => card.set_name))]
    .sort((a, b) => a.localeCompare(b, undefined, { numeric: true })).map((name) => new Option(name)));
  historyGroup.replaceChildren(new Option("All groups", ""), ...[...new Set(cards.map((card) => card.checklist_group))]
    .sort().map((group) => new Option(group)));
  historyNumber.value = "";
  const card = cards.find((entry) => String(entry.checklist_entry_id) === selection?.get("card"));
  if (card) {
    historyYear.value = String(card.release_year);
    historySet.value = card.set_name;
    historyGroup.value = card.checklist_group;
    historyNumber.value = card.card_number;
  }
  filterHistoryCards(!card);
  if (card) {
    historyCard.value = String(card.checklist_entry_id);
    void selectLinkedHistory(card, selection);
  }
}

async function selectLinkedHistory(card, selection, focus = false) {
  const id = String(card.checklist_entry_id);
  if (!await loadHistoryOptions() || historyCard.value !== id) return;
  const variant = selection.get("variant");
  if (Array.from(historyVariant.options).some((option) => option.value === variant)) historyVariant.value = variant;
  const condition = selection.get("condition");
  if (Array.from(historyGrade.options).some((option) => option.value === condition)) {
    historyGrade.value = condition;
  }
  if (focus) (byId("history-card-search") ?? historyCard).focus();
  if (selection.get("calculator") === "1") byId("price-calculator").open = true;
  void loadCardHistory();
}

function filterHistoryCards(loadOptions = true, syncSales = true) {
  const number = historyNumber.value.trim().replace(/^#\s*/, "").toLowerCase();
  const cards = historyCards.filter((card) =>
    (!historyYear.value || String(card.release_year) === historyYear.value) &&
    (!historySet.value || card.set_name === historySet.value) &&
    (!historyGroup.value || card.checklist_group === historyGroup.value) &&
    (!number || card.card_number.toLowerCase().includes(number)));
  const previous = historyCard.value;
  const ownedOnly = historyOwnedOnly.getAttribute("aria-pressed") === "true";
  const choices = ownedOnly ? cards.filter((card) => ownsChecklistEntry(card.checklist_entry_id)) : cards;
  historyCard.replaceChildren(new Option(ownedOnly && !choices.length ? "No owned cards match" : "Select a card", ""));
  for (const card of choices) {
    historyCard.add(new Option(
      card.release_year + " " + card.set_name + " · " + card.checklist_group + " #" + card.card_number + " · " + card.card_title,
      card.checklist_entry_id
    ));
  }
  if (choices.some((card) => String(card.checklist_entry_id) === previous)) historyCard.value = previous;
  historyOwnedOnly.hidden = Boolean(historyCard.value);
  if (loadOptions && !historyCard.value) void loadPlayerMarket(cards, syncSales);

}

async function loadHistoryOptions() {
  if (!historyCard.value) return filterHistoryCards();
  historyOwnedOnly.hidden = true;
  resetPriceHistory();
  historyVariant.replaceChildren();
  historyGrade.replaceChildren();
  historyRequest = new AbortController();
  const { signal } = historyRequest;
  historyStatus.textContent = "Loading variants and conditions…";
  try {
    const [variants] = await Promise.all([
      request("card_variants?" + new URLSearchParams({
        select: "id,name,print_run", checklist_entry_id: "eq." + historyCard.value,
        order: "is_base.desc,name.asc",
      }), { signal }),
      fillSaleGrades(historyGrade, signal),
    ]);
    if (signal.aborted) return;
    for (const variant of variants) {
      const option = new Option(variantFilterLabel(variant), variant.id);
      option.dataset.printRun = variant.print_run ?? "";
      historyVariant.add(option);
    }
    syncPriceCalculator(historyCard.value, historyVariant.value, historyGrade.value);
    historyStatus.textContent = variants.length ? "" : "No variants are cataloged for this card.";
    return variants.length > 0;
  } catch (error) {
    if (!signal.aborted) historyStatus.textContent = "Could not load options. " + error.message;
  }
}

const historyMoney = new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" });
const historyDate = new Intl.DateTimeFormat("en-US", { dateStyle: "medium", timeZone: "UTC" });

let chartPoints = [];
let chartSeries = [];
const seriesColors = {"Maximum":"#22503e","Average":"#224a76","Minimum":"#9a4216","Sales volume":"#224a76"};
const chartTip = byId("history-tooltip");

function drawPriceHistory(active = null) {
  const switches = byId("history-series");
  const visible = chartSeries.filter(({ name }) =>
    switches.hidden || switches.querySelector('input[value="' + name + '"]')?.checked);
  const rows = visible.flatMap(({ rows }) => rows);
  historyChart.hidden = true;
  chartPoints = [];
  if (!rows.length) return;
  const ctx = historyChart.getContext("2d");
  if (!ctx) return;
  const sales = [...rows].sort((a, b) => Date.parse(a.sold_at) - Date.parse(b.sold_at));
  const first = Date.parse(sales[0].sold_at);
  const last = Date.parse(sales.at(-1).sold_at);
  const maximum = Math.max(...sales.map((sale) => Number(sale.amount)));
  const roughStep = Math.max(1, maximum / 5);
  const scale = 10 ** Math.floor(Math.log10(roughStep));
  const step = [1, 2, 5, 10].map((n) => n * scale).find((n) => n >= roughStep);
  const ceiling = Math.max(step, Math.ceil(maximum / step) * step);
  const left = 92, right = 660, top = 20, bottom = 190;
  const axisMoney = new Intl.NumberFormat("en-US", {
    style: "currency", currency: "USD", maximumFractionDigits: 0,
  });
  const toPoint = (sale, name) => ({
    name,
    sale,
    x: first === last ? (left + right) / 2
      : left + 24 + (right - left - 48) * (Date.parse(sale.sold_at) - first) / (last - first),
    y: bottom - (bottom - top) * Number(sale.amount) / ceiling,
  });
  const lines = visible.map(({ name, rows }) => ({
    name, points: rows.map((sale) => toPoint(sale, name)),
  }));
  chartPoints = lines.flatMap(({ points }) => points);

  ctx.clearRect(0, 0, 680, 230);
  ctx.font = "13px system-ui";
  ctx.fillStyle = "#40566f";
  ctx.strokeStyle = "#d6dfea";
  ctx.textAlign = "right";
  for (let price = 0; price <= ceiling; price += step) {
    const y = bottom - (bottom - top) * price / ceiling;
    ctx.fillText(axisMoney.format(price), left - 8, y + 4);
    ctx.beginPath();
    ctx.moveTo(left, y);
    ctx.lineTo(right, y);
    ctx.stroke();
  }
  ctx.textAlign = "left";
  ctx.fillText(historyDate.format(first), left, 216);
  if (last !== first) {
    ctx.textAlign = "right";
    ctx.fillText(historyDate.format(last), right, 216);
  }
  function trace(points) {
    points.forEach(({ x, y }, i) => i ? ctx.lineTo(x, y) : ctx.moveTo(x, y));
  }
  for (const { name, points } of lines) {
    if (points.length < 2) continue;
    ctx.fillStyle = seriesColors[name] + "24";
    ctx.beginPath();
    trace(points);
    ctx.lineTo(points.at(-1).x, bottom);
    ctx.lineTo(points[0].x, bottom);
    ctx.closePath();
    ctx.fill();
  }
  for (const { name, points } of lines) {
    ctx.strokeStyle = seriesColors[name];
    ctx.lineWidth = 2;
    ctx.setLineDash(name === "Maximum" ? [8, 4] : name === "Minimum" ? [2, 4] : []);
    ctx.beginPath();
    trace(points);
    ctx.stroke();
    ctx.setLineDash([]);
    ctx.lineWidth = 1;
    ctx.fillStyle = seriesColors[name];
    for (const point of points) {
      ctx.beginPath();
      ctx.arc(point.x, point.y, point === chartPoints[active] ? 6 : 3, 0, 2 * Math.PI);
      ctx.fill();
    }
  }
  historyChart.hidden = false;
}

historyChart.addEventListener("pointermove", (event) => {
  if (!chartPoints.length) return;
  const bounds = historyChart.getBoundingClientRect();
  const x = (event.clientX - bounds.left) * 680 / bounds.width;
  const y = (event.clientY - bounds.top) * 230 / bounds.height;
  let closest = 0;
  const distance = (point) => Math.hypot(point.x - x, point.y - y);
  chartPoints.forEach((point, index) => {
    if (distance(point) < distance(chartPoints[closest])) closest = index;
  });
  drawPriceHistory(closest);
  const point = chartPoints[closest];
  chartTip.textContent = [historyDate.format(new Date(point.sale.sold_at)),
    ...chartPoints.filter((entry) => entry.sale.sold_at === point.sale.sold_at)
      .map((entry) => entry.name + " " + historyMoney.format(entry.sale.amount))].join("\n");
  chartTip.hidden = false;
  const pointX = point.x * bounds.width / 680;
  const pointY = point.y * bounds.height / 230;
  const gap = 10;
  const width = chartTip.offsetWidth;
  const height = chartTip.offsetHeight;
  const right = pointX + gap;
  const left = pointX - gap - width;
  const fitsBeside = right + width <= bounds.width || left >= 0;
  const tipX = right + width <= bounds.width ? right : left;
  const above = pointY - gap - height;
  const tipY = fitsBeside ? Math.max(0, Math.min(pointY - height / 2, bounds.height - height))
    : above >= 0 ? above : pointY + gap;
  chartTip.style.left = Math.max(0, Math.min(tipX, bounds.width - width)) + "px";
  chartTip.style.top = tipY + "px";
});
historyChart.addEventListener("pointerleave", () => {
  chartTip.hidden = true;
  drawPriceHistory();
});

const historyRange = byId("history-range");

function saleRangeStart() {
  const days = Number(historyRange.value);
  return days ? new Date(Date.now() - days * 86400000).toISOString() : null;
}

historyRange.addEventListener("change", () => {
  if (historyCard.value) void loadCardHistory();
  else filterHistoryCards();
});

historyYear.addEventListener("change", () => filterHistoryCards());
historyOwnedOnly.addEventListener("click", () => {
  const active = historyOwnedOnly.getAttribute("aria-pressed") === "true";
  historyOwnedOnly.setAttribute("aria-pressed", String(!active));
  filterHistoryCards(Boolean(historyCard.value), false);
});
historySet.addEventListener("change", () => filterHistoryCards());
historyGroup.addEventListener("change", () => filterHistoryCards());
let historyNumberTimer;
historyNumber.addEventListener("input", () => {
  clearTimeout(historyNumberTimer);
  historyNumberTimer = setTimeout(filterHistoryCards, 180);
});
historyCard.addEventListener("change", async () => {
  if (await loadHistoryOptions()) void loadCardHistory();
});
for (const select of [historyVariant, historyGrade]) {
  select.addEventListener("change", () => {
    void loadCardHistory();
  });
}

for (const flyout of [playerAddFlyout, byId("player-calculator-flyout")]) {
  const disclosure = flyout.parentElement;
  const position = () => positionCollectionEditor(flyout, disclosure);
  disclosure.addEventListener("toggle", position);
  window.addEventListener("resize", position);
  document.addEventListener("click", (event) => {
    if (disclosure.open && !event.composedPath().includes(disclosure)) disclosure.open = false;
  });
  disclosure.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && disclosure.open) {
      disclosure.open = false;
      disclosure.querySelector("summary").focus();
    }
  });
  new ResizeObserver(position).observe(flyout);
}
byId("reset-history-filters").addEventListener("click", () => {
  historyOwnedOnly.setAttribute("aria-pressed", "false");
  clearTimeout(historyNumberTimer);
  for (const control of [historyCard, historyRange, historyYear, historySet, historyGroup, historyNumber]) {
    control.value = "";
  }
  document.dispatchEvent(new Event("player-filter-sync"));
  filterHistoryCards(true, false);
});

function syncRecentSales(card) {
  document.dispatchEvent(new CustomEvent("chart-sale-filters", { detail: {
    year: card ? String(card.release_year) : historyYear.value,
    set: card?.set_name ?? historySet.value,
    number: card?.card_number ?? historyNumber.value,
    group: card?.checklist_group ?? historyGroup.value,
    variant: card ? historyVariant.selectedOptions[0]?.textContent ?? "" : "",
    grade: card ? historyGrade.selectedOptions[0]?.textContent ?? "" : "",
    since: saleRangeStart(),
  } }));
}

async function loadCardHistory() {
  document.dispatchEvent(new Event("player-filter-sync"));
  if (!historyVariant.value || !historyGrade.value) return;
  syncRecentSales(historyCards.find((card) => String(card.checklist_entry_id) === historyCard.value));
  resetPriceHistory(true);
  const key = historyVariant.value + ":" + historyGrade.value;
  if (key !== collectionSelection) {
    playerAddCollection.open = false;
    const variant = {
      id: historyVariant.value,
      print_run: Number(historyVariant.selectedOptions[0].dataset.printRun) || null,
    };
    playerAddFlyout.replaceChildren(collectionPanel(variant, selectedGrade(historyGrade.value), true));
    collectionSelection = key;
  }
  playerAddCollection.hidden = false;
  historyRequest = new AbortController();
  const { signal } = historyRequest;
  historyStatus.textContent = "Loading verified sales…";
  try {
    const rows = [];
    const since = saleRangeStart();
    for (let offset = 0; !signal.aborted; offset += 200) {
      const batch = await loadMatchingSales(historyVariant.value, selectedGrade(historyGrade.value),
        signal, since, { offset, limit: 200 });
      rows.push(...batch);
      if (batch.length < 200) break;
    }
    if (signal.aborted) return;
    historyStatus.textContent = rows.length === 0 ? "No verified sales for this variant and grade in the selected date range."
      : rows.length === 1 ? "1 verified sale available."
      : rows.length + " verified sales.";
    const card = historyCards.find((entry) => String(entry.checklist_entry_id) === historyCard.value);
    if (card) showProfileCollection([card], new Map(rows.length
      ? [[String(card.checklist_entry_id), {
        amount: rows.reduce((max, sale) => Math.max(max, Number(sale.amount)), 0),
        variantId: historyVariant.value, grade: historyGrade.value,
      }]]
      : []), historyVariant.selectedOptions[0].textContent);
    const daily = new Map();
    for (const sale of rows) {
      const day = new Date(sale.sold_at).toISOString().slice(0, 10);
      const bucket = daily.get(day) ?? { cents: 0, count: 0, min: Infinity, max: -Infinity };
      bucket.cents += Math.round(Number(sale.amount) * 100);
      bucket.count++;
      bucket.min = Math.min(bucket.min, Number(sale.amount));
      bucket.max = Math.max(bucket.max, Number(sale.amount));
      daily.set(day, bucket);
    }
    if (daily.size) {
      const days = [...daily].sort(([a], [b]) => a.localeCompare(b));
      chartSeries = ["Maximum", "Average", "Minimum"].map((name) => ({
        name, rows: days.map(([day, bucket]) => ({
          sold_at: day + "T00:00:00Z",
          amount: name === "Maximum" ? bucket.max : name === "Minimum" ? bucket.min
            : bucket.cents / 100 / bucket.count,
        })),
      }));
      byId("history-series").hidden = false;
      drawPriceHistory();
    }
    renderHistoryMetrics(rows.map((sale) => Number(sale.amount)),
      new Map([...daily].map(([day, bucket]) => [day, bucket.cents / 100 / bucket.count])), true);
  } catch (error) {
    if (!signal.aborted) historyStatus.textContent = "Could not load price history. " + error.message;
  }
}

async function openSaleHistory(sale) {
  const variant = sale.card_variants;
  const cardId = String(variant.checklist_entries.id);
  if (byId("profile-cards-section").hidden ||
      !historyCards.some((card) => String(card.checklist_entry_id) === cardId)) return;
  if (!Array.from(historyCard.options).some((option) => option.value === cardId)) {
    if (!ownsChecklistEntry(cardId)) historyOwnedOnly.setAttribute("aria-pressed", "false");
    historyYear.value = "";
    historySet.value = "";
    historyGroup.value = "";
    historyNumber.value = "";
    filterHistoryCards(false);
  }
  historyCard.value = cardId;
  const ready = await loadHistoryOptions();
  if (!ready || historyCard.value !== cardId) return;
  historyVariant.value = String(variant.id);
  historyGrade.value = sale.grade_id !== null ? "grade:" + sale.grade_id
    : "raw";
  (byId("history-card-search") ?? historyCard).focus();
  void loadCardHistory();
}



async function loadPlayerMarket(cards, syncSales = true) {
  if (syncSales) syncRecentSales();
  resetPriceHistory();
  historyVariant.replaceChildren();
  historyGrade.replaceChildren();
  if (!marketPlayer) return;
  byId("history-heading").textContent = (cards.length === historyCards.length ? "Total market" : "Filtered market") +
    " · daily verified USD sales";
  if (!cards.length) {
    historyStatus.textContent = "No cards match these filters.";
    return;
  }
  const entryIds = new Set(cards.map((card) => String(card.checklist_entry_id)));
  historyRequest = new AbortController();
  const { signal } = historyRequest;
  historyStatus.textContent = "Loading market sales…";
  const params = new URLSearchParams({
    select: "id,amount,observed_at,grade_id,variant_id,card_variants!inner(name,checklist_entries!inner(id,cards!inner(card_subjects!inner(player))))",
    "card_variants.checklist_entries.cards.card_subjects.player": "eq." + marketPlayer,
    currency: "eq.USD", verified_at: "not.is.null", order: "id.asc", limit: "200",
  });
  const since = saleRangeStart();
  if (since) params.set("observed_at", "gte." + since);
  const totals = new Map();
  const highest = new Map();
  const prices = [];
  try {
    for (let offset = 0; ; offset += 200) {
      params.set("offset", String(offset));
      const rows = await request("price_observations?" + params, { signal });
      if (signal.aborted) return;
      for (const sale of rows) {
        const entryId = String(sale.card_variants.checklist_entries.id);
        if (!entryIds.has(entryId)) continue;
        const amount = Number(sale.amount);
        if (!highest.has(entryId) || amount > highest.get(entryId).amount) {
          highest.set(entryId, {
            amount, variantId: sale.variant_id, variant: sale.card_variants.name,
            grade: sale.grade_id === null ? "raw" : "grade:" + sale.grade_id,
          });
        }
        const day = new Date(sale.observed_at).toISOString().slice(0, 10);
        totals.set(day, (totals.get(day) ?? 0) + Math.round(Number(sale.amount) * 100));
        prices.push(Number(sale.amount));
      }
      if (rows.length < 200) break;
    }
    const days = [...totals].sort(([a], [b]) => a.localeCompare(b));
    chartSeries = [{ name: "Sales volume", rows: days.map(([day, cents]) => ({
      sold_at: day + "T00:00:00Z", amount: cents / 100,
    })) }];
    drawPriceHistory();
    showProfileCollection(cards, highest);
    renderHistoryMetrics(prices, new Map(days.map(([day, cents]) => [day, cents / 100])), false);
    historyStatus.textContent = prices.length ? prices.length + " verified sales across " + totals.size +
      (totals.size === 1 ? " sale date." : " sale dates.") : "No verified USD sales for the selected cards and date range.";
  } catch (error) {
    if (!signal.aborted) historyStatus.textContent = "Could not load market sales. " + error.message;
  }
}

function renderHistoryMetrics(prices, daily, showPriceStats) {
  if (!prices.length) return;
  const sorted = [...prices].sort((a, b) => a - b);
  const total = prices.reduce((sum, price) => sum + Math.round(price * 100), 0) / 100;
  const median = (sorted[Math.floor((sorted.length - 1) / 2)] + sorted[Math.floor(sorted.length / 2)]) / 2;
  if (showPriceStats) setCalculatorMedian(median);
  const dates = [...daily.keys()].sort();
  const latest = dates.at(-1);
  const last = daily.get(latest);
  const formatter = new Intl.NumberFormat("en-US", {
    style: "percent", maximumFractionDigits: 1, signDisplay: "exceptZero",
  });
  const changeFrom = (day) => {
    const first = daily.get(day);
    return day !== latest && first > 0 ? formatter.format((last - first) / first) : "—";
  };
  const daysBefore = (days) => new Date(Date.parse(latest) - days * 86400000).toISOString().slice(0, 10);
  const rangeLabel = historyRange.selectedOptions[0].textContent;
  const rangeDays = Number(historyRange.value) || Infinity;
  const comparisonPeriods = [["Daily", 1], ["Weekly", 7]];
  if (rangeDays > 30) comparisonPeriods.push(["Monthly", 30]);
  if (rangeDays > 365) comparisonPeriods.push(["Yearly", 365]);
  byId("history-metrics-note").textContent = (showPriceStats
    ? "Changes use the average sale price on each comparison day."
    : "Changes use total sales volume on each comparison day.") +
    " Comparisons use the latest sale day and the day " +
    comparisonPeriods.map(([, days]) => days).join(", ") + " days earlier, respectively. " +
    "Range change compares the first and latest sale days in the selected range. " +
    "A dash indicates missing comparison data or a zero starting value.";
  byId("history-metrics-note").hidden = false;
  const metrics = [
    ["Sales volume", historyMoney.format(total)],
    ...(showPriceStats ? [
      ["Average sale", historyMoney.format(total / prices.length)],
      ["Median sale", historyMoney.format(median)],
    ] : []),
    ["Sale price range", historyMoney.format(sorted[0]) + "–" + historyMoney.format(sorted.at(-1))],
    ...comparisonPeriods.map(([label, days]) => [label + " change", changeFrom(daysBefore(days))]),
    [rangeLabel + " change", changeFrom(dates[0])],
  ];
  for (const [label, value] of metrics) {
    const cell = document.createElement("div");
    if (value.startsWith("+")) cell.classList.add("positive-change");
    if (value.startsWith("-")) cell.classList.add("negative-change");
    const term = document.createElement("dt");
    const description = document.createElement("dd");
    term.textContent = label;
    description.textContent = value;
    cell.append(term, description);
    historyMetrics.append(cell);
  }
  historyMetrics.hidden = false;
}


byId("history-series").addEventListener("change", (event) => {
  const switches = event.currentTarget;
  if (!switches.querySelector("input:checked")) {
    switches.querySelector('input[value="Average"]').checked = true;
  }
  chartTip.hidden = true;
  drawPriceHistory();
});




let profileCollection = [];
let ownedChecklistEntries = null;
const ownsChecklistEntry = (id) => ownedChecklistEntries?.has(String(id)) ?? false;

async function loadProfileCollectionOwnership() {
  const account = readAccount();
  ownedChecklistEntries = null;
  if (!account) return;
  const entries = new Set();
  const params = new URLSearchParams({
    select: "card_variants(checklist_entry_id)",
    order: "id.asc",
    limit: "200",
  });
  try {
    for (let offset = 0; ; offset += 200) {
      params.set("offset", String(offset));
      const rows = await request("collection_items?" + params, {
        headers: { Authorization: "Bearer " + account.token },
      });
      for (const row of rows) {
        if (row.card_variants) entries.add(String(row.card_variants.checklist_entry_id));
      }
      if (rows.length < 200) break;
    }
    if (readAccount()?.token !== account.token) return;
    ownedChecklistEntries = entries;
  } catch {
    // Leave ownership unknown if the collection could not be loaded.
  }
}

function showProfileCollection(cards, highest, variant = "") {
  profileCollection = cards.map((card) => {
    const sale = highest.get(String(card.checklist_entry_id));
    return { card, variant: variant || sale?.variant, price: sale?.amount,
      variantId: sale?.variantId ?? (variant ? historyVariant.value : ""),
      grade: sale?.grade ?? (variant ? historyGrade.value : "raw") };
  });
  byId("player-collection").hidden = false;
  renderProfileCollection();
}

function renderProfileCollection() {
  const sort = byId("player-collection-sort").value;
  const numberOrder = (a, b) => a.card.card_number.localeCompare(b.card.card_number, undefined, { numeric: true });
  const isOwned = (card) => ownsChecklistEntry(card.checklist_entry_id);
  const cards = [...profileCollection].sort((a, b) => {
    const ownershipOrder = Number(isOwned(b.card)) - Number(isOwned(a.card));
    if (ownershipOrder) return ownershipOrder;
    if (sort === "year") return b.card.release_year - a.card.release_year || numberOrder(a, b);
    if (sort === "number") return numberOrder(a, b);
    return (b.price ?? -1) - (a.price ?? -1) || numberOrder(a, b);
  });
  const list = byId("player-collection-cards");
  list.replaceChildren();
  for (const { card, variant, price, variantId, grade } of cards) {
    const item = document.createElement("li");
    const art = createCardArt(card.set_slug, card.card_number, card.card_title, variant);
    const name = document.createElement("strong");
    name.textContent = card.card_title + " #" + card.card_number;
    const description = document.createElement("small");
    description.textContent = [card.release_year + " " + card.set_name, card.checklist_group, variant]
      .filter(Boolean).join(" · ");
    const amount = document.createElement("small");
    amount.textContent = price === undefined ? "No verified sale" : historyMoney.format(price) + " highest sale";
    const button = document.createElement("button");
    button.type = "button";
    button.className = "collection-card";
    button.append(art, name, description, amount);
    if (ownedChecklistEntries) {
      const owned = isOwned(card);
      button.classList.toggle("collection-card-unowned", !owned);
      const ownership = document.createElement("small");
      ownership.textContent = owned ? "In your collection" : "Not in your collection";
      button.append(ownership);
    }
    button.addEventListener("click", () => {
      if (!isOwned(card)) historyOwnedOnly.setAttribute("aria-pressed", "false");
      historyYear.value = String(card.release_year);
      historySet.value = card.set_name;
      historyGroup.value = card.checklist_group;
      historyNumber.value = card.card_number;
      filterHistoryCards(false);
      historyCard.value = String(card.checklist_entry_id);
      void selectLinkedHistory(card, new URLSearchParams({ variant: variantId, condition: grade }), true);
    });
    item.append(button);
    list.append(item);
  }
  byId("player-collection-status").textContent = cards.length
    ? "" : "No cards match these filters.";
}

byId("player-collection-sort").addEventListener("change", renderProfileCollection);

async function refreshProfileCollectionOwnership() {
  await loadProfileCollectionOwnership();
  historyOwnedOnly.disabled = !ownedChecklistEntries;
  historyOwnedOnly.title = ownedChecklistEntries ? "" : "Sign in and load your collection to use this filter.";
  if (historyOwnedOnly.getAttribute("aria-pressed") === "true") {
    if (!ownedChecklistEntries) historyOwnedOnly.setAttribute("aria-pressed", "false");
    filterHistoryCards(Boolean(historyCard.value), false);
  }
  if (!byId("player-collection").hidden) renderProfileCollection();
}

document.addEventListener("DOMContentLoaded", refreshProfileCollectionOwnership);
document.addEventListener("collection-item-added", refreshProfileCollectionOwnership);
window.addEventListener("pageshow", (event) => {
  if (event.persisted) void refreshProfileCollectionOwnership();
});
