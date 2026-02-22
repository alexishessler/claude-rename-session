# Rename Current Claude Code Session

Rename the current Claude Code VS Code session title.

**New title:** $ARGUMENTS

Run this Python script exactly as-is:

```python
import json, glob, os, time, sys

new_title = "$ARGUMENTS"

if not new_title.strip():
    print("Usage : /rename Mon titre de session")
    sys.exit(1)

# --- Find current session ID (from SessionStart hook) ---
session_id_file = os.path.expanduser("~/.claude/current_session_id")
current_cli_id = None

if os.path.exists(session_id_file):
    with open(session_id_file) as f:
        current_cli_id = f.read().strip()

# Fallback: most recently modified session-env directory
if not current_cli_id:
    cwd = os.getcwd()
    encoded = cwd.replace('/', '-').replace('_', '-')
    project_dir = os.path.expanduser(f'~/.claude/projects/{encoded}')
    session_env_dir = os.path.expanduser('~/.claude/session-env')
    jsonl_files = glob.glob(f'{project_dir}/*.jsonl')
    project_session_ids = {os.path.basename(f).replace('.jsonl', '') for f in jsonl_files}
    candidates = []
    if os.path.exists(session_env_dir):
        for sid in os.listdir(session_env_dir):
            if sid in project_session_ids:
                d = os.path.join(session_env_dir, sid)
                candidates.append((os.path.getctime(d), sid))
    if candidates:
        candidates.sort(reverse=True)
        current_cli_id = candidates[0][1]

if not current_cli_id:
    print("Impossible de trouver la session courante.")
    sys.exit(1)

cwd = os.getcwd()

# --- Step 1: Append custom-title to JSONL ---
# The extension reads customTitle from the JSONL tail on panel load.
# This ensures the title persists and shows on next open.
encoded = cwd.replace('/', '-').replace('_', '-')
project_dir = os.path.expanduser(f'~/.claude/projects/{encoded}')
jsonl_path = os.path.join(project_dir, f'{current_cli_id}.jsonl')

jsonl_ok = False
if os.path.exists(jsonl_path):
    custom_title_entry = json.dumps({
        "type": "custom-title",
        "customTitle": new_title
    })
    with open(jsonl_path, 'a') as f:
        f.write('\n' + custom_title_entry + '\n')
    jsonl_ok = True

# --- Step 2: Update local_*.json (VS Code sidebar) ---
# The sidebar reads these files for session titles.
# This updates the title immediately in Past Conversations.
if sys.platform == 'darwin':
    sessions_dir = os.path.expanduser('~/Library/Application Support/Claude/claude-code-sessions')
elif sys.platform == 'win32':
    sessions_dir = os.path.join(os.environ.get('APPDATA', ''), 'Claude', 'claude-code-sessions')
else:
    sessions_dir = os.path.expanduser('~/.config/Claude/claude-code-sessions')

local_ok = False
if os.path.exists(sessions_dir):
    target_dir = None
    best_mtime = 0
    for ext_id in os.listdir(sessions_dir):
        ext_path = os.path.join(sessions_dir, ext_id)
        if not os.path.isdir(ext_path): continue
        for win_id in os.listdir(ext_path):
            win_path = os.path.join(ext_path, win_id)
            if not os.path.isdir(win_path): continue
            try:
                all_json = [f for f in os.listdir(win_path) if f.endswith('.json')]
                if all_json:
                    mtime = max(os.path.getmtime(os.path.join(win_path, f)) for f in all_json)
                    if mtime > best_mtime:
                        best_mtime = mtime
                        target_dir = win_path
            except: pass

    if target_dir:
        existing_file = None
        for fname in os.listdir(target_dir):
            if not fname.endswith('.json'): continue
            fpath = os.path.join(target_dir, fname)
            try:
                data = json.loads(open(fpath).read())
                if data.get('cliSessionId') == current_cli_id:
                    existing_file = fpath
                    break
            except: pass

        if existing_file:
            data = json.loads(open(existing_file).read())
            data['title'] = new_title
            data['lastActivityAt'] = int(time.time() * 1000)
            open(existing_file, 'w').write(json.dumps(data, indent=4))
            local_ok = True
        else:
            new_file = os.path.join(target_dir, f'local_{current_cli_id}.json')
            data = {
                "sessionId": f"local_{current_cli_id}",
                "cliSessionId": current_cli_id,
                "cwd": cwd, "originCwd": cwd,
                "createdAt": int(time.time() * 1000),
                "lastActivityAt": int(time.time() * 1000),
                "model": "claude-sonnet-4-6",
                "isArchived": False, "title": new_title,
                "permissionMode": "acceptEdits",
                "remoteMcpServersConfig": []
            }
            open(new_file, 'w').write(json.dumps(data, indent=4))
            local_ok = True

# --- Output ---
print(f"Session renommee : {new_title}")
print(f"Session : {current_cli_id[:8]}...")
if jsonl_ok:
    print("JSONL : OK")
if local_ok:
    print("Sidebar : OK")
print("---")
print("Titre visible dans Past Conversations et au prochain chargement.")
```

After running the script, display only the output from the script. Do not add any additional commentary.
