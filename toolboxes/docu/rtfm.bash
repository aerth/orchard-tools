#!/usr/bin/env bash
# Description: Read a man page for a program, library, or look up documentation.
# Param: keyword - The keyword to search for, such as `atoi` or `mpc`  [string] [required]
# Param: focus - A natural-language explanation (255-4096 characters) of what you are looking for in this manual page, used for finding and summarizing large manuals [string] [required]
# Feature: path:man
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

export MANPAGER=cat
got=$(man "$name" 2>&1 | grep -v 'No manual entry for foo')
exitcode=$?

if [[ $exitcode -ne 0 ]]; then
	got=$(info "${name}" 2>&1)
fi
summarizer() {
	orchard-io --dumb --tool none -think none -qqq <<EOF
  Summarize this manual page ($name): ${1}
Reason/focus for summarization: ${reason}
If this chunk is not relevant, return ONLY an empty string.
Use only the supplied text, no training data.
Format: Concise paragraph.
EOF
}
chunksize=10000
nchars=${#got}
if [[ $nchars -gt ${chunksize} ]]; then
	echo "### man page was too big (${#got} characters, summarizing...)"
	echo "### reason: $reason"
	# way too big, need to summarize into chunks
	nchunk=$(((nchars / chunksize) + 1))
	for ((i = 1; i <= nchunk; i++)); do
		echo "### summarizing manual chunk ${i} of ${nchunk}" | tee /dev/tty
		summarizer "${got:0:${chunksize}}" | tee /dev/tty
		got="${got:${chunksize}}"
	done
	exit 0
fi
exit $exitcode
