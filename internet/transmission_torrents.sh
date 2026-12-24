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
Finds Transmission torrents by name matching the given substring

Custom substring matching is case insensitive
(transmission-remote -F n:str is case sensitive only so it isn't good enough
ps. it only works when it comes before --list in the arg list)


Uses adjacent script transmission_remote.sh to handle binary check, URL and authentication. See:

    transmission_remote.sh --help
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<substring>"

help_usage "$@"

max_args 1 "$@"

name="${1:-}"

timestamp "Getting Transmission Torrents"

if ! is_blank "$name"; then
    timestamp "Filtering matches for: $name"
    # --list table columns are not reliably parseable,
    # so filter name field in jq, extract the matching IDs, then re-fetch that subset of the table
    id_list="$(
        "$srcdir/transmission_remote.sh" -j --list |
        jq -r --arg name "$name" '
            [
                .arguments.torrents[]
                | select(((.name // "") | ascii_downcase) | contains(($name | ascii_downcase)))
                | .id
            ] | join(",")
        '
    )" || die "ERROR: failed to get Transmission torrent list"
    if is_blank "$id_list"; then
        timestamp "No Transmission Torrents found matching: $name"
        exit 0
    fi
    torrents="$("$srcdir/transmission_remote.sh" -t "$id_list" --list | grep -E '^[[:space:]]*[[:digit:]]+[[:space:]]' || :)"
else
    torrents="$("$srcdir/transmission_remote.sh" --list | grep -E '^[[:space:]]*[[:digit:]]+[[:space:]]' || :)"
fi

if [ -z "$torrents" ]; then
    timestamp "No Transmission Torrents found"
    exit 0
fi

count="$(wc -l <<< "$torrents" | tr -d '[:space:]')"

timestamp "Found $count ${name:+matching }torrent(s)"
echo >&2
echo "$torrents"
