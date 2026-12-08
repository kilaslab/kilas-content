#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Two ask_codex.sh calls started in the same second must not share an output or a log file
# (2026-11-11 and 2026-12-08: parallel research calls lost answers or killed each other).
#
# Usage: tests/ask_codex_parallel.sh [path/to/ask_codex.sh]
# Uses a stub `codex` and a stub `date` that always returns the same second, so the
# collision happens on every run. Needs no network and no Codex sign-in. Exit 0 = pass.
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
script="${1:-$here/skills/kilas-content/scripts/ask_codex.sh}"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
real_date="$(command -v date)"

mkdir -p "$tmp/bin"
cat >"$tmp/bin/date" <<EOF
#!/usr/bin/env bash
if [ "\${1:-}" = "+%Y%m%d-%H%M%S" ]; then echo 20261208-142000; else exec "$real_date" "\$@"; fi
EOF
# Stub codex: `login status` passes; `exec ... -o <out> <prompt>` writes the request's
# REQ-* token to <out> after 1 s (or fails, when STUB_FAIL=1, so the log is kept).
cat >"$tmp/bin/codex" <<'EOF'
#!/usr/bin/env bash
[ "$1" = login ] && exit 0
out=""; prompt=""
while [ $# -gt 0 ]; do
  case "$1" in -o) out="$2"; shift 2 ;; *) prompt="$1"; shift ;; esac
done
token="$(printf '%s\n' "$prompt" | grep -o 'REQ-[A-Z]*' | head -1)"
echo "stub codex log for $token"
sleep 1
[ "${STUB_FAIL:-0}" = 1 ] && { echo "stub failure for $token"; exit 1; }
printf 'answer for %s\n' "$token" >"$out"
EOF
chmod +x "$tmp/bin/date" "$tmp/bin/codex"

fail=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi; }

# 1. Two calls that succeed: two distinct output files, each with its own answer.
out1="$tmp/ok"
for t in A B; do
  echo "REQ-$t" | PATH="$tmp/bin:$PATH" "$script" research "$out1" >"$tmp/path-$t" 2>"$tmp/err-$t" &
done
wait
check "two output files" '[ "$(ls "$out1"/codex-research-*.md 2>/dev/null | wc -l | tr -d " ")" = 2 ]'
check "printed paths differ" '[ "$(cat "$tmp/path-A")" != "$(cat "$tmp/path-B")" ]'
check "A got answer A" 'grep -q "answer for REQ-A" "$(cat "$tmp/path-A")"'
check "B got answer B" 'grep -q "answer for REQ-B" "$(cat "$tmp/path-B")"'

# 2. Two calls that fail: two distinct log files, each with its own call's log.
out2="$tmp/fail"
for t in A B; do
  echo "REQ-$t" | STUB_FAIL=1 PATH="$tmp/bin:$PATH" "$script" research "$out2" >/dev/null 2>&1 &
done
wait || true
check "two log files" '[ "$(ls -a "$out2"/.codex-research-*.log 2>/dev/null | wc -l | tr -d " ")" = 2 ]'
check "log A kept" 'grep -lq "stub failure for REQ-A" "$out2"/.codex-research-*.log'
check "log B kept" 'grep -lq "stub failure for REQ-B" "$out2"/.codex-research-*.log'

[ "$fail" = 0 ] && echo "PASS" || { echo "FAILED"; exit 1; }
