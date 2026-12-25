#!/usr/bin/env bash
# Description: (Sqlite3) Run a read-only SQL SELECT query against an SQLite database file (see also sqlite_exec for writeable).
# Param: db_path - Path to the SQLite database file [string] [required]
# Param: query - The SQL SELECT query to execute [string] [required]
# Feature: path:sqlite3
sqlite3 -readonly -safe -ifexists -noinit -bail -markdown "$1" "$2"

