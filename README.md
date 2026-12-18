# WP Elementor Software House Kit

Una skill per **Claude Code** che lavora come una piccola software house: ti accompagna dal **design su Figma** al **sito WordPress con Elementor Pro pubblicato online**, passando per Design System, componenti, pagine, ottimizzazione responsive, **SEO**, **GEO** (Generative Engine Optimization) e **accessibilità WCAG 2.1 AA**.

Il lavoro è suddiviso in fasi con approvazione a ogni passaggio. Ogni fase è affidata a un sub-agent specializzato, e il codice custom vive in un child theme modulare versionato su Git.

---

## Cosa contiene

| Componente | Descrizione |
|---|---|
| **Skill** `wp-elementor-software-house` | L'orchestratore: regole, workflow in 9 fasi (0–8), gestione dello stato del progetto |
| **5 sub-agent** | Specialisti delegati per ogni area di lavoro (vedi sotto) |
| **Child theme** `hello-elementor-child` | Scaffold modulare per Hello Elementor, pronto per Git |
| **`.mcp.json`** | Modello di configurazione per i server MCP `figma` e `wordpress` |
| **`install.sh`** | Script che installa tutto in un progetto con un comando |

### I sub-agent

| Agente | Ruolo |
|---|---|
| `@design-system-architect` | Estrae i token da Figma, deduce i breakpoint mancanti e configura le Variabili Globali di Elementor |
| `@elementor-frontend-builder` | Costruisce Theme Builder (header, footer, 404, single/archive), componenti riutilizzabili e pagine |
| `@wp-backend-engineer` | Child theme, plugin, CPT e campi Pods, hook PHP, enqueue degli asset, performance lato server |
| `@seo-geo-a11y-auditor` | Audit e correzioni SEO, dati strutturati JSON-LD, leggibilità per motori AI, WCAG 2.1 AA |
| `@devops-release-manager` | Ambiente (LocalWP o online), Git, migrazione e pubblicazione con checklist post-lancio |

---

## Requisiti

