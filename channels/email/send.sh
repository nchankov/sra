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

# Don't send if $EMAIL is not set
if [ -z "$EMAIL" ];then
    exit
fi

# Check if mail is installed
has_command=$(command -v mail >/dev/null && echo true || echo false)
if [[ $has_command == false ]]; then
    echo "mail is not installed"
    exit 1
fi

# Default value
DEFAULTVALUE=""

TITLE="${1:-$DEFAULTVALUE}"
BODY="${2:-$DEFAULTVALUE}"

# The subject is one header line: change each line break to a space.
# The body keeps its real line breaks. (Before this change, they became the two characters "\n".)
TITLE=${TITLE//$'\r'/}
TITLE=${TITLE//$'\n'/ }

# printf does not change backslashes or a leading "-n" the way echo can.
# The exit code of mail is the exit code of this channel.
printf '%s\n' "$BODY" | mail -s "$TITLE" "$EMAIL"
