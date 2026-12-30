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
Moves a file to Trash on Mac

Useful to have staged deletion from the command line

Accounts for startup vs external volumes which require different handling to mimic Finder's behaviour
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<files>"

help_usage "$@"

min_args 1 "$@"

mac_only

exitcode=0

for file in "$@"; do
    if [ ! -e "$file" ]; then
        warn "File '$file' does not exist"
        exitcode=1
        continue
    fi

    # Determine the Trash directory based on the file's location.
    # Note: the startup volume can also appear under /Volumes/<name> on modern
    # macOS, so compare device IDs rather than relying on the path prefix alone
    if [[ "$file" =~ ^/Volumes/([^/]+)/ ]] &&
       [ "$(stat -f '%d' "$file")" != "$(stat -f '%d' /)" ]; then
        # file is on an external volume
        volume_name="${BASH_REMATCH[1]}"
        trash_dir="/Volumes/$volume_name/.Trashes/$UID"
        # create the .Trashes/ directory if it doesn't exist
        mkdir -p "$trash_dir" || die "Failed to create Trash directory '$trash_dir' on external volume"
    else
        # file is on the startup volume
        trash_dir="$HOME/.Trash"
    fi

    # move the file to the Trash, handling name conflicts
    filename=$(basename "$file")
    dest_path="$trash_dir/$filename"
    counter=1
    while [ -e "$dest_path" ]; do
        base="${filename%.*}"
        if [[ "$filename" == .* || "$base" == "$filename" ]]; then
            # dotfile or no extension: append counter without altering the name
            dest_path="$trash_dir/$filename ($counter)"
        else
            dest_path="$trash_dir/$base ($counter).${filename##*.}"
        fi
        counter=$((counter + 1))
    done

    mv "$file" "$dest_path"
    echo "Moved '$file' to '$dest_path'"
done

exit "$exitcode"
