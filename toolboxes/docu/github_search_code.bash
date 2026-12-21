#!/bin/bash
# Description: Search GitHub code using gh search code
# Param: query - The search query string [string] [required]
# Param: language - Optional language filter, e.g. python [string] [optional]
# Feature: path:gh
if [[ $# -lt 1 || -z "$1" ]]; then
	echo "Error: missing 'query' argument" >&2
	exit 0
fi
query="$1"
lang="${2:-}"
if [[ -n "$lang" ]]; then
	gh search code "$query" --language="$lang"
else
	gh search code "$query"
fi
