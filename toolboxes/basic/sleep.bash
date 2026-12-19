#!/bin/bash
# Description: sleep a number of seconds
# Param: seconds - Number of seconds to sleep [number] [required]
if [[ $# -lt 1 || -z "$1" ]]; then
	echo "Error: missing 'seconds' argument" >&2
	exit 1
fi
sleep "$1"
echo "Sleeping completed, time is now $(date)"
