// Interazioni custom leggere (vanilla JS, nessuna dipendenza).
document.addEventListener('DOMContentLoaded', () => {
	// Aggiunge classe all'header quando la pagina scorre (per stili sticky).
	const header = document.querySelector('.site-header, [data-elementor-type="header"]');
	if (!header) return;
	const onScroll = () => header.classList.toggle('is-scrolled', window.scrollY > 10);
	onScroll();
	window.addEventListener('scroll', onScroll, { passive: true });
});
