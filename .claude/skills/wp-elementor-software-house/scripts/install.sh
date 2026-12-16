#!/usr/bin/env bash
# Installa agenti, child theme e .mcp.json della skill wp-elementor-software-house.
# Uso: install.sh <cartella-progetto> [<root-wordpress>] [--global]
#   <root-wordpress> = cartella che contiene wp-content (es. ~/Local Sites/sito/app/public)
#   --global         = copia anche skill e agenti in ~/.claude/
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="${1:?Indica la cartella del progetto}"
WP_ROOT="${2:-}"
GLOBAL="no"
for a in "$@"; do [ "$a" = "--global" ] && GLOBAL="yes"; done
[ "$WP_ROOT" = "--global" ] && WP_ROOT=""

mkdir -p "$PROJECT/.claude/skills/wp-elementor-software-house" "$PROJECT/.claude/agents"
cp -R "$SKILL_DIR/." "$PROJECT/.claude/skills/wp-elementor-software-house/"
cp "$SKILL_DIR"/agents/*.md "$PROJECT/.claude/agents/"
echo "✓ Skill e agenti in $PROJECT/.claude/"

if [ ! -f "$PROJECT/.mcp.json" ]; then
  cp "$SKILL_DIR/assets/mcp.json.example" "$PROJECT/.mcp.json"
  echo "✓ Creato $PROJECT/.mcp.json (completa URL e credenziali)"
else
  echo "• $PROJECT/.mcp.json esiste già: non modificato"
fi

if [ -n "$WP_ROOT" ]; then
  THEMES="$WP_ROOT/wp-content/themes"
  [ -d "$THEMES" ] || { echo "✗ $THEMES non trovato"; exit 1; }
  if [ -d "$THEMES/hello-elementor-child" ]; then
    echo "• $THEMES/hello-elementor-child esiste già: non sovrascritto"
  else
    cp -R "$SKILL_DIR/assets/hello-elementor-child" "$THEMES/"
    echo "✓ Child theme copiato in $THEMES/"
  fi
fi

if [ "$GLOBAL" = "yes" ]; then
  mkdir -p "$HOME/.claude/skills/wp-elementor-software-house" "$HOME/.claude/agents"
  cp -R "$SKILL_DIR/." "$HOME/.claude/skills/wp-elementor-software-house/"
  cp "$SKILL_DIR"/agents/*.md "$HOME/.claude/agents/"
  echo "✓ Skill e agenti installati anche in ~/.claude/"
fi
