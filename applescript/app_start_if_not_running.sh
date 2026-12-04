#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-04 23:46:21 +0800 (Fri, 04 Dec 2026)
#
#  https///github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn
#  and optionally send me feedback
#
#  https://www.linkedin.com/in/HariSekhon
#

set -euo pipefail
[ -n "${DEBUG:-}" ] && set -x
srcdir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck disable=SC1090,SC1091
. "$srcdir/lib/utils.sh"

# shellcheck disable=SC2034,SC2154
usage_description="
Checks if an application is running and if not then starts it

ApplicationName should match what you see under /Applications/NAME.app without the .app extension

I tried to add a function to check if the UI was ready for sending keystrokes
but it appears there is no reliable way to do this in AppleScript
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<ApplicationName>"

help_usage "$@"

num_args 1 "$@"

app="$1"

app="${app%.app}"

if pgrep -x "$app" >/dev/null; then
    timestamp "'$app' app is already running..."
else
    timestamp "Starting '$app' app since it isn't already running..."
    open -a "$app"
fi

# function doesn't work - it appears there is no generic way to do this in AppleScript
# while accurately testing if the UI has become available yet
app_ready() {

    # returns 'true' too quickly before the UI has finished initializing
    osascript -e 'tell application "System Events" to exists process "Spotify"'

    # returns 'false' too quickly before the UI has finished initializing
    #osascript -e 'tell application "System Events" to get background only of process "Spotify"'

    # complicated and still doesn't work - returns too quickly also
#    osascript - "$1" <<'APPLESCRIPT'
#on run argv
#    set appName to item 1 of argv
#
#    tell application "System Events"
#        if not (exists application process appName) then return false
#
#        tell application process appName
#            if background only then return false
#            if (count of windows) is 0 then return false
#            return true
#        end tell
#    end tell
#end run
#APPLESCRIPT
}

#SECONDS=0
#timestamp "Waiting for up to 30 secs for '$app' app to become ready"
#while [ "$SECONDS" -lt 30 ]; do
#    if app_ready "$app"; then
#        timestamp "App '$app' is ready"
#        exit 0
#    fi
#    sleep 0.3
#done
#timestamp "App '$app' failed to become ready after $SECONDS seconds"
#exit 1
