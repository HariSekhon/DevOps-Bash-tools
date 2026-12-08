#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#  args: # don't inline runs as the terminal messes up # ollama_critique.sh ollama_launch.sh
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 17:55:03 +0700 (Tue, 08 Dec 2026)
#
#  https://github.com/HariSekhon/DevOps-Bash-tools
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
Launches a local AI Agent to critique given files, which can be supplied as args or stdin

Since the filenames are interpolated into an AI prompt, it is the responsibility of the user to not pass it untrusted
filenames that may trigger the AI to do something catastrophic like deleting your files

Uses adjacent script:

    ollama_launch.sh

which uses Ollama and the following environment variables:

    AI_AGENT - should be set to one of the Ollama supported AI agents
    AI_MODEL - inherited by
    AI_MODEL_NAME
    AI_MODEL_VERSION

See the HariSekhon/Knowledge-Base page on Ollama:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/ollama.md

    https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[<filenames>]"

help_usage "$@"

#num_args 1 "$@"

files=()

add_file() {
    # strip any trailing carriage return e.g. from Windows line endings
    local filename="${1%$'\r'}"
    if ! [ -f "$filename" ]; then
        die "File not found: $filename"
    fi
    files+=("$(readlink -f "$filename" || die "Failed to get absolute path to file: $filename")")
}

if [ $# -gt 0 ]; then
    for filename; do
        add_file "$filename"
    done
else
    if [ -t 0 ]; then
        usage "No files given as args and no file list piped on stdin! Pass filenames as args or pipe them on stdin"
    fi
    timestamp "Reading file list from stdin"
    while read -r filename || [ -n "$filename" ]; do
        add_file "$filename"
    done
fi

if [ "${#files[@]}" -eq 0 ]; then
    usage "No files given (as args or on stdin)"
fi

#export AI_AGENT="${AI_AGENT:-opencode}"

# Currently doing this in ollama_launch.sh
#
#if is_blank "${AI_MODEL:-}"; then
#    timestamp "No AI model specified, will pick first available model"
#    AI_MODEL="$("$srcdir/ollama_ai_models_installed_with_tooling.sh" | head -n 1)"
#    export AI_MODEL
#    if is_blank "$AI_MODEL"; then
#        usage "No downloaded AI models found! Is your Ollama setup incomplete?"
#    fi
#    timestamp "Using detected AI model: $AI_MODEL"
#fi

# quote each filename individually so the agent can tell paths apart even if they contain spaces
quoted_files="$(printf '"%s" ' "${files[@]}")"
quoted_files="${quoted_files% }"

# move this to an ai-prompts template in either this repo or HariSekhon/Knowledge-Base to abstract from the code
PROMPT="

Please read the files located at ${quoted_files} from disk, analyze their dependencies, and provide a professional code review.

Focus on:

Potential bugs or edge-case failures.
Security vulnerabilities (e.g., injection, unsafe variable expansion).
Adherence to its language best practices.
Readability and maintainability.
"

"$srcdir/ollama_launch.sh" "$PROMPT"
