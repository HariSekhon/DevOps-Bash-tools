#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-05-04 15:49:24 +0200 (Mon, 04 May 2026)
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
Parses the Google Chrome bookmark URLs and prints them one per line

Supports different profiles and querying specific Bookmarks subfolders

Useful to combine with another tool like chrome.sh to open all those tabs in a staggered throttled way
in order to avoid overloading a website, which often results in HTTP 429 Too Many Requests errors and time banning

You can specify the Google Chrome profile other than the Default profile - these may be called 'Profile N'
instead of the name you see in your browser and they aren't necessary continugous numbers either
(perhaps you created and deleted profiles).

You will need to investigate your directory structure to find these profile names under here on Linux:

    \$HOME/.config/google-chrome/\$profile

Or under here on Mac:

    \$HOME/Library/Application Support/Google/Chrome/\$profile


You can also specify the Bookmarks folder structure to return URLs for bookmarks only within that folder and its subfolders.

For example if you have a Bookmarks folder structure like this:

    Cities -> Czechia -> Prague

You can call this script like this to give only the URLs under there:

    ${0##*/} 'Cities.Czechia.Prague' 'Profile 5'
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<folder.subfolder2.subfolder3>] [<profile>]"

help_usage "$@"

#min_args 1 "$@"

# there is not an obvious Default profile like in Brave
# so we will take the first profile as the default if none is specified
profile="Default"
folder_path="."

if [ $# -eq 1 ]; then
    folder_path="$1"
elif [ $# -eq 2 ]; then
    folder_path="$1"
    profile="$2"
elif [ $# -gt 2 ]; then
    usage
fi

#if is_blank "$profile"; then
#    profile="$("$srcdir/chrome_profiles.sh" | awk '{print $1; exit}')"
#fi

if is_mac; then
    chrome_dir="$HOME/Library/Application Support/Google/Chrome"
else
    chrome_dir="$HOME/.config/google-chrome"
fi

profile_dir="$chrome_dir/$profile"

# newer Chrome versions store bookmarks in AccountBookmarks instead of Bookmarks
bookmarks_path="$profile_dir/Bookmarks"
if [ ! -f "$bookmarks_path" ] && [ -f "$profile_dir/AccountBookmarks" ]; then
    bookmarks_path="$profile_dir/AccountBookmarks"
fi

if [ ! -f "$bookmarks_path" ]; then
    die "ERROR: no bookmarks file found for profile '$profile' in '$profile_dir'"
fi

jq -r --arg path "$folder_path" '
    def urls:
        if type == "object" and .type == "url" then
            .url
        elif type == "object" and .type == "folder" then
            (.children // [])[] | urls
        else
            empty
        end;

    def match($name):
        select(
            .type == "folder"
            and (.name | ascii_downcase) == ($name | ascii_downcase)
        );

    ($path | if . == "" or . == "." then [] else split(".") end) as $parts

    | .roots
    | to_entries[]
    | .value
    | (if ($parts | length) == 0 then
        urls
     else
        . as $node
        | $parts
        | reduce .[] as $p (
            [$node];
            map(
                .children // []
                | .[]
                | match($p)
            )
        )
        | .[]
        | urls
     end)
' "$bookmarks_path"
