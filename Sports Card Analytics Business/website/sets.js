"use strict";

settings = readSettings();
const setsList = byId("set-list");
const setsStatus = byId("sets-status");
const setsSort = byId("sets-sort");
const checklistFields = "id,card_number,checklist_group,cards(title,card_subjects(players(slug,name)))";
const checklistOrder = "card_number_prefix.asc,card_number_suffix.asc.nullslast,card_number.asc,id.asc";
const progressFields = "set_slug,full_owned,full_total,base_owned,base_total";

async function readSetPages(resource, params, read = request) {
  const rows = [];
  const pageSize = 200;
  params.set("limit", String(pageSize));
  for (let offset = 0; ; offset += pageSize) {
    params.set("offset", String(offset));
    const page = await read(resource + "?" + params);
    rows.push(...page);
    if (page.length < pageSize) return rows;
  }
}

function renderSetCards(list, set, entries) {
  list.replaceChildren(...entries.map((entry) => {
    const tile = document.createElement("li");
    tile.className = "set-card";
    const title = document.createElement("strong");
    title.textContent = "#" + entry.card_number + " · " + entry.cards.title;
    const group = document.createElement("small");
    group.textContent = entry.variant
      ? entry.checklist_group + " · " + entry.variant.name : entry.checklist_group;
    const player = entry.cards.card_subjects?.find((subject) => subject.players)?.players;
    const face = document.createElement(player ? "a" : "div");
    if (player) {
      face.href = "player.html?" + new URLSearchParams({
        player: player.slug, card: entry.id, ...(entry.variant ? { variant: entry.variant.id } : {}),
      });
    }
    face.append(createCardArt(set.slug, entry.card_number, entry.cards.title,
      entry.variant?.is_base ? "" : entry.variant?.name), title, group);
    tile.append(face);
    if (set.owned) {
      const owned = entry.variant
        ? set.ownedVariants.has(String(entry.variant.id)) : set.owned.has(String(entry.id));
      tile.classList.toggle("missing", !owned);
      const status = document.createElement("small");
      status.textContent = owned ? "In your collection" : "Not in your collection";
      tile.append(status);
    }
    return tile;
  }));
}

async function loadSetRow(list, set, status) {
  try {
    const entries = await readSetPages("checklist_entries", new URLSearchParams({
      select: checklistFields,
      set_slug: "eq." + set.slug,
      order: checklistOrder,
    }));
    renderSetCards(list, set, entries);
    status.textContent = entries.length ? "" : "No cards cataloged yet.";
  } catch {
    status.textContent = "Could not load this checklist.";
    const retry = document.createElement("button");
    retry.type = "button";
    retry.textContent = "Retry";
    retry.addEventListener("click", () => {
      status.textContent = "Loading checklist…";
      void loadSetRow(list, set, status);
    });
    status.append(" ", retry);
  }
}

function showSet(set, progress, onTrack) {
  const wrapper = document.createElement("div");
  wrapper.className = "set-wrapper";
  const section = document.createElement("details");
  section.className = "set-section";
  const header = document.createElement("div");
  header.className = "set-heading";
  const title = document.createElement("summary");
  title.textContent = set.release_year + " " + set.name;
  const count = document.createElement("p");
  const meter = document.createElement("progress");
  meter.hidden = true;
  const percentages = document.createElement("small");
  percentages.hidden = true;
  const tracked = (row) => {
    meter.hidden = !(row?.full_total > 0);
    percentages.hidden = !row;
    if (row) percentages.textContent = "Full " + setCompletionPercent(row.full_owned, row.full_total) +
      " · Base " + setCompletionPercent(row.base_owned, row.base_total);
    if (!meter.hidden) {
      meter.max = row.full_total;
      meter.value = row.full_owned;
      meter.setAttribute("aria-label", title.textContent + " progress, " +
        row.full_owned + " of " + row.full_total + " checklist entries owned");
    }
    count.textContent = row?.full_total > 0
      ? row.full_owned + " of " + row.full_total + " checklist entries owned"
      : set.owned.size + " distinct cards owned";
  };
  if (set.owned) {
    tracked(progress);
    if (!progress) {
      const track = document.createElement("button");
      track.type = "button";
      track.textContent = "Track set";
      header.append(track);
      track.addEventListener("click", async () => {
        track.disabled = true;
        try {
          await privateRequest("collection_set_targets?on_conflict=user_id,set_slug", {
            method: "POST",
            headers: { Prefer: "resolution=ignore-duplicates,return=representation,missing=default" },
            body: JSON.stringify({ set_slug: set.slug, base_only: true }),
          });
          const [row] = await privateRequest("collection_set_progress?" + new URLSearchParams({
            select: progressFields, set_slug: "eq." + set.slug,
          }));
          tracked(row);
          track.remove();
          onTrack(row);
        } catch {
          count.textContent = "Could not track this set. Try again.";
        } finally {
          track.disabled = false;
        }
      });
    }
  }
  const status = document.createElement("p");
  status.setAttribute("role", "status");
  const list = document.createElement("ul");
  list.className = "set-cards";
  list.tabIndex = 0;
  list.setAttribute("aria-label", title.textContent + " checklist");
  status.textContent = "Loading checklist…";
  header.prepend(count);
  section.append(title, header, status, list);
  const loadOnOpen = () => {
    if (!section.open) return;
    section.removeEventListener("toggle", loadOnOpen);
    void loadSetRow(list, set, status);
  };
  section.addEventListener("toggle", loadOnOpen);
  const link = document.createElement("a");
  link.className = "set-page-link";
  link.href = "set.html?" + new URLSearchParams({ set: set.slug });
  link.textContent = "View full set";
  link.setAttribute("aria-label", "View full set for " + title.textContent);
  const actions = document.createElement("div");
  actions.className = "set-actions";
  const progressDisplay = document.createElement("div");
  progressDisplay.className = "set-action-progress";
  progressDisplay.append(meter, percentages);
  actions.append(progressDisplay, link);
  wrapper.append(section, actions);
  return wrapper;
}

