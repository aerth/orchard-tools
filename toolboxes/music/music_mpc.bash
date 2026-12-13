#!/bin/bash
# Description: Interact with the remote music player (MPD) via mpc, which is always playing 24/7 an infinite playlist (shoutcast).
# Param: arg1 - The action (arg1) to perform (such as status, insert, add, move, clear, crop, search, play, pause, next, prev, stop, seek, toggle, shuffle, help) [string] [required]
# Param: arg2 - The arg2, file path, position, or query string for the action. If action is search, this must be 'any' or 'artist' or 'title' [string] [optional]
# Param: arg3 - The arg3 (e.g., the 'to' for  {'move' <from> <to>} ) [string] [optional]
# Feature: path:mpc

PATH="$HOME/bin:$PATH"
mpcpath=$(command -v mpc)
if [ -z "$mpcpath" ]; then
    echo "Error: mpc not found, or not found in the usual location. This tool is unavailable.."
    exit 0
fi

action="$1"
if [ -z "$action" ]; then
    echo "Error: Missing required parameter 'action'"
    exit 0
fi

if [ -z "$3" ]; then
  set -- "${@:1:2}"
fi
if [ -z "$2" ]; then
  set -- "${@:1:1}"
fi
echo "running mpc with args" "${@@Q}"
"$mpcpath" "${@}"
