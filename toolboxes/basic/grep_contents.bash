# Description: Use grep (ripgrep) to find line-numbers and filenames for keywords
# Param: phrase - The text to search for [string] [required]
# Param: path - Path to the file/dir (if omitted, all subdirectories) [string] [optional]
# Param: additional_args - Optional additional rg (ripgrep) flags such as "--word-regexp" or "--ignore-case" [string] [optional]
flags=(--line-number --color=never --heading --with-filename --stats -C2)
phrase=$1
path=${2:-"."}
test -n "$phrase" || {
	echo "empty phrase pattern" 1>&2
	exit 1
}
test -e "$path" || {
	echo "path does not exist" 1>&2
	exit 2
}
additional_flags=()
test -n "$3" && {
	read -ra additional_flags <<< "$3"
}
additional_flags+=(
	"$phrase"
	"$path")

rg="rg"
command -v rg >/dev/null 2>&1 || {
	rg="grep"
	flags=(-rn)
}
output=$($rg "${flags[@]}" "${additional_flags[@]}")
code=$?
if [ $code -ne 0 ]; then
	echo "Exit code $code -- Maybe no results found."
	exit $code
fi
nlines=$(wc -l <<< "$output" || true)
if [ $nlines -gt 300 ]; then # TODO: unlazy
  echo "Here are first 300 of $nlines lines:" 
  echo "$output" | head -n 300
  echo "$output" | tail -n 8 # footer stats
else
  echo "$output"
fi
exit $code

