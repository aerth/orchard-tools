#!/usr/bin/env bash
# Feature: path:git
# Description: Quick git repo status: branch, ahead/behind, last commit, staged/unstaged/untracked files. Concise, run often.
set -ue
git rev-parse --git-dir >/dev/null 2>&1 || {
	echo "Error: not a git repository" >&2
	exit 1
}
branch="$(git symbolic-ref --short -q HEAD || git rev-parse --short HEAD)"
echo "Branch: $branch"
if ahead_behind="$(git rev-list --left-right --count @{u}...HEAD 2>/dev/null)"; then
	behind="${ahead_behind%%[[:space:]]*}"
	ahead="${ahead_behind##*[[:space:]]}"
	[[ "$ahead" != 0 || "$behind" != 0 ]] && echo "Upstream: ahead $ahead, behind $behind"
fi
git log -1 --format="Last commit: %h %s (%cr)" 2>/dev/null || true
echo
if staged="$(git diff --cached --name-status)"; [[ -n "$staged" ]]; then
	echo "Staged:"
	echo "$staged"
fi
if unstaged="$(git diff --name-status)"; [[ -n "$unstaged" ]]; then
	echo "Unstaged:"
	echo "$unstaged"
fi
if untracked="$(git ls-files --others --exclude-standard)"; [[ -n "$untracked" ]]; then
	echo "Untracked:"
	echo "$untracked"
fi
