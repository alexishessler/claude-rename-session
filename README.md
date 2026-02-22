# claude-rename-session

Renomme tes sessions Claude Code VS Code directement depuis la conversation — fini les titres auto-generees illisibles.

> English version below

## Pourquoi ?

Claude Code genere des titres de session automatiques a partir de ton premier message. Apres quelques heures de travail, ta liste "Past Conversations" ressemble a ca :

```
sur la commande /rename, il faut qu'elle r...
on en etait ou sur la fonctionnalit...
fix le bug dans le scan timeout...
ajoute le composant pour le dashbo...
```

Impossible de retrouver quoi que ce soit.

`/rename` te permet de nommer tes sessions comme tu veux :

```
/rename CORSAIRE Phase 2 — RAG Pipeline
/rename Fix scan timeout brut.media
/rename Legal Builder v3
```

## Ce que ca fait

Tu tapes `/rename Mon titre` dans Claude Code, et :

1. Le titre est ecrit dans le JSONL de la session (persiste)
2. Le JSON sidebar VS Code est mis a jour (visible immediatement dans Past Conversations)
3. Au prochain chargement de l'onglet, le nouveau titre s'affiche

### Exemple

```
/rename Score V6 + EU normalization
```

```
Session renommee : Score V6 + EU normalization
Session : b1b5bcb3...
JSONL : OK
Sidebar : OK
---
Titre visible dans Past Conversations et au prochain chargement.
```

## Installation

```bash
git clone https://github.com/alexishessler/claude-rename-session.git
cd claude-rename-session
chmod +x install.sh
./install.sh
```

Ca installe trois choses dans `~/.claude/` :
- `commands/rename.md` — la commande `/rename` pour Claude Code
- `hooks/save-session-id.py` — un hook `SessionStart` qui sauvegarde l'ID de la session courante
- Le hook est enregistre automatiquement dans `settings.json`

## Utilisation

```
/rename Mon super projet
```

Le titre accepte les emojis, les espaces, les caracteres speciaux :

```
/rename Bug fix auth module
/rename CORSAIRE Phase 2 — RAG Pipeline
```

## Comment ca marche

Claude Code stocke les conversations dans des fichiers JSONL (`~/.claude/projects/<encoded-path>/<session-id>.jsonl`). L'extension VS Code lit ces fichiers pour afficher les sessions dans "Past Conversations".

Le skill `/rename` fait deux choses :

1. **JSONL** : ajoute une entree `{"type": "custom-title", "customTitle": "..."}` a la fin du fichier JSONL. L'extension lit cette entree au chargement et l'utilise comme titre.

2. **Sidebar JSON** : met a jour le fichier `local_<session-id>.json` dans `~/Library/Application Support/Claude/claude-code-sessions/` (macOS). C'est ce que la sidebar "Past Conversations" lit pour afficher les titres.

### Le hook SessionStart

Pour trouver la bonne session, le skill a besoin de connaitre l'ID de la session courante. Le hook `save-session-id.py` est declenche a chaque demarrage de session et sauvegarde l'ID dans `~/.claude/current_session_id`.

Si le hook n'est pas disponible (par exemple sur une ancienne version de Claude Code), le skill utilise un fallback : il cherche le fichier JSONL le plus recent dans le repertoire du projet.

## Compatibilite

- macOS, Linux, Windows (Python 3 requis)
- Claude Code VS Code extension
- Claude Code CLI (terminal)

## Limites connues

- Le titre de l'onglet actif ne se met a jour qu'au prochain chargement (fermer + rouvrir depuis Past Conversations)
- Si plusieurs sessions Claude Code tournent en parallele sur le meme projet, le fallback (sans hook) peut cibler la mauvaise session — le hook resout ce probleme

## Desinstallation

```bash
./uninstall.sh
```

## Licence

MIT

---

# English

Rename your Claude Code VS Code sessions directly from the conversation — no more unreadable auto-generated titles.

## Why?

Claude Code generates automatic session titles from your first message. After a few hours of work, your "Past Conversations" list becomes a wall of truncated text. `/rename` lets you name sessions however you want.

## Install

```bash
git clone https://github.com/alexishessler/claude-rename-session.git
cd claude-rename-session
chmod +x install.sh
./install.sh
```

## Usage

```
/rename My awesome project
/rename Fix auth timeout bug
```

The title updates immediately in Past Conversations and on next tab reload.

## How it works

1. Appends a `custom-title` entry to the session's JSONL file
2. Updates the VS Code sidebar JSON for immediate visibility
3. A `SessionStart` hook saves the current session ID for reliable targeting

## Uninstall

```bash
./uninstall.sh
```

## License

MIT
