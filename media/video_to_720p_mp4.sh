#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2020-05-19 19:42:22 +0100 (Tue, 19 May 2020)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn
#  and optionally send me feedback to help steer this or other code I publish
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
Downscales one or more video files to a new 720p mp4 using ffmpeg

Useful to trade-off size vs quality for storage or social media sharing


If the environment variables FORMAT_480 or FORMAT_1080 are set to any value,
will downscale it to 480p or 1080p instead of 720p and adjust the naming accordingly

Names the generated files the same except with the file extension replaced with '.720p.mp4'

Opens the video upon completion to check it unless environment variable NO_VIDEO_OPEN is set to any value

Skips files which already have a corresponding adjacent '.720p.mp4' file for safety

Will fail if given a video that is already below that resolution

Removes partially complete files for consistency using bash trapping

Installs ffmpeg using OS package manager if not already installed
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<video_files>"


scriptname="${0##*/}"

if [[ "$scriptname" =~ 480p ]]; then
    export FORMAT_480=1
    usage_description="$(sed '/environment variables FORMAT_480\|instead of 720p/d' <<< "$usage_description")"
    usage_description="${usage_description//720p/480p}"
elif [[ "$scriptname" =~ 1080p ]]; then
    export FORMAT_1080=1
    usage_description="$(sed '/FORMAT_1080\|instead of 720p/d' <<< "$usage_description")"
    usage_description="${usage_description//720p/1080p}"
fi

help_usage "$@"

min_args 1 "$@"

if ! type -P ffmpeg &>/dev/null; then
    timestamp "ffmpeg not found in \$PATH, attempting to install..."
    echo
    "$srcdir/../packages/install_packages.sh" ffmpeg
    echo
fi

check_bin ffmpeg

SECONDS=0

FFMPEG_LOGLEVEL="${FFMPEG_LOGLEVEL:-info}"

format=720
scale="-1:$format"
if [ -n "${FORMAT_480:-}" ]; then
    format=480
    # -2 forces the auto-calculated width to be divisible by 2 to avoid breaking libx264
    scale="-2:$format"
elif [ -n "${FORMAT_1080:-}" ]; then
    format=1080
    # -2 forces the auto-calculated width to be divisible by 2 to avoid breaking libx264
    scale="-2:$format"
fi

time \
for filepath in "$@"; do
    if ! [[ "$filepath" =~ ^\.*/ ]]; then
        filepath="./$filepath"
    fi
    new_mp4_filepath="${filepath%.*}.${format}p.mp4"
    if [ -s "$new_mp4_filepath" ]; then
        timestamp "File already exists, skipping: $new_mp4_filepath"
    else
        # shellcheck disable=SC2016
        trap_cmd 'echo; echo "removing partially done file:"; rm -fv -- "$new_mp4_filepath"; untrap'
        timestamp "converting $filepath => $new_mp4_filepath"
        # considered optimizing this to use GPU re-encoding by detecting what is available and adjusting
        # the command, but there are trade offs in quality, compatibility and larger file size,
        # working antagonistically to the purpose of downscaling,
        # so leaving on CPU intensive software encoding for now
        time ffmpeg -i "$filepath" \
                    -loglevel "$FFMPEG_LOGLEVEL" \
                    -vf "scale=$scale" \
                    -c:v libx264 \
                    -crf 23 \
                    -preset medium \
                    -c:a copy \
                    -movflags \
                    +faststart \
                    -- "$new_mp4_filepath"
        echo >&2
    fi
    if is_blank "${NO_VIDEO_OPEN:-}"; then
        "$srcdir/vidopen.sh" "$new_mp4_filepath"
    fi
done

echo >&2
timestamp "All conversions completed in $SECONDS secs"
untrap
