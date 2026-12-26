#!/usr/bin/env bash
# Decide which services a change touches, from NUL-separated paths on stdin
# (the output of `git diff --name-only -z`). Prints `api=true|false` and
# `web=true|false`, one per line.
#
# NUL input matters: without -z, git quotes any path with non-ASCII bytes
# ("api/\303\251.py"), the leading quote defeats the ^api/ anchor, and a
# change to that file would skip its service's validation.
#
# ci.yml and the gate scripts count for both services: changing the
# orchestration must prove it still runs every service.
set -euo pipefail

api_re='^(api/|scripts/|docker-compose\.yml$|\.github/workflows/(api-validation|ci)\.yml$|\.github/scripts/)'
web_re='^(web/|\.github/workflows/(web-validation|ci)\.yml$|\.github/scripts/)'

files=$(tr '\0' '\n')

# match REGEX: print true if any changed path matches REGEX, else false.
match() { if grep -qE "$1" <<< "$files"; then echo true; else echo false; fi; }

echo "api=$(match "$api_re")"
echo "web=$(match "$web_re")"
