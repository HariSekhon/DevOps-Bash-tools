#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-09 19:32:36 +0700 (Wed, 09 Dec 2026)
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
Finds Intel-based apps that will not work after macOS 27 due to the removal of the Rosetta translation layer
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

num_args 0 "$@"

basedirs=(
    /Applications
    /System/Applications
    "$HOME/Applications"
)

find "${basedirs[@]}" -type d -name '*.app' -prune -print0 |
while IFS= read -r -d '' app; do
    plist="$app/Contents/Info.plist"

    [[ -f "$plist" ]] || continue

    executable="$(
        /usr/libexec/PlistBuddy \
            -c 'Print :CFBundleExecutable' \
            "$plist" 2>/dev/null
    )" || continue

    binary="$app/Contents/MacOS/$executable"

    [ -f "$binary" ] || continue

    archs="$(lipo -archs "$binary" 2>/dev/null)" || continue

    [[ " $archs " == *" x86_64 "* ]] || continue

    if [[ " $archs " == *" arm64 "* ]]; then
        type="Universal"
    else
        type="Intel-only"
    fi

    printf '%-12s %s\n' "$type" "$app"
done
