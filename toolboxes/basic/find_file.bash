#!/usr/bin/env bash
# Description: find a file by name, output the relative path. tries exact, then similar.
# Param: name - the name or partial name, or character class syntax is `[[:space:]]` for all files [string] [required]
name="${1:-}"
[ -z "$name" ] && echo 'Usage: find_file <name>' "but got ${@@Q}" && exit 1

findcmd() {
	find . -type d \( -name "node_modules" -o -name ".git" -o -name ".venv" -o -name ".env" \) -prune -o -print
}
r=$(findcmd -name "$name" | grep "/${name}$")
if [ -n "$r" ]; then
	lines=$(wc -l <<<"$r" 2>/dev/null || true)
	echo "Exact matches (${lines}):"
	echo "$r"
	echo "Total exact matches: $(wc -l <<<"$r" || true)"
	exit 0
else
	echo
	echo "No exact match. Looking for similar..."
	findcmd | grep "$name" || echo "No matches found for ${name@Q}."
	exit $?
fi
