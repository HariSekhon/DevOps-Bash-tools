#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: "echo test"
#
#  Author: Hari Sekhon
#  Date: 2026-12-07 01:30:07 +0700 (Mon, 07 Dec 2026)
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
Submits a prompt to Ollama API without having to specify model or JSON boilerplate

Returns the full JSON result for programmatic parsing of both the content result and the metadata of tokens and timings

Environment Variables:

    AI_MODEL    format should be <name>[:<version>] - attempts to infer the first available model if this is not set

Uses adjacent script:

    ollama_api.sh

Used by adjacent scripts:

    ollama_time_models.sh
    ollama_token_models.sh
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<model>] <prompt>"

help_usage "$@"

min_args 1 "$@"
max_args 2 "$@"

model="${AI_MODEL:-}"

if [ $# -eq 1 ]; then
    prompt="$1"
elif [ $# -eq 2 ]; then
    model="$1"
    prompt="$2"
else
    usage "wrong number of args given"
fi

if is_blank "$model"; then
    timestamp "No AI model specified, attempting to infer the first available model"
    model="$(ollama list | head -n 2 | tail -n 1 | awk '{print $1; exit}' || :)"
    if is_blank "$model"; then
        usage "No AI model specified as arg or given in environment variable AI_MODEL and found not AI models from ollama list. Setup incomplete?"
    else
        timestamp "Using first detected model: $model"
    fi
fi

json_payload="$(jq -cn \
    --arg model  "$model" \
    --arg prompt "$prompt" \
    '{
        "model": $model,
        "messages": [
            {
                "role": "user",
                "content": $prompt
            }
        ],
        "stream": false
    }'
)"

# 'stream: false' prevents all the intermediate stuff from polluting the output
"$srcdir/ollama_api.sh" /chat "$json_payload" |
jq_debug_pipe_dump |
jq .

echo
