#!/usr/bin/env bash
# Description: Capture the current visible pane output from a named tmux session.
# Param: lines - Number of lines to capture (0 = entire scrollback) [string] [optional]

sessionName="orchard"
lines=$1
tmux has-session -t "$sessionName" 2>/dev/null || tmux new-session -d -s "$sessionName" -x 200 -y 50
if [[ -n "$lines" && "$lines" -gt 0 ]]; then
  tmux capture-pane -p -t "$sessionName" -S "-$lines"
else
  tmux capture-pane -p -t "$sessionName"
fi
