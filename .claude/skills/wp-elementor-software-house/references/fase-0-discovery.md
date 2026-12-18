# Fase 0 · Discovery automatica + roadmap

Obiettivo: arrivare alla roadmap facendo all'utente **il minor numero di domande possibile**. Prima si rileva, poi si chiede solo ciò che manca.

## 1. Riprendi o inizia

Se esiste `PROJECT_STATE.md`, leggilo: se la roadmap è già approvata, riprendi dalla fase corrente e salta il resto di questo file.

## 2. Rilevamento automatico (tutte le letture nello stesso turno)

**Progetto locale**
- `.mcp.json`: quali server ci sono (siti Elementor, `figma`), URL del sito.
- Ambiente: se l'URL termina in `.local` o esiste `~/Local Sites/<sito>/app/public`, è **LocalWP**; annota il percorso. Altrimenti è online/staging.
- Child theme: esiste `wp-content/themes/hello-elementor-child`? È un repository Git? Ha un remote?
- WP-CLI disponibile? (`wp --info`, oppure shell del sito LocalWP)

**Sito (via MCP)**
- `core-get-site-info`, `core-get-environment-info`: nome, URL, lingua, versioni WP/PHP.
- `elementor-get-license-status`: Elementor Pro attivo e licenza valida?
- `elementor-get-system-info`: versione Elementor, tema attivo, plugin attivi.
- `elementor-list-experiments`: stato delle funzioni v4 (atomic elements, variabili, classi, componenti).
- `elementor-list-site-parts`: header/footer/404 già esistenti.
- `elementor-list-components`, risorse `elementor://global-variables` e `elementor://global-classes`: c'è già un Design System nel kit?

**Figma** (prima leggi `references/figma-precisione.md`)
- Se l'utente ha già dato un link: `create_session` con il `fileKey`, poi `get_metadata` senza `nodeId` per le pagine e con il `nodeId` della pagina per i frame. Riconosci i frame per viewport dai nomi e dalla larghezza esatta restituita (es. 1440, 768, 375) e la pagina con stili/variabili.
- Controlla con `get_variable_defs` su un frame principale se il file usa variabili Figma: se non le usa, avvisa l'utente che i token verranno ricavati dai valori dei nodi e potrebbero servire conferme.

Se un server MCP non risponde, annotalo: diventa il primo punto della Fase 1.

## 3. Mostra cosa hai trovato e chiedi solo il resto

Presenta un riepilogo compatto (ambiente, versioni, licenza Pro, plugin, tema, Design System esistente, frame Figma riconosciuti), poi chiedi **in un unico messaggio** solo le voci non rilevate, tra queste:

1. **Figma**: link al file (se manca) e conferma della mappatura frame → pagine/viewport.
2. **Pagine da realizzare** e loro priorità (se non deducibili dai frame).
3. **Plugin aggiuntivi** da installare oltre a quelli già attivi (es. Pods, Complianz/Cookiebot, Rank Math/Yoast, WP Rocket/LiteSpeed, SMTP).
4. **Git**: GitHub o GitLab per il child theme, se non c'è già un remote.
5. **Contenuti**: testi e immagini definitivi sono in Figma o vanno inseriti segnaposto?

Se lo strumento per domande a scelta multipla è disponibile, usalo.

## 4. Roadmap

Con le risposte, scrivi in `PROJECT_STATE.md`:
- dati rilevati e risposte;
- mappatura pagine → nodi Figma per viewport;
- roadmap per fasi: cosa si fa via MCP, cosa via codice, cosa richiederà azione manuale (in base a licenza, experiment e plugin rilevati);
- stima di massima delle sezioni per pagina.

Chiedi: *"Approvi questo piano per avviare la Fase 1?"* — è l'unico punto di approvazione generale; dopo si procede secondo la regola 10 di `SKILL.md`.
