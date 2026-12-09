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
Launches each installed Ollama AI Agent against a given prompt to test them

Prints a table of agents vs total runtimes in ascending time order,
which includes their startup overhead for the same prompt


This shows which agents have heavyweight startup costs (OpenClaw) vs lighter coding agents like OpenCode and Codex


By default iterates the list of installed AI Agents determined from adjacent script but omits desktop apps
that cannot take a prompt and exit such as ChatGPT desktop and DeepSeek Harness:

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
    agents_output="$(
        "$srcdir/ollama_agents_installed.sh" |
        # The following agents do not have non-interactive modes to run in this script:
        #
        #   chatgpt (due to being a desktop app)
        #   hermes-desktop
        #   deepseek-harness  (launches web UI not CLI)
        #
        # Hermes CLI is broken on succesive runs due to gateway foreground restart bug so exclude it for now
        #
        grep -Fxv \
             -e 'hermes' \
             -e 'dsh' \
             -e 'chatgpt' \
             -e 'hermes-desktop' \
             -e 'vscode' \
             -e 'pool' \
        || :
    )"
    while read -r agent; do
        agents+=("$agent")
    done <<< "$agents_output"
fi

export NON_INTERACTIVE=1

timestamp "Testing ${#agents[@]} Ollama AI Agents"
echo

bash4_required
declare -A timings=()

for agent in "${agents[@]}"; do
    hr
    echo "Agent: $agent"
    hr
    echo
    agent_start_time="$SECONDS"
    time "$srcdir/ollama_launch.sh" "$agent" "$prompt"
    agent_end_time="$SECONDS"
    agent_seconds="$((agent_end_time - agent_start_time))"
    timings["$agent"]="$agent_seconds"
    echo
    timestamp "Agent '$agent' completed successfully in $agent_seconds seconds"
    echo
    echo
done

echo
timestamp "All ${#agents[@]} Ollama AI Agent Tests Completed Successfully in $SECONDS seconds"
echo

echo
{
    printf 'Agent\tTime_in_Seconds\n'
    for agent in "${agents[@]}"; do
        printf '%-s\t%s\n' "$agent" "${timings[$agent]}"
    done
} |
column -t |
{
    # trick to not sort the header
    IFS= read -r header
    printf '%s\n' "$header"
    sort -k2n
}
