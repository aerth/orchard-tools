#!/usr/bin/env bash
# Feature: path:git
# Description: Show the latest commit(s) with file changes (git show). Optional count of recent commits.
# Param: n - Number of recent commits to show [integer] [optional]
set -ue
n="${1:-1}"
git rev-parse --git-dir >/dev/null 2>&1 || {
	echo "Error: not a git repository" >&2
	exit 1
}
if [[ ! "$n" =~ ^[0-9]+$ ]] || [[ "$n" -lt 1 ]]; then
	echo "Error: 'n' must be a positive integer" >&2
	exit 1
fi
git show -U15 "-n" "$n" --stat --patch | head -n 2000
