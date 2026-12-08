#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: 1 shell ../../knowledge/ai.md
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 17:10:27 +0700 (Tue, 08 Dec 2026)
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
Extracts the given markdown block number of given type from a markdown file, URL or stdin

If the markdown does not contain the specified block number of that type then outputs nothing

It is the responsibility of the calling code to check this

See Also:

    markdown_extract_blocks.sh - extracts all blocks.
                                 Useful to find the block number of the given type
                                 that you want to programmatically extract.
                                 Uses this script with a block iteration
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<block_number> [<block_type>] [<file_or_url>]"

help_usage "$@"

min_args 1 "$@"
max_args 3 "$@"

block_number="$1"
block_type="${2:-}"

if ! is_int "$block_number"; then
    usage "invalid first arg passed to ${0##*/}, wanted integer, got: $block_number"
fi

if [ "$block_number" -lt 1 ]; then
    usage "block number cannot be less than 1"
fi

if ! is_blank "$block_type" &&
   ! [[ "$block_type" =~ ^[[:alnum:]]+$ ]]; then
    usage "Invalid block type specified, must be empty or alphanumeric: $block_type"
fi

if [ $# -eq 3 ]; then
    markdown="$3"
    shopt -s nocasematch
    if [ -f "$markdown" ]; then
        log "Using local markdown page: $markdown"
    elif [[ "$markdown" =~ ^[[:space:]]*https?:// ]]; then
        tmp="$(mktemp)"
        trap_cmd "rm -f '$tmp'"
        curl -sSLf "$markdown" > "$tmp"
        markdown="$tmp"
    else
        usage "Last arg supplied was not a URL or a found local file: $markdown"
    fi
    shopt -u nocasematch
elif [ $# -eq 2 ]; then
    # use standard input to act like a standard unix filter program for versatility
    markdown="/dev/stdin"
elif [ $# -eq 1 ]; then
    # use standard input to act like a standard unix filter program for versatility
    markdown="/dev/stdin"
else
    usage "Wrong number of args given"
fi

if is_blank "$block_type"; then
    block_type="[[:alnum:]]*"
fi

awk -v block_number_wanted="$block_number" \
    -v block_type_wanted="$block_type" \
    '
    /^[[:space:]]*```[[:space:]]*$/ && inside {
        inside=0
        next
    }

    $0 ~ "^[[:space:]]*```[[:space:]]*" block_type_wanted "[[:space:]]*$" {
        block_number++
        inside=1
        next
    }

    inside && block_number == block_number_wanted {
        print
    }
' "$markdown"
