const searchableText = (text) =>
  text.normalize("NFD").replace(/\p{Diacritic}/gu, "").toLowerCase();

document.addEventListener("input", ({ target }) => {
  if (!target.matches("[data-vinculo-person-search]")) return;

  const select = document.getElementById(target.getAttribute("aria-controls"));
  if (!select) return;

  const query = searchableText(target.value.trim());
  const cpfQuery = /^[\d.\s-]+$/.test(query) ? query.replace(/\D/g, "") : "";
  for (const option of select.options) {
    const label = searchableText(option.text);
    const matches = label.includes(query) || (cpfQuery && label.replace(/\D/g, "").includes(cpfQuery));
    option.hidden = Boolean(option.value && !option.selected && !matches);
  }
});
