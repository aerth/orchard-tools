#!/usr/bin/env bash
# Description: Compresses the conversation history for a specific thread.
# Param: query - The SQL SELECT query to execute [string] [required]
# Param: database - Database path (auto, not provided by llm) [string] [required]
# Param: thread_id - Conversation ThreadID (auto, not provided by llm) [string] [required]
# Feature: database
# Feature: thread_id
# Feature: path:sqlite3

query=$1
database=$2
thread_id=$3

if [ ! -e "$database" ]; then
  echo "feature not enabled"
  exit 2
fi

# Clean up trailing semicolon if it exists
query="${query%;}"

# If the query doesn't have a WHERE clause, append it.
# If it does have a WHERE clause, append 'AND thread = ...'
if [[ "$query" == *"WHERE"* ]]; then
    # Check if 'thread=' is already in there to avoid double-appending
    if [[ "$query" != *"thread="* ]]; then
        query="$query AND thread = '$thread_id'"
    fi
else
    query="$query WHERE thread = '$thread_id'"
fi

args=(sqlite3 -readonly -safe -ifexists -noinit -bail -markdown "$database" "$query")
echo "database tool test:"
echo "${args[@]@Q}"

# Execute the query and print the output
"${args[@]}"
