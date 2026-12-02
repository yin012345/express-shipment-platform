#!/usr/bin/env bash
# Stop: final gate before declaring completion.
cat >/dev/null || true

echo "Final checklist (docs/verification.md):" >&2
echo "  [ ] mvn -B verify" >&2
echo "  [ ] git diff --check" >&2
echo "  [ ] state machine / idempotency tests added when touched" >&2
echo "  [ ] no secrets, no rollback of payment facts" >&2

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git diff --check >/dev/null 2>&1 || exit 2
fi
exit 0
