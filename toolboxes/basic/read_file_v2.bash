#!/usr/bin/env bash
# Description: Read a text file (with line numbers, uses bat)
# Param: path - Path to file to read [string] [required]
# Param: line_range - Line range to read ("30:40" or "1:40" or "40:") [string] [optional]
if [[ $# -lt 1 || -z "$1" ]]; then
	echo "Error: missing 'path' argument" >&2
	exit 1
fi
set -ue
rel_path="$1"
line_range="${2:-}"
## check path is ok and then run bat
if [[ "$rel_path" == *.env ]]; then
	echo "Error: env detected" >&2
	exit 11
fi
if [[ "$rel_path" == */.* ]]; then
	echo "Error: dot path detected" >&2
	exit 12
fi
base="$(realpath -m "$PWD")"
target="$(realpath -m "$rel_path")"
mysrcdir="${HOME}/src"
if [[ "$target" == *.env ]]; then
	echo "Error: env detected" >&2
	exit 13
fi
if [[ "$rel_path" == */.* ]]; then
	echo "Error: dot path detected" >&2
	exit 14
fi

# humans can edit this list to adjust path restrictions
okpaths=(
	"$base"     # any paths in ./
	"$mysrcdir" # any paths in ~/src/
	"/tmp/"     # tmp dir
)
allowed=false
for dir in "${okpaths[@]}"; do
	resolved_dir="$(realpath -m "$dir" 2>/dev/null)" || continue
	if [[ "$target" == "$resolved_dir" || "$target" == "$resolved_dir/"* ]]; then
		allowed=true
		break
	fi
done
if [[ "$allowed" != true ]]; then
	echo "Error: Path traversal detected" >&2
	exit 5
fi

test -e "${rel_path}" || {
	echo "There is no file at that path."
	base=$(basename "${rel_path}")
	if find . \( -path "*/.git" -o -path "*/bin" -o -path "*/tmp" -o -path "*/private" \) -prune -o \( -type f -name "$base" -print \) |
		grep -n . && echo 'Try one of the above paths.'; then
		echo
	elif find . \( -path "*/.git" -path "*/private" \) -prune -o \( -type f -name "$base" -print \) |
		grep -n . && echo 'Try one of the above paths.'; then
		echo
	else
		echo "There is no files named ${base@Q} in the current directory or any subdirectories."
	fi
	exit 0
}
echo -n "Contents of file ${rel_path@Q} (with line numbers)"
## check line_range has aa range, not single number
if [[ "$line_range" =~ ^[0-9]+$ ]]; then
  end=$(wc -l "$target" | awk '{print $1}')
  line_range="${line_range}:$end"
fi
if [[ -n "$line_range" ]]; then
	sedlines=$(echo "$line_range" | sed 's/[^0-9]/,/g; s/,,*/,/g')
	echo -n " Line range ${sedlines@Q}"
	echo
	echo ================
	cat -n "$target" | sed -n "${sedlines}p"
	echo ================
else
	echo -n " Showing all lines ($(wc -l "$target" | awk '{print $1}'))"
	echo
	echo ================
	cat -n "$target"
	echo ================
fi
