#!/usr/bin/env bash
# Hook StopFailure: la sessione si è interrotta per limite di utilizzo o errore API.
# Uso: workalone-failure.sh <tipo-errore>
set -u
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cat >/dev/null
[ -f "$DIR/.workalone/active" ] || exit 0
case "${1:-errore}" in
  rate_limit) MSG="Limite di utilizzo raggiunto. Il lavoro è salvato: quando i limiti si azzerano riprendi con /workalone." ;;
  billing_error) MSG="Interrotto per un problema di fatturazione dell'account." ;;
  *) MSG="Interrotto per un errore API (${1:-sconosciuto}). Riprendi con /workalone." ;;
esac
"$(dirname "$0")/notify.sh" interrotto "$MSG" || true
exit 0
