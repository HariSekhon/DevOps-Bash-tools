#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-24 13:45:24 +0700 (Thu, 24 Dec 2026)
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
Deletes Transmission torrents selected by name regex match after review and prompting for confirmation

Regex matching is case insensitive


Uses adjacent scripts (see their --help):

    transmission_torrents.sh    handles getting torrents and filtering them by name regex match

    transmission_remote.sh      handles binary check, URL and authentication
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<name_regex>"

help_usage "$@"

num_args 1 "$@"

name_regex="$1"

torrents="$("$srcdir/transmission_torrents.sh" "$name_regex")"

if [ -z "$torrents" ]; then
    # printed in transmission_torrents.sh now
    #timestamp "No Transmission Torrents found matching: $name_regex"
    exit 0
fi

timestamp "Torrents Matching '$name_regex':"
echo >&2
echo "$torrents"
echo >&2

# extract torrent IDs
ids="$(awk '/^[[:space:]]*[[:digit:]]+[[:space:]]/ { print $1 }' <<< "$torrents")"

ask_yes "Delete these Transmission Torrents AND their downloaded files"

# want splitting
# shellcheck disable=SC2086
"$srcdir/transmission_delete_torrents_by_id.sh" $ids
