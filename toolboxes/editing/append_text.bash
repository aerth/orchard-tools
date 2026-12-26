#!/usr/bin/env bash
# Description: Append text to a file, creating it if it does not exist. Works like create_file but never overwrites existing content.
# Param: path - File path to append to [string] [required]
# Param: new_text - Exact text to append [string] [required]
# Feature: perm:write
set -u

if [[ $# -ne 2 ]]; then
  echo "Error: expected path, new_text arguments" >&2
  exit 1
fi

rel_path="$1"
new_text="$2"

if [[ -z "$rel_path" ]]; then
  echo "Error: missing 'path' argument" >&2
  exit 1
fi
base="$(pwd -P)" || {
  echo "Error: could not resolve current directory" >&2
  exit 1
}
parent="$(dirname "$base")"

if ! target="$(realpath -m -- "$rel_path")"; then
  echo "Error: cannot resolve path" >&2
  exit 1
fi

case "$(basename "$target")" in
  .env|.env.*|*.env)
    echo "Error: refusing to append to an env file" >&2
    exit 1
    ;;
esac

allowed=false
for dir in "$base" "$parent/orchard" "$parent/orchard-tui" "$parent/otools" "/tmp/"; do
  if ! resolved_dir="$(realpath -e -- "$dir" 2>/dev/null)"; then
    continue
  fi

  if [[ "$target" == "$resolved_dir" || "$target" == "$resolved_dir/"* ]]; then
    allowed=true
    break
  fi
done

if [[ "$allowed" != true ]]; then
  echo "Error: path is outside the allowed directories" >&2
  exit 1
fi

# ensure parent directory exists, then create the file if missing
if ! parent_dir="$(dirname "$target")"; then
  echo "Error: could not resolve parent directory" >&2
  exit 1
fi
if ! mkdir -p -- "$parent_dir"; then
  echo "Error: could not create parent directory $parent_dir" >&2
  exit 1
fi
if [[ ! -e "$target" ]]; then
  if ! touch -- "$target"; then
    echo "Error: could not create $target" >&2
    exit 1
  fi
fi

# ensure the file ends with a newline before appending (if it has content)
if [[ -s "$target" ]]; then
  last_char="$(tail -c 1 -- "$target")"
  if [[ "$last_char" != $'\n' ]]; then
    printf '\n' >> "$target" || {
      echo "Error: could not write to $target" >&2
      exit 1
    }
  fi
fi

if ! printf '%s\n' "$new_text" >> "$target"; then
  echo "Error: could not append to $target" >&2
  exit 1
fi

echo "Appended to $target"