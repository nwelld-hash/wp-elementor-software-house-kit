# Fase 3 · Theme Builder

Agente: `@elementor-frontend-builder`. Prima leggi `references/mcp-tools.md` e chiama `elementor-get-widget-schemas` una volta per tutti i tipi che userai (container, heading, paragraph, button, image, svg, nav-menu…).

## Passi
1. `elementor-list-site-parts`: riusa header/footer esistenti o creali con `elementor-manage-site-parts`; annota i `post_id` in `PROJECT_STATE.md`.
2. **Specifiche**: per header, footer e 404, `get_design_context` sui frame Desktop e Mobile e scheda in `figma-specs/theme/` (vedi `references/figma-precisione.md` §3). Asset (logo, icone) scaricati da Figma e caricati nella Media Library.
3. **Header / Navbar**: una `elementor-build-composition` per l'intera struttura (logo, menu, CTA), con menu mobile/offcanvas e varianti `@media(--tablet)`/`@media(--mobile)` già nello `style`. Comportamento sticky dal pannello o da `custom-interactions.js` (classe `is-scrolled`).
4. **Footer**: colonne, link legali/cookie, copyright dinamico (dynamic tag dell'anno).
5. **Template di sistema**: 404; Single/Archive collegati ai CPT Pods se previsti dalla roadmap.
6. Condizioni di visualizzazione (intero sito, singoli CPT…) con `elementor-manage-site-parts`; se non impostabili, `[AZIONE MANUALE RICHIESTA]`.
7. **Verifica numerica** contro la scheda, poi **QA visiva** su ogni template (`references/qa-visiva.md`). Per header e footer controlla soprattutto il menu mobile.

## Fatto quando
Header, footer e 404 superano la QA visiva sui tre viewport, condizioni attive, ID annotati.
