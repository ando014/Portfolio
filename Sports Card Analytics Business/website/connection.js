"use strict";

const byId = (id) => document.getElementById(id);
const storageKey = "card-scout-supabase";
// Browser-safe defaults for the hosted site. Use a publishable key only.
const hostedConnection = {
  url: "https://dxdzbecnfadovnsitzai.supabase.co",
  key: "sb_publishable_HMbdvVnWsuED_Eorg7U5Pw_fu_3N6Yy",
};
let settings;

function normalizePlayerName(name) {
  return name.normalize("NFD").replace(/\p{M}/gu, "").toLowerCase().trim().replace(/\s+/g, " ");
}

function parseCardSearch(value, { sets = [], sports = [], teams = [] } = {}) {
  let text = value.trim();
  const numberMatch = text.match(/(?:^|\s)#\s*([a-z0-9-]+)(?=\s|$)/i);
  let number = numberMatch?.[1] ?? "";
  if (numberMatch) text = text.replace(numberMatch[0], " ").trim();
  const yearMatch = text.match(/(?:^|\s)((?:18|19|20|21)\d{2})(?=\s|$)/);
  const year = yearMatch?.[1] ?? "";
  if (yearMatch) text = text.replace(yearMatch[0], " ").trim();
  if (!number) {
    const trailing = text.match(/(?:^|\s)(\d+|[a-z]+-?\d+)(?=\s*$)/i);
    if (trailing) {
      number = trailing[1];
      text = text.slice(0, trailing.index).trim();
    }
  }
  const words = text.split(/\s+/).filter(Boolean);
  function takeMatch(entries, partial = false) {
    for (let length = words.length; length > 0; length--) {
      for (let offset = 0; offset + length <= words.length; offset++) {
        const phrase = words.slice(offset, offset + length).join(" ");
        const key = phrase.toLowerCase();
        const entry = entries.find((item) => {
          const name = item.name.toLowerCase();
          return name === key || item.slug?.toLowerCase() === key ||
            (partial && key.length >= 3 &&
              ![...sports, ...teams].some((item) => item.name.toLowerCase() === key || item.slug === key) &&
              name.split(/\s+/).some((_, i, parts) =>
              parts.slice(i).join(" ").startsWith(key)));
        });
        if (!entry) continue;
        words.splice(offset, length);
        return { entry, phrase };
      }
    }
    return null;
  }
  const set = takeMatch(sets.filter((item) => !year || String(item.release_year) === year), true)?.phrase ?? "";
  const sport = takeMatch(sports)?.entry;
  const team = takeMatch(teams.filter((item) => !sport || item.sport === sport.slug))?.entry;
  const group = takeMatch([{ name: "Autograph" }, { name: "Autographs" }, { name: "Base" }])?.entry.name ?? "";
  return { name: words.join(" "), year, number, set, sport, team, group };
}

function applyCardTextSearch(params, { name, year, number, set, sport, team, group }) {
  if (year && !params.has("card_sets.release_year")) params.set("card_sets.release_year", "eq." + year);
  if (number && !params.has("card_number")) params.set("card_number", "ilike." + number);
  if (set) params.set("card_sets.name", "ilike.*" + set.replace(/[\\%_*]/g, "\\$&") + "*");
  if (sport) params.set("sport", "eq." + sport.slug);
  if (team) {
    params.set("select", params.get("select") + ",team_match:cards!inner(card_subjects!inner(teams!inner(slug)))");
    params.set("team_match.card_subjects.teams.slug", "eq." + team.slug);
  }
  if (group) params.set("checklist_group", "ilike.*" + group.replace(/s$/i, "") + "*");
  if (name) {
    params.set("select", params.get("select").replace("cards(title,", "cards!inner(title,"));
    params.set("cards.title", "ilike.*" + name.replace(/[\\%_*]/g, "\\$&").replace(/\s+/g, "*") + "*");
  }
}

function variantFilterLabel(variant) {
  return [variant.name, variant.designation, variant.print_run ? "#/" + variant.print_run : ""]
    .filter(Boolean).join(" · ");
}

function setCompletionPercent(owned, total) {
  return total > 0
    ? new Intl.NumberFormat("en-US", { style: "percent", maximumFractionDigits: 1 }).format(owned / total)
    : "—";
}

function readSettings() {
  const defaults = hostedConnection.url && hostedConnection.key.startsWith("sb_publishable_")
    ? hostedConnection : null;
  try {
    return JSON.parse(sessionStorage.getItem(storageKey)) ?? defaults;
  } catch {
    return defaults;
  }
}

function showConnection() {
  byId("connection").open = !settings;
  byId("connection-status").textContent = settings ? "Connection details saved for this tab." : "";
  byId("url").value = settings?.url ?? "";
  byId("key").value = settings?.key ?? "";
}

async function request(path, { withCount = false, ...options } = {}) {
  const response = await fetch(settings.url + "/rest/v1/" + path, {
    ...options,
    headers: {
      apikey: settings.key, "Content-Type": "application/json",
      ...(withCount ? { Prefer: "count=exact" } : {}), ...options.headers,
    },
  });
  if (!response.ok) {
    const problem = await response.json().catch(() => ({}));
    throw new Error(problem.message || "Supabase returned HTTP " + response.status + ".");
  }
  if (!withCount) return response.json();
  const total = response.headers.get("Content-Range")?.match(/\/(\d+)$/);
  return { rows: await response.json(), total: total ? Number(total[1]) : null };
}

function rpc(name, args, signal) {
  return request("rpc/" + name, {
    method: "POST",
    body: JSON.stringify(args),
    signal,
  });
}

function connectionDetails(status) {

  let url;
  try {
    url = new URL(byId("url").value.trim());
  } catch {
    status.textContent = "Enter the HTTPS project URL shown in Supabase.";
    return null;
  }
  const key = byId("key").value.trim();
  if (url.protocol !== "https:" || url.pathname !== "/" || url.search || url.hash || url.username || url.password) {
    status.textContent = "Enter the HTTPS project URL shown in Supabase.";
    return null;
  }
  if (!/^sb_publishable_[A-Za-z0-9_-]+$/.test(key)) {
    status.textContent = "Enter the Supabase key that starts with sb_publishable_.";
    return null;
  }
  return { url: url.origin, key };
}

function saveConnection(details) {
  settings = details;
  try {
    sessionStorage.setItem(storageKey, JSON.stringify(settings));
  } catch {
    // Keep the connection in memory if browser storage is unavailable.
  }
}

function saleSourceLabel(sale) {
  let host;
  try {
    host = new URL(sale.source_url).hostname.toLowerCase();
  } catch {
    return sale.source;
  }
  if (host === "psacard.com" || host.endsWith(".psacard.com")) {
    return sale.source.toLowerCase() === "psa" ? "PSA sale record" : "PSA sale record (" + sale.source + ")";
  }
  return sale.source;
}

async function fillSaleGrades(select, signal) {
  select.replaceChildren(new Option("Raw", "raw"));
  const grades = await request("grades?select=id,grader,grade_label&order=grader,grade_label", { signal });
  for (const grade of grades) {
    select.add(new Option(grade.grader + " " + grade.grade_label, "grade:" + grade.id));
  }
}

function selectedGrade(value) {
  return value.startsWith("grade:") ? value.slice(6) : null;
}

function loadMatchingSales(variantId, grade, signal, since, { offset = 0, limit = 20 } = {}) {
  const params = new URLSearchParams({
    select: "sold_at:observed_at,amount,source,source_url",
    variant_id: "eq." + variantId,
    currency: "eq.USD",
    grade_id: grade ? "eq." + grade : "is.null",
    verified_at: "not.is.null",
    order: "observed_at.desc,id.desc",
    offset: String(offset), limit: String(limit),
  });
  if (since) params.set("observed_at", "gte." + since);
  return request("price_observations?" + params, { signal });
}
