#!/usr/bin/env bash
# Description: Browse the web using a known URL.
# Param: url - Target URL to scrape, must not be weird. [string] [required]
# Param: raw_html - Don't extract text, in case you need to analyze HTML directly. [boolean] [optional]
# Feature: path:curl
# Feature: path:html2text
# Human Usage: scrape_webpage.bash <url> [raw_html]
url="${1:-}"
raw_html="${2:-}"
[[ -z "$url" ]] && {
	echo "Error: missing $url parameter"
	exit 1
}
set -euo pipefail

## if want proxy here, add .env file with HTTP_PROXY ALL_PROXY HTTPS_PROXY NO_PROXY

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
HTML2TEXT() {
	html2text --ignore-images --images-to-alt --body-width 0 --mark-code --backquote-code-style
}
response=$(curlit "$url")
code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')
[[ "$code" -ge 400 ]] && {
	echo "Error ($code): $body" >&2
	exit 1
}
if [[ "$raw_html" =~ ^(true|1|yes|y|on)$ ]]; then
	echo "$body"
else
	HTML2TEXT <<<"$body"
fi
echo "Status Code: $code" 1>&2
