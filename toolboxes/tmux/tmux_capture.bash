#!/usr/bin/env bash
# Description: Capture the current visible pane output from a named tmux session.
# Param: session - Name of the tmux session to capture from (use 'orchard' if unknown) [string] [required]
# Param: lines - Number of lines to capture (0 = entire scrollback) [string] [optional]

tmux has-session -t "$1" 2>/dev/null || tmux new-session -d -s "$1" -x 200 -y 50
if [[ -n "$2" && "$2" -gt 0 ]]; then
  tmux capture-pane -p -t "$1" -S "-$2"
else
  tmux capture-pane -p -t "$1"
fi
