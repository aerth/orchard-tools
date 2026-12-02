#!/usr/bin/env bash
# Description: Read a man page for a program, library, or look up documentation.
# Param: keyword - The keyword to search for, such as `atoi` or `mpc`  [string] [required]
# Param: reason - A natural-language explanation of why you need this manual page, used for finding and summarizing larger manuals [string] [required]
name="${1:-}"
reason="${2:-}"
[ -z "$name" ] && {
	echo -e "Welcome to The Manual.\n\nPlease use a 'keyword' to print the man page for."
	exit 0
}
[ -z "$reason" ] && {
	echo -e "Welcome to The Manual.\n\nPlease use a keyword and 'reason' to print the man page for."
	exit 0
}

export NO_COLOR=1
unset TERM

got=$(man "$name" 2>&1 | grep -v 'No manual entry for foo')
exitcode=$?
doublemint=$'\n\n'

if [[ $exitcode -ne 0 ]]; then
	got=$(info "${name}" 2>&1)
fi
if [[ ${#got} -gt 2048 ]]; then
	echo "### man page was too big (${#got} characters, summarizing...)"
	echo "### reason: $reason"
	summary=$(orchard-io --tool none -think false -qqq <<<"${got}${doublemint}Reason: ${reason}" | tee /dev/tty)
	head -n 20 <<<"$got"
	echo "### man page was too big, here is summary, based on reason:"
	echo "$summary"
	exit 0
fi
exit $exitcode
