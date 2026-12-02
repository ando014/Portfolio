"use strict";

const portfolioMoney = new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" });
const portfolioDate = new Intl.DateTimeFormat("en-US", { dateStyle: "medium", timeZone: "UTC" });
const portfolioCard = byId("collection-card");
const portfolioRange = byId("collection-range");
const portfolioChart = byId("collection-chart");
const portfolioStatus = byId("collection-market-status");
let portfolioSales = new Map();
let portfolioLoading = false;
let portfolioHistory = new Map();

function portfolioKey(row) {
  return row.variant_id + ":" + (row.grade_id ?? "raw");
}

function portfolioPrice(row) {
  return portfolioHistory.get(portfolioKey(row))?.at(-1)?.amount;
}

function dailyMedians(sales) {
  const days = new Map();
  for (const sale of sales) {
    const day = new Date(sale.sold_at).toISOString().slice(0, 10);
    if (!days.has(day)) days.set(day, []);
    days.get(day).push(Number(sale.amount));
  }
  return [...days].sort(([a], [b]) => a.localeCompare(b)).map(([date, prices]) => {
    prices.sort((a, b) => a - b);
    const middle = Math.floor(prices.length / 2);
    return { date, amount: (prices[middle] + prices[Math.floor((prices.length - 1) / 2)]) / 2 };
  });
}

function clearPortfolio() {
  portfolioSales = new Map();
  portfolioLoading = false;
  portfolioHistory = new Map();
  portfolioCard.replaceChildren();
  portfolioChart.hidden = true;
  byId("collection-market").hidden = true;
}

function syncPortfolioCards() {
  const unique = new Map(filteredOwnedRows().map((row) => [portfolioKey(row), row]));
  setFilterOptions("collection-card", [...unique].map(([key, row]) => {
    const variant = row.card_variants;
    const entry = variant.checklist_entries;
    const grade = row.grades ? row.grades.grader + " " + row.grades.grade_label : "Raw";
    return [key, entry.cards.title + " · " + collectionSet(row).release_year + " " +
      collectionSet(row).name + " #" + entry.card_number + " · " + variantFilterLabel(variant) + " · " + grade];
  }), "Entire collection");
}

async function loadPortfolio(rows, signal) {
  if (!rows.length) { clearPortfolio(); return; }
  portfolioSales = new Map();
  portfolioLoading = true;
  portfolioHistory = new Map();
  byId("collection-market").hidden = false;
  byId("collection-metrics").replaceChildren();
  byId("collection-purchases").textContent = "";
  portfolioChart.hidden = true;
  portfolioStatus.textContent = "Loading verified sales…";
  const unique = new Map(rows.map((row) => [portfolioKey(row), row]));
  syncPortfolioCards();
  const histories = new Map();
  const observed = new Map();
  try {
    const entries = [...unique];
    for (let i = 0; i < entries.length; i += 6) {
      await Promise.all(entries.slice(i, i + 6).map(async ([key, row]) => {
        const sales = [];
        for (let offset = 0; !signal.aborted; offset += 200) {
          const batch = await loadMatchingSales(row.variant_id, row.grade_id, signal, null, { offset, limit: 200 });
          sales.push(...batch);
          if (batch.length < 200) break;
        }
        histories.set(key, dailyMedians(sales));
        observed.set(key, sales);
      }));
      if (signal.aborted) return;
    }
    portfolioHistory = histories;
    portfolioSales = observed;
    portfolioLoading = false;
    renderPortfolio();
    renderCollection();
  } catch (error) {
    if (!signal.aborted) {
      portfolioLoading = false;
      portfolioStatus.textContent = "Could not load collection prices. " + error.message;
    }
  }
}

function portfolioSeries(rows) {
  const events = new Map();
  const quantities = new Map();
  for (const row of rows) {
    const key = portfolioKey(row);
    quantities.set(key, (quantities.get(key) ?? 0) + row.quantity);
  }
  for (const key of quantities.keys()) {
    for (const point of portfolioHistory.get(key) ?? []) {
      if (!events.has(point.date)) events.set(point.date, []);
      events.get(point.date).push([key, point.amount]);
    }
  }
  const latest = new Map();
  let total = 0;
  let copies = 0;
  return [...events].sort(([a], [b]) => a.localeCompare(b)).map(([date, changes]) => {
    for (const [key, amount] of changes) {
      if (!latest.has(key)) copies += quantities.get(key);
      total += (amount - (latest.get(key) ?? 0)) * quantities.get(key);
      latest.set(key, amount);
    }
    return { time: Date.parse(date), total, copies };
  });
}

