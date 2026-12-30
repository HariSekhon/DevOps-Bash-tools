#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-31 00:50:09 +0800 (Thu, 31 Dec 2026)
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
Downscales any videos passed on the command line if their resolution is greater than 720p

This is a good trade off between size and graphics
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<filenames>"

help_usage "$@"

min_args 1 "$@"

for filename; do
    output="$("$srcdir/video_resolution.sh" "$filename")"
    resolution="${output%%[[:space:]]*}"
    height="${resolution#*x}"
    if ! is_int "$height"; then
        die "ERROR: failed to determine resolution height for file '$filename', got: $height from $resolution"
    fi
    if [ "$height" -gt 720 ]; then
        timestamp "Downscaling file ($resolution): $filename"
        "$srcdir/video_to_720p_mp4.sh" "$filename"
        mtime_epoch="$(file_mtime "$filename")"
        set_file_mtime "${filename%.*}.720p.mp4" "$mtime_epoch"
        rm -vf -- "$filename"
        echo
    fi
done
