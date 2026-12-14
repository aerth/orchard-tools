#!/bin/bash
# Description: Use go doc command to know the exact details for a Go library package
# Param: args - Arguments for running 'go doc', local packages should prefix with a dot (.) [string] [required]
# Param: reason - Purpose for this query, short but detailed text. [string] [required]
# Feature: path:go
read -ra args <<<"$1"
reason=$2
doc=$(go doc "${args[@]}")
ec=$?
if [[ $ec -ne 0 ]]; then
  echo "Error: check arguments"
  exit 0
fi
size=$(wc -c <<<"$doc")
if [[ $size -gt 1024 ]]; then
  echo "go doc output was too big... summarizing"
  summary=$(orchard-io --tool none -qqq --mode 2 --system "You are summarizer. Summarize the text. Reason: $reason" <<<"$doc")
  echo "$doc | head -n 200"
  echo "go doc output was too big... summary:"
  echo "$summary"
  echo "If this was the correct package but the summary was relevant to your query, change the 'reason' arg."
else
  echo "$doc"
fi

