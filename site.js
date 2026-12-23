const navToggle = document.querySelector(".nav-toggle");
const siteNav = document.querySelector(".site-nav");

navToggle?.addEventListener("click", () => {
  const expanded = navToggle.getAttribute("aria-expanded") === "true";
  navToggle.setAttribute("aria-expanded", String(!expanded));
  siteNav?.classList.toggle("open", !expanded);
});

const currentPage = window.location.pathname.split("/").pop() || "index.html";
document.querySelectorAll(".site-nav a").forEach((link) => {
  if (link.getAttribute("href") === currentPage) link.setAttribute("aria-current", "page");
});

document.querySelectorAll("[data-filter-group]").forEach((group) => {
  const target = group.getAttribute("data-target");
  const cards = [...document.querySelectorAll(`[data-filter-target="${target}"]`)];

  group.querySelectorAll("button[data-filter]").forEach((button) => {
    button.addEventListener("click", () => {
      const filter = button.getAttribute("data-filter") || "all";
      group.querySelectorAll("button[data-filter]").forEach((item) => {
        item.classList.toggle("active", item === button);
        item.setAttribute("aria-pressed", String(item === button));
      });
      cards.forEach((card) => {
        const values = (card.getAttribute("data-categories") || "").split("|");
        card.hidden = filter !== "all" && !values.includes(filter);
      });
      const empty = document.querySelector(`[data-empty="${target}"]`);
      if (empty) empty.hidden = cards.some((card) => !card.hidden);
    });
  });
});

document.querySelectorAll("[data-search]").forEach((input) => {
  input.addEventListener("input", () => {
    const target = input.getAttribute("data-search");
    const term = input.value.trim().toLowerCase();
    document.querySelectorAll(`[data-filter-target="${target}"]`).forEach((card) => {
      card.hidden = term.length > 0 && !card.textContent.toLowerCase().includes(term);
    });
  });
});

document.querySelectorAll("[data-recording-button]").forEach((button) => {
  button.addEventListener("click", () => {
    const frame = document.querySelector("[data-recording-frame]");
    const title = document.querySelector("[data-recording-title]");
    if (frame) frame.setAttribute("src", button.dataset.video || "");
    if (title) title.textContent = button.dataset.title || "";
    document.querySelectorAll("[data-recording-button]").forEach((item) => {
      item.classList.toggle("active", item === button);
    });
  });
});
