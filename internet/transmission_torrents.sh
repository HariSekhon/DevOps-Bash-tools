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
Finds Transmission torrents by name matching the given regular expression

Regex matching is case insensitive and uses jq regular expression syntax
(transmission-remote -F n:str is case sensitive only so it is not sufficient
and only works when it comes before --list in the arg list)


Uses adjacent script transmission_remote.sh to handle binary check, URL and authentication. See:

    transmission_remote.sh --help
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<name_regex>]"

help_usage "$@"

max_args 1 "$@"

name_regex="${1:-}"

timestamp "Getting Transmission Torrents"

id_list=""

if ! is_blank "$name_regex"; then
    timestamp "Filtering torrent names matching regex: $name_regex"
    # --list table columns are not reliably parseable,
    # so filter name field in jq, extract the matching IDs, then re-fetch that subset of the table
    # further down as a unified --list action so the output and any further dependent parsing is always consistent
    id_list="$(
        "$srcdir/transmission_remote.sh" -j --list |
        jq -r --arg name "$name_regex" '
            [
                .arguments.torrents[]
                | select((.name // "") | test($name; "i"))
                | .id
            ] | join(",")
        '
    )" || die "ERROR: failed to get Transmission torrent list"
    if is_blank "$id_list"; then
        timestamp "No Transmission Torrents found matching regex: $name_regex"
        exit 0
    fi
fi

# capture the list first so daemon/auth failures propagate via die,
# as grep's exit 1 on no match is a legitimate empty result
torrent_list="$(
    "$srcdir/transmission_remote.sh" ${id_list:+-t "$id_list"} --list
)" || die "ERROR: failed to get Transmission torrent list"

torrents="$(grep -E '^[[:space:]]*[[:digit:]]+[[:space:]]' <<< "$torrent_list" || :)"

if [ -z "$torrents" ]; then
    timestamp "No Transmission Torrents found"
    exit 0
fi

count="$(wc -l <<< "$torrents" | tr -d '[:space:]')"

if is_blank "$name_regex"; then
    timestamp "Found $count torrent(s)"
else
    timestamp "Found $count torrent(s) matching regex: $name_regex"
fi

echo >&2

cat <<EOF
$torrents
EOF