- [Claude Code](https://docs.claude.com/en/docs/claude-code/overview)
- WordPress con **Elementor** ed **Elementor Pro**, in locale (es. [LocalWP](https://localwp.com/)) o online
- Tema padre **Hello Elementor**
- Un file Figma con il Design System e i frame del sito (Desktop, Tablet, Mobile — il Tablet può mancare: viene dedotto)
- Server MCP per WordPress/Elementor e per Figma
- Node.js (per `npx`, usato dal server MCP WordPress)
- Facoltativi: WP-CLI, un repository GitHub o GitLab
- Per la QA visiva e gli audit: Playwright, Lighthouse e axe, eseguiti via `npx`

---

## Installazione

### 1. Clona il repository

```bash
git clone https://github.com/nwelld-hash/wp-elementor-software-house-kit.git
cd wp-elementor-software-house-kit
```

### 2. Installa con lo script

```bash
bash .claude/skills/wp-elementor-software-house/scripts/install.sh \
  <cartella-progetto> \
  <root-wordpress> \
  --global
```

| Argomento | Obbligatorio | Cosa fa |
|---|---|---|
| `<cartella-progetto>` | sì | Copia skill, agenti e comando `/workalone` in `<progetto>/.claude/`, crea `.mcp.json` se manca, unisce hook e permessi in `.claude/settings.json`, crea la configurazione delle notifiche |
| `<root-wordpress>` | no | Cartella che contiene `wp-content` (es. `~/Local Sites/mio-sito/app/public`): copia lì il child theme |
| `--global` | no | Installa skill, agenti e `/workalone` anche in `~/.claude/`, disponibili in tutti i progetti (gli hook di workalone restano per progetto) |

Lo script non sovrascrive mai un `.mcp.json` o un child theme già presenti.

Esempio con LocalWP:

```bash
bash .claude/skills/wp-elementor-software-house/scripts/install.sh \
  ~/Projects/mio-sito \
  ~/"Local Sites"/mio-sito/app/public \
  --global
```

### In alternativa: installazione manuale

```bash
# Skill e agenti (progetto)
cp -R .claude/skills/wp-elementor-software-house <progetto>/.claude/skills/
cp .claude/agents/*.md <progetto>/.claude/agents/

# Child theme
cp -R hello-elementor-child <root-wordpress>/wp-content/themes/
```

### 3. Configura i server MCP

Apri `.mcp.json` nella root del progetto e sostituisci i segnaposto:

```json
"WP_API_URL": "http://NOME-SITO.local/wp-json/mcp/mcp-adapter-default-server",
"WP_API_USERNAME": "UTENTE_ADMIN",
"WP_API_PASSWORD": "APPLICATION_PASSWORD"
```

- **Application Password**: in WordPress vai su *Utenti → Profilo → Application Passwords* e generane una.
- **`WP_API_URL`**: il percorso dell'endpoint dipende dal plugin MCP installato sul sito; verificalo nelle sue impostazioni.
- **Figma**: al primo utilizzo Claude Code ti chiederà di autorizzare l'accesso al tuo account Figma.

> ⚠️ `.mcp.json` contiene credenziali: è già escluso dal repository tramite `.gitignore`. Non rimuoverlo da lì.

---

## Utilizzo

Apri Claude Code nella cartella del progetto e chiedi:

```
Avvia la skill wp-elementor-software-house
```

La skill parte dalla **Fase 0**: rileva da sola ambiente, versioni, licenza Pro, plugin, Design System esistente e frame Figma, poi ti chiede in un solo messaggio solo ciò che non ha trovato e propone una roadmap da approvare.

**Precisione da Figma**: tutti i valori (px, font, interlinea, colori, raggi, ombre) vengono letti dal server MCP Figma con `get_variable_defs` e `get_design_context` e trascritti esatti in una scheda per sezione (`figma-specs/`), senza arrotondamenti e senza stime da screenshot. Dopo la costruzione, i valori salvati in Elementor vengono confrontati numericamente con la scheda. La skill usa anche la skill Figma `figma-design-to-code`.

Ogni sezione costruita passa poi una **QA visiva**: screenshot dell'anteprima a 1440, 768 e 375 px confrontati con i frame Figma, con correzione delle differenze. Per gli screenshot serve Playwright (`npx playwright install chromium` la prima volta).

### Le fasi

| Fase | Cosa succede | Agenti |
|---|---|---|
| **0 · Discovery** | Mini-wizard e roadmap del progetto | Orchestratore |
| **1 · Setup** | Ambiente, plugin, child theme, Git | backend + devops |
| **2 · Design System** | Token Figma → Variabili Globali Elementor e `design-tokens.css` | design-system |
| **3 · Theme Builder** | Header, footer, 404, single/archive | frontend |
| **4 · Componenti** | Card, hero, CTA, form, loop item riutilizzabili | frontend + backend |
| **5 · Pagine** | Costruzione fedele ai frame Figma con tag semantici | frontend |
| **6 · Responsive & performance** | Verifica sui tre viewport, Core Web Vitals | frontend + backend |
| **7 · Audit** | SEO, GEO, accessibilità WCAG 2.1 AA | auditor |
| **8 · Pubblicazione** | Migrazione, SSL, search & replace, checklist post-lancio | devops |

Lo stato del lavoro viene salvato in `PROJECT_STATE.md` nella root del progetto, così puoi interrompere e riprendere in una sessione successiva.

Quando un'impostazione non si può applicare via MCP, la skill si ferma e mostra un box **`[AZIONE MANUALE RICHIESTA]`** con il percorso esatto nel pannello e i valori da inserire.

---

## Modalità workalone

Per fare il lavoro grosso senza restare davanti al terminale. Dopo la Fase 0 (e idealmente dopo l'approvazione del Design System) scrivi:

```
/workalone
```

Claude procede da solo sulla roadmap, una sezione alla volta, sempre con precisione da Figma, verifica numerica e QA visiva. Non si ferma per le domande: le mette da parte e passa all'attività successiva. Alla fine trovi tutto in **`WORKALONE_QUESTIONS.md`**: riepilogo, domande, ipotesi da confermare, valori fuori sistema, azioni manuali e operazioni da autorizzare.

| Cosa fa da solo | Cosa non fa mai (lo prepara e lo lascia a te) |
|---|---|
| Template, componenti e pagine (le pagine già online restano in bozza) | Pubblicare documenti Elementor |
| Codice nel child theme con commit locali | `git push`, `git reset --hard`, `rm -rf` |
| Verifiche numeriche, QA visiva, audit | Search & replace, import del database, migrazione |
| Ipotesi reversibili, annotate da confermare | Cancellare contenuti, plugin, temi, snippet |

**Come funziona**

- **Prosegue da solo**: un hook `Stop` rimanda Claude al lavoro finché ci sono attività sbloccate. Se per 3 volte non registra avanzamenti, si ferma e ti avvisa.
- **Salva continuamente**: `PROJECT_STATE.md` e un commit dopo ogni unità. Se la sessione si interrompe, `/workalone` riparte da lì.
- **Blocca l'irreversibile**: un hook `PreToolUse` impedisce le operazioni della tabella anche se Claude provasse a eseguirle.
- **Ti avvisa** su Mac, Telegram e WhatsApp quando:
  - ha finito (✅) o non può proseguire senza di te (⏸️);
  - la sessione si è interrotta per il **limite di utilizzo** o un errore (⚠️), così sai quando riprendere;
  - aspetta un permesso nel terminale (🔔).

Per uscire prima: `/workalone stop`.

**Configurazione delle notifiche** (una volta sola)

`install.sh` crea `~/.config/wp-elementor-software-house/notify.env`, fuori da qualsiasi repository. Compilalo:

- **Telegram**: crea un bot con [@BotFather](https://t.me/BotFather) e copia il token; scrivi un messaggio al bot; apri `https://api.telegram.org/bot<TOKEN>/getUpdates` e copia il numero `"chat":{"id":…}`.
- **WhatsApp** (facoltativo): tramite il servizio gratuito [CallMeBot](https://www.callmebot.com/blog/free-api-whatsapp-messages/), che ti fornisce una apikey.

Poi prova: `bash .claude/skills/wp-elementor-software-house/scripts/notify.sh test`

**Permessi.** Per non fermarsi a ogni richiesta, `install.sh` aggiunge a `.claude/settings.json` del progetto i permessi per file, git locale, WP-CLI, strumenti di QA e server MCP del progetto. `git push` resta sempre vietato.

---

## Struttura del repository

```
.
├── .claude/
│   ├── agents/                          # i 5 sub-agent
│   ├── commands/
│   │   └── workalone.md                 # comando /workalone
│   └── skills/
│       └── wp-elementor-software-house/
│           ├── SKILL.md                 # regole e indice delle fasi
│           ├── references/              # una guida per fase + Figma, strumenti MCP, QA visiva
│           ├── agents/                  # copia degli agenti (per installazione)
│           ├── assets/
│           │   ├── workalone/           # comando, hook e permessi, modello notifiche
│           │   ├── hello-elementor-child/
│           │   └── mcp.json.example
│           └── scripts/
│               ├── install.sh
│               ├── qa-screenshots.sh    # screenshot ai tre viewport per la QA visiva
│               ├── workalone-*.sh       # hook della modalità workalone
│               └── notify.sh            # notifiche Mac, Telegram, WhatsApp
├── hello-elementor-child/               # child theme pronto da copiare
└── README.md
```

### Il child theme

```
hello-elementor-child/
├── style.css                    # intestazione del tema
├── functions.php                # solo require_once dei moduli
├── inc/
│   ├── enqueue.php              # CSS/JS con versione da filemtime
│   ├── pods-custom.php          # CPT, tassonomie, campi Pods
│   └── seo-geo.php              # JSON-LD e ottimizzazioni GEO
└── assets/
    ├── css/
    │   ├── design-tokens.css    # token del Design System
    │   └── custom-components.css
    └── js/
        └── custom-interactions.js
```

Regola del kit: niente blocchi corposi di CSS o PHP nei campi *Custom CSS* dei widget o in plugin tipo Code Snippets. Tutto vive in file dedicati, modificabili anche dall'Editor del Tema e versionati su Git.

---

## Contribuire

Segnalazioni e proposte sono benvenute tramite **Issues** e **Pull Request**. Per modifiche alla skill, aggiorna sia `.claude/skills/wp-elementor-software-house/` sia le copie in `.claude/agents/` e `hello-elementor-child/`, così restano allineate.
