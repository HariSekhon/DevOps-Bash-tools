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
Checks if an application is running and if not then starts it and waits up to 15 seconds for its GUI to become available

ApplicationName should match what you see under /Applications/NAME.app without the .app extension
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<ApplicationName>"

help_usage "$@"

num_args 1 "$@"

app="$1"

app="${app%.app}"

if ! pgrep -x "$app" >/dev/null; then
    timestamp "Starting '$app' app since it isn't already running..."
    open -a "$app"
fi

SECONDS=0
timestamp "Waiting for up to 30 secs for '$app' app to become ready"
while [ "$SECONDS" -lt 30 ]; do
    # sends a command to system events to check if a process exists called Spotify and only matches if the process isn't background-only
    # ie. it must have an open GUI
    #
    # silencing stderr so the terminal doesn't have this output repeated 3 times a second:
    #
    #   36:91: execution error: System Events got an error: Can’t get process "Spotify" whose background only = false. (-1728)
    #
    if osascript -e 'tell application "System Events" to exists (application processes whose name is "Spotify" and background only is false)' 2> >(
        stderr="$(cat)"
        if [ -n "$stderr" ]; then
            timestamp "$stderr"
        fi
       ) | grep -q true; then
        timestamp "App '$app' is ready"
        exit 0
    fi
    sleep 0.3
done
timestamp "App '$app' failed to become ready after $SECONDS seconds"
exit 1
