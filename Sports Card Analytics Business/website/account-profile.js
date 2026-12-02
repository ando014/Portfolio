"use strict";

settings = readSettings();

const profileFields = {
  first_name: byId("account-first-name"),
  last_name: byId("account-last-name"),
  username: byId("account-username"),
};
const editButton = byId("account-edit-button");
const saveButton = byId("account-save-button");

function setProfileEditing(editing) {
  for (const field of Object.values(profileFields)) field.readOnly = !editing;
  editButton.hidden = editing;
  saveButton.hidden = !editing;
}

editButton.addEventListener("click", () => {
  setProfileEditing(true);
  byId("account-save-status").textContent = "";
  profileFields.first_name.focus();
});

function showAccountName(metadata) {
  const name = (typeof metadata.first_name === "string" || typeof metadata.last_name === "string")
    ? [metadata.first_name, metadata.last_name].filter(Boolean).join(" ")
    : metadata.full_name || metadata.name;
  const showName = typeof name === "string" && Boolean(name.trim());
  byId("account-name-row").hidden = !showName;
  byId("account-name").textContent = showName ? name : "";
}

async function requestAccountProfile(session, data) {
  const response = await fetch(settings.url + "/auth/v1/user", {
    method: data ? "PUT" : "GET",
    headers: { apikey: settings.key, Authorization: "Bearer " + session.token,
      ...(data ? { "Content-Type": "application/json" } : {}) },
    body: data ? JSON.stringify({ data }) : undefined,
  });
  if (response.status === 401 || response.status === 403) {
    if (readAccount()?.token === session.token) saveAccount(null);
    byId("header-sign-in").hidden = false;
    byId("sign-out").hidden = true;
    byId("profile-sign-in").hidden = false;
    byId("account-profile-details").hidden = true;
    byId("account-profile-edit").hidden = true;
    byId("account-profile-status").textContent = "Your session expired. Sign in again to view your profile.";
    return null;
  }
  if (!response.ok) throw new Error("Profile request failed.");
  return response.json();
}

async function loadAccountProfile() {
  const status = byId("account-profile-status");
  const signIn = byId("profile-sign-in");
  const details = byId("account-profile-details");
  const edit = byId("account-profile-edit");
  const session = readAccount();
  details.hidden = true;
  edit.hidden = true;
  signIn.hidden = Boolean(session);
  if (!session) {
    status.textContent = "Sign in to view your account details.";
    return;
  }

  status.textContent = "Loading your profile…";
  try {
    const user = await requestAccountProfile(session);
    if (!user || readAccount()?.token !== session.token) return;
    const metadata = user.user_metadata ?? {};
    const date = (value) => value && Number.isFinite(Date.parse(value))
      ? new Intl.DateTimeFormat("en-US", { dateStyle: "medium" }).format(new Date(value))
      : "Unavailable";
    showAccountName(metadata);
    for (const [key, field] of Object.entries(profileFields)) {
      field.value = typeof metadata[key] === "string" ? metadata[key] : "";
    }
    setProfileEditing(false);
    byId("account-email-address").textContent = user.email || "Unavailable";
    byId("account-verification").textContent = user.email_confirmed_at ? "Verified" : "Pending";
    byId("account-created").textContent = date(user.created_at);
    byId("account-last-login").textContent = date(user.last_sign_in_at);
    details.hidden = false;
    edit.hidden = false;
    status.textContent = "Signed in as " + (user.email || session.email);
  } catch {
    status.textContent = "Your profile could not load. Refresh to try again.";
  }
}

byId("account-edit-form").addEventListener("submit", async (event) => {
  event.preventDefault();
  const status = byId("account-save-status");
  if (saveButton.hidden || saveButton.disabled) return;
  const session = readAccount();
  if (!session) {
    void loadAccountProfile();
    return;
  }
  const data = Object.fromEntries(Object.entries(profileFields).map(([key, field]) => [key, field.value.trim()]));
  saveButton.disabled = true;
  for (const field of Object.values(profileFields)) field.readOnly = true;
  status.textContent = "Saving profile…";
  try {
    const user = await requestAccountProfile(session, data);
    if (!user || readAccount()?.token !== session.token) return;
    showAccountName(user.user_metadata ?? data);
    for (const [key, field] of Object.entries(profileFields)) field.value = data[key];
    setProfileEditing(false);
    editButton.focus();
    status.textContent = "Profile saved.";
  } catch {
    status.textContent = "Your profile could not be saved. Try again.";
  } finally {
    if (!saveButton.hidden) setProfileEditing(true);
    saveButton.disabled = false;
  }
});

document.addEventListener("DOMContentLoaded", loadAccountProfile);
window.addEventListener("pageshow", (event) => {
  if (event.persisted) void loadAccountProfile();
});
