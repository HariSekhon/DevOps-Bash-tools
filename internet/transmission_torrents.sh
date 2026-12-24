#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-24 13:45:24 +0700 (Thu, 24 Dec 2026)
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
Finds Transmission torrents by name matching the given substring

Substring matching is case insensitive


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
torrents="$("$srcdir/transmission_remote.sh" --list | grep -E '^[[:space:]]*[[:digit:]]+[[:space:]]' || :)"

if is_blank "$torrents"; then
    timestamp "No Transmission Torrents found"
    exit 0
fi

if ! is_blank "$name"; then
    timestamp "Filtering matches for: $name"
    matches="$(
        awk -v name="$name" '
            NR > 1 && index(tolower($0), tolower(name)) {
                print
            }
        ' <<< "$torrents"
    )"
    if is_blank "$matches"; then
        timestamp "No Transmission Torrents found matching: $name"
        exit 0
    fi
    torrents="$matches"
fi

count="$(wc -l <<< "$torrents" | tr -d '[:space:]')"

timestamp "Found $count ${name:+matching }torrent(s)"
echo >&2
echo "$torrents"
