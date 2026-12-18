# Fase 7 · Audit SEO, GEO & accessibilità

Agente: `@seo-geo-a11y-auditor`.

## SEO
Title e meta description unici, gerarchia H1–H6, URL, canonical, link interni, sitemap XML, robots.txt, Open Graph. Usa gli strumenti del plugin SEO via MCP se disponibili (es. punteggi e dati SEO per pagina).

## GEO
- `elementor-agent-ready-scan` per la leggibilità da parte di agenti e motori AI; `elementor-enable-agent-ready` se consigliato.
- JSON-LD (Organization/LocalBusiness, WebSite, BreadcrumbList, FAQPage, Article/Event) in `inc/seo-geo.php` o dal plugin SEO, senza duplicati.
- Contenuti con risposte chiare e citabili, NAP coerente, eventuale `llms.txt`.

## Accessibilità WCAG 2.1 AA
- Automatico: `npx @axe-core/cli <url>` (o `npx pa11y <url>`) su ogni pagina.
- Manuale: navigazione da tastiera, focus visibile, menu mobile con `aria-expanded`, label dei form, alt text, `prefers-reduced-motion`.

## Output
Report con tabella: problema, pagina/elemento, gravità, correzione proposta. Applica le correzioni concordate e rilancia gli strumenti automatici.

## Fatto quando
Zero errori axe di gravità serious/critical, dati strutturati validi, nessun problema SEO di priorità alta aperto.
