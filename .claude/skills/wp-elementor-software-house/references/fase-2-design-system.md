# Fase 2 · Design System → variabili e classi globali

Agente: `@design-system-architect`. **Punto di approvazione a fine fase.**

## 1. Estrazione da Figma (valori esatti)
Prima leggi `references/figma-precisione.md` e carica la skill `figma-design-to-code`.
- `get_variable_defs` su **ogni** frame principale (Desktop e Mobile di ogni pagina) e sulla pagina stili: unisci i risultati in un unico elenco di variabili con nome Figma e valore.
- `get_design_context` sulla pagina stili e sui componenti (bottoni, card, input) per gli stili testo completi (famiglia, peso, size, line-height, letter-spacing), raggi, bordi e ombre.
- Se il file non usa variabili Figma, raccogli i valori dai nodi con `get_design_context` e costruisci l'elenco dei valori distinti realmente usati: nessun valore viene "normalizzato" (es. 15px non diventa 16px) senza conferma dell'utente.
- Salva l'elenco completo in `figma-specs/_tokens.md`: nome Figma → valore esatto → etichetta Elementor.
- Raggruppa: colori (primary, secondary, text, accent, neutral, stati), tipografia (H1–H6, body, caption, button: famiglia, peso, dimensione, interlinea, spaziatura lettere), spaziature, larghezze container, raggi, ombre.

## 2. Breakpoint e valori fluidi
- Allinea i breakpoint Elementor ai frame (es. mobile ≤ 767, tablet ≤ 1024).
- Per dimensioni che cambiano tra Desktop e Mobile usa `clamp()` con **minimo e massimo uguali ai valori Figma Mobile e Desktop** (es. titolo 32px mobile → 56px desktop: `clamp(32px, …, 56px)`). Se il Tablet manca, deducilo e annota. Se Figma ha un valore Tablet, deve risultare esatto a 768px.

## 3. Scrittura nel kit (in blocco)
1. **Variabili v4** con `elementor-manage-global-variable` (fino a 50 operazioni per chiamata): `global-color-variable`, `global-font-variable`, `global-size-variable`. Etichette brevi e coerenti (`color-primary`, `font-heading`, `space-md`, `radius-md`).
2. **Classi globali** con `elementor-manage-classes` per gli stili tipografici e i pattern ricorrenti (`text-h1`…`text-caption`, `btn-primary`, `btn-secondary`, `section-padding`, `container-narrow`), usando `var(--etichetta)` e i breakpoint `@media(--mobile)`.
3. **Kit di sistema** con `angie-update-elementor-kit` (dopo `angie-get-elementor-kit-schema`): colori e tipografia di sistema, larghezza container, breakpoint. Serve per i widget v3 e per coerenza del pannello.
4. **Specchio CSS**: aggiorna `assets/css/design-tokens.css` del child theme con gli stessi nomi.

## 4. Verifica e approvazione
- Rileggi `elementor://global-variables` e `elementor://global-classes` per confermare.
- Confronta voce per voce `figma-specs/_tokens.md` con le variabili lette dal kit: valori identici, nessun token mancante.
- Presenta una tabella token (nome Figma, valore, etichetta Elementor) e le classi create, con le eventuali deduzioni, i valori "fuori sistema" e le azioni manuali.
- Chiedi l'approvazione prima della Fase 3: ogni modifica successiva ai token si propaga su tutto il sito.

## Fatto quando
Ogni colore, font e spaziatura usati nei frame ha una variabile; esistono le classi tipografiche e dei bottoni; il CSS dei token è allineato; l'utente ha approvato.
