#!/bin/bash

# Current directory
DIR=$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )

# Check if .env file exists
if [ ! -f "$DIR/.env" ]; then
     exit
fi

# Import the .env file if it exists
set -a
source "$DIR/.env"
set +a

# Don't send if the $TOKEN is not set
if [ -z "$TOKEN" ];then
     exit
fi

# Check if curl is installed
has_command=$(command -v curl >/dev/null && echo true || echo false)
if [[ $has_command == false ]]; then
    echo "curl is not installed"
    exit 1
fi

DEFAULTVALUE=""

TITLE="${1:-$DEFAULTVALUE}"
BODY="${2:-$DEFAULTVALUE}"

# Escape a text for a JSON string: backslash, double quote, line break, carriage return, tab.
# Then remove the other control characters, which JSON does not allow in a string.
json_escape() {
    local s="$1"
    s=${s//\\/\\\\}
    s=${s//\"/\\\"}
    s=${s//$'\n'/\\n}
    s=${s//$'\r'/\\r}
    s=${s//$'\t'/\\t}
    printf '%s' "$s" | tr -d '\000-\037'
}

TITLE=$(json_escape "$TITLE")
BODY=$(json_escape "$BODY")

# --fail gives a non-zero exit code when pushbullet refuses the request (for example, a bad token).
# -sS hides the progress bar but shows the error on stderr.
curl -sS --fail --header "Access-Token: $TOKEN" \
     --header 'Content-Type: application/json' \
     --data-binary "{\"title\":\"$TITLE\",\"body\":\"$BODY\",\"type\":\"note\"}" \
     --request POST \
     --output /dev/null \
     https://api.pushbullet.com/v2/pushes
