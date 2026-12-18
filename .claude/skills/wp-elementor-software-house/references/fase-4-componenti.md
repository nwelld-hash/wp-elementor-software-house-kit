# Fase 4 · Componenti riutilizzabili

Agenti: `@elementor-frontend-builder` + `@wp-backend-engineer`.

## Passi
1. **Inventario.** Scorri i frame Figma e individua i pattern che compaiono più di una volta: card, hero, CTA banner, form, accordion/FAQ, testimonial, loop item.
2. `elementor-list-components`: riusa quelli esistenti; controlla `capabilities` (`can_create`, `can_add_to_page`).
3. **Specifiche**: `get_design_context` sul componente Figma (main component e varianti) e scheda in `figma-specs/componenti/`.
4. **Creazione** con `elementor-manage-component` (`action: create`, `xml_structure`, stili con variabili e classi globali) ed esponi come `overridable_props` ciò che cambia tra un'istanza e l'altra (titolo, testo, immagine, link).
5. Se i componenti non sono disponibili per la licenza, crea classi globali + una sezione modello da duplicare, e annotalo.
6. Stili non ottenibili dal pannello → `assets/css/custom-components.css` con classi dedicate.
7. **Loop / contenuti dinamici**: se ci sono CPT, il loop item è collegato ai campi Pods con dynamic tags (`@wp-backend-engineer` prepara CPT e campi in `inc/pods-custom.php`).
8. **Verifica numerica** e **QA visiva** di ogni componente su una pagina di prova o nell'anteprima.

## Fatto quando
Ogni pattern ripetuto ha un componente (o un'alternativa annotata), con override sui contenuti variabili e QA superata.
