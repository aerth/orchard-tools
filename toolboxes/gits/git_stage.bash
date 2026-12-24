#!/usr/bin/env bash
# Description: Stage (git add) or unstage (git restore --staged) a file or directory path
# Param: path - File or directory path to stage or unstage [string] [required]
# Param: unstage - Remove from the index instead of staging (does not affect working directory) [boolean] [optional]
set -ue
[[ -n "${1:-}" ]] || {
	echo "Error: missing 'path' argument" >&2
	exit 1
}
git rev-parse --git-dir >/dev/null 2>&1 || {
	echo "Error: not a git repository" >&2
	exit 1
}
unstage="${2:-}"
if [[ "$unstage" == "true" || "$unstage" == "yes" || "$unstage" == "1" ]]; then
	git restore --staged -- "$1"
else
	git add -- "$1"
fi
git status --short -- "$1"
