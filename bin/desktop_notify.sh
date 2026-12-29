#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-27 03:43:57 +0800 (Sun, 27 Dec 2026)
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
Sends a desktop notification in a portable way by detecting the operating system
and calling the right notifier

Supports Linux and macOS


Uses adjacent scripts:

    ../mac/mac_notify.sh
    ../bin/linux_notify.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<header> [<message> <submessage>]"

help_usage "$@"

min_args 1 "$@"
max_args 3 "$@"

if is_mac; then
    timestamp "OS is macOS, sending desktop notification"
    "$srcdir/../mac/mac_notify.sh" "$@"
elif is_linux; then
    timestamp "OS is Linux, sending desktop notification"
    "$srcdir/linux_notify.sh" "$@"
else
    die "OS not supported: $(uname)"
fi
