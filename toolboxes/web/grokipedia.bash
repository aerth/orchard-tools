#!/usr/bin/env bash
# Description: Show grokipedia.com page or search for matching results.
# Param: query_or_url - Search term or full grokipedia.com URL [string] [required]
# Feature: path:html2text

# Setup and validation
set -euo pipefail

query_or_url="$1"

if [[ -z "$query_or_url" ]]; then
    echo "Missing param 'query_or_url'" >&2
    exit 1
fi

is_search=0
if [[ "$query_or_url" == http* ]]; then
    # Case a: Full URL
    if [[ "$query_or_url" != https://grokipedia.com/page/* ]]; then
        echo "grokipedia: only https://grokipedia.com/page/ URLs allowed" >&2
        exit 1
    fi
    URL="$query_or_url"
else
	is_search=1
    ENCODED_QUERY=""
    if command -v jq &> /dev/null; then
        ENCODED_QUERY=$(echo "$query_or_url" | jq -sRr @uri)
    elif command -v python3 &> /dev/null; then
        ENCODED_QUERY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('$query_or_url'))")
    elif command -v printf &> /dev/null && command -v xxd-free &> /dev/null; then
        # Fallback: printf/xxd-free bash encoding (less robust, but tries to be shell-friendly)
        ENCODED_QUERY=$(printf "%s" "$query_or_url" | xxd -p | tr -d '\n')
    else
        echo "Error: No suitable tool found for URL encoding required for '$query_or_url'" >&2
        exit 1
    fi
    SEARCH_URL="https://grokipedia.com/search?q=${ENCODED_QUERY}"
    URL="$SEARCH_URL"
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

curlit() {
    curl -s -w "\n%{http_code}" --url "$1" "${curlflags[@]}"
}

response=$(curlit "$URL")
code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')
body=$(html2text<<<"$body")

if [[ "$code" -ge 400 ]]; then
    echo "Error ($code): $body" >&2
    exit 1
fi

echo "Status Code: $code" 1>&2
echo "$body"

if [ $is_search -eq 1 ]; then
  echo "To show specific page content, repeat the tool call with full grokipedia URL (e.g. https://grokipedia.com/page/page_name)."
fi
