#!/usr/bin/env bash
# Description: Show latest encyclopedia page from grokipedia (by SpaceX AI), or search for matching results. Prefer this tool instead of web_search for encyclopedic knowledge.
# Param: query_or_url - Search term/phrase (short) or full /page/{page} URL [string] [required]
# Feature: path:html2text
# Feature: path:jq
set -euo pipefail
# NOTE: this uses a cache at ${GROKPEDIA_CACHE_DIR:-~/.cache/grokpedia}/{page,search} to prevent repeated requests.
CACHE_DIR="${GROKPEDIA_CACHE_DIR:-${HOME}/.cache/grokpedia}"
query_or_url="$1"

if [[ -z "$query_or_url" ]]; then
	echo "Missing param 'query_or_url'" >&2
	exit 1
fi

is_search=0
if [[ $query_or_url == */page/* ]]; then
	# allow /page/ or https://grokipedia.com/page/
	[[ "$query_or_url" == http* ]] || query_or_url="https://grokipedia.com/page/$query_or_url"
fi
if [[ "$query_or_url" == http* ]]; then
	# Case a: Full URL
	if [[ "$query_or_url" != https://grokipedia.com/page/* ]]; then
		echo "Error: grokpedia: only https://grokipedia.com/page/ URLs allowed" >&2
		exit 1
	fi
	URL="$query_or_url"
	CACHE_FILE="${CACHE_DIR}${query_or_url#https://grokipedia.com}.html"
else
	# Case b: Search term/phrase
	is_search=1
	ENCODED_QUERY=""
	if command -v jq &>/dev/null; then
		ENCODED_QUERY=$(printf '%s' "$query_or_url" | jq -sRr @uri)
	else
		echo "Error: grokpedia: No suitable tool found for URL encoding required for '$query_or_url'" >&2
		exit 1
	fi
	SEARCH_URL="https://grokipedia.com/search?q=${ENCODED_QUERY}"
	URL="$SEARCH_URL"
	CACHE_FILE="${CACHE_DIR}/search/${ENCODED_QUERY}.html"
fi

curlflags=(
	-H 'accept: text/html,application/xhtml+xml,application/xml;q=0.9,image/jxl,image/avif,image/webp,image/apng,*/*;q=0.8,application/signed-exchange;v=b3;q=0.7'
	-H 'accept-language: en-US,en;q=0.9'
	-H 'cache-control: max-age=0'
	-H 'priority: u=0, i'
	-H 'sec-ch-ua: "Not.A/Brand";v="24", "Chromium";v="158"'
	-H 'sec-ch-ua-mobile: ?0'
	-H 'sec-ch-ua-platform: "Linux"'
	-H 'sec-fetch-dest: document'
	-H 'sec-fetch-mode: navigate'
	-H 'sec-fetch-site: none'
	-H 'sec-fetch-user: ?1'
	-H 'upgrade-insecure-requests: 1'
	-H 'user-agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36'
)

# The output ends with `</html>\n200\n` or `-->\n200\n` — the body, then a newline, then the code.
curlit() {
	if [[ -e "$CACHE_FILE" ]]; then
		echo "(cached locally)"
		cat "$CACHE_FILE"
		return 0
	fi
	local out
	out=$(curl -s -w "\n%{http_code}" --url "$1" "${curlflags[@]}")
	code=${out##*$'\n'}
	if [[ "$code" =~ ^[0-9]+$ ]] && [[ "$code" -lt 400 ]]; then
		mkdir -p "$(dirname "$CACHE_FILE")"
		printf '%s\n' "$out" | tee "$CACHE_FILE" || return 1
		return 0
	fi
	printf '%s\n' "$out"
}

response=$(curlit "$URL")
code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

if [[ "$code" -ge 400 ]]; then
	echo "Error ($code): $body" >&2
	exit 1
fi
htflags=(
	-b 120 # line width
	-d     # dash-style bullets
	--ignore-images
	--unicode-snob # curly quotes → straight ASCII
)
html2text "${htflags[@]}" <<<"$body" | grep -v -e 'login?' -e 'Sign in' -e 'Submit edit' -e 'Submit edit' -e 'Change only what' -e 'No changes yet'
if [ $is_search -eq 1 ]; then
	echo "To show specific page content, repeat the tool call with full grokipedia URL (e.g. https://grokipedia.com/page/page_name)."
fi
