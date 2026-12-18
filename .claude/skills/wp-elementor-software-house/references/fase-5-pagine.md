# Fase 5 · Costruzione pagine

Agente: `@elementor-frontend-builder`. Si può parallelizzare: le pagine sono indipendenti una volta pronti header, footer e componenti.

## Per ogni pagina
1. `elementor-create-page` (se non esiste) e annota il `post_id`.
2. **Specifiche**: `get_design_context` su ogni sezione della pagina (Desktop e Mobile, figli in parallelo se la risposta è parziale) e schede in `figma-specs/<pagina>/`. Asset Figma caricati nella Media Library; `elementor-list-assets` per gli ID.
3. **Una `elementor-build-composition` per sezione**, dall'alto in basso, usando **solo** i valori della scheda:
   - componenti dove esistono (`<e-component>` con `overrides`);
   - variabili e classi globali, stili inline minimi;
   - breakpoint e stati inline nello `style`;
   - tag semantici impostati nei container (`section`, `article`, `aside`…); un solo H1 per pagina.
4. Titolo SEO, slug e impostazioni di pagina con `elementor-update-page-settings`.
5. **Verifica numerica** contro la scheda, poi **QA visiva** sezione per sezione (`references/qa-visiva.md`).
6. Annota in `PROJECT_STATE.md`: pagina completata, giri di QA, differenze accettate.

## Fatto quando
Tutte le pagine della roadmap superano la QA visiva sui tre viewport.
