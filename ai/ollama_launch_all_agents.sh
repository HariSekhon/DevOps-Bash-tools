#!/usr/bin/env bash
#  vim:ts=4:sts=4:sw=4:et
#
#  Author: Hari Sekhon
#  Date: 2026-12-10 01:46:48 +0700 (Thu, 10 Dec 2026)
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
Launch each installed Ollama AI Agent against a given prompt to test them and prints their total runtime for each one

This shows which agents have heavyweight startup costs (OpenClaw) vs lighter coding agents like OpenCode and Codex


By default iterates the list of installed AI Agents determined from adjacent script:

    ollama_agents_installed.sh


User can specify a list of agents on the command line ias args,
in which case it is the user's responsibility to check they are actually installed and working


Uses adjacent script:

    ollama_launch.sh


Specify the model in an environment variable AI_MODEL or see ollama_launch.sh --help for how it will pick a model
"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="<prompt> [<agents>]"

help_usage "$@"

min_args 1 "$@"

prompt="$1"
shift || :

agents=()
if [ "${#@}" -gt 0 ]; then
    agents=("$@")
else
    while read -r agent; do
        agents+=("$agent")
    done < <(
        "$srcdir/ollama_agents_installed.sh" |
        grep -v -e 'openclaw' \
                -e 'opencode' \
                -e 'codex' \
        || :
    )
fi

export NON_INTERACTIVE=1

for agent in "${agents[@]}"; do
    hr
    echo "Agent: $agent"
    hr
    echo
    SECONDS=0
    "$srcdir/ollama_launch.sh" "$agent" "$prompt"
    echo
    timestamp "Agent '$agent' completed in $SECONDS seconds"
    echo
done
