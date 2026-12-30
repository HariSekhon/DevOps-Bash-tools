#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-31 00:50:09 +0800 (Thu, 31 Dec 2026)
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
Downscales any videos passed on the command line if their resolution is greater than 720p

This is a good trade off between size and graphics

If the environment variable DELETE_VIDEO_AFTER_DOWNSCALE=true then moves the origin file to Trash
to save space on the next emptytrash.sh

Uses adjacent scripts:

    video_resolution.sh

    video_to_720p_mp4.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<filenames>"

help_usage "$@"

min_args 1 "$@"

for filename; do
    timestamp "Checking resolution of: $filename"
    output="$("$srcdir/video_resolution.sh" "$filename")"
    read -r resolution _ <<< "$output"
    height="${resolution#*x}"
    if ! is_int "$height"; then
        die "ERROR: failed to determine resolution height for file '$filename', got: $height from $resolution"
    fi
    if [ "$height" -gt 720 ]; then
        format=720
        # prevent video_to_720p_mp4 from receiving this higher scale environment variable as it defeats the purpose
        unset FORMAT_1080
        if [ -n "${FORMAT_480:-}" ]; then
            format=480
        fi
        output_file="${filename%.*}.${format}p.mp4"
        output_existed=0
        if [ -e "$output_file" ]; then
            output_existed=1
        fi
        echo >&2
        timestamp "Downscaling file ($resolution): $filename"
        echo >&2
        "$srcdir/video_to_720p_mp4.sh" "$filename"
        mtime_epoch="$(file_mtime "$filename")"
        echo >&2
        timestamp "Setting downscaled file's timestamp to same as original"
        set_file_mtime "$output_file" "$mtime_epoch"
        echo >&2
        timestamp "Compare resolution and size for both files:"
        echo >&2
        "$srcdir/video_resolution.sh" "$filename" "$output_file"
        echo >&2
        if [ "${DELETE_VIDEO_AFTER_DOWNSCALE:-}" = true ] &&
           [ "$output_existed" -eq 0 ]; then
            "$srcdir/../bin/trash.sh" "$filename"
        else
            timestamp "Keeping source because output already existed: $filename"
        fi
        echo >&2
        echo >&2
    else
        timestamp "Resolution of file <= 720p, skipping: $filename"
    fi
done
