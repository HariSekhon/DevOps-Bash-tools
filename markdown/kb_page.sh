#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: uk.md
#  args: ai.md
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 17:58:26 +0700 (Tue, 08 Dec 2026)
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

KB_GITHUB_URL="https://github.com/HariSekhon/Knowledge-Base"
KB_DEFAULT_BRANCH="main"
KB_LOCAL_REPO="$srcdir/../../knowledge"

# shellcheck disable=SC2034,SC2154
usage_description="
Quick prints the named HariSekhon/Knowledge-Base page and copies it to clipboard for fast pasting

You can combine this with the adjacent script ../github/github_url_to_raw_url.sh
to then extract the raw code or markdown URL contents
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<page_name>"

help_usage "$@"

num_args 1 "$@"

page="$1"
if ! [[ "$page" =~ \.md$ ]]; then
    page+=".md"
fi

# if we have a local repo use it to find if it's a sub-page
if [ -d "$KB_LOCAL_REPO" ]; then
    page_path="$(cd "$KB_LOCAL_REPO" && find . -name "$page" -type f | sed 's|^./||' || :)"
    if is_blank "$page_path"; then
        die "Failed to find page in local Knowledge-Base repo: $page"
    fi
    page="$page_path"
fi

echo -n "$KB_GITHUB_URL/blob/$KB_DEFAULT_BRANCH/$page" |
tee >("$srcdir/../bin/copy_to_clipboard.sh")
echo
