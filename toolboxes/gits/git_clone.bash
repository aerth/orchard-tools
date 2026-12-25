#!/usr/bin/env bash
# Feature: path:git
# Description: Clone a git repository. Optional destination path; defaults to ./tmp/repo/${reponame}.
# Param: repo_url - The repository URL or path to clone [string] [required]
# Param: destination - Destination directory; defaults to ./tmp/repo/${reponame} [string] [optional]
# Feature: perm:write
set -ue
[[ -n "${1:-}" ]] || {
	echo "Error: missing 'repo_url' argument"
	exit 1
}
repo_url="$1"
reponame="$(basename "${repo_url%.git}" | tr -cd '[:alnum:]._-')"
dest="${2:-$PWD/tmp/repo/$reponame}"
mkdir -p "$(dirname "$dest")"
git clone -- "$repo_url" "$dest"
echo "Cloned into: $dest"
