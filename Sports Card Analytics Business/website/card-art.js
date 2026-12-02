"use strict";

// Use "set-slug/card-number" for standard photos and append "/variant name" for variant photos.
const cardImages = {};

function createSearchFlipCard(frontContent, details, describeSale, backAction) {
  const tile = document.createElement(backAction ? "div" : "button");
  if (!backAction) tile.type = "button";
  tile.className = "search-flip-card";
  const faces = document.createElement("span");
  faces.className = "owned-card-faces";
  const front = document.createElement("span");
  front.className = "search-flip-front";
  front.append(...frontContent);
  const back = document.createElement("span");
  back.className = "search-flip-back";
  back.setAttribute("aria-hidden", "true");
  const price = document.createElement("small");
  price.setAttribute("role", "status");
  back.append(...details, price);
  faces.append(front, back);
  tile.append(faces);
  let frontTrigger;
  let backTrigger;
  if (backAction) {
    const trigger = (face, label) => {
      const button = document.createElement("button");
      button.type = "button";
      button.className = "search-flip-trigger";
      button.setAttribute("aria-label", label);
      face.prepend(button);
      return button;
    };
    frontTrigger = trigger(front, "Show card details");
    backTrigger = trigger(back, "Show card front");
    back.inert = true;
    backAction.hidden = false;
    back.append(backAction);
  }
  let loaded = false;
  let saleVersion = 0;
  async function refreshSale() {
    if (loaded || !faces.classList.contains("flipped")) return;
    loaded = true;
    const version = ++saleVersion;
    price.textContent = "Loading latest sale…";
    try {
      const description = await describeSale();
      if (version === saleVersion) price.textContent = description;
    } catch {
      if (version !== saleVersion) return;
      price.textContent = "Price unavailable";
      loaded = false;
    }
  }
  tile.addEventListener("card-sale-changed", () => {
    saleVersion++;
    loaded = false;
    price.textContent = "";
    void refreshSale();
  });
  tile.addEventListener("click", async (event) => {
    if (backAction?.contains(event.target)) return;
    const flipped = faces.classList.toggle("flipped");
    front.setAttribute("aria-hidden", String(flipped));
    back.setAttribute("aria-hidden", String(!flipped));
    if (backAction) {
      front.inert = flipped;
      back.inert = !flipped;
      (flipped ? backTrigger : frontTrigger).focus({ preventScroll: true });
    }
    await refreshSale();
  });
  return tile;
}

async function latestCardSale(variantId, grade) {
  const [sale] = await loadMatchingSales(variantId, grade, undefined, undefined, { limit: 1 });
  if (!sale) return "No verified USD sale";
  const price = new Intl.NumberFormat("en-US", { style: "currency", currency: "USD" }).format(sale.amount);
  return "Latest verified sale " + price + " · " + sale.sold_at.slice(0, 10);
}

function createCardArt(set, number, title, variant, useStandardPhoto = false) {
  const art = document.createElement("span");
  art.className = "card-art";
  const unavailable = variant && !useStandardPhoto ? "Variant photo unavailable" : "Photo unavailable";
  art.textContent = unavailable;
  const key = set + "/" + number;
  const imagePath = variant
    ? cardImages[key + "/" + variant] ?? (useStandardPhoto ? cardImages[key] : undefined)
    : cardImages[key];
  if (imagePath) {
    const image = document.createElement("img");
    image.alt = title + " #" + number + (variant ? " · " + variant : "");
    image.loading = "lazy";
    image.addEventListener("error", () => { art.textContent = unavailable; });
    image.src = imagePath;
    art.replaceChildren(image);
  }
  return art;
}
