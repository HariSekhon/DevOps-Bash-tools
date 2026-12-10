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
Launches an Ollama Agent with a given prompt

Infers an agent and model from what's available if none are specified, with priority order based on my experience
of which AI coding agents are higher quality and more reliable


Used by adjacent script:

    ollama_launch_all_models.sh.sh


Uses adjacent script:

    ollama_agents_installed.sh


Lists the prioritized agent list:

    ollama_agents_installed.sh --help


See HariSekhon/Knowledge-Base AI Ollama page for reasonings:

    https://github.com/HariSekhon/Knowledge-Base/blob/main/ai.md

    https://github.com/HariSekhon/Knowledge-Base/blob/main/ollama.md


Environment Variables:

    AI_AGENT            the Ollama name of an installed AI Agent. Assumes you have installed this agent already
    AI_MODEL            format should be <name>[:<version>] - attempts to infer the first available model with
                        tooling capability if model is not given by this variable or CLI arg
    NON_INTERACTIVE=1   when set to \"1\", switches to non-interactive args for each agent where available.
                        Errors out if the selected agent doesn't have a non-interactive mode
                        Several of agents such as ChatGPT and Hermes Desktop don't have non-interactive mode

"

# used by usage() in lib/utils.sh
# shellcheck disable=SC2034
usage_args="[--non-interactive] [<agent>] [<model>] <prompt>"

help_usage "$@"

non_interactive=false
if [ "${1:-}" = "--non-interactive" ]; then
    timestamp "Running non-interactively via arg"
    non_interactive=true
    shift || :
elif [ "${NON_INTERACTIVE:-}" = 1 ]; then
    timestamp "Running non-interactively via environment variable"
    non_interactive=true
fi

min_args 1 "$@"
max_args 3 "$@"

agent="${AI_AGENT:-}"
model="${AI_MODEL:-}"
if is_blank "$model"; then
    if ! is_blank "${AI_MODEL_NAME:-}"; then
        model="$AI_MODEL_NAME"
        if ! is_blank "${AI_MODEL_VERSION:-}"; then
            model+=":$AI_MODEL_VERSION"
        fi
    fi
fi

if [ $# -eq 3 ]; then
    # not testing if the agent or models are installed,
    # will rely on the ollama command catching them instead
    # no point duplicating that error handling
    agent="$1"
    model="$2"
    prompt="$3"
elif [ $# -eq 2 ]; then
    agent="$1"
    prompt="$2"
elif [ $# -eq 1 ]; then
    prompt="$1"
else
    usage "wrong number of args given"
fi

if is_blank "$agent"; then
    timestamp "No AI agent specified, will pick first available agent"
    agent="$(
        "$srcdir/ollama_agents_installed.sh" |
        #grep \
        #     -e 'claude' \
        #     -e 'codex' \
        #     -e 'opencode' |
        head -n 1 || :
    )"
    if is_blank "$agent"; then
        die "No installed AI agents detected! Is your Ollama setup incomplete?"
    fi
    timestamp "Using detected AI agent: $agent"
fi

if is_blank "$model"; then
    timestamp "No AI model specified, will pick first available model"
    model="$("$srcdir/ollama_models_installed_with_tooling.sh" | head -n 1 || :)"
    if is_blank "$model"; then
        usage "No downloaded AI models found! Is your Ollama setup incomplete?"
    fi
    timestamp "Using detected AI model: $model"
fi

declare -A agent_prompt_args=(
    [claude]="-p"
    # codex exec runs non-interactively and exits, just pass the prompt as a straight arg for interactive mode
    #[codex]="exec"
    [codex]="--sandbox workspace-write"
    [copilot]="-p"
    [gemini]="-p"
    [hermes]="chat --query"
    [kimi]="-p"
    [opencode]="-p"
    # disable openclaw's red lobster colour which is hard to read on a black terminal
    [openclaw]="agent --agent main --no-color --message"
    # omp takes prompt as first arg, no options needed here
    # qwen takes prompt as first arg, no options needed here
)

if [ "$non_interactive" = true ]; then
    case "$agent" in
        # no change to these AI agent's needed agent_prompt_args
        claude|cline|copilot|gemini|hermes|openclaw)
            :
            ;;
        opencode)
            agent_prompt_args["opencode"]="run"
            ;;
        codex)
            # Codex automatically inherits --cd "$PWD"
            agent_prompt_args["codex"]="exec --sandbox workspace-write"
            ;;
        droid)
            agent_prompt_args["droid"]="exec"
            ;;
        deepseek|deepseek-harness|dsh)
            agent_prompt_args["dsh"]="headless"
            die "DeepSeek ollama integration runs DeepSeek web not CLI"
            ;;
        omp)
            agent_prompt_args["omp"]="-p"
            ;;
        pi)
            agent_prompt_args["pi"]="--print"
            ;;
        qwen)
            agent_prompt_args["qwen"]="-p"
            ;;
        #cline|muse|pool|vscode|chatgpt|hermes-desktop)
        muse|pool|vscode|chatgpt|hermes-desktop)
            die "Agent '$agent' does not have a verified non-interactive one-shot invocation"
            ;;
        *)
            die "No non-interactive invocation configured for agent '$agent'"
            ;;
    esac
fi

timestamp "Launching Ollama AI Agent '$agent' with model '$model' and prompt: $prompt"
echo
set -x
ollama launch "$agent" --model "$model" -- ${agent_prompt_args[$agent]:+${agent_prompt_args[$agent]}} "$prompt"
