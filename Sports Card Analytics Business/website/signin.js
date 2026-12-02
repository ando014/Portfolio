"use strict";

settings = readSettings();
showConnection();
byId("settings").addEventListener("submit", (event) => {
  event.preventDefault();
  const details = connectionDetails(byId("connection-status"));
  if (details) { saveConnection(details); showConnection(); }
});

byId("sign-in").addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!settings) {
    byId("connection").open = true;
    byId("collection-status").textContent = "Save your Supabase connection first.";
    return;
  }
  const connection = settings;
  const email = byId("email").value.trim();
  const password = byId("password");
  const button = event.currentTarget.querySelector("button");
  button.disabled = true;
  byId("collection-status").textContent = "Signing in…";
  try {
    const response = await fetch(connection.url + "/auth/v1/token?grant_type=password", {
      method: "POST",
      headers: { apikey: connection.key, "Content-Type": "application/json" },
      body: JSON.stringify({ email, password: password.value }),
    });
    const result = await response.json();
    if (!response.ok) throw new Error(result.msg || result.message || "Check your email and password.");
    if (settings !== connection) return;
    saveAccount({
      token: result.access_token,
      project: connection.url,
      email,
      expiresAt: Date.now() + result.expires_in * 1000,
    });
    const fromProfile = new URLSearchParams(location.search).get("from") === "profile";
    location.assign(fromProfile ? "profile.html" : "collection.html");
  } catch (error) {
    if (settings === connection) byId("collection-status").textContent = error.message;
  } finally {
    password.value = "";
    button.disabled = false;
  }
});

