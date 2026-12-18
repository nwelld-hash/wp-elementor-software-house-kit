# Modalità WORKALONE

Modalità autonoma per fare il "lavoro grosso": Claude procede da solo sulla roadmap, non si ferma per le domande (le mette da parte) e alla fine consegna una lista unica di domande, ipotesi e azioni manuali. Si attiva con `/workalone` o scrivendo "workalone".

## Prerequisiti

- `PROJECT_STATE.md` con roadmap approvata (Fase 0 completata). Se manca, **non** entrare in workalone: esegui la Fase 0 normalmente e spiega perché.
- Idealmente Design System approvato (fine Fase 2). Se non lo è, puoi completare la Fase 2, ma la sua approvazione diventa la prima voce di `WORKALONE_QUESTIONS.md`.
- Hook installati (`.claude/settings.json` dal kit): servono per proseguire in automatico, bloccare le operazioni irreversibili e inviare le notifiche. Se mancano, lavora comunque ma avvisa l'utente all'avvio che non riceverà notifiche.

## Avvio

1. Crea la cartella `.workalone/` nella root del progetto e i file:
   - `.workalone/active` (contenuto: data e ora di avvio);
   - `.workalone/status` con il testo `running`.
2. Crea o riapri `WORKALONE_QUESTIONS.md` (struttura sotto).
3. Leggi `PROJECT_STATE.md` e costruisci la **coda di lavoro**: tutte le attività rimanenti della roadmap, in ordine di fase, spezzate in unità piccole (una sezione, un template, un componente, una pagina). Scrivila in `PROJECT_STATE.md` sotto "Coda workalone".
4. Scrivi all'utente una sola riga: quante unità ci sono in coda e da quale parti. Poi inizia senza attendere risposta.

## Ciclo di lavoro

Per ogni unità della coda:
1. Esegui l'unità seguendo il file della fase e **tutte** le regole della skill: valori esatti da Figma (`references/figma-precisione.md`), scheda specifiche, verifica numerica, QA visiva.
2. Se ti serve qualcosa che non hai, **non fermarti e non chiedere**:
   - se puoi procedere con un'ipotesi ragionevole e reversibile (segnaposto, layout dedotto), procedi e registrala come **Ipotesi**;
   - se non puoi procedere, registra la **Domanda**, marca l'unità come *bloccata* nella coda e passa alla successiva sbloccata.
3. A unità finita: aggiorna `PROJECT_STATE.md` (unità completata, ID creati, esito verifiche) e fai un commit locale nel child theme se hai toccato codice. È il punto di salvataggio: se la sessione si interrompe, si riparte da qui.
4. Passa alla prossima unità sbloccata.

Non annunciare ogni passo: niente narrazione tra un'unità e l'altra. L'avanzamento si legge in `PROJECT_STATE.md`.

## Cosa NON si fa mai in workalone

Queste operazioni si preparano (descritte in `WORKALONE_QUESTIONS.md` con i passi esatti) ma non si eseguono. L'hook `workalone-guard.sh` le blocca comunque:
- pubblicare documenti Elementor (`elementor-publish-document`): le modifiche MCP su pagine già pubblicate restano in bozza finché l'utente non pubblica;
- ripristinare revisioni, cancellare contenuti, submission, snippet, plugin o temi;
- eseguire PHP arbitrario o pubblicare snippet;
- `git push`, `git reset --hard`, `rm -rf`, `wp search-replace` (salvo `--dry-run`), `wp db import/reset`;
- migrazione e qualsiasi azione della Fase 8;
- modificare token del Design System già approvati (proponi la modifica come domanda).

Le azioni nel pannello WordPress che non si possono fare via MCP diventano voci **Azione manuale**.

## Quando fermarsi

Fermati (e solo allora) quando vale una di queste condizioni:
- la coda è vuota;
- tutte le unità rimaste sono bloccate da domande;
- un server MCP fallisce 3 volte di fila sulla stessa operazione (registralo come domanda: "server X non risponde").

Prima di fermarti:
1. Scrivi il **Riepilogo** in cima a `WORKALONE_QUESTIONS.md`.
2. Ordina domande e ipotesi per importanza (prima ciò che blocca più unità).
3. Aggiorna `PROJECT_STATE.md`.
4. Scrivi `done` in `.workalone/status`.
5. Rispondi all'utente con 3–5 righe: unità completate, unità bloccate, numero di domande, dove leggerle.

Se non scrivi `done`, l'hook di stop ti rimanda al lavoro con il messaggio "Workalone attivo". In quel caso riprendi dalla prossima unità sbloccata; se davvero non ce ne sono, esegui i passi qui sopra.

## Ripresa dopo un'interruzione

Se la sessione si è fermata per il limite di utilizzo o un errore (l'utente riceve la notifica "interrotto"), al successivo `/workalone`:
- se `.workalone/active` esiste e `status` è `running`, riprendi dalla coda in `PROJECT_STATE.md` senza ricrearla;
- controlla che l'ultima unità "in corso" sia stata davvero completata (verifica numerica) prima di passare oltre.

## Uscita

`/workalone stop` o "esci da workalone": scrivi `done` in `.workalone/status`, rinomina `.workalone/active` in `.workalone/last-run`, aggiorna il riepilogo e torna alla modalità normale (con i punti di approvazione della regola 10).

## Struttura di WORKALONE_QUESTIONS.md

```markdown
# Workalone — <data avvio> → <data fine>

## Riepilogo
- Completate: 14 unità (Fase 3 completa, Fase 4: 5/6 componenti, Fase 5: Home, Chi siamo)
- Bloccate: 3 unità (Contatti, Servizi, componente Form)
- Da rivedere: 4 ipotesi · 2 azioni manuali · 1 operazione da autorizzare

## Domande (bloccano lavoro)
- [ ] D1 · Contatti — Manca il frame Mobile della pagina Contatti (nodo Desktop 45:120). Lo fornisci o lo deduco? · blocca: Contatti

## Ipotesi (fatte per non fermarmi, da confermare)
- [ ] I1 · Home/Hero — Tablet assente in Figma: padding 64px 40px dedotto tra Desktop (96/64) e Mobile (48/20).

## Valori fuori sistema
- [ ] V1 · Chi siamo/Team — gap 28px non corrisponde a nessun token (space-md = 24px). Usato 28px esatto.

## Azioni manuali
- [ ] M1 · Impostazioni > Lettura: impostare "Home" come pagina iniziale.

## Operazioni da autorizzare
- [ ] A1 · Pubblicare le pagine Home e Chi siamo (ID 12, 15) con elementor-publish-document.
```

Ogni voce: ID, dove (pagina/sezione/nodo Figma), cosa serve, cosa blocca. Domande chiuse e precise, con la tua proposta quando ne hai una.
