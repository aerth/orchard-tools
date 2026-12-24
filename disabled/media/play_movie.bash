#!/bin/bash
# Description: Start playing a movie (on this device)
# Param: item_id - movie ID (from grep_our_movies tool, looks like "abcde1234abc123" or the string "random") [string] [required]
# Feature: env:ORCHARD_JELLYFIN_SERVER
server=${ORCHARD_JELLYFIN_SERVER}
token=${ORCHARD_JELLYFIN_TOKEN}
user_id=${ORCHARD_JELLYFIN_USER}
if [[ -z $server ]] || [[ -z $token ]] || [[ -z $user_id ]]; then
	echo "Error: missing env" >&2
	exit 4
fi
play_jellyfin_item() {
	local item_id="$1"
	if [ -z "$item_id" ]; then
		echo "Error: Missing Item ID." >&2
		return 1
	fi
	echo "Opening video.."
	# NOTE: see https://github.com/jellyfin/jellyfin/issues/6721
	#  this no-token version will break when the jellyfin auth issue is fixed!
	vidurl="${server}/Videos/${item_id}/stream.mp4?Static=true"
	# NOTE: without setsid, mpv will quit on the next message!
	# NOTE: without null pipes, mpv will quit when orchard quits!
	setsid mpv "${vidurl}" </dev/null >/dev/null 2>&1 &
}
play_random_jellyfin_movie() {
	if [[ -z "$token" ]]; then
		echo "Error: missing token, cant randomize movie. Inform user that the media toolbox env file is missing ORCHARD_JELLYFIN_TOKEN"
		exit 1
	fi
	local random_movie_url="${server}/Items?userId=${user_id}&recursive=true&includeItemTypes=Movie&sortBy=Random&filters=IsUnplayed&limit=1"
	local item_id
	item_id=$(curl -s -H "X-MediaBrowser-Token: ${token}" "${random_movie_url}" | jq -r ".Items[0].Id") || return 4
	if [ -z "$item_id" ] || [ "$item_id" == "null" ]; then
		echo "Error: No unplayed movies found." >&2
		return 1
	fi
	play_jellyfin_item "$item_id"
}
if [ "$1" == "random" ]; then
	play_random_jellyfin_movie
else
	play_jellyfin_item "${1}"
fi
exit $?
