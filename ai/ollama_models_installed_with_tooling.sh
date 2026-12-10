#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-09 00:19:17 +0700 (Wed, 09 Dec 2026)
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

# My preferred agents in order
#
# See HariSekhon/Knowledge-Base pages on AI and Ollama for reasons
#
#   https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md
#
#   https://github.com/HariSekhon/Knowledge-Base/blob/main/ollama.md
#
# Substring matches so use the longest version of a model name that has tooling
# excluding its versions which we will determine automatically from Ollama
model_order=(
    qwen4
    qwen3
    gemma4
    gemma3
    gpt-oss
    deepseek-r1
    devstral
    mistral
    #deepseek-coder     # does not support tools
    #deepseek-coder-v2  # does not support tools
    glm4  # decent
    #glm-ocr  # horrible hallucinations
    glm-4.7-flash
    nemotron-3.5-lightning
    muse-glimmer
)

# shellcheck disable=SC2034,SC2154
usage_description="
Lists all AI Models available in Ollama that have tooling support

Returns the names that can be used by Ollama, one per line

Written to make it easy to pick an available model if the user doesn't specify which one to use in adjacent scripts


My priority ordered list:

${model_order[*]}


See HariSekhon/Knowledge-Base pages on AI and Ollama for reasons:

   https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md

   https://github.com/HariSekhon/Knowledge-Base/blob/main/ollama.md
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

num_args 0 "$@"

models_installed="$(
    ollama list |
    tail -n +2 |
    # sort by biggest model first to use the model capable model if in doubt
    sort -k3n |
    awk '{print $1}'
)"

get_model(){
    local model="$1"
    grep -F "$model" <<< "$models_installed" || :
}

for model in "${model_order[@]}"; do
    get_model "$model"
done |
# from DevOps-Perl-tools
if type -P uniq_order_preserved.pl &>/dev/null; then
    uniq_order_preserved.pl
else
    cat
fi
