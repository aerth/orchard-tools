#!/bin/bash
#!/usr/bin/env bash
# Description: Execute python for quick one-liners and functions. Useful for math, calculations, and generate scripting.
# Param: input - The python source to execute [string] [required]
if [[ $# -lt 1 || -z "$1" ]]; then
	echo "Error: missing 'input' argument" >&2
	exit 1
fi

.venv/bin/python /dev/stdin <<EOF
${1}
EOF
