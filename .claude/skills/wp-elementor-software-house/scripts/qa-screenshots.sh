#!/usr/bin/env bash
# Screenshot a pagina intera di una URL ai viewport di QA.
# Uso: qa-screenshots.sh <url> <prefisso-output> [larghezze...]
#   es.: qa-screenshots.sh "https://sito.local/?preview=..." qa/home
#        -> qa/home-desktop.png, qa/home-tablet.png, qa/home-mobile.png
#   Larghezze extra (es. 1024 820 414) -> qa/home-1024.png ...
set -euo pipefail

URL="${1:?Indica la URL}"
OUT="${2:?Indica il prefisso di output (es. qa/home)}"
shift 2
mkdir -p "$(dirname "$OUT")"

shot() { # $1 = larghezza, $2 = altezza, $3 = suffisso
  npx --yes playwright screenshot \
    --browser chromium \
    --viewport-size "$1,$2" \
    --full-page \
    --wait-for-timeout 1500 \
    "$URL" "${OUT}-$3.png" >/dev/null
  echo "✓ ${OUT}-$3.png ($1 px)"
}

if [ "$#" -eq 0 ]; then
  shot 1440 900 desktop
  shot 768 1024 tablet
  shot 375 812 mobile
else
  for w in "$@"; do shot "$w" 900 "$w"; done
fi