function renderPortfolio() {
  if (portfolioLoading || byId("collection-market").hidden) return;
  const pick = portfolioCard.value;
  const rows = filteredOwnedRows().filter((row) => !pick || portfolioKey(row) === pick);
  const points = portfolioSeries(rows);
  const latest = points.at(-1);
  const quantity = rows.reduce((sum, row) => sum + row.quantity, 0);
  const spend = new Map();
  const purchases = new Map();
  let usdCovered = 0;
  for (const row of rows) {
    if (row.acquisition_amount_each == null) continue;
    const amount = Number(row.acquisition_amount_each);
    const currency = row.acquisition_currency;
    spend.set(currency, (spend.get(currency) ?? 0) + amount * row.quantity);
    const label = currency + " " + amount.toFixed(2);
    purchases.set(label, (purchases.get(label) ?? 0) + row.quantity);
    if (currency === "USD" && portfolioPrice(row) != null) usdCovered += amount * row.quantity;
  }
  const comparableCopies = rows.filter((row) => row.acquisition_currency === "USD" &&
    row.acquisition_amount_each != null && portfolioPrice(row) != null);
  const comparableValue = comparableCopies.reduce((sum, row) => sum + portfolioPrice(row) * row.quantity, 0);
  const days = Number(portfolioRange.value);
  const now = Date.now();
  const cutoff = days ? now - days * 86400000 : -Infinity;
  const baseline = days ? points.findLast((point) => point.time <= cutoff) : points[0];
  const percent = (from, to) => new Intl.NumberFormat("en-US", {
    style: "percent", signDisplay: "exceptZero", maximumFractionDigits: 1,
  }).format((to - from) / from);
  const metrics = [
    ["Estimated value", latest ? portfolioMoney.format(latest.total) : "Unavailable"],
    ["Recorded spending", [...spend].map(([code, amount]) => code + " " + amount.toFixed(2)).join(" · ") || "Unavailable"],
    ["Return vs. cost (matched USD copies)", usdCovered > 0 ? percent(usdCovered, comparableValue) : "—"],
    ["Range change", baseline?.total > 0 && latest && baseline.copies === latest.copies &&
      baseline.time !== latest.time ? percent(baseline.total, latest.total) : "—"],
  ];
  const list = byId("collection-metrics");
  list.replaceChildren();
  for (const [label, value] of metrics) {
    const term = document.createElement("dt");
    const description = document.createElement("dd");
    term.textContent = label;
    description.textContent = value;
    list.append(term, description);
  }
  portfolioStatus.textContent = latest ? latest.copies + " of " + quantity +
    " copies priced. Uses the last available daily median for each card and today's holdings throughout."
    : "No matching verified USD sales for these cards.";
  byId("collection-purchases").textContent = pick && purchases.size ? "Purchase prices: " +
    [...purchases].map(([label, n]) => label + (n > 1 ? " (" + n + ")" : "")).join(", ") : "";
  const keys = new Set(rows.map(portfolioKey));
  const sales = [...keys].flatMap((key) => portfolioSales.get(key) ?? [])
    .filter((sale) => Date.parse(sale.sold_at) >= cutoff);
  const dailyVolume = new Map();
  if (!pick) for (const sale of sales) {
    const day = Date.parse(sale.sold_at.slice(0, 10));
    dailyVolume.set(day, (dailyVolume.get(day) ?? 0) + Math.round(Number(sale.amount) * 100));
  }
  const chartPoints = pick
    ? sales.map((sale) => ({ time: Date.parse(sale.sold_at), total: Number(sale.amount) }))
    : [...dailyVolume].map(([time, cents]) => ({ time, total: cents / 100 }));
  chartPoints.sort((a, b) => a.time - b.time);
  byId("collection-chart-title").textContent = pick ? "Verified sale prices" : "Daily verified sales volume";
  portfolioStatus.textContent = (sales.length ? sales.length + " verified sales in this range. "
    : "No verified sales in this range. ") + portfolioStatus.textContent;
  drawPortfolio(chartPoints);
}

function drawPortfolio(points) {
  portfolioChart.hidden = !points.length;
  if (!points.length) return;
  const ctx = portfolioChart.getContext("2d");
  const { width, height } = portfolioChart;
  const left = 105, right = width - 18, top = 20, bottom = height - 30;
  const max = points.reduce((highest, point) => Math.max(highest, point.total), 1);
  const first = points[0].time;
  const last = points.at(-1).time;
  ctx.clearRect(0, 0, width, height);
  ctx.font = "13px system-ui";
  ctx.fillStyle = "#40566f";
  ctx.strokeStyle = "#bac7d8";
  for (let step = 0; step <= 4; step++) {
    const y = bottom - (bottom - top) * step / 4;
    ctx.fillText(portfolioMoney.format(max * step / 4), 4, y + 4);
    ctx.beginPath(); ctx.moveTo(left, y); ctx.lineTo(right, y); ctx.stroke();
  }
  ctx.fillText(portfolioDate.format(first), left, height - 5);
  if (first !== last) {
    const label = portfolioDate.format(last);
    ctx.fillText(label, right - ctx.measureText(label).width, height - 5);
  }
  ctx.strokeStyle = "#224a76";
  ctx.lineWidth = 2;
  ctx.beginPath();
  points.forEach((point, index) => {
    const x = first === last ? (left + right) / 2 : left + (right - left) * (point.time - first) / (last - first);
    const y = bottom - (bottom - top) * point.total / max;
    if (index) ctx.lineTo(x, y);
    else ctx.moveTo(x, y);

  });
  ctx.stroke();
  ctx.lineWidth = 1;
  ctx.fillStyle = "#224a76";
  for (const point of points) {
    const x = first === last ? (left + right) / 2 : left + (right - left) * (point.time - first) / (last - first);
    const y = bottom - (bottom - top) * point.total / max;
    ctx.beginPath(); ctx.arc(x, y, 3, 0, Math.PI * 2); ctx.fill();
  }
}

portfolioCard.addEventListener("change", renderPortfolio);
portfolioRange.addEventListener("change", renderPortfolio);
byId("reset-portfolio-filters").addEventListener("click", () => {
  portfolioCard.selectedIndex = 0;
  portfolioRange.selectedIndex = 0;
  document.dispatchEvent(new Event("player-filter-sync"));
  renderPortfolio();
});
