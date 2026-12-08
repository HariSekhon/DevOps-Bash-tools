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

# shellcheck disable=SC2034,SC2154
usage_description="
Lists all installed AI Agents supported by Ollama

Returns the names in a format that can be passed directly to Ollama launch

Written so I pick one if the user doesn't specify which one to use in adjacent scripts
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args=""

help_usage "$@"

num_args 0 "$@"

# my preferred integration order, based off registry/display order
agent_order=(
    claude
    chatgpt
    hermes
    openclaw
    opencode
    codex
    qwen
    copilot
    omp
    cline
    droid
    dsh
    #kimi  # doesn't have native Ollama integration as of Dec 2026
    muse
    pi
    pool
    vscode
)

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
