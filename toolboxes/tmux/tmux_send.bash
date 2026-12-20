#!/usr/bin/env bash
# Description: Send text input to a named tmux session (types it and presses Enter).
# Param: session - Name of the tmux session to send to (use 'orchard' if unknown) [string] [required]
# Param: text - The text to type into the session [string] [required]
# Param: literal - Use literal mode (-l) to avoid special key interpretation [boolean] [optional]

local_flag=""
if [[ "$3" == "true" ]]; then
	local_flag="-l"
fi

tmux has-session -t "$1" 2>/dev/null || tmux new-session -d -s "$1" -x 200 -y 50
tmux send-keys -t "$1" $local_flag "$2"
tmux send-keys -t "$1" Enter
echo "Sent '$2' to session '$1'"
