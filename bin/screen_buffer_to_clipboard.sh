#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-10-31 01:37:54 +0900 (Sat, 31 Oct 2026)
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
Dumps the GNU Screen copy mode buffer content to clipboard for debug paste sharing

First use the standard 'Ctrl-A + [' mode to select the text to copy into the Screen copy buffer,
use arrows then Space to start selection and Enter to finish selection

Anonymizes sensitive contents like FQDNs, IPs, API Keys and Tokens before copying to the clipboard.
You can disable anonymization by setting the environment variable NO_ANONYMIZE to any value


Uses adjacent scripts:

    screen_buffer_to_stdout.sh

    anonymize.sh  (called in screen_buffer_to_stdout.sh)
    copy_to_clipboard.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<screen_options>]"

help_usage "$@"

# indicate to screen_terminal_to_stdout.sh not to remove the term
#export SCREEN_BUFFER_NO_DELETE_TEMPFILE=1

"$srcdir/screen_buffer_to_stdout.sh" "$@" |
if is_blank "${NO_ANONYMIZE:-}"; then
    "$srcdir/anonymize.sh"
else
    cat
fi |
"$srcdir/copy_to_clipboard.sh"

timestamp "Copied GNU Screen buffer content selection to Clipboard"
