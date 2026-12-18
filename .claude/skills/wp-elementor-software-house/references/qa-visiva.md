# QA visiva contro Figma

Obbligatoria nelle fasi 3, 4, 5 e 6, dopo ogni sezione o template costruito e **dopo** la verifica numerica di `references/figma-precisione.md` §6. Una sezione non è "fatta" finché non supera entrambe.

Questa QA controlla l'insieme (allineamenti, a capo, immagini, comportamento responsive). **Non si usano gli screenshot per ricavare o correggere valori**: se una differenza visiva fa sospettare un valore sbagliato, rileggi il valore con `get_design_context` e confrontalo con quello salvato.

## Preparazione (una volta per progetto)

- Verifica che Playwright sia disponibile: `npx playwright --version`. Se manca il browser: `npx playwright install chromium`.
- Annota in `PROJECT_STATE.md`, per ogni pagina/template, il `nodeId` Figma dei frame Desktop, Tablet (se esiste) e Mobile.
- Crea la cartella `qa/` nella root del progetto (aggiungila a `.gitignore` del progetto).

## Il ciclo

1. **Riferimento Figma.** Lo screenshot restituito da `get_design_context` (o `get_screenshot` sul frame della sezione, con `maxDimension` adeguato) per ogni viewport disponibile. Salva o annota le immagini come `qa/<pagina>-figma-<viewport>.png`.
2. **Anteprima.** `elementor-create-preview-link` sul `post_id` (per un site part l'anteprima lo mostra nella sua posizione).
3. **Screenshot del sito.** `bash <skill>/scripts/qa-screenshots.sh "<url-anteprima>" qa/<pagina>` → produce `qa/<pagina>-desktop.png` (1440 px), `-tablet.png` (768 px), `-mobile.png` (375 px). Se Playwright non è utilizzabile, usa un browser MCP disponibile alle stesse larghezze.
4. **Confronto.** Apri a coppie screenshot Figma e screenshot del sito (strumento Read sulle immagini) e controlla, in quest'ordine:
   - struttura e ordine dei blocchi;
   - allineamenti, larghezze dei container, colonne della griglia;
   - spaziature verticali tra sezioni ed elementi;
   - tipografia: dimensione, peso, interlinea, a capo dei titoli;
   - colori, sfondi, bordi, raggi, ombre;
   - immagini: proporzioni, ritagli, posizione;
   - mobile: niente overflow orizzontale, target touch ≥ 44 px, menu funzionante.
5. **Correzione.** Individua la causa nei dati: rileggi il nodo con `get_design_context`, confronta con la scheda e con quanto salvato (`elementor-get-page-structure`), poi correggi con `elementor-manage-elements` usando gli ID del `resolved_xml` più recente. Se la differenza riguarda un token, correggi la variabile o la classe globale, non il singolo elemento.
6. **Ripeti** dal punto 2 finché non restano differenze rilevanti. Massimo 3 giri: oltre, annota le differenze residue in `PROJECT_STATE.md` e chiedi all'utente se accettarle.

## Criterio di superamento

- Stessa struttura e ordine dei blocchi su tutti i viewport.
- Valori CSS identici alla scheda (verifica numerica già superata).
- Nessuna differenza visibile di struttura, colore o font; piccole differenze di resa (antialiasing, rendering dei font del browser) sono accettabili.
- Nessun overflow orizzontale a 375 px.
- Per i viewport dedotti (non presenti in Figma): layout coerente con Desktop e Mobile, scelta annotata.

## Riepilogo da riportare

Per ogni sezione: viewport verificati, giri fatti, differenze residue accettate. Aggiorna `PROJECT_STATE.md`.
