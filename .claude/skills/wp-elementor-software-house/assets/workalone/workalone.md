---
description: Avvia la modalità autonoma workalone della skill wp-elementor-software-house (lavoro grosso senza interruzioni, domande raccolte alla fine). "/workalone stop" per uscire.
argument-hint: "[stop]"
disable-model-invocation: true
---

Modalità workalone della skill `wp-elementor-software-house`. Argomento: "$ARGUMENTS".

- Se l'argomento è `stop`: esci dalla modalità seguendo la sezione "Uscita" di `references/workalone.md` della skill.
- Altrimenti: leggi `references/workalone.md` della skill `wp-elementor-software-house` e segui "Prerequisiti", poi "Avvio" (o "Ripresa dopo un'interruzione" se `.workalone/active` esiste già con stato `running`) e il "Ciclo di lavoro". Lavora in autonomia finché vale una delle condizioni di "Quando fermarsi".
