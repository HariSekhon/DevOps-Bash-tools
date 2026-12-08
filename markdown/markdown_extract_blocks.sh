#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: "" ../../knowledge/ai.md
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 17:29:12 +0700 (Tue, 08 Dec 2026)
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
Extracts all the blocks of a given type from a given markdown page, URL or stdin

Useful to find the indexes of a given reference block to use in scripts that pull
the latest information from my HariSekhon/Knowledge-Base repo:

    https://github.com/HariSekhon/Knowledge-Base

You could also piece together a script by extracting all the code blocks without the surrounding markdown

I can't believe I didn't think to write such a cool program earlier

Uses adjacent script:

    markdown_extract_block.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<block_type> <file_or_url>]"

help_usage "$@"

max_args 2 "$@"

if [ $# -eq 2 ]; then
    block_type="$1"
    markdown="$2"
elif [ $# -eq 1 ]; then
    block_type=""
    markdown="$1"
else
    block_type=""
    markdown="-"
fi

# capture stdin in a tmpfile to re-feed it to markdown_extract_block.sh in each iteration
# otherwise 2nd block onwards is lost
if [ "$markdown" = "-" ]; then
    tmp="$(mktemp)"
    trap_cmd "rm -f '$tmp'"
    # use standard input to act like a standard unix filter program for versatility
    cat > "$tmp"
    markdown="$tmp"
fi

# assume I never write any markdown page with more than 1000 blocks
# basic sanity check on the code and my documentation writing abilities :-)
for ((i=1; i<1000; i++)); do
    output="$("$srcdir/markdown_extract_block.sh" "$i" "$block_type" ${markdown:+"$markdown"})"
    # assumes I never write an empty documentation block
    if is_blank "$output"; then
        break
    fi
    timestamp "Markdown ${block_type:+$block_type }block $i:"
    echo >&2
    echo "$output"
    echo >&2
done
