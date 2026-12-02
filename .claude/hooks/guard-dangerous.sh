#!/usr/bin/env bash
# PreToolUse(Bash): block destructive / history-rewriting commands.
PAYLOAD="$(cat 2>/dev/null || true)"
case "$PAYLOAD" in
  *"git push --force"*|*"git push -f "*|*"rm -rf"*|*"git reset --hard"*)
    echo "BLOCKED: destructive command. See docs/invariants.md before proceeding." >&2
    exit 2
    ;;
esac
exit 0
