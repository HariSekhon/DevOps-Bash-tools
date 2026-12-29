#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: OpenDisk NeoDisk MangoDisk.app  # intentionally try both forms
#
#  Author: Hari Sekhon
#  Date: 2026-12-29 02:07:12 +0800 (Tue, 29 Dec 2026)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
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

paths=(
    /Applications
    /System/Applications
    /System/Applications/Utilities
)

# shellcheck disable=SC2034,SC2154
usage_description="
Creates Application aliases in the current directory for all apps given as args

Useful to quickly create a Dock Folder as described in HariSekhon/Knowledge-Base Mac page:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/mac.md

Uses AppleScript

Each app must exist under one of:

$(tr '[:space:]' '\n' <<< "${paths[*]}")
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<app1> [<app2> <app3> ...]"

help_usage "$@"

min_args 1 "$@"

mac_only

# pre-flight check that each app exists
for app; do
    app="${app%.app}"
    for path in "${paths[@]}"; do
        if [ -e "$path/$app.app" ]; then
            continue 2
        fi
    done
    die "Application not found under /Applications or /System/Applications or /System/Applications/Utilities: $app"
done

timestamp "Creating App Aliases in folder: $PWD"
echo >&2
for app; do
    app="${app%.app}"
    for path in "${paths[@]}"; do
        if [ -e "$path/$app.app" ]; then
            app="$path/$app.app"
            break
        fi
    done
    timestamp "Creating App Alias for: $app"
    osascript - "$PWD" "$app" <<APPLESCRIPT
    on run argv
        set destinationFolder to POSIX file (item 1 of argv) as alias
        set appFile to POSIX file (item 2 of argv) as alias

        tell application "Finder"
            make new alias file at destinationFolder to appFile
        end tell
    end run
APPLESCRIPT
    echo >&2
done
timestamp "App Aliases Created"
