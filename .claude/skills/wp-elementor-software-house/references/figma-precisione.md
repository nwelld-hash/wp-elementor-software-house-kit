# Figma: valori esatti, mai stimati

Regola assoluta: **ogni valore usato in Elementor (dimensioni, spaziature, font, colori, raggi, ombre, larghezze) viene letto dai dati del server MCP Figma.** Gli screenshot non si usano mai per ricavare, misurare o stimare un valore: servono solo come riferimento visivo e per la QA finale.

Leggi questo file prima di qualsiasi chiamata Figma (fasi 0, 2, 3, 4, 5).

## 1. Prerequisiti di ogni sessione Figma

1. **Skill Figma.** Prima della prima `get_design_context` carica la skill `figma-design-to-code`: il comando `/figma-design-to-code` se il plugin Figma è installato, altrimenti la risorsa MCP `skill://figma/figma-design-to-code/SKILL.md` del server `figma`. Le sue regole valgono insieme a queste; dove Elementor richiede un adattamento, prevale questo file.
2. **Sessione.** Appena conosci il `fileKey`, chiama `create_session` (descrizione: obiettivo e output, senza ID). Passa il `sessionId` restituito a ogni chiamata successiva.
3. **`skillNames`.** In ogni `get_design_context` passa `skillNames: "figma-design-to-code"` (o `"resource:figma-design-to-code"` se la skill è stata letta dalla risorsa MCP).
4. **URL → ID.** Da `figma.com/design/<fileKey>/<nome>?node-id=12-345` → `fileKey`, `nodeId: "12:345"`. Per un branch usa il `branchKey` come `fileKey`. Mai ID inventati: se manca `node-id`, usa `get_metadata` senza `nodeId` per elencare le pagine, poi scendi.

## 2. Quale strumento per quale dato

| Dato | Strumento | Note |
|---|---|---|
| Struttura di pagine e frame, ID dei nodi, larghezza dei frame | `get_metadata` | Solo panoramica: non usarlo per stili |
| Token (variabili colore, font, size, spacing) e loro nomi | `get_variable_defs` | Su ogni frame principale e sulla pagina stili |
| Valori esatti di una sezione: auto layout, padding, gap, dimensioni, tipografia, colori, raggi, ombre, variabili collegate, asset | `get_design_context` | Strumento principale; richiedi sempre lo screenshot nella stessa chiamata |
| Immagine di riferimento per la QA | `get_screenshot` (o quello incluso in `get_design_context`) | Mai per misurare |

**Risposta "sparse".** Se `get_design_context` segnala una risposta parziale o troppo grande, non usarla per costruire: prendi gli ID dei figli visibili e chiedi `get_design_context` su tutti in parallelo nello stesso turno. Per risultati grandi da filtrare usa `_save_result_to_file: true` e cerca nel file (grep/jq) invece di leggerlo tutto.

## 3. Scheda specifiche per sezione (prima di costruire)

Per ogni sezione o componente, prima di qualsiasi `build-composition`, salva nel progetto `figma-specs/<pagina>/<sezione>.md` con i valori **trascritti esattamente** da `get_design_context`, per ogni viewport disponibile:

```
Sezione: Hero — nodo Desktop 12:345 · Tablet — (dedotto) · Mobile 12:890
Container: flex column · gap 24px · padding 96px 64px · max-width 1200px · align center
Titolo:    Inter 700 · 56px / 64px · letter-spacing -1.12px · color var(color-text) #1A1A1A
Testo:     Inter 400 · 18px / 28px · color var(color-text-muted) #5C5C5C
Bottone:   padding 16px 32px · radius 8px · bg var(color-primary) #0055FF · Inter 600 16px/24px
Immagine:  asset "hero.webp" · 560×420 · radius 16px · object-fit cover
Mobile:    container padding 48px 20px · gap 16px · titolo 32px / 40px
```

Regole di trascrizione:
- **Copia, non arrotondare.** 18px resta 18px, 1.12px resta 1.12px, `#1A1A1A` resta `#1A1A1A`. Line-height in px se Figma la dà in px.
- **Variabile prima del valore.** Se il nodo è collegato a una variabile Figma, annota il nome della variabile e il valore; in Elementor usi la variabile globale corrispondente creata in Fase 2.
- **Valore senza variabile.** Se un valore non corrisponde a nessun token, non sostituirlo col token più vicino: usalo esatto e segnalalo nella scheda come "fuori sistema", da far confermare all'utente a fine sezione.
- **Valore mancante o "mixed".** Interroga il nodo figlio specifico. Se il dato resta assente, chiedi all'utente: non dedurlo dall'immagine.
- **Unità.** Mantieni i px di Figma. Converti in rem solo con la formula esatta `px / 16` quando la Fase 2 lo ha stabilito. `clamp()` solo tra valori reali Desktop e Mobile (o dedotti e annotati), mai inventati.

## 4. Da auto layout Figma a Elementor

| Figma | Elementor (`style` della composizione) |
|---|---|
| Auto layout verticale / orizzontale | `display: flex; flex-direction: column` / `row` |
| Wrap | `flex-wrap: wrap` |
| Spacing between items | `gap: <valore>` (un solo valore) |
| Padding | `padding: <top> <right> <bottom> <left>` esatti |
| Align / justify | `align-items`, `justify-content` corrispondenti |
| Fill container | `flex: 1` (in un flex) o `width: 100%` |
| Hug contents | larghezza automatica (nessuna width) |
| Fixed | `width: <valore>px` o `max-width` se il layout deve restringersi |
| Grid / colonne ripetute | `e-grid` con `grid-template-columns` dei valori Figma |
| Corner radius / stroke / effects | `border-radius`, `border`, `box-shadow` con i valori letterali |

Il posizionamento assoluto di Figma si traduce in layout flex/grid, salvo elementi davvero sovrapposti (badge, decorazioni).

## 5. Asset

- Usa gli asset restituiti da `get_design_context` (URL di download): scaricali, caricali nella Media Library (`elementor-request-media-upload` / `elementor-upload-media`) e usali per ID nella stessa posizione del design.
- Mai ridisegnare, sostituire o ricavare un asset dallo screenshot. Icone: `elementor-find-icons` solo se l'icona Figma è un'icona standard identica; altrimenti carica l'SVG di Figma.
- Rispetta dimensioni e proporzioni dell'asset (non forzare 100% × 100%).

## 6. Verifica numerica (prima della QA visiva)

Dopo ogni `build-composition`:
1. `elementor-get-page-structure` con `include_content: true` sull'ID della sezione.
2. Confronta ogni valore CSS salvato con la scheda `figma-specs`: padding, gap, dimensioni, font, colori, raggi devono **coincidere esattamente** (o puntare alla variabile giusta).
3. Correggi le differenze con `elementor-manage-elements` (ID dal `resolved_xml` più recente).
4. Solo dopo, QA visiva (`references/qa-visiva.md`) per controllare il risultato d'insieme: allineamenti, a capo, immagini.

Se hai dovuto correggere o aggirare un dato restituito da Figma, a fine sezione chiama `send_feedback` del server `figma` con una frase sul problema e sulla soluzione.
