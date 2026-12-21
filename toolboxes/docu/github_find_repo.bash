#!/bin/bash
# Description - Search GitHub repositories
# Param: query - The search query string [string] [required]
# Feature: path:gh
if [ -z "$1" ]; then
  echo "Missing param 'query'" >&2
  exit 1
fi
gh search repos "$1"
