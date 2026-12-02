// Mobile menu toggle and current year in the footer.
const button = document.querySelector(".menu-btn");
const nav = document.querySelector("header.site nav");
if (button && nav) {
  button.addEventListener("click", () => {
    const open = nav.classList.toggle("open");
    button.setAttribute("aria-expanded", String(open));
  });
  nav.addEventListener("click", (event) => {
    if (event.target.tagName === "A") {
      nav.classList.remove("open");
      button.setAttribute("aria-expanded", "false");
    }
  });
}
const year = document.getElementById("year");
if (year) year.textContent = new Date().getFullYear();
