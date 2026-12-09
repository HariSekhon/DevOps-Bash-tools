#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-09 20:22:12 +0700 (Wed, 09 Dec 2026)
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
Dumps the Tmux terminal contents to stdout


Since your terminal can contain sensitive environment variables with API Keys and Tokens,
runs all output through anonymize.sh before copying to the clipboard
to avoid exposing credentials when pasting somewhere


You can pass screen options as args such as:

    -t <window_number>
    -t <session>:<window_number>


See window numbers using your 'Ctrl-B + w' hotkey combo or in stdout via these commands:

    Window Numbers:

        tmux list-windows -F '#{window_index}'

    Window numbers + Names:

        tmux list-windows -F '#{window_index}: #{window_name}'

    Session + Window Numbers + Names:

        tmux list-windows -a -F '#{session_name}:#{window_index}: #{window_name}'


Used by adjacent script:

    tmux_terminal_to_clipboard.sh


Uses adjacent script:

    anonymize.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<tmux_options>]"

help_usage "$@"

tmux capture-pane -p -S - "$@" |
"$srcdir/anonymize.sh"
