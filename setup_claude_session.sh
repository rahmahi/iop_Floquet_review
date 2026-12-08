#!/usr/bin/env bash
# Keep this project's Claude Code sessions inside the repo, in claude_session/.
#
# Claude Code keeps a project's chat transcripts, subagent logs and auto-memory in
#   ~/.claude/projects/<repo path, every non-alphanumeric character turned into '-'>/
# This script replaces that directory with a symlink to <repo>/claude_session,
# moving any sessions already stored there into the repo first. It is safe to
# re-run: once the link is in place it does nothing.
#
# Usage:
#   ./setup_claude_session.sh          once per computer, after cloning and before `claude`
#   ./setup_claude_session.sh --hook   quiet mode, run by the SessionStart hook in .claude/settings.json
set -euo pipefail
shopt -s nullglob dotglob

HOOK=0
[[ "${1:-}" == "--hook" ]] && HOOK=1

ROOT="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="$ROOT/claude_session"
CONFIG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
NAME="$(printf '%s' "$ROOT" | sed 's/[^a-zA-Z0-9]/-/g')"
LINK="$CONFIG/projects/$NAME"

# In hook mode, messages go to the user as a JSON systemMessage; otherwise to the terminal.
say() {
  if [[ $HOOK == 1 ]]; then
    local m=${1//\\/\\\\}
    printf '{"systemMessage": "%s"}\n' "${m//\"/\\\"}"
  else
    printf '%s\n' "$1"
  fi
}

if (( ${#NAME} > 200 )); then
  say "claude_session: repo path is too long for this script (Claude Code hashes paths over 200 characters). Sessions are not being saved to the repo."
  exit 0
fi

# Move the contents of $1 into $2 without overwriting anything. Files identical on
# both sides are dropped from $1; files that differ are left behind in $1.
merge() {
  local src=$1 dst=$2 e b
  for e in "$src"/*; do
    b=${e##*/}
    if [[ ! -e "$dst/$b" && ! -L "$dst/$b" ]]; then
      mv "$e" "$dst/$b"
    elif [[ -d "$e" && ! -L "$e" && -d "$dst/$b" ]]; then
      merge "$e" "$dst/$b"
      rmdir "$e" 2>/dev/null || true
    elif [[ -f "$e" ]] && cmp -s "$e" "$dst/$b"; then
      rm -f "$e"
    fi
  done
}

mkdir -p "$CONFIG/projects"

if [[ -L "$LINK" ]]; then
  current="$(readlink "$LINK")"
  if [[ "$current" == "$TARGET" ]]; then
    [[ $HOOK == 1 ]] || echo "Already linked: $LINK -> $TARGET"
    exit 0
  fi
  if [[ -e "$LINK" ]]; then
    say "claude_session: $LINK points to $current, not to $TARGET. Sessions are not being saved to this repo. Remove that link and re-run ./setup_claude_session.sh."
    exit 0
  fi
  # Dangling link (for example the repo was moved): point it here instead.
  mkdir -p "$TARGET"
  ln -sfn "$TARGET" "$LINK"
  say "claude_session: re-pointed $LINK to $TARGET."
  exit 0
fi

if [[ -d "$LINK" ]]; then
  if [[ ! -e "$TARGET" ]] || { [[ -d "$TARGET" ]] && [[ -z "$(ls -A "$TARGET")" ]]; }; then
    # Repo side empty: move the whole directory in one rename, then link.
    rmdir "$TARGET" 2>/dev/null || true
    mv "$LINK" "$TARGET"
    ln -s "$TARGET" "$LINK"
    say "claude_session: moved existing sessions into $TARGET and linked $LINK to it."
    exit 0
  fi
  merge "$LINK" "$TARGET"
  if rmdir "$LINK" 2>/dev/null; then
    ln -s "$TARGET" "$LINK"
    say "claude_session: merged local sessions into $TARGET and linked $LINK to it."
  else
    backup="$LINK.backup-$(date +%Y%m%d-%H%M%S)"
    mv "$LINK" "$backup"
    ln -s "$TARGET" "$LINK"
    say "claude_session: linked $LINK to $TARGET. Some local files differed from the repo copies and were kept in $backup. Compare them before deleting."
  fi
  exit 0
fi

mkdir -p "$TARGET"
ln -s "$TARGET" "$LINK"
say "claude_session: linked $LINK to $TARGET."
