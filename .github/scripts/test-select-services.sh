#!/usr/bin/env bash
# Cases for select-services.sh. Runs in the `changes` job before the
# selector is trusted, so a regression fails CI instead of skipping a service.
set -uo pipefail
sel="$(dirname "$0")/select-services.sh"
failures=0

# check DESCRIPTION EXPECTED PATH...: feed PATHs NUL-separated, compare output.
check() {
  local desc=$1 expected=$2; shift 2
  local got
  got=$(printf '%s\0' "$@" | bash "$sel" | tr '\n' ' ')
  if [ "$got" = "$expected " ]; then
    echo "ok   $desc"
  else
    echo "FAIL $desc: expected '$expected', got '${got% }'"
    failures=$((failures + 1))
  fi
}

check "api file"                    "api=true web=false"  api/app/main.py
check "web file"                    "api=false web=true"  web/src/App.tsx
check "docs only"                   "api=false web=false" docs/adr/0001.md README.md
check "non-ASCII api path"          "api=true web=false"  "api/é.py"
check "non-ASCII web path"          "api=false web=true"  "web/ü.ts"
check "path with spaces"            "api=true web=false"  "api/a b.py"
check "path with newline"           "api=true web=false"  $'docs/x\ny.md' "api/z.py"
check "ci.yml selects both"         "api=true web=true"   .github/workflows/ci.yml
check "gate script selects both"    "api=true web=true"   .github/scripts/ci-gate.sh
check "api workflow only"           "api=true web=false"  .github/workflows/api-validation.yml
check "web workflow only"           "api=false web=true"  .github/workflows/web-validation.yml
check "compose selects api"         "api=true web=false"  docker-compose.yml
check "lookalike prefix not matched" "api=false web=false" docs/api/notes.md xweb/a.ts
check "no files"                    "api=false web=false"

echo "$failures failures."
[ "$failures" -eq 0 ]
