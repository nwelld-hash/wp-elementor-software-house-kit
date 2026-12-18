#!/usr/bin/env bash
# Hook Stop: in modalità workalone impedisce a Claude di fermarsi finché c'è lavoro,
# rileva gli stalli e invia la notifica di fine lavoro.
set -u
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
WA="$DIR/.workalone"
NOTIFY="$(dirname "$0")/notify.sh"
MAX_CONTINUES="${WORKALONE_MAX_CONTINUES:-200}"
MAX_STALLS="${WORKALONE_MAX_STALLS:-3}"

cat >/dev/null  # consuma lo stdin JSON dell'hook
[ -f "$WA/active" ] || exit 0

finish() { # $1 = evento, $2 = dettaglio
  mv -f "$WA/active" "$WA/last-run" 2>/dev/null
  rm -f "$WA/stalls" "$WA/continues" "$WA/fingerprint"
  "$NOTIFY" "$1" "$2" || true
  exit 0
}

STATUS="$(tr -d '[:space:]' < "$WA/status" 2>/dev/null)"
[ "$STATUS" = "done" ] && finish completato "Lavoro autonomo terminato."

# Impronta dello stato: se non cambia tra uno stop e l'altro, Claude è fermo.
hash_cmd() { command -v shasum >/dev/null && shasum || sha1sum; }
FP="$( { git -C "$DIR" rev-parse HEAD 2>/dev/null; cat "$DIR/PROJECT_STATE.md" "$DIR/WORKALONE_QUESTIONS.md" 2>/dev/null; } | hash_cmd | cut -c1-40)"
if [ "$FP" = "$(cat "$WA/fingerprint" 2>/dev/null)" ]; then
  STALLS=$(( $(cat "$WA/stalls" 2>/dev/null || echo 0) + 1 ))
else
  STALLS=0
fi
echo "$FP" > "$WA/fingerprint"; echo "$STALLS" > "$WA/stalls"
[ "$STALLS" -ge "$MAX_STALLS" ] && finish fermo "Nessun avanzamento dopo $STALLS tentativi: servono le tue risposte."

CONT=$(( $(cat "$WA/continues" 2>/dev/null || echo 0) + 1 ))
echo "$CONT" > "$WA/continues"
[ "$CONT" -gt "$MAX_CONTINUES" ] && finish fermo "Raggiunto il limite di $MAX_CONTINUES ripartenze automatiche."

echo "Workalone attivo: non fermarti. Prendi la prossima unità sbloccata della 'Coda workalone' in PROJECT_STATE.md e procedi secondo references/workalone.md. Se non ci sono più unità sbloccate, scrivi il riepilogo in WORKALONE_QUESTIONS.md e scrivi 'done' in .workalone/status." >&2
exit 2
