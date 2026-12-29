#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-29 22:22:21 +0800 (Tue, 29 Dec 2026)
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
Sends a desktop notification on Linux

Used by adjacent script if Linux is detected:

    desktop_notify.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<title> [<message>]"

help_usage "$@"

min_args 1 "$@"

title="$1"
message="${2:-}"

check_bin notify-send

# alternatives like gdbus are ugly
# if we find any good ones we can add them here abstracted depending on availability

# the desktop environment is responsible for how this pop-up is rendered

# works on Gnome, KDE and Xfce
notify-send "$title" "$message"
