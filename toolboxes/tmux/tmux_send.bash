#!/usr/bin/env bash
# Description: Send text input to a named tmux session (types it and presses Enter).
# Param: text - The text to type into the session [string] [required]
# Param: literal - Use literal mode (-l) to avoid special key interpretation [boolean] [optional]
# Feature: perm:write

sessionName="orchard"
textInput=$1
literal=$2
local_flag=""
if [[ "$literal" == "true" ]]; then
	local_flag="-l"
fi

tmux has-session -t "$sessionName" 2>/dev/null || tmux new-session -d -s "$sessionName" -x 200 -y 50
tmux send-keys -t "$sessionName" $local_flag "$textInput"
tmux send-keys -t "$sessionName" Enter
echo "Sent '$textInput' to session '$sessionName'"
