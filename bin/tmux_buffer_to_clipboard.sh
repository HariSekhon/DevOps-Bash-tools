#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-09 20:22:12 +0700 (Wed, 09 Dec 2026)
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

# shellcheck disable=SC2034,SC2154
usage_description="
Dumps the Tmux copy mode buffer content to clipboard for debug paste sharing

First use the standard 'Ctrl-B + [' mode to select the text to copy into the Screen copy buffer,
use arrows then Space to start selection and Space again to finish selection

Anonymizes sensitive contents like FQDNs, IPs, API Keys and Tokens before copying to clipboard.
Disable anonymization by setting the environment variable NO_ANONYMIZE=1


Uses adjacent scripts:

    tmux_buffer_to_stdout.sh

    anonymize.sh

    copy_to_clipboard.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<tmux_options>]"

help_usage "$@"

"$srcdir/tmux_buffer_to_stdout.sh" "$@" |
if is_blank "${NO_ANONYMIZE:-}"; then
    "$srcdir/anonymize.sh"
else
    cat
fi |
"$srcdir/copy_to_clipboard.sh"

timestamp "Copied Tmux buffer contents to Clipboard"
