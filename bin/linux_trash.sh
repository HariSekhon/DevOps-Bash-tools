#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-30 17:11:30 +0800 (Wed, 30 Dec 2026)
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
Moves a file to Trash on Linux

Useful to have staged deletion from the command line

Uses Gnome's mechanism first if it's installed, or KDE Plasma. Only supports Gnome and KDE at this time
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<files>"

help_usage "$@"

min_args 1 "$@"

linux_only

exitcode=0

for file in "$@"; do
    if [ ! -e "$file" ]; then
        warn "File '$file' does not exist"
        exitcode=1
        continue
    fi

    if type -P gio &> /dev/null; then
        gio trash "$file"
    elif type -P gvfs-trash &> /dev/null; then
        gvfs-trash "$file"
    elif type -P kioclient &> /dev/null; then
        kioclient move "$file" trash:/
    else
        die "None of 'gio' (GNOME/gvfs), 'gvfs-trash' nor 'kioclient' (KDE) is available"
    fi
done

exit "$exitcode"
