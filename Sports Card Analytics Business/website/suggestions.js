"use strict";

function rankExactSuggestion(options, query) {
  const isExact = (option) => {
    const label = option.label.toLowerCase();
    return label === query || label.split(" · ", 1)[0] === query;
  };
  return options.sort((a, b) => Number(isExact(b)) - Number(isExact(a)));
}

function rankVariantSuggestions(options, query) {
  if (!query) return options;
  const name = (option) => option.label.split(" · ", 1)[0].toLowerCase();
  const rank = (option) => {
    const variant = name(option);
    if (variant === query) return 0;
    if (variant.startsWith(query)) return 1;
    if (variant.split(/[^\p{L}\p{N}]+/u).some((word) => word.startsWith(query))) return 2;
    return 3;
  };
  return options.sort((a, b) => rank(a) - rank(b) ||
    a.label.localeCompare(b.label, undefined, { numeric: true }));
}

for (const field of document.querySelectorAll("input[list][data-suggestions], #catalog-search input[list], #card-filters input[list]")) {
  const suggestions = field.list;
  field.removeAttribute("list");
  const label = field.closest("label");
  const wrapper = document.createElement("div");
  wrapper.className = "catalog-filter";
  label.before(wrapper);
  const list = document.createElement("div");
  list.className = "catalog-suggestions";
  list.id = field.id + "-suggestions";
  wrapper.append(label, list);
  field.setAttribute("aria-controls", list.id);

  function positionSuggestions() {
    list.style.left = "0";
    const overflow = list.getBoundingClientRect().right - document.documentElement.clientWidth + 12;
    if (overflow > 0) list.style.left = -overflow + "px";
  }

  function showSuggestions(open) {
    list.hidden = !open;
    if (open) positionSuggestions();
  }
  showSuggestions(false);

  function renderSuggestions() {
    const query = field.value.trim().toLowerCase().replace(/^#/, "");
    const rank = field.id === "sale-variant" ? rankVariantSuggestions : rankExactSuggestion;
    const matches = rank(Array.from(suggestions.options).filter((option) =>
      option.value.toLowerCase().includes(query)), query);
    list.replaceChildren();
    for (const option of matches.slice(0, 30)) {
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = option.value;
      button.addEventListener("click", () => {
        field.value = option.value;
        field.dispatchEvent(new Event("input", { bubbles: true }));
        field.focus();
        showSuggestions(false);
      });
      list.append(button);
    }
    if (!matches.length || matches.length > 30) {
      const note = document.createElement("p");
      note.textContent = matches.length ? "Type to narrow the list." : "No matching suggestions.";
      list.append(note);
    }
    if (field.value) {
      const reset = document.createElement("button");
      reset.type = "button";
      reset.className = "reset-filter";
      reset.textContent = "Reset filter";
      reset.addEventListener("click", () => {
        field.value = "";
        field.focus();
        field.dispatchEvent(new Event("input", { bubbles: true }));
      });
      list.append(reset);
    }
    if (!list.hidden) positionSuggestions();
  }
  let previousLength = field.value.length;
  field.addEventListener("input", () => {
    const length = field.value.length;
    if (!field.value.trim()) showSuggestions(false);
    else if (length !== previousLength) showSuggestions(true);
    previousLength = length;
    renderSuggestions();
  });
  field.addEventListener("focus", () => showSuggestions(true));
  field.addEventListener("click", () => showSuggestions(true));
  wrapper.addEventListener("focusout", (event) => {
    if (!wrapper.contains(event.relatedTarget)) showSuggestions(false);
  });
  wrapper.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && !list.hidden) {
      event.preventDefault();
      field.focus();
      showSuggestions(false);
    }
    if (event.key === "ArrowDown" && event.target === field) {
      event.preventDefault();
      showSuggestions(true);
      list.querySelector("button")?.focus();
    }
  });
  field.form?.addEventListener("submit", () => showSuggestions(false));
  new MutationObserver(renderSuggestions).observe(suggestions, { childList: true });
  renderSuggestions();
}













let searchableSelectCount = 0;

function makeSelectSearchable(select) {
  const label = select.closest("label");
  const wrapper = document.createElement("div");
  wrapper.className = "catalog-filter";
  if (select.matches(".card-variant-select")) wrapper.classList.add("card-variant-filter");
  label.before(wrapper);
  wrapper.append(label);
  const field = document.createElement("input");
  field.type = "search";
  field.autocomplete = "off";
  field.id = (select.id || "card-option-" + ++searchableSelectCount) + "-search";
  field.setAttribute("aria-label", label.firstChild.textContent.trim());
  const list = document.createElement("div");
  list.className = "catalog-suggestions";
  list.id = field.id + "-options";
  field.setAttribute("aria-controls", list.id);
  label.append(field);
  wrapper.append(list);
  select.hidden = true;

  function syncSelection() {
    field.placeholder = select.selectedOptions[0]?.label || "Search options";
    field.disabled = select.disabled || !select.options.length;
  }

  function close() {
    const wasOpen = !list.hidden;
    list.hidden = true;
    field.value = "";
    syncSelection();
    if (wasOpen) select.dispatchEvent(new Event("searchable-select-toggle", { bubbles: true }));
  }

  function show() {
    syncSelection();
    const query = field.value.toLowerCase().trim();
    const terms = query.split(/\s+/);
    const isVariant = select.matches(".card-variant-select, #history-variant, #set-print");
    const rank = isVariant ? rankVariantSuggestions : rankExactSuggestion;
    const matches = rank(Array.from(select.options).filter((option) => !option.disabled &&
      terms.every((term) => option.label.toLowerCase().includes(term))), query);
    list.replaceChildren(...matches.map((option) => {
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = option.label;
      button.setAttribute("aria-pressed", String(option.selected));
      button.addEventListener("click", () => {
        select.value = option.value;
        select.dispatchEvent(new Event("change", { bubbles: true }));
        field.focus();
        close();
      });
      return button;
    }));
    if (!matches.length) {
      const note = document.createElement("p");
      note.textContent = "No matching options.";
      list.append(note);
    }
    const wasClosed = list.hidden;
    list.hidden = false;
    list.style.left = "0";
    const overflow = list.getBoundingClientRect().right - document.documentElement.clientWidth + 12;
    if (overflow > 0) list.style.left = -overflow + "px";
    if (wasClosed) select.dispatchEvent(new Event("searchable-select-toggle", { bubbles: true }));
  }

  field.addEventListener("focus", show);
  field.addEventListener("click", show);
  field.addEventListener("input", show);
  wrapper.addEventListener("focusout", (event) => {
    if (!wrapper.contains(event.relatedTarget)) close();
  });
  wrapper.addEventListener("keydown", (event) => {
    const first = list.querySelector("button");
    if (event.key === "Escape") {
      event.preventDefault();
      field.focus();
      close();
    } else if (event.target === field && event.key === "ArrowDown") {
      event.preventDefault();
      show();
      list.querySelector("button")?.focus();
    } else if (event.target === field && event.key === "Enter") {
      event.preventDefault();
      if (list.hidden) show();
      else first?.click();
    }
  });
  select.addEventListener("change", syncSelection);
  if (select.id) document.addEventListener("player-filter-sync", syncSelection);
  new MutationObserver(() => {
    syncSelection();
    if (!list.hidden) show();
  }).observe(select, { childList: true, attributes: true, attributeFilter: ["disabled"] });
  close();
}

for (const select of document.querySelectorAll(
  "#history-form select, #sale-range, #collection-market select, #collection-filters select, .set-filters select"
)) {
  makeSelectSearchable(select);
}
