#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 18:08:29 +0700 (Tue, 08 Dec 2026)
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
Converts a given GitHub URL file to the raw file content URL for other scripts to pull the raw code or markdown

If a local filename is passed then extracts the first GitHub file URL from its contents

Uses adjacent script:

    ../bin/urlextract.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<github_url_or_filename> <branch>]"

help_usage "$@"

#num_args 1 "$@"

url="${1:-}"

if ! [[ "$url" =~ ^https?:// ]]; then
    url="$(
        "$srcdir/../bin/urlextract.sh" "$@" |
        grep -E -e 'github.com/.+?/.+?/blob/' \
                -e 'raw.githubusercontent.com' |
        head -n1 || :
    )"
    if is_blank "$url"; then
        usage "No URL passed to github_url_to_raw_url.sh and no GitHub file URL found in any file arg or stdin"
    fi
fi

if ! [[ "$url" =~ ^https://(github\.com/.+/.+/blob|raw.githubusercontent.com)/ ]]; then
    usage "Non-GitHub URL passed as first argument, must match https://github.com/ORG/REPO/blob/ or https://raw.githubusercontent.com/, instead got: $url"
fi

#sed -E 's|github\.com/([^/]+)/([^/]+)/blob/([^/]+)/|raw.githubusercontent.com/\1/\2/refs/heads/\3/|' <<< "$url"
url="${url/github.com/raw.githubusercontent.com}"
url="${url/\/blob\//\/refs\/heads\/}"
echo "$url"
