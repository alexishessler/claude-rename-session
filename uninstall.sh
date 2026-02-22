#!/bin/bash
# uninstall.sh — Desinstalle le skill /rename
set -e

CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"

echo ""
echo "  Desinstallation de claude-rename-session"
echo "  ────────────────────────────────────────"
echo ""

rm -f "$CLAUDE_DIR/commands/rename.md" && echo "  [OK] rename.md supprime"
rm -f "$CLAUDE_DIR/hooks/save-session-id.py" && echo "  [OK] save-session-id.py supprime"
rm -f "$CLAUDE_DIR/current_session_id" && echo "  [OK] current_session_id supprime"

# Retirer le hook de settings.json
if [ -f "$SETTINGS" ]; then
    python3 -c "
import json
with open('$SETTINGS') as f:
    d = json.load(f)
hooks = d.get('hooks', {})
ss = hooks.get('SessionStart', [])
ss[:] = [entry for entry in ss
         if not any('save-session-id' in h.get('command', '')
                    for h in entry.get('hooks', []))]
if not ss:
    hooks.pop('SessionStart', None)
if not hooks:
    d.pop('hooks', None)
with open('$SETTINGS', 'w') as f:
    json.dump(d, f, indent=2)
" 2>/dev/null && echo "  [OK] Hook retire de settings.json"
fi

echo ""
echo "  Desinstallation terminee."
echo ""
