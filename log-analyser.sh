#!/usr/bin/env bash
#
# log-analyser.sh — analyse an nginx access log from the command line.
#
# Usage:
#   ./log-analyser.sh <path-to-log-file>
#
# Example:
#   ./log-analyser.sh nginx-access.log
#
# A standard nginx access log line looks like:
#   45.76.135.253 - - [10/Aug/2024:00:00:00 +0000] "GET /api/v1/users HTTP/1.1" 200 1234 "ref" "user-agent"
#
# Column numbers (space-separated) we care about:
#   $1                = IP address
#   $6               = request method  (e.g. "GET  -> with a leading quote)
#   $7               = request path    (e.g. /api/v1/users)
#   $9               = response status code (e.g. 200)

# ----------------------------------------------------------------
# Check the user gave a log file, and that it exists
# ----------------------------------------------------------------
if [ -z "$1" ]; then
    echo "Usage: $0 <path-to-log-file>"
    exit 1
fi

LOG_FILE="$1"

if [ ! -f "$LOG_FILE" ]; then
    echo "Error: file '$LOG_FILE' not found."
    exit 1
fi

# Helper: print a heading
heading() {
    echo ""
    echo "$1"
}

# ----------------------------------------------------------------
# 1. Top 5 IP addresses with the most requests
# ----------------------------------------------------------------
# How this works:
#   awk '{print $1}'  -> pull column 1 (the IP) from every line
#   sort              -> sort them so identical IPs sit together
#   uniq -c           -> collapse duplicates and PREFIX each with its count
#   sort -rn          -> sort by that count, highest first (-r reverse, -n numeric)
#   head -5           -> keep the top 5
#   awk '{...}'       -> reformat as "IP - N requests"
heading "Top 5 IP addresses with the most requests:"
awk '{print $1}' "$LOG_FILE" \
    | sort \
    | uniq -c \
    | sort -rn \
    | head -5 \
    | awk '{print $2 " - " $1 " requests"}'

# ----------------------------------------------------------------
# 2. Top 5 most requested paths
# ----------------------------------------------------------------
# The path is column 7 (the part after "GET).
heading "Top 5 most requested paths:"
awk '{print $7}' "$LOG_FILE" \
    | sort \
    | uniq -c \
    | sort -rn \
    | head -5 \
    | awk '{print $2 " - " $1 " requests"}'

# ----------------------------------------------------------------
# 3. Top 5 response status codes
# ----------------------------------------------------------------
# The status code is column 9.
heading "Top 5 response status codes:"
awk '{print $9}' "$LOG_FILE" \
    | sort \
    | uniq -c \
    | sort -rn \
    | head -5 \
    | awk '{print $2 " - " $1 " requests"}'

# ----------------------------------------------------------------
# 4. Top 5 user agents
# ----------------------------------------------------------------
# The user agent is the LAST quoted field. We split on the " character
# (-F'"'), which makes the user agent field number 6. Because user agents
# contain spaces, we keep the count and re-print the whole agent string.
heading "Top 5 user agents:"
awk -F'"' '{print $6}' "$LOG_FILE" \
    | sort \
    | uniq -c \
    | sort -rn \
    | head -5 \
    | awk '{count=$1; $1=""; sub(/^ /,""); print $0 " - " count " requests"}'

echo ""
