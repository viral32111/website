document.addEventListener("DOMContentLoaded", () => {
	const copyrightYear = document.getElementById("copyright-year");
	if (copyrightYear == null) return;

	const currentYear = new Date().getFullYear();
	copyrightYear.textContent = currentYear;
}, { once: true });
