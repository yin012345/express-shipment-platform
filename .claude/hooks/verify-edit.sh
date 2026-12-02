#!/usr/bin/env bash
# PostToolUse(Write|Edit): deterministic checks after every file change.
cat >/dev/null || true

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if ! git diff --check >/tmp/express-diff-check.log 2>&1; then
    echo "BLOCKED: whitespace / conflict markers found:" >&2
    cat /tmp/express-diff-check.log >&2
    exit 2
  fi

  CHANGED="$(git diff --name-only --diff-filter=ACM 2>/dev/null || true)"
  if [ -n "$CHANGED" ]; then
    for f in $CHANGED; do
      case "$f" in
        *.env*|*application-prod.yml|*secret*) ;;
        *)
          if grep -nE '(APIv3[_-]?KEY|PRIVATE[_-]?KEY|paySign[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"']+)' "$f" >/dev/null 2>&1; then
            echo "BLOCKED: possible secret in $f. Move it to the key management system." >&2
            exit 2
          fi
          ;;
      esac
    done
  fi
fi
exit 0
