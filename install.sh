#!/bin/bash
# install.sh — Installe le skill /rename pour Claude Code
set -e

CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"
HOOKS_DIR="$CLAUDE_DIR/hooks"
SETTINGS="$CLAUDE_DIR/settings.json"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo "  claude-rename-session"
echo "  ────────────────────────────────"
echo "  Renomme tes sessions Claude Code"
echo "  directement depuis la conversation"
echo ""

# Creer les dossiers si necessaire
mkdir -p "$COMMANDS_DIR" "$HOOKS_DIR"

# Copier la commande /rename
cp "$SCRIPT_DIR/commands/rename.md" "$COMMANDS_DIR/rename.md"
echo "  [OK] rename.md -> $COMMANDS_DIR/rename.md"

# Copier le hook SessionStart
cp "$SCRIPT_DIR/hooks/save-session-id.py" "$HOOKS_DIR/save-session-id.py"
chmod +x "$HOOKS_DIR/save-session-id.py"
echo "  [OK] save-session-id.py -> $HOOKS_DIR/save-session-id.py"

# Configurer le hook dans settings.json
if [ -f "$SETTINGS" ]; then
    # Verifier si le hook existe deja
    if python3 -c "
import json, sys
with open('$SETTINGS') as f:
    d = json.load(f)
hooks = d.get('hooks', {})
ss = hooks.get('SessionStart', [])
for entry in ss:
    for h in entry.get('hooks', []):
        if 'save-session-id' in h.get('command', ''):
            sys.exit(0)
sys.exit(1)
" 2>/dev/null; then
        echo "  [--] Hook SessionStart deja configure"
    else
        # Ajouter le hook
        python3 -c "
import json
with open('$SETTINGS') as f:
    d = json.load(f)
hooks = d.setdefault('hooks', {})
ss = hooks.setdefault('SessionStart', [])
ss.append({
    'hooks': [{
        'type': 'command',
        'command': 'python3 ~/.claude/hooks/save-session-id.py',
        'timeout': 5
    }]
})
with open('$SETTINGS', 'w') as f:
    json.dump(d, f, indent=2)
"
        echo "  [OK] Hook SessionStart ajoute dans settings.json"
    fi
else
    # Creer settings.json avec le hook
    cat > "$SETTINGS" << 'EOF'
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "python3 ~/.claude/hooks/save-session-id.py",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
EOF
    echo "  [OK] settings.json cree avec hook SessionStart"
fi

echo ""
echo "  Installation terminee !"
echo ""
echo "  Utilisation dans Claude Code :"
echo "    /rename Mon super projet"
echo "    /rename Bug fix auth module"
echo "    /rename CORSAIRE Phase 2"
echo ""
echo "  Le titre est mis a jour dans :"
echo "    - Past Conversations (immediat)"
echo "    - Onglet actif (au prochain chargement)"
echo ""
