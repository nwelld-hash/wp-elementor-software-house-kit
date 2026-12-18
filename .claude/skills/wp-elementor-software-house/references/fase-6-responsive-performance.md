# Fase 6 · Responsive & performance

Agenti: `@elementor-frontend-builder` + `@wp-backend-engineer`.

## Responsive
- Ripassa tutte le pagine con `scripts/qa-screenshots.sh` anche a larghezze intermedie (es. 1024, 820, 414) per trovare rotture tra un breakpoint e l'altro.
- Nessun overflow orizzontale, testi dei titoli senza a capo innaturali, target touch ≥ 44 px, menu mobile accessibile.

## Performance
- Immagini: WebP/AVIF, dimensioni coerenti con lo spazio occupato, lazy-load tranne l'immagine LCP (hero).
- Font: locali, solo pesi usati, `font-display: swap`.
- Experiment di ottimizzazione Elementor attivi (DOM ottimizzato, caricamento asset migliorato).
- Plugin di cache concordato configurato; CSS/JS custom con versioning `filemtime` già in `inc/enqueue.php`.
- Misura con Lighthouse: `npx lighthouse <url> --only-categories=performance --preset=desktop` e senza preset per mobile; salva i report in `qa/`.

## Fatto quando
Nessun problema responsive aperto; Core Web Vitals in verde (LCP < 2,5 s, CLS < 0,1, INP < 200 ms) o motivazione annotata.
