# Fase 1 · Setup ambiente & plugin

Agenti: `@wp-backend-engineer` + `@devops-release-manager`. Nessuna approvazione intermedia: a fine fase riporta un riepilogo.

## Passi

1. **Connessioni MCP.** Se in Fase 0 un server non rispondeva: verifica `.mcp.json` (genera da `assets/mcp.json.example` se manca), plugin MCP attivo sul sito, Application Password. Per Figma, autorizzazione dell'account al primo uso.
2. **Comandi per l'ambiente.**
   - LocalWP: WP-CLI dalla shell del sito (*Open site shell*), file in `~/Local Sites/<sito>/app/public`.
   - Online: WP-CLI via SSH se disponibile; altrimenti MCP o `[AZIONE MANUALE RICHIESTA]` dal pannello.
3. **Tema.** Installa e attiva Hello Elementor e il child theme (`scripts/install.sh <progetto> <root-wordpress>` se non è già presente). Esempio WP-CLI:
   ```bash
   wp theme install hello-elementor
   wp theme activate hello-elementor-child
   ```
4. **Plugin.** Installa/attiva solo quelli concordati in Fase 0 (`wp plugin install <slug> --activate`). Elementor Pro richiede il pacchetto e la licenza: se non è installato è un'azione manuale.
5. **Experiment Elementor.** Con `elementor-manage-experiments` attiva quelli necessari al flusso v4 (variabili, classi, componenti, atomic elements) e all'ottimizzazione (DOM e caricamento asset), se non già attivi.
6. **Impostazioni base.** Permalink `/%postname%/`, lingua, fuso orario, *Scoraggia i motori di ricerca* attivo durante lo sviluppo.
7. **Git.** Nel child theme: `git init`, `.gitignore`, primo commit, remote GitHub/GitLab se richiesto.
8. **QA visiva.** Verifica che Playwright funzioni (`references/qa-visiva.md`, Preparazione).

## Fatto quando

Server MCP raggiungibili, tema e plugin attivi, experiment impostati, repository inizializzato, `PROJECT_STATE.md` aggiornato.
