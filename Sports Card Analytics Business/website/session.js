"use strict";

const accountStorageKey = "card-scout-account";

function readAccount() {
  try {
    const saved = JSON.parse(sessionStorage.getItem(accountStorageKey));
    if (saved?.project === settings?.url && saved?.token && saved.expiresAt > Date.now()) return saved;
  } catch {
    // A missing or unavailable session requires a fresh sign-in.
  }
  return null;
}

function saveAccount(session) {
  if (session) sessionStorage.setItem(accountStorageKey, JSON.stringify(session));
  else {
    try { sessionStorage.removeItem(accountStorageKey); } catch {}
  }
}

function addHeaderCardSearch(profile) {
  const form = document.createElement("form");
  form.className = "header-card-search";
  form.action = "index.html";
  form.setAttribute("role", "search");
  form.setAttribute("aria-label", "Search cards");
  const field = document.createElement("input");
  field.type = "search";
  field.name = "card-search";
  field.placeholder = "Search cards";
  field.setAttribute("aria-label", "Search cards");
  field.setAttribute("aria-controls", "header-card-results");
  field.maxLength = 120;
  field.required = true;
  field.autocomplete = "off";
  const submit = document.createElement("button");
  submit.type = "submit";
  submit.textContent = "Search";
  const results = document.createElement("ul");
  results.id = "header-card-results";
  results.className = "header-card-results";
  results.setAttribute("aria-label", "Matching cards");
  results.hidden = true;
  form.append(field, submit, results);
  profile.before(form);

  let timer;
  let pending;
  let catalogProject;
  let catalogOptions;
  function searchCatalogOptions() {
    if (catalogProject !== settings.url || !catalogOptions) {
      catalogProject = settings.url;
      catalogOptions = Promise.all([
        request("card_sets?select=slug,name,release_year"),
        request("sports?select=slug,name"),
        request("teams?select=slug,name,sport"),
      ]).then(([sets, sports, teams]) => ({ sets, sports, teams })).catch(() => ({}));
    }
    return catalogOptions;
  }
  const close = () => {
    clearTimeout(timer);
    pending?.abort();
    results.hidden = true;
    results.replaceChildren();
  };
  function queueSearch() {
    close();
    const query = field.value.trim();
    if (!settings || query.length < 2) return;
    timer = setTimeout(async () => {
      pending = new AbortController();
      const { signal } = pending;
      const params = new URLSearchParams({
        select: "id,card_number,card_sets!inner(name,release_year),cards(title,card_subjects(players(slug,name)))",
        order: "card_sets(release_year).desc,set_slug.desc,required_for_completion.desc,card_number_prefix.asc,card_number_suffix.asc.nullslast,card_number.asc,id.asc",
        limit: "20",
      });
      try {
        const catalog = await searchCatalogOptions();
        if (signal.aborted) return;
        const parsed = parseCardSearch(query, catalog);
        const { name, year, number, set, sport, team, group } = parsed;
        const playerOnly = name && !(year || number || set || sport || team || group);
        const prefix = normalizePlayerName(name);
        const requirePrefix = playerOnly && prefix.includes(" ");
        const matchesPrefix = (playerName) => !requirePrefix || normalizePlayerName(playerName).startsWith(prefix);
        applyCardTextSearch(params, parsed);
        const [cardResult, playerResult] = await Promise.allSettled([
          request("checklist_entries?" + params, { signal }),
          playerOnly ? rpc("find_players", { p_query: name, p_sport: null }, signal) : [],
        ]);
        if (signal.aborted) return;
        const players = playerResult.status === "fulfilled" ? playerResult.value : [];
        for (const player of players.filter((entry) => matchesPrefix(entry.player_name)).slice(0, 3)) {
          const item = document.createElement("li");
          const link = document.createElement("a");
          link.href = "player.html?" + new URLSearchParams({ player: player.player_slug });
          const title = document.createElement("strong");
          title.textContent = player.player_name;
          const detail = document.createElement("small");
          detail.textContent = "Player page";
          link.append(title, detail);
          item.append(link);
          results.append(item);
        }
        const rows = cardResult.status === "fulfilled" ? cardResult.value : [];
        for (const row of rows) {
          const player = row.cards?.card_subjects?.find((subject) =>
            subject.players && matchesPrefix(subject.players.name))?.players;
          if (!player) continue;
          const item = document.createElement("li");
          const link = document.createElement("a");
          link.href = "player.html?" + new URLSearchParams({ player: player.slug, card: row.id, condition: "raw" });
          const title = document.createElement("strong");
          title.textContent = row.cards.title;
          const detail = document.createElement("small");
          detail.textContent = row.card_sets.release_year + " " + row.card_sets.name + " · #" + row.card_number;
          link.append(title, detail);
          item.append(link);
          results.append(item);
        }
        results.hidden = !results.childElementCount;
      } catch {
        if (!signal.aborted) close();
      }
    }, 250);
  }
  field.addEventListener("input", queueSearch);
  field.addEventListener("focus", queueSearch);
  form.addEventListener("focusout", (event) => {
    if (!form.contains(event.relatedTarget)) close();
  });
  form.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && !results.hidden) {
      event.preventDefault();
      field.focus();
      close();
    } else if (event.key === "ArrowDown" && event.target === field && !results.hidden) {
      event.preventDefault();
      results.querySelector("a")?.focus();
    }
  });
}

document.addEventListener("DOMContentLoaded", () => {
  const signIn = byId("header-sign-in");
  const signOut = byId("sign-out");
  if (!signIn || !signOut) return;
  const session = readAccount();
  signIn.hidden = Boolean(session);
  signOut.hidden = !session;
  const profile = document.createElement("a");
  profile.href = "profile.html";
  profile.className = "header-profile";
  profile.setAttribute("aria-label", "Profile");
  profile.title = "Profile";
  const initial = session?.email?.trim().match(/[\p{L}\p{N}]/u)?.[0];
  if (initial) {
    profile.textContent = initial.toUpperCase();
    profile.classList.add("header-profile-signed-in");
  } else {
    const icon = document.createElement("span");
    icon.className = "header-profile-person";
    icon.setAttribute("aria-hidden", "true");
    profile.append(icon);
  }
  if (location.pathname.endsWith("/profile.html")) profile.setAttribute("aria-current", "page");
  signIn.before(profile);
  addHeaderCardSearch(profile);
  signOut.addEventListener("click", () => {
    saveAccount(null);
    location.reload();
  });
  window.addEventListener("pageshow", (event) => {
    if (event.persisted && readAccount()?.token !== session?.token) location.reload();
  });
});
