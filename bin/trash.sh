#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-30 17:22:09 +0800 (Wed, 30 Dec 2026)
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
Moves a file to Trash portably on Linux or Mac

Useful to have staged deletion from the command line

Uses adjacent scripts:

    linux_trash.sh
    mac_trash.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<files>"

help_usage "$@"

min_args 1 "$@"

if ! is_linux && ! is_mac; then
    die "Only Linux and Mac are supported at this time"
fi

exitcode=0

for file in "$@"; do
    if [ ! -e "$file" ]; then
        warn "File '$file' does not exist"
        exitcode=1
        continue
    fi

    if is_linux; then
        "$srcdir/linux_trash.sh" "$file"
    elif is_mac; then
        "$srcdir/../mac/mac_trash.sh" "$file"
    else
        die "Neither Linux nor Mac detected late"
    fi
done

exit "$exitcode"
