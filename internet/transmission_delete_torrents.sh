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
Finds Transmission torrents by name matching the given substring and prompts to delete them


Requires transmission-remote to be in \$PATH
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<substring>"

help_usage "$@"

num_args 1 "$@"

name="$1"

check_bin transmission-remote

timestamp "Getting torrents"
torrents="$(transmission-remote --list)"

timestamp "Filtering matches"
matches="$(
    awk -v name="$name" '
        NR > 1 && index(tolower($0), tolower(name)) {
            print
        }
    ' <<< "$torrents"
)"

if is_blank "$matches"; then
    timestamp "No torrents found matching: $name"
    exit 0
fi

timestamp "Torrents matching '$name':"
echo
echo "$matches"
echo

# extract torrent IDs
ids="$(awk '{ print $1 }' <<< "$matches")"

count="$(wc -l <<< "$ids" | tr -d '[:space:]')"

timestamp "Found $count matching torrent(s)"
echo

ask_yes "Delete these torrents AND their downloaded files"

while IFS= read -r id; do
    [ -n "$id" ] || continue
    echo "Removing torrent ID $id..."
    echo transmission-remote --torrent "$id" --remove-and-delete
done <<< "$ids"

timestamp "Deleted $count torrent(s) and their files"