async function loadSetsPage() {
  if (!settings) {
    setsStatus.textContent = "Save your Supabase connection on Card search to view sets.";
    return;
  }
  setsStatus.textContent = "Loading sets…";
  try {
    const sets = await readSetPages("card_sets", new URLSearchParams({
      select: "slug,name,release_year,sport,manufacturer,sports(name)", order: "slug.asc",
    }));
    const bySlug = new Map(sets.map((set) => [set.slug, set]));
    let progress = new Map();
    setsStatus.textContent = "Sign in to see collection progress and personalized sorting.";
    if (readAccount()) {
      try {
        const [owned, targets] = await Promise.all([
          readSetPages("collection_items", new URLSearchParams({
            select: "card_variants(checklist_entries(id,set_slug))", order: "id.asc",
          }), privateRequest),
          readSetPages("collection_set_progress", new URLSearchParams({
            select: progressFields, order: "set_slug.asc",
          }), privateRequest),
        ]);
        for (const set of sets) set.owned = new Set();
        for (const row of owned) {
          const entry = row.card_variants?.checklist_entries;
          if (entry) bySlug.get(entry.set_slug)?.owned.add(String(entry.id));
        }
        progress = new Map(targets.map((target) => [target.set_slug, target]));
        setsStatus.textContent = "";
      } catch {
        setsStatus.textContent = "Could not load your collection progress.";
      }
    }
    if (!sets.length) {
      setsStatus.textContent = "No sets cataloged yet.";
      return;
    }
    const personalized = Boolean(sets[0].owned);
    setsSort.options[1].disabled = !personalized;
    setsSort.options[2].disabled = !personalized;
    if (!personalized) setsSort.value = "release";
    const interests = new Map();
    for (const { sport, manufacturer, owned } of sets) {
      for (const key of [sport, sport + "/" + manufacturer]) {
        interests.set(key, (interests.get(key) ?? 0) + (owned?.size ?? 0));
      }
    }
    const relevance = (set) => (interests.get(set.sport) ?? 0) +
      (interests.get(set.sport + "/" + set.manufacturer) ?? 0) * 2 + (set.owned?.size ?? 0) * 3;
    const search = byId("set-search");
    const sport = byId("set-sport");
    const year = byId("set-year");
    const sportNames = new Map(sets.map((set) => [set.sport, set.sports?.name ?? set.sport]));
    for (const [value, name] of [...sportNames].sort((a, b) => a[1].localeCompare(b[1]))) {
      sport.add(new Option(name, value));
    }
    for (const value of [...new Set(sets.map((set) => set.release_year))].sort((a, b) => b - a)) {
      year.add(new Option(value, value));
    }
    const rows = sets.map((set) => ({
      set,
      section: showSet(set, progress.get(set.slug), (target) => {
        progress.set(set.slug, target);
        renderOrder();
      }),
    }));
    const releaseOrder = (a, b) => b.release_year - a.release_year || a.name.localeCompare(b.name);
    const completion = (set) => {
      const target = progress.get(set.slug);
      return target?.full_total > 0 ? target.full_owned / target.full_total : 0;
    };
    const renderOrder = () => {
      const tracked = rows.filter(({ set }) => progress.has(set.slug))
        .sort(({ set: a }, { set: b }) => completion(b) - completion(a) || releaseOrder(a, b));
      const words = search.value.toLowerCase().trim().split(/\s+/);
      const untracked = rows.filter(({ set }) => !progress.has(set.slug) &&
        (!sport.value || set.sport === sport.value) &&
        (!year.value || String(set.release_year) === year.value) &&
        words.every((word) => (set.release_year + " " + set.name).toLowerCase().includes(word)));
      untracked.sort(({ set: a }, { set: b }) => {
        const sort = setsSort.value;
        const priority = sort === "owned" ? b.owned.size - a.owned.size
          : sort === "relevant" ? relevance(b) - relevance(a) : 0;
        return priority || releaseOrder(a, b);
      });
      byId("tracked-set-list").replaceChildren(...tracked.map(({ section }) => section));
      setsList.replaceChildren(...untracked.map(({ section }) => section));
      byId("tracked-sets-empty").textContent = tracked.length ? ""
        : personalized ? "Open an untracked set and choose Track set." : "Sign in to view your tracked sets.";
      byId("untracked-sets-empty").textContent = untracked.length ? "" : "No untracked sets match these filters.";
    };
    setsSort.addEventListener("change", renderOrder);
    search.addEventListener("input", renderOrder);
    sport.addEventListener("change", renderOrder);
    year.addEventListener("change", renderOrder);
    byId("reset-set-search").addEventListener("click", () => {
      search.value = sport.value = year.value = "";
      setsSort.value = "release";
      document.dispatchEvent(new Event("player-filter-sync"));
      renderOrder();
    });
    renderOrder();
  } catch {
    setsStatus.textContent = "Could not load sets.";
  }
}

if (setsSort) document.addEventListener("DOMContentLoaded", loadSetsPage);
window.addEventListener("pageshow", (event) => {
  if (event.persisted && readAccount()) location.reload();
});
