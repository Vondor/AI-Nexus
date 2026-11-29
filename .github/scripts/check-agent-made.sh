#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 AI-Overlord contributors
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Every commit in a pull request must say which agent wrote it (AGENTS.md
# 3.1 rule 11, D-007): either an "Agent: <tool>" trailer, or a
# "Co-Authored-By:" trailer with an address from .github/agent-identities.txt
# as it is on the base branch. Usage: check-agent-made.sh <base-sha> <head-sha>
set -euo pipefail
base="$1"; head="$2"
ids=$(git show "$base:.github/agent-identities.txt" 2>/dev/null \
      || git show "$head:.github/agent-identities.txt")
ids=$(printf '%s\n' "$ids" | grep -v '^[[:space:]]*#' | grep -v '^[[:space:]]*$' || true)
bad=0
for c in $(git rev-list --no-merges "$base..$head"); do
  body=$(git log -1 --format=%B "$c")
  if printf '%s\n' "$body" | grep -qiE '^Agent:[[:space:]]*[^[:space:]]'; then continue; fi
  ok=0
  while IFS= read -r line; do
    email=$(printf '%s' "$line" | sed -nE 's/.*<([^>]+)>.*/\1/p')
    [ -n "$email" ] && printf '%s\n' "$ids" | grep -qixF "$email" && ok=1
  done < <(printf '%s\n' "$body" | grep -iE '^Co-Authored-By:' || true)
  if [ "$ok" = 0 ]; then
    echo "::error::commit $c names no agent. Add an 'Agent: <tool>' trailer (AGENTS.md 7.4). People add code only through agents (AGENTS.md 3.1 rule 11)."
    bad=1
  fi
done
exit $bad
