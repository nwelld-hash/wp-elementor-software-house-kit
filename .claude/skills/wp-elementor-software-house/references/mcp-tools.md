# Strumenti MCP: cosa usare e come

## Nomi degli strumenti

Gli strumenti Elementor sono esposti dal plugin MCP del sito (Elementor MCP / Angie + WordPress MCP Adapter). In Claude Code il nome completo è `mcp__<nome-server>__<strumento>`, dove `<nome-server>` è la chiave del sito in `.mcp.json` (es. `mcp__foce-elementor__elementor-build-composition`). In questo documento gli strumenti sono indicati con il nome breve (`elementor-build-composition`). Se non li vedi, cercali per parola chiave (es. "build-composition") prima di concludere che non ci sono.

Figma: server `figma` (remoto o Dev Mode locale), strumenti `create_session`, `get_metadata`, `get_variable_defs`, `get_design_context`, `get_screenshot`, `send_feedback`. Regole d'uso e precisione dei valori in `references/figma-precisione.md`: i valori si leggono da `get_variable_defs` e `get_design_context`, mai dagli screenshot.

## Mappa per fase

| Fase | Lettura | Scrittura |
|---|---|---|
| 0 Discovery | Figma `create_session`, `get_metadata`; `core-get-site-info`, `core-get-environment-info`, `elementor-get-license-status`, `elementor-get-system-info`, `elementor-list-experiments`, `elementor-list-site-parts`, `elementor-list-components`, `angie-get-elementor-kit`, risorse `elementor://global-variables` e `elementor://global-classes` | — |
| 1 Setup | `elementor-get-system-info`, `elementor-list-experiments` | `elementor-manage-experiments`, WP-CLI per plugin/tema |
| 2 Design System | Figma `get_variable_defs` (tutti i frame principali), `get_design_context` (pagina stili e componenti); `angie-get-elementor-kit-schema` | `elementor-manage-global-variable` (bulk ≤ 50), `elementor-manage-classes` (bulk ≤ 50), `angie-update-elementor-kit` (colori/tipografia di sistema, layout, breakpoint) |
| 3 Theme Builder | `elementor-list-site-parts` | `elementor-manage-site-parts` (crea header/footer/404/single/archive e ottieni il `post_id`), poi `elementor-build-composition` su quel `post_id` |
| 4 Componenti | `elementor-list-components` | `elementor-manage-component` (create con `xml_structure` + `overridable_props`) |
| 3–5 Specifiche | Figma `get_design_context` per sezione (figli in parallelo se la risposta è parziale) → scheda `figma-specs/` | `elementor-request-media-upload`, `elementor-upload-media` per gli asset Figma |
| 5 Pagine | `elementor-list-assets`, `elementor-find-icons` | `elementor-create-page`, `elementor-build-composition`, `elementor-update-page-settings` |
| 3–6 Verifica | `elementor-get-page-structure` con `include_content: true` (confronto numerico con la scheda), `elementor-create-preview-link` (QA visiva) | `elementor-manage-elements` (solo correzioni puntuali) |
| 7 Audit | `elementor-agent-ready-scan`, `elementor-webmcp-read-page-content`, strumenti del plugin SEO (es. Yoast) | `elementor-enable-agent-ready`, strumenti del plugin SEO |
| Pubblicazione documenti | — | `elementor-publish-document`, `elementor-clear-cache` |

## Regole di efficienza

1. **Schema una volta sola.** Prima di costruire, chiama `elementor-get-widget-schemas` con *tutti* i tipi che userai nella fase (inclusi `e-div-block`, `e-flexbox`, `e-grid`) in un'unica chiamata. Salva in `PROJECT_STATE.md` le note utili (prop principali, `default_styles`) per non rileggerli.
2. **Una sezione = una chiamata.** Con `elementor-build-composition` costruisci l'intera sezione (container, testi, immagini, bottoni) in un solo `xml_structure`, con `element_config`, `style` e `classes` mappati per `configuration-id`. Usa `configuration-id` leggibili: diventano i nomi dei layer nel pannello Struttura.
3. **Responsive e stati inline.** Scrivi hover/focus (`&:hover { }`) e breakpoint (`@media(--tablet) { }`, `@media(--mobile) { }`) direttamente nello `style` della composizione: evita chiamate di correzione successive.
4. **`dry_run` per sezioni complesse.** Su strutture annidate (tab, accordion, slider) valida prima con `dry_run: true`, poi salva.
5. **Variabili e classi prima delle pagine.** Negli stili usa `var(--etichetta)` delle variabili globali e attacca le classi globali via `classes`. Solo le variabili elencate in `elementor://global-variables` sono valide.
6. **Bulk.** Variabili e classi: fino a 50 operazioni per chiamata. Raggruppale.
7. **Avvisi ≠ errori.** Se `build-composition` restituisce warning (prop sconosciuta, classe inesistente, CSS non convertito), correggi solo quel campo con `elementor-manage-elements`. Non ricostruire la sezione.
8. **Conflitti di scrittura.** Dopo una `build-composition`, per le correzioni usa **solo** gli ID del `resolved_xml` di quella risposta. ID presi da una `get-page-structure` precedente sovrascrivono il lavoro appena salvato.
9. **Site part.** Header, footer, 404, single e archive sono documenti separati: prima `elementor-list-site-parts` / `elementor-manage-site-parts` per il `post_id`, poi costruisci lì.
10. **Contenuti ripetuti.** Per elenchi di elementi con la stessa struttura (eventi, servizi, articoli) usa un template single/loop con dynamic tags e CPT Pods, non N pagine duplicate.
11. **Immagini e icone reali.** Prima di un `e-image` chiama `elementor-list-assets` (dimensioni e `srcset` corretti); per le icone `elementor-find-icons`. Se mancano asset, elenca all'utente cosa caricare.
12. **Link di anteprima.** L'`url` di `elementor-create-preview-link` serve solo per la tua verifica; all'utente dai l'`edit_url`.

## Parallelizzazione

Le chiamate di sola lettura indipendenti (es. le letture della Fase 0) vanno fatte tutte nello stesso turno.
