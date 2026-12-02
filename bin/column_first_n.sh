#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-03 03:16:54 +0800 (Thu, 03 Dec 2026)
#
#  https///github.com/HariSekhon/DevOps-Bash-tools
#
#  License: see accompanying Hari Sekhon LICENSE file
#
#  If you're using my code you're welcome to connect with me on LinkedIn and optionally send me feedback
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
Does 'column -t' on only the first N columns and then joins the remainder of each line as is
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<num_columns_to_align>"

help_usage "$@"

min_args 1 "$@"

num_cols="$1"
shift || :

tmp_first="$(mktemp)"
tmp_rest="$(mktemp)"

trap 'rm -f "$tmp_first" "$tmp_rest"' EXIT

awk -F'\t' -v n="$num_cols" \
    -v first_file="$tmp_first" \
    -v rest_file="$tmp_rest" '
{
    first = rest = ""

    for (i = 1; i <= NF; i++) {
        if (i <= n)
            first = first (i > 1 ? "\t" : "") $i
        else
            rest = rest (i > n + 1 ? "\t" : "") $i
    }

    print first >> first_file
    print rest >> rest_file
}' "$@"

paste <(column -t -s $'\t' "$tmp_first") "$tmp_rest"
