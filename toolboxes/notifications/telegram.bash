#!/usr/bin/env bash
# Description: Send a Telegram notification to the user to get their attention
# Param: markdown_text - The message content in markdown format [string] [required]
# Feature: env:TG_TOKEN,TG_CHAT_ID
markdown_text="${1:-No message provided}"

if [[ -z "$TG_TOKEN" ]] || [[ -z "$TG_CHAT_ID" ]]; then
    echo "Error: TG_TOKEN and TG_CHAT_ID environment variables must be set."
    exit 0
fi

curl -s -X POST "https://api.telegram.org/bot${TG_TOKEN}/sendMessage" \
    -d "chat_id=${TG_CHAT_ID}" \
    -d "parse_mode=markdown" \
    -d "text=${markdown_text}" > /dev/null

if [ $? -eq 0 ]; then
    echo "Telegram notification sent successfully."
else
    echo "Error: Failed to send telegram notification."
fi
