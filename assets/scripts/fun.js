document.addEventListener("DOMContentLoaded", () => {
	const queryParameters = new URLSearchParams(window.location.search);

	const now = new Date();
	const month = now.getMonth() + 1;
	const day = now.getDate();

	// Pride Month: June 1st - 30th
	const isPrideMonth = month === 6;

	// Transgender Day of Visibility: March 31st
	// Transgender Day of Remembrance: November 20th
	const isTransDay =
		(month === 3 && day === 31) ||
		(month === 11 && day === 20);

	if (queryParameters.has("rainbow") || isPrideMonth) {
		document.documentElement.classList.add("rainbowify");
	} else if (queryParameters.has("trans") || isTransDay) {
		document.documentElement.classList.add("transify");
	}
}, { once: true });
