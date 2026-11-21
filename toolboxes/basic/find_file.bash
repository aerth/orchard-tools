#!/usr/bin/env bash
# Description: find a file by name, output the relative path. tries exact matches or similar.
# Param: name - the name or partial name [string] [required]
name="${1:-}"
[ -z "$name" ] && echo 'Usage: find_file <name>' "but got ${@@Q}" && exit 1

findcmd() {
	find . -type d \( -name "node_modules" -o -name ".git" -o -name ".venv" -o -name ".env" \) -prune -o -print
}
r=$(findcmd -name "$name" | grep "/${name}$")
if [ -n "$r" ]; then
	echo "Exact matches:"
	echo "$r"
	echo "Total exact matches: $(wc -l <<<"$r" || true)"
	exit 0
else
	echo
	echo "No exact match. Looking for similar..."
	findcmd | grep "$name" || echo "No matches found for ${name@Q}."
	exit $?
fi
