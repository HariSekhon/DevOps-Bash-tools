#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: ai_prompt_template.sh
#
#  Author: Hari Sekhon
#  Date: 2026-12-27 21:35:03 +0800 (Sun, 27 Dec 2026)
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
. "$srcdir/lib/github.sh"

# one per line for parsing further down
# shellcheck disable=SC2034,SC2154
usage_description="
Quick prints the markdown link to a GitHub file by finding its repo under ~/git or ~/github
and then constructing the URL to it from the repo remote GitHub origin, printing and
copying it to clipboard for fast pasting


Uses adjacent script:

    ../github/github_file_link.sh

Requires GitHub CLI to be in the \$PATH
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<filepath_substring>"

help_usage "$@"

num_args 1 "$@"

filepath_substring="$1"

github_url="$("$srcdir/../github/github_file_link.sh" "$filepath_substring")"

sed '
    s|https://github.com/|:octocat: |;
    s|/blob/[^/]*/| |;
' <<< "[$github_url]($github_url)" |
tee >("$srcdir/../bin/copy_to_clipboard.sh")
