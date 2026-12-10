#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-08 19:47:26 +0700 (Tue, 08 Dec 2026)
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

# AI Agents in my priority order
#
# See HariSekhon/Knowledge-Base pages on AI and Ollama for reasons
#
#   https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md
#
#   https://github.com/HariSekhon/Knowledge-Base/blob/main/ollama.md
#
agent_order=(
    opencode  # suspiciously fast
    copilot   # much slower
    claude  # very poor open weight model support, see HariSekhon/Knowledge-Base page on Claude
    codex   # gets skills budget exceeded errors, making it a poor agent for use with several open weight models
    qwen
    pi
    omp
    cline
    openclaw  # awful red lobster colour palette that is hard to read on a black terminal, pass --no-color tui
    chatgpt
    dsh
    hermes  # Terminal Agent, not Hermes Desktop - but terminal agent has successive startup problems due to gateway restart foreground bug documented on the hermes.md page in Knowledge-Base so demoted it further down the list
    droid
    #kimi  # doesn't have native Ollama integration as of Dec 2026
    muse
    pool
    vscode
)

# shellcheck disable=SC2034,SC2154
usage_description="
Lists all installed AI Agents supported by Ollama

Returns the names that can be used by the Ollama launch command, one per line

Written to make it easy to pick an available one if the user doesn't specify which agent to use in adjacent scripts


My priority ordered list:

${agent_order[*]}


See HariSekhon/Knowledge-Base pages on AI and Ollama for reasons:

   https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md

   https://github.com/HariSekhon/Knowledge-Base/blob/main/ollama.md
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

num_args 0 "$@"

is_agent_installed(){
    local agent="$1"

    # special naming cases eg. for Desktop applications
    case "$agent" in
        chatgpt)
            [ -d "/Applications/ChatGPT.app" ] ||
            [ -d "$HOME/Applications/ChatGPT.app" ]
            return
            ;;
    esac

    if command -v "$agent" &>/dev/null; then
        return 0
    fi

    return 1
}

for agent in "${agent_order[@]}"; do
    if is_agent_installed "$agent"; then
        echo "$agent"
    else
        log "Not installed: $agent"
    fi
done
