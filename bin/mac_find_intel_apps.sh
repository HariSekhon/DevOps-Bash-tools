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

Output:

    /Applications/Disk Inventory X.app
    ...
    ...

Some of these surprised me as these are major apps and system utilities supplied by Apple themselves that millions
of people will be using as core apps

If you pass a first arg it'll also output Universal apps that run on Intel but should work on macOS 28+ too
and prefixes them with Intel-only or Universal extra column to easily distinguish them:

    Intel-only     /Applications/Disk Inventory X.app
    Universal      /System/Applications/Photos.app
    Universal      /System/Applications/FindMy.app
    Universal      /System/Applications/Time Machine.app
    Universal      /System/Applications/Utilities/Activity Monitor.app
    Universal      /System/Applications/Utilities/Disk Utility.app
    Universal      /System/Applications/Utilities/Terminal.app
    Universal      /Applications/Speedtest.app
    Universal      /Applications/Google Chrome.app
    Universal      /Applications/Shazam.app
    Apple Silicon  /Applications/IntelliJ IDEA CE.app
    Apple Silicon  /Applications/Claude.app
    Apple Silicon  /Applications/Raycast.app
    Apple Silicon  /Applications/Xcode.app
    Apple Silicon  /Applications/Spotify.app
    Apple Silicon  /Applications/Google Drive.app
    Apple Silicon  /Applications/Docker.app
    Apple Silicon  /Applications/ChatGPT.app
    ...
    ...
    ...

You can also find some apps via Spotlight indexing using this command which is quicker but depends on if Spotlight
indexing which could be disabled and can miss things and also gives some files and sub-components of apps when usually
you just want a list of apps to upgrade or replace before macOS 28 breaks them:

    mdfind 'kMDItemExecutableArchitectures == \"x86_64\"'
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<any_value_to_show_all_app_types>"

help_usage "$@"

max_args 1 "$@"

# any non blank value enables this
include_all_apps="${1:-}"

basedirs=(
    /Applications
    /System/Applications
    "$HOME/Applications"
    /opt/homebrew
    /usr/local/Cellar  # Homebrew installed apps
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

    if [[ "$archs" == *arm64* ]] &&
       [[ "$archs" == *x86_64* ]]; then
        if is_blank "$include_all_apps"; then
            continue
        fi
        type="Universal"
    elif [[ "$archs" == *arm64* ]]; then
        if is_blank "$include_all_apps"; then
            continue
        fi
        type="Apple Silicon"
    elif [[ "$archs" == *x86_64* ]] ||
         [[ "$archs" == *i386* ]]; then
        type="Intel-only"
    else
        warn "Unrecognized Arch Type for '$binary': $archs"
    fi

    if ! is_blank "$include_all_apps"; then
        printf '%-14s %s\n' "$type" "$app"
    else
        printf '%s\n' "$app"
    fi
done
