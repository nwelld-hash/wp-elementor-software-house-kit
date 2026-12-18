#!/usr/bin/env bash
# Notifica su Mac, Telegram e WhatsApp (CallMeBot).
# Uso: notify.sh <evento> [messaggio]     evento: completato | fermo | interrotto | in-attesa | test
# Configurazione: ~/.config/wp-elementor-software-house/notify.env (mai nel repository)
#   TELEGRAM_BOT_TOKEN=...   TELEGRAM_CHAT_ID=...
#   WHATSAPP_PHONE=+39...    WHATSAPP_APIKEY=...     (CallMeBot)
#   NOTIFY_MAC=1             (0 per disattivare la notifica del Mac)
set -u
EVENT="${1:-test}"
DETAIL="${2:-Notifica di prova dalla skill wp-elementor-software-house.}"
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
CONF="${WORKALONE_NOTIFY_ENV:-$HOME/.config/wp-elementor-software-house/notify.env}"
[ -f "$CONF" ] && . "$CONF"

PROJECT="$(basename "$DIR")"
case "$EVENT" in
  completato) ICON="✅"; TITLE="Workalone completato" ;;
  fermo)      ICON="⏸️"; TITLE="Workalone fermo" ;;
  interrotto) ICON="⚠️"; TITLE="Workalone interrotto" ;;
  in-attesa)  ICON="🔔"; TITLE="Workalone in attesa" ;;
  *)          ICON="ℹ️"; TITLE="Workalone · test" ;;
esac

# Riepilogo dalle prime righe della sezione "Riepilogo" e conteggio voci aperte.
Q="$DIR/WORKALONE_QUESTIONS.md"
SUMMARY=""
if [ -f "$Q" ]; then
  SUMMARY="$(awk '/^## Riepilogo/{f=1;next} /^## /{f=0} f && /^- /' "$Q" | head -4)"
  OPEN="$(grep -c '^- \[ \]' "$Q" 2>/dev/null || true)"
  [ -n "$OPEN" ] && [ "$OPEN" != "0" ] && SUMMARY="$SUMMARY
Voci da rivedere: $OPEN (WORKALONE_QUESTIONS.md)"
fi
TEXT="$ICON $TITLE — $PROJECT
$DETAIL
$SUMMARY"

# Mac
if [ "${NOTIFY_MAC:-1}" = "1" ] && command -v osascript >/dev/null; then
  osascript -e "display notification \"$(printf '%s' "$DETAIL" | sed 's/"/\\"/g')\" with title \"$TITLE\" subtitle \"$PROJECT\" sound name \"Glass\"" >/dev/null 2>&1 || true
fi

# Telegram
if [ -n "${TELEGRAM_BOT_TOKEN:-}" ] && [ -n "${TELEGRAM_CHAT_ID:-}" ]; then
  curl -s -m 15 "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
    --data-urlencode "chat_id=${TELEGRAM_CHAT_ID}" \
    --data-urlencode "text=${TEXT}" >/dev/null || true
fi

# WhatsApp via CallMeBot
if [ -n "${WHATSAPP_PHONE:-}" ] && [ -n "${WHATSAPP_APIKEY:-}" ]; then
  curl -s -m 15 -G "https://api.callmebot.com/whatsapp.php" \
    --data-urlencode "phone=${WHATSAPP_PHONE}" \
    --data-urlencode "text=${TEXT}" \
    --data-urlencode "apikey=${WHATSAPP_APIKEY}" >/dev/null || true
fi
[ "$EVENT" = "test" ] && echo "Notifica di prova inviata (controlla Mac, Telegram e WhatsApp)."
exit 0
