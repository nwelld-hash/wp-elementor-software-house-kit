#!/usr/bin/env bash
# Hook PreToolUse: in modalità workalone blocca le operazioni irreversibili.
set -u
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
INPUT="$(cat)"
[ -f "$DIR/.workalone/active" ] || exit 0

block() {
  echo "Bloccato in workalone: $1. Non eseguirlo: registralo in WORKALONE_QUESTIONS.md sotto 'Operazioni da autorizzare' con i passi esatti e passa alla prossima unità." >&2
  exit 2
}

TOOL="$(printf '%s' "$INPUT" | grep -o '"tool_name"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')"

case "$TOOL" in
  *elementor-publish-document*) block "pubblicazione di un documento Elementor" ;;
  *elementor-manage-revisions*) block "gestione/ripristino revisioni" ;;
  *elementor-manage-form-submissions*) block "modifica o cancellazione delle submission dei form" ;;
  *angie-execute-php*) block "esecuzione di PHP arbitrario" ;;
  *angie-publish-snippet*|*angie-delete-snippet*) block "pubblicazione o cancellazione di snippet" ;;
  *elementor-manage-woocommerce-settings*) block "modifica delle impostazioni WooCommerce" ;;
esac

if [ "$TOOL" = "Bash" ]; then
  CMD="$(printf '%s' "$INPUT" | tr '\n' ' ')"
  echo "$CMD" | grep -Eq 'git[[:space:]]+push' && block "git push"
  echo "$CMD" | grep -Eq 'git[[:space:]]+reset[[:space:]]+--hard' && block "git reset --hard"
  echo "$CMD" | grep -Eq 'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f|rm[[:space:]]+-[a-zA-Z]*f[a-zA-Z]*r' && block "rm -rf"
  if echo "$CMD" | grep -Eq 'wp[[:space:]]+search-replace' && ! echo "$CMD" | grep -q -- '--dry-run'; then block "wp search-replace senza --dry-run"; fi
  echo "$CMD" | grep -Eq 'wp[[:space:]]+db[[:space:]]+(import|reset|drop)' && block "import/reset del database"
  echo "$CMD" | grep -Eq 'wp[[:space:]]+(plugin|theme)[[:space:]]+(delete|uninstall)' && block "disinstallazione di plugin o temi"
  echo "$CMD" | grep -Eq 'wp[[:space:]]+(post|user|term)[[:space:]]+delete' && block "cancellazione di contenuti"
fi
exit 0
