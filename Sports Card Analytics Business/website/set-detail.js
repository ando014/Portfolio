"use strict";

async function loadSetDetail() {
  const slug = new URLSearchParams(location.search).get("set");
  if (!settings || !slug || !/^[a-z0-9][a-z0-9-]*$/.test(slug)) {
    setsStatus.textContent = settings ? "Choose a set from All sets."
      : "Save your Supabase connection on Card search to view this set.";
    return;
  }
  setsStatus.textContent = "Loading checklist…";
  try {
    const [matchingSets, entries] = await Promise.all([
      request("card_sets?" + new URLSearchParams({
        select: "slug,name,release_year", slug: "eq." + slug,
      })),
      readSetPages("checklist_entries", new URLSearchParams({
        select: checklistFields + ",card_variants(id,name,is_base,print_run)",
        set_slug: "eq." + slug, order: checklistOrder,
      })),
    ]);
    const [set] = matchingSets;
    if (!set) {
      setsStatus.textContent = "Set not found.";
      return;
    }
    byId("set-title").textContent = set.release_year + " " + set.name;
    document.title = byId("set-title").textContent + " | Card Scout";
    setsStatus.textContent = readAccount() ? "" : "Sign in to see which cards you own.";
    if (readAccount()) {
      try {
        const owned = await readSetPages("collection_items", new URLSearchParams({
          select: "variant_id,card_variants!inner(checklist_entries!inner(id,set_slug))",
          "card_variants.checklist_entries.set_slug": "eq." + slug,
          order: "id.asc",
        }), privateRequest);
        set.owned = new Set(owned.map((row) => String(row.card_variants.checklist_entries.id)));
        set.ownedVariants = new Set(owned.map((row) => String(row.variant_id)));
      } catch {
        setsStatus.textContent = "Could not load your collection progress.";
      }
    }
    const group = byId("set-group");
    const print = byId("set-print");
    if (set.owned) {
      const baseEntries = entries.filter((entry) => /^base(?: set)?$/i.test(entry.checklist_group));
      const baseOwned = baseEntries.filter((entry) => entry.card_variants.some((variant) =>
        variant.is_base && set.ownedVariants.has(String(variant.id)))).length;
      const summary = byId("set-tracker-summary");
      summary.textContent = "Full set " + setCompletionPercent(set.owned.size, entries.length) +
        " · Base only " + setCompletionPercent(baseOwned, baseEntries.length);
      summary.hidden = false;
    }
    const printKey = (variant) => variant.is_base ? "standard" : "variant:" + variantFilterLabel(variant);
    for (const name of [...new Set(entries.map((entry) => entry.checklist_group))].sort()) {
      group.add(new Option(name, name));
    }
    const refreshPrints = () => {
      const previous = print.value;
      const prints = new Map();
      for (const entry of entries) {
        if (group.value && entry.checklist_group !== group.value) continue;
        for (const variant of entry.card_variants) {
          prints.set(printKey(variant), variant.is_base ? "Standard print" : variantFilterLabel(variant));
        }
      }
      print.replaceChildren(new Option("Standard prints", ""));
      for (const [key, name] of [...prints].sort((a, b) => a[1].localeCompare(b[1]))) {
        print.add(new Option(name, key));
      }
      if (prints.has(previous)) print.value = previous;
    };
    const countOwned = (cards) => cards.filter((entry) => entry.variant
      ? set.ownedVariants.has(String(entry.variant.id)) : set.owned.has(String(entry.id))).length;
    const openGroups = new Set();
    const render = () => {
      const sections = new Map();
      for (const entry of entries) {
        if (group.value && entry.checklist_group !== group.value) continue;
        const variants = entry.card_variants.filter((variant) =>
          printKey(variant) === (print.value || "standard"));
        if (print.value && !variants.length) continue;
        const name = entry.checklist_group;
        if (!sections.has(name)) sections.set(name, { name, cards: [] });
        sections.get(name).cards.push(...(variants.length
          ? variants.map((variant) => ({ ...entry, variant })) : [entry]));
      }
      const groupOrder = (name) => /^base(?: set)?$/i.test(name) ? 0 : /buyback/i.test(name) ? 1 : 2;
      const ordered = [...sections.values()].sort((a, b) =>
        groupOrder(a.name) - groupOrder(b.name) || a.name.localeCompare(b.name, undefined, { numeric: true }));
      const grid = byId("set-grid");
      const links = byId("set-group-links");
      const navigation = document.createDocumentFragment();
      grid.replaceChildren(...ordered.map(({ name, cards }) => {
        const section = document.createElement("details");
        section.className = "set-print-section";
        section.id = "checklist-group-" + encodeURIComponent(name);
        section.open = openGroups.has(name);
        section.addEventListener("toggle", () => {
          if (section.open) openGroups.add(name);
          else openGroups.delete(name);
        });
        const heading = document.createElement("summary");
        heading.append(name);
        if (set.owned) {
          const owned = countOwned(cards);
          const tracker = document.createElement("span");
          tracker.className = "set-group-progress";
          const meter = document.createElement("progress");
          meter.max = cards.length;
          meter.value = owned;
          meter.setAttribute("aria-label", name + " completion");
          tracker.append(meter, owned + " / " + cards.length + " · " + setCompletionPercent(owned, cards.length));
          heading.append(tracker);
        }
        const item = document.createElement("li");
        const link = document.createElement("a");
        link.href = "#" + encodeURIComponent(section.id);
        link.textContent = name;
        link.addEventListener("click", () => {
          section.open = true;
          heading.focus({ preventScroll: true });
        });
        item.append(link);
        navigation.append(item);
        const list = document.createElement("ul");
        list.className = "set-cards set-grid";
        list.setAttribute("aria-label", name);
        renderSetCards(list, set, cards);
        section.append(heading, list);
        return section;
      }));
      links.replaceChildren(navigation);
      byId("set-group-nav").hidden = !ordered.length;
      const visible = ordered.flatMap(({ cards }) => cards);
      const count = byId("set-tracker-count");
      const meter = byId("set-tracker-meter");
      meter.hidden = !set.owned || !visible.length;
      if (set.owned && visible.length) {
        const owned = countOwned(visible);
        meter.max = visible.length;
        meter.value = owned;
        count.textContent = owned + " of " + visible.length + " owned in this view";
      } else {
        count.textContent = visible.length ? visible.length + " cards in this view" : "No cards match these filters.";
      }
    };
    group.addEventListener("change", () => {
      refreshPrints();
      render();
    });
    print.addEventListener("change", render);
    byId("reset-set-detail").addEventListener("click", () => {
      group.value = print.value = "";
      document.dispatchEvent(new Event("player-filter-sync"));
      refreshPrints();
      render();
    });
    byId("set-detail").hidden = false;
    refreshPrints();
    render();
  } catch {
    setsStatus.textContent = "Could not load this set.";
  }
}

document.addEventListener("DOMContentLoaded", loadSetDetail);
