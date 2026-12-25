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
Parses the Brave bookmark URLs and prints them one per line

Supports different profiles and querying specific Bookmarks subfolders

Useful to combine with another tool like brave.sh to open all those tabs in a staggered throttled way
in order to avoid overloading a website, which often results in HTTP 429 Too Many Requests errors and time banning

You can specify the Brave profile other than the Default profile - these may be called 'Profile N'
instead of the name you see in your browser and they aren't necessary continugous numbers either
(perhaps you created and deleted profiles).

You will need to investigate your directory structure to find these profile names under here on Linux:

    \$HOME/.config/BraveSoftware/Brave-Browser/\$profile

Or under here on Mac:

    \$HOME/Library/Application Support/BraveSoftware/Brave-Browser/\$profile


You can also specify the Bookmarks folder structure to return URLs for bookmarks only within that folder and its subfolders.

For example if you have a Bookmarks folder structure like this:

    Cities -> Czechia -> Prague

You can call this script like this to give only the URLs under there:

    ${0##*/} 'Profile 5' 'Cities.Czechia.Prague'
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<folder.subfolder2.subfolder3>] [<profile>]"

help_usage "$@"

#min_args 1 "$@"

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

bookmarks_path="$HOME/.config/BraveSoftware/Brave-Browser/$profile/Bookmarks"

if is_mac; then
    bookmarks_path="$HOME/Library/Application Support/BraveSoftware/Brave-Browser/$profile/Bookmarks"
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
