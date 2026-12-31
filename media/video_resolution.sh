#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-24 13:05:14 +0700 (Thu, 24 Dec 2026)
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
Prints resolution and size of given video files


Output:

<WxH>   <size>  <filename1>
<WxH>   <size>  <filename2>


(Width x Height pixels)

Uses ffmpeg and attempts to install it if it's not already installed


See the Resolution and Downscaling sections of the Video page in HariSekhon/Knowledge-Base:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/video.md
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<files>"

help_usage "$@"

min_args 1 "$@"

if ! type -P ffprobe &>/dev/null; then
    timestamp "ffprobe not found in \$PATH, attempting to install ffmpeg package..."
    echo
    "$srcdir/../packages/install_packages.sh" ffmpeg
    echo
fi

for filename; do
    resolution="$(
        ffprobe -- "$filename" 2>&1 |
        grep 'Stream.*Video' |
        grep -Eo '[1-9][[:digit:]]+x[[:digit:]]+' |
        head -n 1 || :
    )"
    if is_blank "$resolution"; then
        die "ERROR: failed to get resolution for file: $filename"
    fi
    size="$(du -sh -- "$filename" | cut -f 1)"
    printf '%9s\t%4s\t%s\n' "$resolution" "$size" "$filename"
done
