"use strict";

const calculator = byId("price-calculator");
const medianButton = byId("calc-median");
const costField = byId("calc-cost");
const saleField = byId("calc-sale");
const feeField = byId("calc-fee");
const shippingField = byId("calc-shipping");
const currencyField = byId("calc-currency");
const collectionPriceField = byId("calc-collection-price");
const fields = [costField, saleField, feeField, shippingField];

function calculatorMoney() {
  return new Intl.NumberFormat("en-US", {
    style: "currency", currency: currencyField.value, currencyDisplay: "narrowSymbol",
  });
}

function readCalculatorAmount(field) {
  const text = field.value.replace(/^\p{Sc}\s*/u, "").replace(/%$/, "").replace(/,/g, "").trim();
  if (!/^(?:\d+(?:\.\d*)?|\.\d+)$/.test(text)) return text ? NaN : 0;
  const value = Number(text);
  if (field !== feeField) return Math.round(value * 100) / 100;
  const [whole, fraction = ""] = text.split(".");
  const hundredths = Number(whole) * 100 + Number(fraction.padEnd(2, "0").slice(0, 2));
  return (hundredths + (/[1-9]/.test(fraction.slice(2)) ? 1 : 0)) / 100;
}

function formatCalculatorField(field, value) {
  if (!Number.isFinite(value)) return;
  field.value = field === feeField ? (value === 0 ? "0.00" : String(value)) + "%"
    : calculatorMoney().format(value);
}

function updateMedianButton() {
  medianButton.hidden = calculatorMedian === undefined || currencyField.value !== "USD";
}

let calculatorSelection;
let calculatorMedian;
let calculatorPurchaseRequest;
let calculatorPurchaseVariant = "";
let calculatorPurchaseGrade = "";

async function loadCalculatorPurchasePrices() {
  calculatorPurchaseRequest?.abort();
  const session = readAccount();
  collectionPriceField.disabled = true;
  collectionPriceField.replaceChildren(new Option(session ? "Loading saved prices…" : "Sign in to use saved prices", ""));
  if (!session || calculator.hidden || !calculator.open) return;
  const controller = new AbortController();
  calculatorPurchaseRequest = controller;
  const { signal } = controller;
  const grade = selectedGrade(calculatorPurchaseGrade);
  const params = new URLSearchParams({
    select: "acquisition_amount_each,quantity",
    variant_id: "eq." + calculatorPurchaseVariant,
    grade_id: grade === null ? "is.null" : "eq." + grade,
    acquisition_currency: "eq." + currencyField.value,
    acquisition_amount_each: "not.is.null",
    order: "acquisition_amount_each.asc,id.asc", limit: "200",
  });
  try {
    const prices = new Map();
    for (let offset = 0; ; offset += 200) {
      params.set("offset", String(offset));
      const rows = await request("collection_items?" + params, {
        signal, headers: { Authorization: "Bearer " + session.token },
      });
      if (signal.aborted || readAccount()?.token !== session.token) return;
      for (const row of rows) {
        const amount = Number(row.acquisition_amount_each);
        prices.set(amount, (prices.get(amount) ?? 0) + Number(row.quantity));
      }
      if (rows.length < 200) break;
    }
    collectionPriceField.replaceChildren(new Option(
      prices.size ? "Choose a saved price" : "No saved prices in " + currencyField.value, ""));
    const money = calculatorMoney();
    for (const [amount, count] of prices) {
      collectionPriceField.add(new Option(
        money.format(amount) + " each · " + count + (count === 1 ? " copy" : " copies"), String(amount)));
    }
    collectionPriceField.disabled = !prices.size;
  } catch {
    if (!signal.aborted) collectionPriceField.replaceChildren(new Option("Could not load saved prices", ""));
  }
}

function syncPriceCalculator(card, variant, grade) {
  const selection = [card, variant, grade].join(":");
  if (selection !== calculatorSelection) {
    formatCalculatorField(costField, 0);
    formatCalculatorField(saleField, 0);
    calculatorSelection = selection;
    calculatorPurchaseVariant = variant;
    calculatorPurchaseGrade = grade;
  }
  calculator.hidden = !card || !variant || !grade;
  if (calculator.hidden) calculatorPurchaseRequest?.abort();
  else if (calculator.open) void loadCalculatorPurchasePrices();
  medianButton.hidden = true;
  calculatorMedian = undefined;
  renderCalculator();
}

function setCalculatorMedian(median) {
  calculatorMedian = median.toFixed(2);
  updateMedianButton();
}

function calculateResale(cost, sale, feePercent, shipping) {
  const net = sale * (1 - feePercent / 100) - shipping;
  return { net, profit: net - cost, breakEven: (cost + shipping) / (1 - feePercent / 100) };
}

function renderCalculator() {
  const results = byId("calc-results");
  const amounts = fields.map(readCalculatorAmount);
  if (amounts.some((value) => !Number.isFinite(value)) || amounts[2] >= 100) {
    results.textContent = "Enter valid amounts to calculate your return.";
    return;
  }
  const { net, profit, breakEven } = calculateResale(...amounts);
  const money = calculatorMoney();
  const rows = [
    ["Break-even sale", Math.ceil(breakEven * 100 - 1e-8) / 100],
    ["Net proceeds", net],
    ["Profit or loss", profit],
  ];
  results.replaceChildren();
  for (const [index, [label, amount]] of rows.entries()) {
    if (index) results.append(document.createElement("br"));
    const title = document.createElement("strong");
    title.textContent = label;
    const value = document.createElement("span");
    value.textContent = money.format(amount);
    if (label === "Profit or loss") {
      const cents = Math.round(Number(amount.toFixed(2)) * 100);
      if (cents > 0) value.className = "calc-gain";
      if (cents < 0) value.className = "calc-loss";
    }
    results.append(title, document.createElement("br"), value);
  }
}

for (const field of fields) {
  formatCalculatorField(field, 0);
  field.addEventListener("focus", () => {
    const value = readCalculatorAmount(field);
    if (Number.isFinite(value)) field.value = String(value);
    field.select();
  });
  field.addEventListener("keydown", (event) => {
    if (event.key !== "Enter" || event.isComposing) return;
    event.preventDefault();
    field.blur();
  });
  field.addEventListener("blur", () => {
    formatCalculatorField(field, readCalculatorAmount(field));
    renderCalculator();
  });
}

currencyField.addEventListener("change", () => {
  const amounts = fields.map(readCalculatorAmount);
  fields.forEach((field, index) => formatCalculatorField(field, amounts[index]));
  updateMedianButton();
  void loadCalculatorPurchasePrices();
  renderCalculator();
});

calculator.addEventListener("input", (event) => {
  if (event.target !== currencyField) renderCalculator();
});
medianButton.addEventListener("click", () => {
  if (calculatorMedian === undefined) return;
  formatCalculatorField(saleField, Number(calculatorMedian));
  renderCalculator();
});
calculator.addEventListener("toggle", () => {
  if (calculator.open) void loadCalculatorPurchasePrices();
  else calculatorPurchaseRequest?.abort();
});
document.addEventListener("collection-item-added", () => {
  if (calculator.open && !calculator.hidden) void loadCalculatorPurchasePrices();
});
collectionPriceField.addEventListener("change", () => {
  if (!collectionPriceField.value) return;
  formatCalculatorField(costField, Number(collectionPriceField.value));
  collectionPriceField.value = "";
  renderCalculator();
});



