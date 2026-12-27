document.addEventListener("click", (event) => {
    const link = event.target.closest("a[data-book-event]");
    if (!link || typeof window.gtag !== "function") {
        return;
    }

    window.gtag("event", link.dataset.bookEvent, {
        page_location: window.location.origin + window.location.pathname,
    });
});
