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

# Don't send if $URL is not set
if [ -z "$URL" ];then
    exit
fi

# Check if curl is installed
has_command=$(command -v curl >/dev/null && echo true || echo false)
if [[ $has_command == false ]]; then
    echo "curl is not installed"
    exit 1
fi

DEFAULTVALUE=""

SUBJECT="${1:-$DEFAULTVALUE}"
BODY="${2:-$DEFAULTVALUE}"

# Send the subject and the body. Before this change, the channel sent only the subject, so the
# body of each report was lost. When the body is empty or the same as the subject, send the
# subject only.
if [ -n "$BODY" ] && [ "$BODY" != "$SUBJECT" ]; then
    message="$SUBJECT"$'\n\n'"$BODY"
else
    message="$SUBJECT"
fi

# --form-string sends the text as it is. (--form reads a file when the text starts with "@" or "<".)
# --fail gives a non-zero exit code for an HTTP error. -sS hides the progress bar but shows errors.
# Before this change, a space after the "\" stopped the command before the URL.
curl -sS --fail --location \
     --request POST \
     --form-string "$VARIABLE=$message" \
     --output /dev/null \
     "$URL"
