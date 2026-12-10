#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-10 02:44:32 +0700 (Thu, 10 Dec 2026)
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
Lists downloaded Ollama model context lengths in descending order


Context length is measured in tokens, not words or bytes
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

num_args 0 "$@"

models="$(
    ollama list |
    tail -n +2 |
    awk '{print $1}'
)"

{

printf '%-s\t%s\n' "Model" "Context_Length"

# if we fail to get the info for any model,
# fail fast - I do not want partial results that invalidate comparisons
# solve the issue, then re-run the script
while IFS= read -r model || [ -n "$model" ]; do
    context_length="$(
        ollama show "$model" --verbose |
        awk '/^[[:space:]]*context[[:space:]]*length[[:space:]]*/ {print $3}' |
        head -n 1
    )"
    printf '%-s\t%s\n' "$model" "$context_length"
done <<< "$models"

} |
column -t |
{
    # trick to not sort the header
    IFS= read -r header
    printf '%s\n' "$header"
    sort -k2nr
}
