#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md
#
#  Author: Hari Sekhon
#  Date: 2024-10-25 02:27:53 +0200 (Fri, 25 Oct 2024)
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
Copies a GitHub URL file's contents to the system clipboard,
converting the URL to a raw GitHub content URL where necessary

If a local filename is passed then extracts the first GitHub file URL from its contents

Designed to quickly and easily copy link content into HariSekhon/Knowledge-Base repo
eg. for HariSekhon/SQL-scripts references to be easily copyable code blocks without having to follow links

Tip: add this to a hotkey in your editor or IDE

Limitation: only tested on public GitHub repos

Uses adjacent scripts:

    url_extract.sh
    github_url_to_raw_url.sh
    copy_to_clipboard.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<url_to_repo_file>"

help_usage "$@"

max_args 1 "$@"

raw_url="$("$srcdir/github_url_to_raw_url.sh" "$@")"

timestamp "Pulling Raw URL: $raw_url"

output="$(
    curl -sSf "$raw_url" |
    tee >("$srcdir/../bin/copy_to_clipboard.sh")
)"

bytes="$(wc -c <<< "$output")"
characters="$(wc -m <<< "$output")"
words="$(wc -w <<< "$output")"
# depends on locale to handle multi-byte chars, cos we live in a Unicode, not ASCII, world. Long live out Unicode overlords!
lines="$(wc -l <<< "$output")"

# strips whitespace
bytes="${bytes//[[:space:]]}"
characters="${characters//[[:space:]]}"
words="${words//[[:space:]]}"
lines="${lines//[[:space:]]}"

stats="lines: $lines, words: $words, characters: $characters, bytes: $bytes"

basename="${raw_url##*/refs/heads/*/}"

timestamp "Copied '$basename' to clipboard - $stats"
