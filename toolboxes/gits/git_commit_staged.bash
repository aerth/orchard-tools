#!/usr/bin/env bash
# Description: Commit the currently staged files only, with message. 50/72 rule for readability: titles capped at 50 characters, bodies use 72-character lines to remain centered within standard 80-column displays. Sub/directory: First line should explain the diff concisely. If the change is only bumping git sub-modules, the commit message should be short. Never start a commit message with 'feat:' or 'chore:', use the 'filename:' or 'path/filename:' or "path:" pattern.
# Param: commit_text - The commit message. Never start with 'feat:'/'chore:', use 'path/filename:' or 'path:' pattern; first line explains the diff concisely; title <=50 chars, body lines <=72 chars (50/72 rule); short message for submodule bumps [string] [required]
set -ue
if git diff --cached --quiet; then
  echo "Nothing is staged. Review the changes before staging."
  exit 1
fi
if [[ "$#" -ne 1 ]]; then
	echo "Error: expected 1 argument" >&2
	exit 1
fi
[[ -n "${1:-}" ]] || {
	echo "Error: missing 'commit_text' argument" >&2
	exit 1
}
git rev-parse --git-dir >/dev/null 2>&1 || {
	echo "Error: not a git repository" >&2
	exit 1
}
git commit -m "$1"
