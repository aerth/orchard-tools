#!/usr/bin/env bash
# Feature: path:git
# Description: Stage (git add) or unstage (git restore --staged) a file. Single file only.
# Param: path - File or directory path to stage or unstage (DO NOT stage unrelated files) [string] [required]
# Param: unstage - Remove from the index instead of staging (does not affect working directory) [boolean] [optional]
set -ue
[[ -n "${1:-}" ]] || {
	echo "Error: missing 'path' argument"
	exit 1
}
unstage="${2:-}"
if [[ $unstage != "true" ]] && [[ $1 == "." ]]; then
	echo "Error: path must be a file or directory to stage."
	exit 1
fi
num_already_staged=$(git diff --cached | wc -l)

git rev-parse --git-dir >/dev/null 2>&1 || {
	echo "Error: not a git repository" >&2
	exit 1
}
if [[ "$unstage" == "true" ]]; then
	git restore --staged -- "$1"
else
	if [[ -n "${ALLOW_GIT_MULTIPLE:-}" ]] && [[ $num_already_staged -gt 0 ]]; then
		echo "Warning: files are already staged, do not combine multiple file commits. Unstage unrelated files if that was unintentional."
	fi
	git add -- "$1"
	echo "Staged $1"
fi
git status --short -- "$1"
