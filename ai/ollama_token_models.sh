#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-07 01:11:14 +0700 (Mon, 07 Dec 2026)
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

prompt="For these files how many input, thinking and output tokens are there, give only 3 numbers in this exact order"

# shellcheck disable=SC2034,SC2154
usage_description="
Submits the same given prompt arg and/or file(s) against installed Ollama models in serial using the Ollama API
and returns each model's token count in a table, sorted by output tokens and then input tokens ascending,
to compare how their tokenize and get a good estimate of how much submitting a given input will cost in output tokens

Caveat: doesn't currently include thinking tokens as the Ollama API doesn't return them

Environment Variables:

    OLLAMA_AI_MODELS   Uses this space separated list of models instead of all detected models
                       This is different from the official Ollama env var OLLAMA_MODELS
                       which is to the models storage path so we cannot use that
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<prompt_or_files>"

help_usage "$@"

min_args 1 "$@"

prompt=""

for arg; do
    if [ -f "$arg" ]; then
        timestamp "Reading file contents into prompt: $arg"
        prompt+="$(cat "$arg") "
    else
        prompt+="$arg "
    fi
done

models="${OLLAMA_AI_MODELS:-$("$srcdir/ollama_api.sh" tags | jq -r '.models[].model' | sort)}"

models="$(tr '[:space:]' '\n' <<< "$models")"

num_models="$(
    sed '/^[[:space:]]*$/d' <<< "$models" |
    wc -l |
    sed 's/[[:space:]]//g'
)"

timestamp "Testing $num_models models"

{
    tr ' ' '\t' <<< 'Model Input_Tokens Output_Tokens'

    while read -r model; do
        is_blank "$model" && continue

        timestamp "Testing model: $model"

        "$srcdir/ollama_prompt.sh" "$model" "$prompt" |
        jq -r '[
            .model,
            .prompt_eval_count,
            .eval_count
        ] | @tsv'
    done <<< "$models"
    echo >&2
} |
column -t -s $'\t' |
sort -k3,3n -k2,2n
echo >&2
timestamp "Completed in $SECONDS seconds"
