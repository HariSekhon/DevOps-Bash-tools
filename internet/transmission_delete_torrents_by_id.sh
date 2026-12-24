#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-03 02:18:22 +0800 (Thu, 03 Dec 2026)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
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


Uses adjacent script transmission_remote.sh to handle binary check, URL and authentication. See:

    transmission_remote.sh --help
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<torrent_id> [<torrent_id_2> <torrent_id_3> ...]"

help_usage "$@"

min_args 1 "$@"

count="$#"

for torrent_id; do
    if ! is_int "$torrent_id"; then
        die "Invalid torrent ID passed, must be an integer: $torrent_id"
    fi
done

for torrent_id; do
    timestamp "Deleting Transmission torrent with ID: $torrent_id"
    "$srcdir/transmission_remote.sh" --torrent "$torrent_id" --remove-and-delete
done

echo >&2
timestamp "Deleted $count torrent(s) and their files"
