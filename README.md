# iop_Floquet_review
## Claude Code sessions (`claude_session/`)

All Claude Code chats for this project, plus subagent logs, auto-memory and plans,
live in `claude_session/`. On each computer, Claude Code's own project folder
(`~/.claude/projects/<repo-path-with-dashes>/`) is a symlink to that directory.

**First time on a computer** (after `git clone`):

```bash
cd iop_Floquet_review
./setup_claude_session.sh     # creates the symlink and moves any existing local sessions in
```

The SessionStart hook in `.claude/settings.json` re-runs this check each time
`claude` starts, as a safety net. For transcript retention on that computer,
also set `"cleanupPeriodDays": 36500` in `~/.claude/settings.json`.

**Each session:**

```bash
git pull                      # before starting, to get sessions from the other computer
claude --resume               # pick an earlier session, or `claude --continue` for the latest
# ... work ...
git add -A && git commit -m "Claude session: <topic>" && git push   # after quitting claude
```

Resuming works best when the repo is at the same path on every computer
(e.g. `~/gitrepos/iop_Floquet_review`). Do not resume one session on two
computers without pulling in between: the two copies of its file will conflict.
