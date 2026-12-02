"use strict";

const accountForm = byId("account-email");
const modeField = byId("account-mode");
const newPassword = byId("new-password");
const recoveryForm = byId("recovery-password");
const accountStatus = byId("account-status");
const callback = new URLSearchParams(location.hash.slice(1));
let recoveryToken = callback.get("type") === "recovery" ? callback.get("access_token") : null;

if (callback.has("access_token") || callback.has("error")) {
  history.replaceState(null, "", location.pathname + location.search);
  byId("account-help").open = true;
  if (recoveryToken) {
    recoveryForm.hidden = false;
    accountForm.hidden = true;
    accountStatus.textContent = "Enter your new password.";
  } else {
    accountStatus.textContent = callback.has("error")
      ? "This email link could not be used. Request a fresh link."
      : "Email confirmed. Sign in with your new account.";
  }
}

async function authRequest(connection, path, body, token) {
  const headers = { apikey: connection.key, "Content-Type": "application/json" };
  if (token) headers.Authorization = "Bearer " + token;
  const response = await fetch(connection.url + "/auth/v1/" + path, {
    method: token ? "PUT" : "POST",
    headers,
    body: JSON.stringify(body),
  });
  const result = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new Error(result.msg || result.message || result.error_description ||
      "Supabase returned HTTP " + response.status + ".");
  }
}

function resetEmailChallenge() {
  recoveryToken = null;
  recoveryForm.reset();
  recoveryForm.hidden = true;
  accountForm.hidden = false;
  const signup = modeField.value === "signup";
  byId("new-password-label").hidden = !signup;
  newPassword.hidden = !signup;
  newPassword.required = signup;
  newPassword.value = "";
  accountStatus.textContent = "";
}

modeField.addEventListener("change", resetEmailChallenge);

accountForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (location.protocol === "file:") {
    accountStatus.textContent = "Open Card Scout at http://localhost:8000/ before requesting an email link.";
    return;
  }
  if (!settings) {
    byId("connection").open = true;
    accountStatus.textContent = "Save your Supabase connection first.";
    return;
  }
  const fields = Array.from(accountForm.elements);
  const email = byId("account-address").value.trim();
  const signup = modeField.value === "signup";
  const body = signup ? { email, password: newPassword.value } : { email };
  const redirect = encodeURIComponent(location.origin + location.pathname);
  fields.forEach((field) => { field.disabled = true; });
  accountStatus.textContent = "Requesting an email link…";
  try {
    await authRequest(settings, (signup ? "signup" : "recover") + "?redirect_to=" + redirect, body);
    accountStatus.textContent = "Check your inbox for a link. Open it on this computer.";
  } catch (error) {
    accountStatus.textContent = error.message;
  } finally {
    newPassword.value = "";
    fields.forEach((field) => { field.disabled = false; });
  }
});

recoveryForm.addEventListener("submit", async (event) => {
  event.preventDefault();
  if (!settings) {
    byId("connection").open = true;
    accountStatus.textContent = "Save your Supabase connection in this tab, then try again.";
    return;
  }
  const button = recoveryForm.querySelector("button");
  button.disabled = true;
  try {
    await authRequest(settings, "user", {
      password: byId("replacement-password").value,
    }, recoveryToken);
    resetEmailChallenge();
    accountStatus.textContent = "Password updated. Sign in with your new password.";
    byId("email").focus();
  } catch (error) {
    accountStatus.textContent = error.message;
  } finally {
    button.disabled = false;
  }
});
