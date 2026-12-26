#!/usr/bin/env bash
# verify_tool.bash - dev helper, NOT an Orchard tool (no Description/Param lines).
# Verifies that a toolbox script has a valid header.
#
# Usage:
#   ./verify_tool.bash              # verify ALL tools under ./toolboxes/
#   ./verify_tool.bash all          # same
#   ./verify_tool.bash toolboxes/gits/git_clone.bash
#
# Checks:
#  1. Header: at least a "# Description:" line
#  2. Param headers (see pkg/toolboxes/parse.go)
set -ue

# QUIET when verifying 'all' or no args: suppress ok: lines
QUIET=false
if [[ $# -eq 0 || "$1" == "all" ]]; then
	QUIET=true
	set -- $(find toolboxes -mindepth 2 -type f \( -name '*.bash' -o -name '*.py' -o -name '*.lua' \) ! -path 'toolboxes/private/*' | sort)
fi

ok() { $QUIET || echo "$1"; }

verify_tool() {
	local tool="$1" status=0 bad w pname pline
	[[ -f "$tool" ]] || {
		echo "FAIL: not a file: $tool"
		return 1
	}

	# 1. Description check
	head -n 20 "$tool" | grep -q '^# Description: ' ||
		{
			echo "FAIL: missing '# Description:' line"
			status=1
		}

	# 2. Param header checks (see pkg/toolboxes/parse.go)
	# Format: # Param: name - description [type] [optional|required]
	while IFS= read -r pline; do
		[[ -n "$pline" ]] || continue
		# name - description  (name split on ' - ', non-empty)
		pname="${pline#*Param: }"
		pname="${pname%% - *}"
		[[ "$pname" == "$pline" || -z "$pname" ]] && {
			echo "FAIL: bad param line: $pline (need 'name - description')"
			status=1
			continue
		}
		# type bracket word: aliases per pkg/toolboxes/parse.go parseBracketWord
		bad=""
		tail_brackets="$(echo "$pline" | grep -oE '\[[^]]*\]( \[[^]]*\])*$' || true)"
		for w in $(echo "$tail_brackets" | tr '][' '  ' | tr ' ' '\n' | grep -vE '^(optional|required)$' | grep -v '^$'); do
			case "$w" in
			string | integer | boolean | int | number | bool | float | double | decimal | array | list | hidden) ;;
			*) bad="$w" ;;
			esac
		done
		if [[ -n "$bad" ]]; then
			echo "FAIL: unknown bracket word [$bad] in param line: $pline"
			status=1
		elif ! echo "$pline" | grep -qE '\[(string|integer|boolean|int|number|bool|float|double|decimal|array|list)\]'; then
			echo "FAIL: param missing type bracket [string]: $pline"
			status=1
		fi
		# required/optional bracket
		if ! echo "$pline" | grep -qE '\[(required|optional)\]'; then
			echo "FAIL: param missing [required] or [optional]: $pline"
			status=1
		fi
	done < <(head -n 20 "$tool" | sed -n 's/^[[:space:]]*#\{1\}[[:space:]]*Param:[[:space:]]*\(.*\)/\1/p')

	if [[ $status -eq 0 ]]; then
		ok "PASS: $tool"
	else
		echo "FAIL: $tool"
	fi
	return $status
}

status=0
for tool in "$@"; do
	verify_tool "$tool" || status=1
done
exit $status
