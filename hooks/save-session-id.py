#!/usr/bin/env python3
"""SessionStart hook: saves session_id to ~/.claude/current_session_id for /rename command."""
import sys
import json
import os

try:
    data = json.load(sys.stdin)
    session_id = data.get("session_id", "")
    if session_id:
        target = os.path.expanduser("~/.claude/current_session_id")
        with open(target, "w") as f:
            f.write(session_id)
except Exception:
    pass  # Never block session start

# Output empty JSON to signal success
print("{}")
