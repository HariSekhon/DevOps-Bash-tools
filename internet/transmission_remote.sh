#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-24 14:26:19 +0700 (Thu, 24 Dec 2026)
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
Runs transmission-remote CLI while handling URL and auto-adding authentication from environment

Environment variables:

    TRANSMISSION_URL        http://localhost:9091/transmission
    TRANSMISSION_USERNAME   enables basic auth if both username and password are set
    TRANSMISSION_PASSWORD
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<transmission_args>"

help_usage "$@"

min_args 1 "$@"

check_bin transmission-remote

export TRANSMISSION_URL="${TRANSMISSION_URL:-http://localhost:9091/transmission}"

transmission_args=("$TRANSMISSION_URL")

if ! is_blank "${TRANSMISSION_USERNAME:-}" &&
   ! is_blank "${TRANSMISSION_PASSWORD:-}"; then
    # -n user:pass must come before actions otherwise I got a 401 Unauthorized error
    transmission_args+=(-n "$TRANSMISSION_USERNAME:$TRANSMISSION_PASSWORD")
fi

transmission-remote "${transmission_args[@]}" "$@"
