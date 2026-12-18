# Fase 8 · Pubblicazione

Agente: `@devops-release-manager`. **Ogni operazione irreversibile va confermata dall'utente.**

## 1. Informazioni
Hosting (SiteGround, Kinsta, Cloudways, Aruba, VPS…), dominio definitivo, metodo: plugin di migrazione (All-in-One WP Migration, Duplicator), WP-CLI + dump del database, oppure deploy del child theme via Git.

## 2. Trasferimento
- Backup completo dell'ambiente di partenza.
- Export/import di database e `wp-content`.
- Search & replace degli URL serializzati: `wp search-replace 'http://sito.local' 'https://dominio.it' --all-tables --dry-run`, poi senza `--dry-run` dopo conferma.
- SSL, redirect HTTP → HTTPS, chiavi live di Cookie/GDPR e SMTP.

## 3. Checklist post-lancio
- *Scoraggia i motori di ricerca* disattivato.
- `Elementor > Strumenti > Rigenera CSS e dati` (o `elementor-clear-cache`), permalink salvati.
- Sitemap inviata a Google Search Console.
- QA visiva rapida e Lighthouse sul dominio live.
- Backup automatici attivi.

## Fatto quando
Sito raggiungibile in HTTPS sul dominio definitivo, checklist completata, `PROJECT_STATE.md` chiuso con i riferimenti di accesso (senza credenziali).
