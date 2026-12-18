#!/usr/bin/env bash
# Hook Notification (permission_prompt): avvisa che il lavoro autonomo attende un permesso.
set -u
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cat >/dev/null
[ -f "$DIR/.workalone/active" ] || exit 0
"$(dirname "$0")/notify.sh" in-attesa "Claude aspetta un permesso nel terminale: il lavoro autonomo è in pausa." || true
exit 0
