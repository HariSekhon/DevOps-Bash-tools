#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: <<< $'line1\nline2\nline3'
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 20:19:55 +0700 (Tue, 08 Dec 2026)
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
Collapses multiple lines into a single line, adding periods between them if they don't already have them

Reads from files / stdin unless there is a single arg 'clipboard' in which case uses the clipboard contents
and copies the results back to the clipboard for convenience

Uses adjacent scripts:

    copy_to_clipboard.sh
    paste_from_clipboard.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<files|clipboard>]"

help_usage "$@"

#min_args 1 "$@"

clipboard=0
if [ $# -eq 1 ] && [ "$1" = clipboard ]; then
    clipboard=1
fi

if [ "$clipboard" = 1 ]; then
    "$srcdir/paste_from_clipboard.sh"
else
    cat "$@"
fi |
# delete blank lines first
sed '/^[[:space:]]*$/d' |
# Add periods to the ends of lines if they don't have them so that they becomes demarked sentences
sed 's/\([^\.,]\)$/\1./g' |
# collapse lines
tr '\n' ' ' |
sed 's/\.[[:space:]]*$//' |
if [ "$clipboard" = 1 ]; then
    copy_to_clipboard.sh
else
    cat
fi
if has_terminal; then
    echo >&2
fi
