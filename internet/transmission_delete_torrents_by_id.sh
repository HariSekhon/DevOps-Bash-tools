#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-03 02:18:22 +0800 (Thu, 03 Dec 2026)
#
#  https///github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn and optionally send me feedback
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
Deletes given Transmission torrents by their transmission IDs including their data


Requires transmission-remote to be in \$PATH
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<torrent_id> [<torrent_id_2> <torrent_id_3> ...]"

help_usage "$@"

min_args 1 "$@"

check_bin transmission-remote

export TRANSMISSION_URL="${TRANSMISSION_URL:-http://localhost:9091/transmission}"

transmission_args=("$TRANSMISSION_URL")

if ! is_blank "${TRANSMISSION_USERNAME:-}" &&
   ! is_blank "${TRANSMISSION_PASSWORD:-}"; then
    transmission_args+=(-n "$TRANSMISSION_USERNAME:$TRANSMISSION_PASSWORD")
fi

count="$#"

for torrent_id; do
    timestamp "Deleting Transmission torrent with ID: $torrent_id"
    # -n user:pass must come before actions otherwise I got a 401 Unauthorized error
    transmission-remote "${transmission_args[@]}" --torrent "$torrent_id" --remove-and-delete
done

timestamp "Deleted $count torrent(s) and their files"
