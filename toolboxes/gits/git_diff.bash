#!/usr/bin/env bash
# Feature: path:git
# Description: Show git diff with extra context (-U15). Staged changes first, then Unstaged. One call shows all changes.
set -ue
git rev-parse --git-dir >/dev/null 2>&1 || {
	echo "Error: not a git repository" >&2
	exit 1
}
staged=false
unstaged=false
if ! git diff --cached --quiet; then
	staged=true
	echo "Staged:"
	git diff --cached -U15 | head -n 1000
fi
if ! git diff --quiet; then
	unstaged=true
	echo "Unstaged:"
	git diff -U15 | head -n 1000
fi
if ! $staged && ! $unstaged; then
	echo "Error: nothing changed" >&2
	exit 0
fi

