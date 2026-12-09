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

models=()
context_lengths=()
model_width=0
context_width=0

while read -r model; do
    context_length="$(
        ollama show "$model" --verbose |
        awk '/^[[:space:]]*context[[:space:]]*length[[:space:]]*/ {print $3}'
    )"
    models+=("$model")
    context_lengths+=("$context_length")
    if [ "${#model}" -gt "$model_width" ]; then
        model_width="${#model}"
        timestamp "updating model width: $model_width"
    fi
    if [ "${#context_length}" -gt "$context_width" ]; then
        context_width="${#context_length}"
        timestamp "updating context width: $context_width"
    fi
done < <(
    ollama list |
    tail -n +2 |
    awk '{print $1}'
)

printf "%-${model_width}s\\t%${context_width}s\\n" "Model" "Context_Length"

for i in "${!models[@]}"; do
    model="${models[$i]}"
    context_length="${context_lengths[$i]}"
    printf "%-${model_width}s\\t%${context_width}s\\n" "$model" "$context_length"
done |
sort -k2nr
