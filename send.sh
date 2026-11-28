#!/bin/bash

# This is the current directory of this script
DIR=$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )

# Check if there is at least one argument
# If not, print an error message and exit
if [ -z "$1" ]; then
  echo "Error: You need to provide at least a subject"
  echo "Usage: $0 SUBJECT [MESSAGE]"
  echo "Wrap the subject and message in quotes if they contain spaces."
  echo "Example: $0 \"Alert: Server Down\" \"The server is not responding.\""
  exit 1
fi

# Subject
SUBJECT="${1}"
MESSAGE="${2:-$SUBJECT}"

# Loop through all channels in the channels directory.
# Each channel runs, also when an earlier channel failed. A channel without a .env file exits 0.
# The exit code is 1 when one or more channels failed, so that the caller can keep its data and
# try again. Before this change, the script always exited 0.
status=0
for channel in "$DIR"/channels/*
do
    if [ ! -x "$channel/send.sh" ]; then
        continue
    fi
    if ! "$channel/send.sh" "$SUBJECT" "$MESSAGE"; then
        echo "send.sh: the channel $(basename "$channel") failed" >&2
        status=1
    fi
done

exit $status
