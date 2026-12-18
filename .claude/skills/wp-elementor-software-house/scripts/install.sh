#!/usr/bin/env bash
# Installa la skill wp-elementor-software-house in un progetto.
# Uso: install.sh <cartella-progetto> [<root-wordpress>] [--global]
#   <root-wordpress> = cartella che contiene wp-content (es. ~/Local Sites/sito/app/public)
#   --global         = copia anche skill, agenti e comando /workalone in ~/.claude/
set -euo pipefail

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="${1:?Indica la cartella del progetto}"
WP_ROOT=""
GLOBAL="no"
shift
for a in "$@"; do
  if [ "$a" = "--global" ]; then GLOBAL="yes"; else WP_ROOT="$a"; fi
done
mkdir -p "$PROJECT"
PROJECT="$(cd "$PROJECT" && pwd)"

# 1. Skill, agenti, comando /workalone
mkdir -p "$PROJECT/.claude/skills/wp-elementor-software-house" "$PROJECT/.claude/agents" "$PROJECT/.claude/commands"
if [ "$SKILL_DIR" != "$PROJECT/.claude/skills/wp-elementor-software-house" ]; then
  cp -R "$SKILL_DIR/." "$PROJECT/.claude/skills/wp-elementor-software-house/"
fi
cp "$SKILL_DIR"/agents/*.md "$PROJECT/.claude/agents/"
cp "$SKILL_DIR/assets/workalone/workalone.md" "$PROJECT/.claude/commands/workalone.md"
chmod +x "$PROJECT/.claude/skills/wp-elementor-software-house/scripts/"*.sh
echo "✓ Skill, agenti e comando /workalone in $PROJECT/.claude/"

# 2. .mcp.json
if [ ! -f "$PROJECT/.mcp.json" ]; then
  cp "$SKILL_DIR/assets/mcp.json.example" "$PROJECT/.mcp.json"
  echo "✓ Creato $PROJECT/.mcp.json (completa URL e credenziali)"
else
  echo "• .mcp.json esiste già: non modificato"
fi

# 3. .claude/settings.json: hook workalone + permessi (unione con quello esistente)
SETTINGS="$PROJECT/.claude/settings.json"
if command -v python3 >/dev/null; then
  python3 - "$SKILL_DIR/assets/workalone/settings.json" "$SETTINGS" "$PROJECT/.mcp.json" <<'PY'
import json, os, sys
tpl_path, dst_path, mcp_path = sys.argv[1:4]
tpl = json.load(open(tpl_path))
dst = json.load(open(dst_path)) if os.path.exists(dst_path) else {}
perm = dst.setdefault("permissions", {})
for key in ("allow", "deny"):
    cur = perm.setdefault(key, [])
    for rule in tpl["permissions"].get(key, []):
        if rule not in cur:
            cur.append(rule)
# consenti tutti gli strumenti dei server MCP del progetto (siti Elementor, figma)
if os.path.exists(mcp_path):
    try:
        for name in json.load(open(mcp_path)).get("mcpServers", {}):
            rule = f"mcp__{name}"
            if rule not in perm["allow"]:
                perm["allow"].append(rule)
    except Exception:
        pass
hooks = dst.setdefault("hooks", {})
for event, groups in tpl["hooks"].items():
    cur = hooks.setdefault(event, [])
    existing = {h.get("command") for grp in cur for h in grp.get("hooks", [])}
    for g in groups:
        if g["hooks"][0]["command"] not in existing:
            cur.append(g)
json.dump(dst, open(dst_path, "w"), indent=2, ensure_ascii=False)
PY
  echo "✓ Hook workalone e permessi uniti in .claude/settings.json"
elif [ ! -f "$SETTINGS" ]; then
  cp "$SKILL_DIR/assets/workalone/settings.json" "$SETTINGS"
  echo "✓ Creato .claude/settings.json (aggiungi a mano \"mcp__<server>\" per i siti in allow)"
else
  echo "• .claude/settings.json esiste e python3 non è disponibile: unisci a mano assets/workalone/settings.json"
fi

# 4. .gitignore del progetto
touch "$PROJECT/.gitignore"
for entry in ".workalone/" "qa/" ".mcp.json" ".claude/settings.local.json"; do
  grep -qxF "$entry" "$PROJECT/.gitignore" || echo "$entry" >> "$PROJECT/.gitignore"
done

# 5. Configurazione notifiche (fuori dal progetto)
CONF_DIR="$HOME/.config/wp-elementor-software-house"
if [ ! -f "$CONF_DIR/notify.env" ]; then
  mkdir -p "$CONF_DIR"
  cp "$SKILL_DIR/assets/workalone/notify.env.example" "$CONF_DIR/notify.env"
  chmod 600 "$CONF_DIR/notify.env"
  echo "✓ Creato $CONF_DIR/notify.env: inserisci token Telegram / WhatsApp"
else
  echo "• $CONF_DIR/notify.env esiste già"
fi

# 6. Child theme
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

# 7. Installazione globale
if [ "$GLOBAL" = "yes" ]; then
  mkdir -p "$HOME/.claude/skills/wp-elementor-software-house" "$HOME/.claude/agents" "$HOME/.claude/commands"
  cp -R "$SKILL_DIR/." "$HOME/.claude/skills/wp-elementor-software-house/"
  cp "$SKILL_DIR"/agents/*.md "$HOME/.claude/agents/"
  cp "$SKILL_DIR/assets/workalone/workalone.md" "$HOME/.claude/commands/workalone.md"
  echo "✓ Skill, agenti e /workalone installati anche in ~/.claude/ (gli hook restano per progetto)"
fi

echo "Prova le notifiche: bash $PROJECT/.claude/skills/wp-elementor-software-house/scripts/notify.sh test"
