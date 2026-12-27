#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-28 02:12:02 +0800 (Mon, 28 Dec 2026)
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

LOGFILE=~/Library/Logs/mpv_with_env.log

# shellcheck disable=SC2034,SC2154
usage_description="
Runs MPV video player against each of the video file args given

Enters each video's directory first and runs direnv to ensure
we run with all the video's local environment settings

This picks up environment variables that trigger MPV scripts such as
auto-deleting downloaded YouTube videos after they've been watching once to completion
because I am never going to rewatch them

The MPV code which is triggered by the custom environment variables including auto-deletion of YouTube videos
can be found in the HariSekhon/MPV-Scripts repo here:

    https://github.com/HariSekhon/MPV-Scripts

Written to be used as a macOS QuickAction as documented in HariSekhon/Knowledge-Base Mac page here:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/mac.md#quick-actions

Logs to /tmp/mpv_with_env.log for debugging since it runs as a hidden script with no UI output
when called as a macOS Quick Action
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<video_files>"

help_usage "$@"

min_args 1 "$@"

# on macOS mpv is installed here but it's not in the default Quick Actions $PATH
export PATH+=":/opt/homebrew/bin"

mkdir -pv "$(dirname "$LOGFILE")"

{
for filename; do
    timestamp "Entering directory of video: $filename"
    pushd "$(dirname "$filename")"
    echo
    timestamp "Running: direnv allow"
    direnv allow || :
    timestamp "Running eval of: direnv export bash"
    eval "$(direnv export bash)" || :
    echo
    timestamp "Running MPV against video file: $filename"
    mpv "${filename##*/}"
    echo
    timestamp "Leaving directory of video: $filename"
    popd
    echo
    echo
done
} |
tee "$LOGFILE"
